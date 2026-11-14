-- PROPOSED CLOUD CORE BUNDLE — NOT APPLIED.
--
-- This is an additive rollout candidate for the hosted project after the
-- registration foundation. It intentionally contains no demo content, payment
-- accounts, student data, or service-role secrets. Validate in an isolated
-- PostgreSQL/Supabase environment before applying to production.
--
-- The hosted project currently has no CLI migration-history table. Do not use
-- `supabase db push` or `migration repair` for this file until migration
-- history has been reconciled.

BEGIN;

CREATE TABLE IF NOT EXISTS public.courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    academic_level_id UUID NOT NULL REFERENCES public.academic_levels(id) ON DELETE RESTRICT,
    title TEXT NOT NULL,
    description TEXT,
    instructor TEXT NOT NULL DEFAULT 'MAADDAA HARAASHII',
    category TEXT NOT NULL DEFAULT 'Islamic Learning',
    academic_year TEXT NOT NULL DEFAULT '',
    academic_year_id UUID REFERENCES public.academic_years(id) ON DELETE SET NULL,
    cover_image_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_courses_academic_level
    ON public.courses(academic_level_id);
CREATE INDEX IF NOT EXISTS idx_courses_academic_year
    ON public.courses(academic_year_id);

DROP TRIGGER IF EXISTS set_courses_updated_at ON public.courses;
CREATE TRIGGER set_courses_updated_at
    BEFORE UPDATE ON public.courses
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TABLE IF NOT EXISTS public.lessons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
    month_number INTEGER NOT NULL DEFAULT 1 CHECK (month_number BETWEEN 1 AND 12),
    lesson_number INTEGER NOT NULL DEFAULT 1 CHECK (lesson_number >= 1),
    title TEXT NOT NULL,
    description TEXT,
    content_type TEXT NOT NULL DEFAULT 'text' CHECK (content_type IN (
        'pdf', 'text', 'image', 'audio', 'video', 'external_link'
    )),
    content_text TEXT,
    storage_path TEXT,
    external_url TEXT,
    duration TEXT NOT NULL DEFAULT '00:00',
    publication_status TEXT NOT NULL DEFAULT 'draft' CHECK (
        publication_status IN ('draft', 'published', 'archived')
    ),
    published_at TIMESTAMPTZ,
    access_level TEXT NOT NULL DEFAULT 'subscription_required' CHECK (
        access_level IN ('public_free', 'authenticated_free', 'subscription_required')
    ),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT unique_course_month_lesson UNIQUE (course_id, month_number, lesson_number)
);

CREATE INDEX IF NOT EXISTS idx_lessons_course_order
    ON public.lessons(course_id, month_number, lesson_number);
CREATE INDEX IF NOT EXISTS idx_lessons_publication
    ON public.lessons(publication_status);
CREATE INDEX IF NOT EXISTS idx_lessons_access_level
    ON public.lessons(access_level);

DROP TRIGGER IF EXISTS set_lessons_updated_at ON public.lessons;
CREATE TRIGGER set_lessons_updated_at
    BEFORE UPDATE ON public.lessons
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TABLE IF NOT EXISTS public.subscription_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    annual_fee NUMERIC(10, 2),
    currency TEXT NOT NULL DEFAULT 'ETB',
    is_configured BOOLEAN NOT NULL DEFAULT false,
    duration_months INTEGER NOT NULL DEFAULT 12 CHECK (duration_months > 0),
    subscription_start_policy TEXT NOT NULL DEFAULT 'approval_date' CHECK (
        subscription_start_policy IN ('approval_date', 'payment_date', 'fixed_academic_year')
    ),
    updated_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.payment_methods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    code TEXT NOT NULL UNIQUE,
    instructions TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    payment_method_id UUID REFERENCES public.payment_methods(id) ON DELETE SET NULL,
    payment_method_name TEXT NOT NULL,
    amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
    currency TEXT NOT NULL DEFAULT 'ETB',
    transaction_reference TEXT NOT NULL,
    payment_date TIMESTAMPTZ NOT NULL DEFAULT now(),
    receipt_storage_path TEXT,
    student_note TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (
        status IN ('unpaid', 'pending', 'approved', 'rejected', 'expired')
    ),
    rejection_reason TEXT,
    verified_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_payments_student ON public.payments(student_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON public.payments(status);

CREATE TABLE IF NOT EXISTS public.annual_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    payment_id UUID REFERENCES public.payments(id) ON DELETE SET NULL,
    amount NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (amount >= 0),
    currency TEXT NOT NULL DEFAULT 'ETB',
    status TEXT NOT NULL DEFAULT 'pending' CHECK (
        status IN ('none', 'pending', 'approved', 'rejected', 'expired')
    ),
    start_date TIMESTAMPTZ,
    expiry_date TIMESTAMPTZ,
    rejection_reason TEXT,
    approved_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT annual_subscription_dates_valid CHECK (
        expiry_date IS NULL OR start_date IS NULL OR expiry_date > start_date
    )
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_student_status
    ON public.annual_subscriptions(student_id, status, expiry_date DESC);

DROP TRIGGER IF EXISTS set_payment_methods_updated_at ON public.payment_methods;
CREATE TRIGGER set_payment_methods_updated_at
    BEFORE UPDATE ON public.payment_methods
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
DROP TRIGGER IF EXISTS set_payments_updated_at ON public.payments;
CREATE TRIGGER set_payments_updated_at
    BEFORE UPDATE ON public.payments
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();
DROP TRIGGER IF EXISTS set_annual_subscriptions_updated_at ON public.annual_subscriptions;
CREATE TRIGGER set_annual_subscriptions_updated_at
    BEFORE UPDATE ON public.annual_subscriptions
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE OR REPLACE FUNCTION public.has_active_annual_subscription(p_student_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    IF auth.uid() IS NULL OR (p_student_id <> auth.uid() AND NOT public.is_admin()) THEN
        RETURN false;
    END IF;

    RETURN EXISTS (
        SELECT 1
        FROM public.annual_subscriptions
        WHERE student_id = p_student_id
          AND status = 'approved'
          AND expiry_date IS NOT NULL
          AND expiry_date > now()
    );
END;
$$;

REVOKE ALL ON FUNCTION public.has_active_annual_subscription(UUID)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.has_active_annual_subscription(UUID)
    TO authenticated;

CREATE OR REPLACE FUNCTION public.get_lesson_secure_content(p_lesson_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_user_id UUID := auth.uid();
    v_lesson RECORD;
    v_allowed BOOLEAN := false;
BEGIN
    SELECT l.* INTO v_lesson
    FROM public.lessons AS l
    WHERE l.id = p_lesson_id
      AND l.publication_status = 'published';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Lesson is unavailable.';
    END IF;

    IF v_lesson.access_level = 'public_free' THEN
        v_allowed := true;
    ELSIF v_user_id IS NOT NULL AND v_lesson.access_level = 'authenticated_free' THEN
        v_allowed := true;
    ELSIF v_user_id IS NOT NULL
          AND v_lesson.access_level = 'subscription_required'
          AND public.has_active_annual_subscription(v_user_id) THEN
        v_allowed := true;
    END IF;

    IF NOT v_allowed THEN
        RAISE EXCEPTION 'Lesson access is not authorized.';
    END IF;

    RETURN jsonb_build_object(
        'id', v_lesson.id,
        'course_id', v_lesson.course_id,
        'title', v_lesson.title,
        'description', v_lesson.description,
        'month_number', v_lesson.month_number,
        'lesson_number', v_lesson.lesson_number,
        'content_type', v_lesson.content_type,
        'content_text', v_lesson.content_text,
        'storage_path', v_lesson.storage_path,
        'external_url', v_lesson.external_url,
        'duration', v_lesson.duration,
        'publication_status', v_lesson.publication_status,
        'access_level', v_lesson.access_level,
        'published_at', v_lesson.published_at
    );
END;
$$;

REVOKE ALL ON FUNCTION public.get_lesson_secure_content(UUID)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_lesson_secure_content(UUID)
    TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.approve_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_duration_months INTEGER
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_payment public.payments;
    v_subscription_id UUID;
BEGIN
    IF auth.uid() IS NULL OR NOT public.is_admin() OR p_admin_id <> auth.uid() THEN
        RAISE EXCEPTION 'Only the authenticated administrator may approve payments.';
    END IF;
    IF p_duration_months IS NULL OR p_duration_months <= 0 THEN
        RAISE EXCEPTION 'Subscription duration must be positive.';
    END IF;

    SELECT * INTO v_payment
    FROM public.payments
    WHERE id = p_payment_id
    FOR UPDATE;
    IF NOT FOUND OR v_payment.status <> 'pending' THEN
        RAISE EXCEPTION 'Payment is not pending.';
    END IF;

    UPDATE public.payments
    SET status = 'approved', verified_by = auth.uid(), verified_at = now()
    WHERE id = p_payment_id;

    INSERT INTO public.annual_subscriptions (
        student_id, payment_id, amount, currency, status,
        start_date, expiry_date, approved_by, approved_at
    ) VALUES (
        v_payment.student_id, v_payment.id, v_payment.amount, v_payment.currency,
        'approved', now(), now() + make_interval(months => p_duration_months),
        auth.uid(), now()
    )
    RETURNING id INTO v_subscription_id;

    RETURN v_subscription_id;
END;
$$;

REVOKE ALL ON FUNCTION public.approve_student_payment(UUID, UUID, INTEGER)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.approve_student_payment(UUID, UUID, INTEGER)
    TO authenticated;

CREATE OR REPLACE FUNCTION public.reject_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_rejection_reason TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    IF auth.uid() IS NULL OR NOT public.is_admin() OR p_admin_id <> auth.uid() THEN
        RAISE EXCEPTION 'Only the authenticated administrator may reject payments.';
    END IF;
    IF p_rejection_reason IS NULL OR length(btrim(p_rejection_reason)) = 0 THEN
        RAISE EXCEPTION 'A rejection reason is required.';
    END IF;

    UPDATE public.payments
    SET status = 'rejected',
        rejection_reason = btrim(p_rejection_reason),
        verified_by = auth.uid(),
        verified_at = now()
    WHERE id = p_payment_id AND status = 'pending';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment is not pending.';
    END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.reject_student_payment(UUID, UUID, TEXT)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.reject_student_payment(UUID, UUID, TEXT)
    TO authenticated;

ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscription_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.annual_subscriptions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Students view active courses" ON public.courses;
CREATE POLICY "Students view active courses"
    ON public.courses FOR SELECT TO authenticated
    USING (is_active = true);
DROP POLICY IF EXISTS "Admins manage courses" ON public.courses;
CREATE POLICY "Admins manage courses"
    ON public.courses FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Authenticated users view published lesson metadata" ON public.lessons;
CREATE POLICY "Authenticated users view published lesson metadata"
    ON public.lessons FOR SELECT TO authenticated
    USING (publication_status = 'published');
DROP POLICY IF EXISTS "Admins manage lessons" ON public.lessons;
CREATE POLICY "Admins manage lessons"
    ON public.lessons FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

-- RLS does not hide columns. Ordinary clients receive metadata only; protected
-- text and object paths are returned by get_lesson_secure_content().
REVOKE SELECT ON public.lessons FROM PUBLIC, anon, authenticated;
GRANT SELECT (
    id, course_id, month_number, lesson_number, title, description,
    content_type, duration, publication_status, published_at,
    access_level, created_at, updated_at
) ON public.lessons TO authenticated;

DROP POLICY IF EXISTS "Public read subscription settings" ON public.subscription_settings;
CREATE POLICY "Public read subscription settings"
    ON public.subscription_settings FOR SELECT
    USING (true);
DROP POLICY IF EXISTS "Admins manage subscription settings" ON public.subscription_settings;
CREATE POLICY "Admins manage subscription settings"
    ON public.subscription_settings FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Students read active payment methods" ON public.payment_methods;
CREATE POLICY "Students read active payment methods"
    ON public.payment_methods FOR SELECT
    USING (is_active = true OR public.is_admin());
DROP POLICY IF EXISTS "Admins manage payment methods" ON public.payment_methods;
CREATE POLICY "Admins manage payment methods"
    ON public.payment_methods FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Students submit own payments" ON public.payments;
CREATE POLICY "Students submit own payments"
    ON public.payments FOR INSERT TO authenticated
    WITH CHECK (student_id = auth.uid() AND status = 'pending');
DROP POLICY IF EXISTS "Students view own payments" ON public.payments;
CREATE POLICY "Students view own payments"
    ON public.payments FOR SELECT TO authenticated
    USING (student_id = auth.uid() OR public.is_admin());
DROP POLICY IF EXISTS "Admins manage payments" ON public.payments;
CREATE POLICY "Admins manage payments"
    ON public.payments FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Students view own subscriptions" ON public.annual_subscriptions;
CREATE POLICY "Students view own subscriptions"
    ON public.annual_subscriptions FOR SELECT TO authenticated
    USING (student_id = auth.uid() OR public.is_admin());
DROP POLICY IF EXISTS "Admins manage subscriptions" ON public.annual_subscriptions;
CREATE POLICY "Admins manage subscriptions"
    ON public.annual_subscriptions FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Private lesson media. Object names must use lessons/{lesson_uuid}/filename.
INSERT INTO storage.buckets (id, name, public)
VALUES ('lesson-media', 'lesson-media', false)
ON CONFLICT (id) DO UPDATE SET public = false;

CREATE OR REPLACE FUNCTION public.can_access_lesson_media(p_object_name TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_lesson_id UUID;
    v_access_level TEXT;
BEGIN
    IF p_object_name !~ '^lessons/[0-9a-fA-F-]{36}/[^/]+$' THEN
        RETURN false;
    END IF;
    v_lesson_id := split_part(p_object_name, '/', 2)::UUID;
    SELECT access_level INTO v_access_level
    FROM public.lessons
    WHERE id = v_lesson_id AND publication_status = 'published';
    IF v_access_level = 'public_free' THEN
        RETURN true;
    END IF;
    IF auth.uid() IS NULL THEN
        RETURN false;
    END IF;
    IF v_access_level = 'authenticated_free' THEN
        RETURN true;
    END IF;
    RETURN v_access_level = 'subscription_required'
       AND public.has_active_annual_subscription(auth.uid());
END;
$$;

REVOKE ALL ON FUNCTION public.can_access_lesson_media(TEXT)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.can_access_lesson_media(TEXT)
    TO anon, authenticated;

DROP POLICY IF EXISTS "Authorized users read lesson media" ON storage.objects;
CREATE POLICY "Authorized users read lesson media"
    ON storage.objects FOR SELECT
    USING (bucket_id = 'lesson-media' AND public.can_access_lesson_media(name));
DROP POLICY IF EXISTS "Admins manage lesson media" ON storage.objects;
CREATE POLICY "Admins manage lesson media"
    ON storage.objects FOR ALL TO authenticated
    USING (bucket_id = 'lesson-media' AND public.is_admin())
    WITH CHECK (bucket_id = 'lesson-media' AND public.is_admin());

COMMIT;
