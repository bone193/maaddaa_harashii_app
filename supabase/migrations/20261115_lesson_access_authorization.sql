-- PROPOSED LOCAL MIGRATION ONLY.
-- Do not apply to production until live schema, migration history, backup,
-- rollback, and owner approval have been completed.

-- 1. Authoritative lesson access classification.
ALTER TABLE public.lessons
    ADD COLUMN IF NOT EXISTS access_level TEXT NOT NULL DEFAULT 'subscription_required';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'public.lessons'::regclass
          AND conname = 'lessons_access_level_check'
    ) THEN
        ALTER TABLE public.lessons
            ADD CONSTRAINT lessons_access_level_check
            CHECK (access_level IN (
                'public_free',
                'authenticated_free',
                'subscription_required'
            ));
    END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS idx_lessons_access_level
    ON public.lessons(access_level);

-- Existing hardening grants only safe metadata columns. Add the policy field.
GRANT SELECT (access_level)
    ON TABLE public.lessons TO authenticated;

-- 2. Audited lesson access-level changes.
CREATE TABLE IF NOT EXISTS public.lesson_access_level_audit (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
    old_access_level TEXT,
    new_access_level TEXT NOT NULL,
    changed_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    reason TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_lesson_access_audit_lesson_time
    ON public.lesson_access_level_audit(lesson_id, changed_at DESC);

ALTER TABLE public.lesson_access_level_audit ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Admins view lesson access audit"
    ON public.lesson_access_level_audit;
CREATE POLICY "Admins view lesson access audit"
    ON public.lesson_access_level_audit FOR SELECT
    TO authenticated
    USING (public.is_admin());

REVOKE INSERT, UPDATE, DELETE
    ON public.lesson_access_level_audit FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.audit_lesson_access_level_change()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    IF NEW.access_level IS DISTINCT FROM OLD.access_level THEN
        IF auth.uid() IS NULL OR NOT public.is_admin() THEN
            RAISE EXCEPTION 'Only an authenticated administrator may change lesson access.';
        END IF;

        INSERT INTO public.lesson_access_level_audit (
            lesson_id,
            old_access_level,
            new_access_level,
            changed_by,
            reason
        ) VALUES (
            NEW.id,
            OLD.access_level,
            NEW.access_level,
            auth.uid(),
            NULLIF(current_setting('request.jwt.claims', true)::jsonb ->> 'lesson_access_reason', '')
        );
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS audit_lesson_access_level_change
    ON public.lessons;
CREATE TRIGGER audit_lesson_access_level_change
    BEFORE UPDATE OF access_level ON public.lessons
    FOR EACH ROW
    EXECUTE FUNCTION public.audit_lesson_access_level_change();

REVOKE ALL ON FUNCTION public.audit_lesson_access_level_change()
    FROM PUBLIC, anon, authenticated;

-- 3. Minimal teacher verification and assignment boundary.
CREATE TABLE IF NOT EXISTS public.teacher_verifications (
    teacher_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (
        status IN ('pending', 'approved', 'rejected', 'suspended')
    ),
    verified_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    verified_at TIMESTAMPTZ,
    decision_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.teaching_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    teacher_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
    lesson_id UUID REFERENCES public.lessons(id) ON DELETE CASCADE,
    starts_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    ends_at TIMESTAMPTZ,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT teaching_assignments_valid_period CHECK (
        ends_at IS NULL OR ends_at > starts_at
    )
);

CREATE INDEX IF NOT EXISTS idx_teaching_assignments_teacher_scope
    ON public.teaching_assignments(teacher_id, course_id, lesson_id, is_active);

ALTER TABLE public.teacher_verifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teaching_assignments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Teachers view own verification"
    ON public.teacher_verifications;
CREATE POLICY "Teachers view own verification"
    ON public.teacher_verifications FOR SELECT
    TO authenticated
    USING (teacher_id = auth.uid() OR public.is_admin());

DROP POLICY IF EXISTS "Admins manage teacher verification"
    ON public.teacher_verifications;
CREATE POLICY "Admins manage teacher verification"
    ON public.teacher_verifications FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Teachers view own assignments"
    ON public.teaching_assignments;
CREATE POLICY "Teachers view own assignments"
    ON public.teaching_assignments FOR SELECT
    TO authenticated
    USING (teacher_id = auth.uid() OR public.is_admin());

DROP POLICY IF EXISTS "Admins manage teaching assignments"
    ON public.teaching_assignments;
CREATE POLICY "Admins manage teaching assignments"
    ON public.teaching_assignments FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

CREATE OR REPLACE FUNCTION public.has_active_teaching_assignment(
    p_teacher_id UUID,
    p_course_id UUID,
    p_lesson_id UUID
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.teacher_verifications verification
        JOIN public.teaching_assignments assignment
          ON assignment.teacher_id = verification.teacher_id
        WHERE verification.teacher_id = p_teacher_id
          AND verification.status = 'approved'
          AND assignment.course_id = p_course_id
          AND assignment.is_active = true
          AND assignment.starts_at <= now()
          AND (assignment.ends_at IS NULL OR assignment.ends_at > now())
          AND (assignment.lesson_id IS NULL OR assignment.lesson_id = p_lesson_id)
    );
$$;

REVOKE ALL ON FUNCTION public.has_active_teaching_assignment(UUID, UUID, UUID)
    FROM PUBLIC, anon, authenticated;

-- 4. Replace lesson authorization with the authoritative access policy.
CREATE OR REPLACE FUNCTION public.get_lesson_secure_content(p_lesson_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_profile RECORD;
    v_lesson RECORD;
    v_course RECORD;
    v_access_level TEXT;
BEGIN
    SELECT * INTO v_lesson
    FROM public.lessons
    WHERE id = p_lesson_id
      AND publication_status = 'published';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Lesson not found or unavailable.';
    END IF;

    v_access_level := COALESCE(v_lesson.access_level, 'subscription_required');

    SELECT * INTO v_course
    FROM public.courses
    WHERE id = v_lesson.course_id
      AND is_active = true;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Course not found or unavailable.';
    END IF;

    -- Public-free content is the only content available without Auth.
    IF v_access_level <> 'public_free' THEN
        IF v_user_id IS NULL THEN
            RAISE EXCEPTION 'Authentication is required.';
        END IF;

        SELECT * INTO v_profile
        FROM public.profiles
        WHERE id = v_user_id;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Profile not found.';
        END IF;

        IF v_profile.role = 'admin' THEN
            NULL;
        ELSIF v_profile.role = 'teacher' THEN
            IF NOT public.has_active_teaching_assignment(
                v_user_id, v_lesson.course_id, v_lesson.id
            ) THEN
                RAISE EXCEPTION 'Teacher assignment does not authorize this lesson.';
            END IF;
        ELSIF v_profile.role = 'student' THEN
            IF v_profile.academic_level_id IS DISTINCT FROM v_course.academic_level_id THEN
                RAISE EXCEPTION 'Access denied for this academic level.';
            END IF;

            IF v_access_level = 'subscription_required'
               AND NOT public.has_active_annual_subscription(v_user_id) THEN
                RAISE EXCEPTION 'An active subscription is required.';
            END IF;
        ELSE
            RAISE EXCEPTION 'Access denied.';
        END IF;
    END IF;

    RETURN jsonb_build_object(
        'id', v_lesson.id,
        'course_id', v_lesson.course_id,
        'title', v_lesson.title,
        'description', v_lesson.description,
        'content_type', v_lesson.content_type,
        'content_text', v_lesson.content_text,
        'storage_path', v_lesson.storage_path,
        'external_url', v_lesson.external_url,
        'duration', v_lesson.duration,
        'access_level', v_access_level,
        'is_locked', false
    );
END;
$$;

REVOKE ALL ON FUNCTION public.get_lesson_secure_content(UUID)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_lesson_secure_content(UUID)
    TO anon, authenticated;
