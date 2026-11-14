-- PROPOSED LOCAL MIGRATION ONLY.
-- Do not apply to production without live schema verification, backup/recovery
-- planning, isolated testing, and explicit owner approval.

CREATE TABLE IF NOT EXISTS public.academic_years (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT academic_years_valid_date_range CHECK (end_date > start_date)
);

CREATE INDEX IF NOT EXISTS idx_academic_years_active_dates
    ON public.academic_years(is_active, start_date DESC);

DROP TRIGGER IF EXISTS set_academic_years_updated_at ON public.academic_years;
CREATE TRIGGER set_academic_years_updated_at
    BEFORE UPDATE ON public.academic_years
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS academic_year_id UUID
    REFERENCES public.academic_years(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_profiles_academic_year
    ON public.profiles(academic_year_id);

ALTER TABLE public.academic_years ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read active academic years"
    ON public.academic_years;
CREATE POLICY "Public read active academic years"
    ON public.academic_years FOR SELECT
    USING (is_active = true);

DROP POLICY IF EXISTS "Admins manage academic years"
    ON public.academic_years;
CREATE POLICY "Admins manage academic years"
    ON public.academic_years FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

CREATE OR REPLACE FUNCTION public.validate_student_registration_links()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_village_kebele UUID;
BEGIN
    IF NEW.role <> 'student' THEN
        RETURN NEW;
    END IF;

    IF NEW.kebele_id IS NULL OR NEW.village_id IS NULL
       OR NEW.academic_level_id IS NULL OR NEW.academic_year_id IS NULL THEN
        IF TG_OP = 'INSERT' THEN
            RAISE EXCEPTION 'Student registration requires location, academic level, and academic year.';
        END IF;
        RETURN NEW;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM public.kebeles
        WHERE id = NEW.kebele_id AND is_active = true
    ) THEN
        RAISE EXCEPTION 'Selected kebele is not active.';
    END IF;

    SELECT kebele_id INTO v_village_kebele
    FROM public.villages
    WHERE id = NEW.village_id AND is_active = true;
    IF v_village_kebele IS NULL OR v_village_kebele <> NEW.kebele_id THEN
        RAISE EXCEPTION 'Selected village does not belong to the selected kebele.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM public.academic_levels
        WHERE id = NEW.academic_level_id AND is_active = true
    ) THEN
        RAISE EXCEPTION 'Selected academic level is not active.';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM public.academic_years
        WHERE id = NEW.academic_year_id
          AND is_active = true
          AND end_date > start_date
    ) THEN
        RAISE EXCEPTION 'Selected academic year is not active.';
    END IF;

    RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.validate_student_registration_links() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS validate_student_registration_links
    ON public.profiles;
CREATE TRIGGER validate_student_registration_links
    BEFORE INSERT OR UPDATE OF role, kebele_id, village_id,
        academic_level_id, academic_year_id ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.validate_student_registration_links();

-- New Auth accounts create student profiles server-side from signup metadata.
-- This prevents a client from choosing a privileged role and avoids an
-- Auth/profile split when the normal signup flow is used.
CREATE OR REPLACE FUNCTION public.handle_new_student_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    INSERT INTO public.profiles (
        id,
        full_name,
        phone_number,
        academic_level_id,
        academic_year_id,
        kebele_id,
        village_id,
        role
    ) VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
        COALESCE(NEW.raw_user_meta_data ->> 'phone_number', NEW.phone, ''),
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

REVOKE ALL ON FUNCTION public.handle_new_student_profile() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS on_auth_user_created_student_profile ON auth.users;
CREATE TRIGGER on_auth_user_created_student_profile
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_student_profile();

-- Tighten self-updates: registration/academic administration fields remain
-- database-controlled after signup. Admins retain management access.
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
            AND role = (SELECT p.role FROM public.profiles p WHERE p.id = auth.uid())
            AND academic_level_id IS NOT DISTINCT FROM (
                SELECT p.academic_level_id FROM public.profiles p WHERE p.id = auth.uid()
            )
            AND academic_year_id IS NOT DISTINCT FROM (
                SELECT p.academic_year_id FROM public.profiles p WHERE p.id = auth.uid()
            )
            AND kebele_id IS NOT DISTINCT FROM (
                SELECT p.kebele_id FROM public.profiles p WHERE p.id = auth.uid()
            )
            AND village_id IS NOT DISTINCT FROM (
                SELECT p.village_id FROM public.profiles p WHERE p.id = auth.uid()
            )
        )
    );
