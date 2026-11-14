-- Harden existing security-definer functions and keep lesson content server-only.

REVOKE CREATE ON SCHEMA public FROM PUBLIC, anon, authenticated;

ALTER FUNCTION public.is_admin()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.has_active_annual_subscription(UUID)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.get_lesson_secure_content(UUID)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.notify_students_on_lesson_publish()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.approve_student_payment(UUID, UUID, INT)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.reject_student_payment(UUID, UUID, TEXT)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.broadcast_announcement(UUID)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_is_authorized_teacher(UUID, UUID)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_is_public_question(UUID)
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_record_question_history()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_validate_question_update()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_validate_answer()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_set_question_answered()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_notify_question_assignment()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_notify_answered_student()
    SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_protect_attachment_metadata()
    SET search_path = pg_catalog, public, auth, pg_temp;

REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.has_active_annual_subscription(UUID)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.get_lesson_secure_content(UUID)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.notify_students_on_lesson_publish()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.approve_student_payment(UUID, UUID, INT)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.reject_student_payment(UUID, UUID, TEXT)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.broadcast_announcement(UUID)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_is_authorized_teacher(UUID, UUID)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_is_public_question(UUID)
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_record_question_history()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_validate_question_update()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_validate_answer()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_set_question_answered()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_notify_question_assignment()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_notify_answered_student()
    FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.qa_protect_attachment_metadata()
    FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_lesson_secure_content(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.approve_student_payment(UUID, UUID, INT)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.reject_student_payment(UUID, UUID, TEXT)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.broadcast_announcement(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.qa_is_authorized_teacher(UUID, UUID)
    TO authenticated;
GRANT EXECUTE ON FUNCTION public.qa_is_public_question(UUID) TO authenticated;

DROP POLICY IF EXISTS "Users update own profile without role elevation"
    ON public.profiles;
CREATE POLICY "Users update own profile without role elevation"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (id = auth.uid() OR public.is_admin())
    WITH CHECK (
        public.is_admin()
        OR (
            id = auth.uid()
            AND role = (SELECT profile.role FROM public.profiles AS profile
                        WHERE profile.id = auth.uid())
            AND academic_level_id IS NOT DISTINCT FROM (
                SELECT profile.academic_level_id
                FROM public.profiles AS profile
                WHERE profile.id = auth.uid()
            )
        )
    );

-- RLS controls lesson rows; column grants additionally prevent content leakage.
REVOKE SELECT ON TABLE public.lessons FROM PUBLIC, anon, authenticated;
GRANT SELECT (
    id,
    course_id,
    month_number,
    lesson_number,
    title,
    description,
    content_type,
    duration,
    publication_status,
    published_at,
    created_at,
    updated_at
) ON TABLE public.lessons TO authenticated;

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
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Unauthenticated request.';
    END IF;

    SELECT * INTO v_profile
    FROM public.profiles
    WHERE id = v_user_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Profile not found.';
    END IF;

    SELECT * INTO v_lesson
    FROM public.lessons
    WHERE id = p_lesson_id
      AND publication_status = 'published';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Lesson not found or unavailable.';
    END IF;

    SELECT * INTO v_course
    FROM public.courses
    WHERE id = v_lesson.course_id
      AND is_active = true;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Course not found or unavailable.';
    END IF;

    IF v_profile.role NOT IN ('admin', 'teacher') THEN
        IF v_profile.role <> 'student'
           OR v_profile.academic_level_id IS DISTINCT FROM v_course.academic_level_id THEN
            RAISE EXCEPTION 'Access denied for this academic level.';
        END IF;
        IF NOT public.has_active_annual_subscription(v_user_id) THEN
            RAISE EXCEPTION 'An active annual subscription is required.';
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
        'is_locked', false
    );
END;
$$;

CREATE OR REPLACE FUNCTION public.approve_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_duration_months INT DEFAULT 12
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_payment RECORD;
    v_start_date TIMESTAMPTZ;
    v_expiry_date TIMESTAMPTZ;
    v_student_name TEXT;
BEGIN
    IF auth.uid() IS NULL
       OR auth.uid() <> p_admin_id
       OR NOT EXISTS (
           SELECT 1 FROM public.profiles
           WHERE id = auth.uid() AND role = 'admin'
       ) THEN
        RAISE EXCEPTION 'Access denied. Only the authenticated administrator can approve payments.';
    END IF;

    SELECT * INTO v_payment
    FROM public.payments
    WHERE id = p_payment_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment record not found.';
    END IF;

    IF v_payment.status = 'approved' THEN
        RETURN jsonb_build_object('success', false, 'message', 'Payment is already approved.');
    END IF;

    v_start_date := now();
    v_expiry_date := v_start_date + (p_duration_months || ' months')::interval;

    UPDATE public.payments
    SET status = 'approved',
        verified_by = p_admin_id,
        verified_at = now(),
        updated_at = now()
    WHERE id = p_payment_id;

    INSERT INTO public.annual_subscriptions (
        student_id, payment_id, amount, currency, status, start_date,
        expiry_date, approved_by, approved_at
    )
    VALUES (
        v_payment.student_id, v_payment.id, v_payment.amount, v_payment.currency,
        'approved', v_start_date, v_expiry_date, p_admin_id, now()
    )
    ON CONFLICT (student_id) DO UPDATE SET
        payment_id = EXCLUDED.payment_id,
        amount = EXCLUDED.amount,
        currency = EXCLUDED.currency,
        status = 'approved',
        start_date = EXCLUDED.start_date,
        expiry_date = EXCLUDED.expiry_date,
        approved_by = EXCLUDED.approved_by,
        approved_at = EXCLUDED.approved_at,
        rejection_reason = NULL,
        updated_at = now();

    INSERT INTO public.notifications (
        recipient_user_id, title, message, category, related_entity_type,
        related_entity_id, is_read
    )
    VALUES (
        v_payment.student_id,
        'Kaffaltiin Keessan Mirkanaa''eera! (Payment Approved)',
        'Kaffaltiin waggaa ' || v_payment.amount || ' ' || v_payment.currency ||
            ' milkaa''inaan mirkanaa''eera. Darsiileen hundi isiniif banamaniiru.',
        'payment',
        'subscription',
        p_payment_id::text,
        false
    );

    RETURN jsonb_build_object(
        'success', true,
        'payment_id', p_payment_id,
        'status', 'approved',
        'expiry_date', v_expiry_date
    );
END;
$$;

CREATE OR REPLACE FUNCTION public.reject_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_rejection_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_payment RECORD;
BEGIN
    IF auth.uid() IS NULL
       OR auth.uid() <> p_admin_id
       OR NOT EXISTS (
           SELECT 1 FROM public.profiles
           WHERE id = auth.uid() AND role = 'admin'
       ) THEN
        RAISE EXCEPTION 'Access denied. Only the authenticated administrator can reject payments.';
    END IF;

    SELECT * INTO v_payment
    FROM public.payments
    WHERE id = p_payment_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment record not found.';
    END IF;

    UPDATE public.payments
    SET status = 'rejected',
        rejection_reason = p_rejection_reason,
        verified_by = p_admin_id,
        verified_at = now(),
        updated_at = now()
    WHERE id = p_payment_id;

    UPDATE public.annual_subscriptions
    SET status = 'rejected',
        rejection_reason = p_rejection_reason,
        updated_at = now()
    WHERE student_id = v_payment.student_id;

    INSERT INTO public.notifications (
        recipient_user_id, title, message, category, related_entity_type,
        related_entity_id, is_read
    )
    VALUES (
        v_payment.student_id,
        'Kaffaltiin Hin Fudhatamne (Payment Rejected)',
        'Kaffaltiin keessan sababa kanaan hin fudhatamne: ' ||
            p_rejection_reason || '. Maaloo sirreessuun deebisaa yaalaa.',
        'payment',
        'subscription',
        p_payment_id::text,
        false
    );

    RETURN jsonb_build_object(
        'success', true,
        'payment_id', p_payment_id,
        'status', 'rejected'
    );
END;
$$;

-- The auth trigger creates the profile in the same transaction as the Auth user.
CREATE OR REPLACE FUNCTION public.create_student_profile_for_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_phone_number TEXT;
BEGIN
    IF COALESCE(NEW.raw_user_meta_data ->> 'role', '') <> 'student' THEN
        RETURN NEW;
    END IF;

    v_phone_number := NULLIF(
        COALESCE(NEW.phone, NEW.raw_user_meta_data ->> 'phone_number'),
        ''
    );
    IF v_phone_number IS NULL THEN
        RAISE EXCEPTION 'A phone number is required to create a student profile.';
    END IF;

    INSERT INTO public.profiles (
        id,
        full_name,
        phone_number,
        academic_level_id,
        kebele_id,
        village_id,
        role
    )
    VALUES (
        NEW.id,
        COALESCE(NULLIF(NEW.raw_user_meta_data ->> 'full_name', ''), 'Barataa'),
        v_phone_number,
        NULLIF(NEW.raw_user_meta_data ->> 'academic_level_id', '')::UUID,
        NULLIF(NEW.raw_user_meta_data ->> 'kebele_id', '')::UUID,
        NULLIF(NEW.raw_user_meta_data ->> 'village_id', '')::UUID,
        'student'
    );
    RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.create_student_profile_for_auth_user()
    FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS create_student_profile_after_auth_signup ON auth.users;
CREATE TRIGGER create_student_profile_after_auth_signup
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.create_student_profile_for_auth_user();
