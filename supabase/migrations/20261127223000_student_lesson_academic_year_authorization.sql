-- LOCAL IMPLEMENTATION ONLY.
-- Do not apply to production until current schema/migration history are
-- verified and the owner approves deployment. This keeps lesson opening
-- aligned with the academic-year filtering used by the Flutter course list.

BEGIN;

-- Keep an explicit lesson-level year available for targeted lesson metadata.
-- Existing and new clients may omit it; authorization falls back to the
-- owning course's academic year for backwards compatibility.
ALTER TABLE public.lessons
    ADD COLUMN IF NOT EXISTS academic_year_id UUID
        REFERENCES public.academic_years(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_lessons_academic_year
    ON public.lessons(academic_year_id);

-- Server-recorded lesson entitlements:
-- Keeps an already-opened paid lesson accessible online after subscription expiry
-- ONLY while the student's account is active, their current academic level and
-- academic year still match, and the lesson remains published.
CREATE TABLE IF NOT EXISTS public.student_lesson_entitlements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
    academic_level_id UUID NOT NULL REFERENCES public.academic_levels(id) ON DELETE RESTRICT,
    academic_year_id UUID NOT NULL REFERENCES public.academic_years(id) ON DELETE RESTRICT,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    revoked_at TIMESTAMPTZ,
    revocation_reason TEXT
);

ALTER TABLE public.student_lesson_entitlements
    DROP CONSTRAINT IF EXISTS student_lesson_entitlements_student_id_lesson_id_key;

DROP INDEX IF EXISTS public.idx_student_lesson_entitlements_active;
CREATE UNIQUE INDEX idx_student_lesson_entitlements_active
    ON public.student_lesson_entitlements(student_id, lesson_id)
    WHERE revoked_at IS NULL;

ALTER TABLE public.student_lesson_entitlements ENABLE ROW LEVEL SECURITY;
DO $$
DECLARE
    entitlement_policy RECORD;
BEGIN
    FOR entitlement_policy IN
        SELECT policyname
        FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename = 'student_lesson_entitlements'
    LOOP
        EXECUTE format(
            'DROP POLICY %I ON public.student_lesson_entitlements',
            entitlement_policy.policyname
        );
    END LOOP;
END;
$$;
REVOKE ALL ON TABLE public.student_lesson_entitlements
    FROM PUBLIC, anon, authenticated;

-- Rule 1: Changing a student's academic level or year revokes prior entitlements.
CREATE OR REPLACE FUNCTION public.revoke_entitlements_on_student_scope_change()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    IF NEW.academic_level_id IS DISTINCT FROM OLD.academic_level_id
       OR NEW.academic_year_id IS DISTINCT FROM OLD.academic_year_id THEN
        UPDATE public.student_lesson_entitlements
        SET revoked_at = now(),
            revocation_reason = 'student_academic_scope_changed'
        WHERE student_id = NEW.id
          AND revoked_at IS NULL
          AND (
              academic_level_id IS DISTINCT FROM NEW.academic_level_id
              OR academic_year_id IS DISTINCT FROM NEW.academic_year_id
          );
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_revoke_entitlements_on_student_scope_change ON public.profiles;
CREATE TRIGGER trg_revoke_entitlements_on_student_scope_change
    AFTER UPDATE OF academic_level_id, academic_year_id ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.revoke_entitlements_on_student_scope_change();
REVOKE ALL ON FUNCTION public.revoke_entitlements_on_student_scope_change()
    FROM PUBLIC, anon, authenticated;

-- Rule 2: Archiving a lesson permanently revokes its entitlements.
CREATE OR REPLACE FUNCTION public.revoke_entitlements_on_lesson_archive()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    IF NEW.publication_status = 'archived'
       AND OLD.publication_status IS DISTINCT FROM NEW.publication_status THEN
        UPDATE public.student_lesson_entitlements
        SET revoked_at = now(),
            revocation_reason = 'lesson_archived'
        WHERE lesson_id = NEW.id
          AND revoked_at IS NULL;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_revoke_entitlements_on_lesson_unpublish ON public.lessons;
DROP TRIGGER IF EXISTS trg_revoke_entitlements_on_lesson_archive ON public.lessons;
CREATE TRIGGER trg_revoke_entitlements_on_lesson_archive
    AFTER UPDATE OF publication_status ON public.lessons
    FOR EACH ROW
    EXECUTE FUNCTION public.revoke_entitlements_on_lesson_archive();
REVOKE ALL ON FUNCTION public.revoke_entitlements_on_lesson_archive()
    FROM PUBLIC, anon, authenticated;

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
    v_required_academic_year_id UUID;
    v_has_subscription BOOLEAN := false;
    v_has_entitlement BOOLEAN := false;
    v_record_entitlement BOOLEAN := false;
    v_result JSONB;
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

    v_required_academic_year_id := COALESCE(
        v_lesson.academic_year_id,
        v_course.academic_year_id
    );

    -- Public-free content remains available to guests by design.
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
        IF v_profile.account_status IS DISTINCT FROM 'active' THEN
            RAISE EXCEPTION 'Account is not active.';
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
            -- Prefer stable IDs. Legacy courses without an ID may match the
            -- year name, consistent with the existing Flutter listing logic.
            IF v_required_academic_year_id IS NOT NULL THEN
                IF v_profile.academic_year_id IS DISTINCT FROM v_required_academic_year_id THEN
                    RAISE EXCEPTION 'Access denied for this academic year.';
                END IF;
            ELSIF NULLIF(BTRIM(v_course.academic_year), '') IS NOT NULL THEN
                IF NOT EXISTS (
                    SELECT 1
                    FROM public.academic_years AS academic_year
                    WHERE academic_year.id = v_profile.academic_year_id
                      AND LOWER(BTRIM(academic_year.name)) =
                          LOWER(BTRIM(v_course.academic_year))
                ) THEN
                    RAISE EXCEPTION 'Access denied for this academic year.';
                END IF;
            ELSE
                RAISE EXCEPTION 'Course academic year is not configured.';
            END IF;

            IF v_profile.academic_level_id IS DISTINCT FROM v_course.academic_level_id THEN
                RAISE EXCEPTION 'Access denied for this academic level.';
            END IF;

            IF v_access_level = 'subscription_required' THEN
                v_has_subscription := public.has_active_annual_subscription(v_user_id);
                v_has_entitlement := EXISTS (
                    SELECT 1
                    FROM public.student_lesson_entitlements AS entitlement
                    WHERE entitlement.student_id = v_user_id
                      AND entitlement.lesson_id = v_lesson.id
                      AND entitlement.revoked_at IS NULL
                      AND entitlement.academic_level_id = v_profile.academic_level_id
                      AND entitlement.academic_year_id = v_profile.academic_year_id
                );

                IF NOT v_has_subscription AND NOT v_has_entitlement THEN
                    RAISE EXCEPTION 'An active subscription is required.';
                END IF;

                v_record_entitlement := v_has_subscription
                    AND v_profile.academic_level_id IS NOT NULL
                    AND v_profile.academic_year_id IS NOT NULL;
            END IF;
        ELSE
            RAISE EXCEPTION 'Access denied.';
        END IF;
    END IF;

    v_result := jsonb_build_object(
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

    -- Insert only after every identity, status, publication, academic-scope,
    -- and subscription check has passed. The result and grant commit atomically.
    IF v_record_entitlement THEN
        INSERT INTO public.student_lesson_entitlements (
            student_id,
            lesson_id,
            academic_level_id,
            academic_year_id
        ) VALUES (
            v_user_id,
            v_lesson.id,
            v_profile.academic_level_id,
            v_profile.academic_year_id
        )
        ON CONFLICT (student_id, lesson_id) WHERE revoked_at IS NULL
        DO NOTHING;
    END IF;

    RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.get_lesson_secure_content(UUID)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_lesson_secure_content(UUID)
    TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.can_access_lesson_media(p_object_name TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_lesson_id UUID;
BEGIN
    IF p_object_name IS NULL
       OR p_object_name !~ '^lessons/[0-9a-fA-F-]{36}/[^/]+$' THEN
        RETURN false;
    END IF;
    v_lesson_id := split_part(p_object_name, '/', 2)::UUID;

    IF NOT EXISTS (
        SELECT 1
        FROM public.lessons AS lesson
        WHERE lesson.id = v_lesson_id
          AND lesson.storage_path = p_object_name
    ) THEN
        RETURN false;
    END IF;

    -- Reuse the exact lesson RPC decision. This also records the first
    -- subscription-authorized media opening before Storage grants the object.
    PERFORM public.get_lesson_secure_content(v_lesson_id);
    RETURN true;
EXCEPTION
    WHEN OTHERS THEN
        RETURN false;
END;
$$;

REVOKE ALL ON FUNCTION public.can_access_lesson_media(TEXT)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.can_access_lesson_media(TEXT)
    TO anon, authenticated;

COMMIT;
