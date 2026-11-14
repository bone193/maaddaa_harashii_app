-- Temporary development compatibility for email/password Auth.
-- Apply only while SMS Phone Auth is unavailable. Restore the phone-required
-- constraint before production phone registration is enabled.

BEGIN;

ALTER TABLE public.profiles
    ALTER COLUMN phone_number DROP NOT NULL;

DROP TRIGGER IF EXISTS create_student_profile_after_auth_signup
    ON auth.users;

CREATE OR REPLACE FUNCTION public.handle_new_student_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    INSERT INTO public.profiles (
        id, full_name, phone_number, academic_level_id, academic_year_id,
        kebele_id, village_id, role
    ) VALUES (
        NEW.id,
        COALESCE(NULLIF(NEW.raw_user_meta_data ->> 'full_name', ''), 'Barataa'),
        NULLIF(COALESCE(NEW.phone, NEW.raw_user_meta_data ->> 'phone_number'), ''),
        NULLIF(NEW.raw_user_meta_data ->> 'academic_level_id', '')::UUID,
        NULLIF(NEW.raw_user_meta_data ->> 'academic_year_id', '')::UUID,
        NULLIF(NEW.raw_user_meta_data ->> 'kebele_id', '')::UUID,
        NULLIF(NEW.raw_user_meta_data ->> 'village_id', '')::UUID,
        'student'
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$;

COMMIT;
