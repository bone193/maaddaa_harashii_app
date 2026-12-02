-- Local implementation migration for student gender and registration admin.
-- Do not apply remotely until production migration history and profile trigger
-- definitions have been reconciled and deployment is explicitly approved.

BEGIN;

ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS gender TEXT;

DO $migration$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'public.profiles'::regclass
          AND conname = 'profiles_gender_allowed_values'
    ) THEN
        ALTER TABLE public.profiles
            ADD CONSTRAINT profiles_gender_allowed_values
            CHECK (gender IS NULL OR gender IN ('male', 'female'));
    END IF;
END;
$migration$;

-- Admin UI writes need SQL privileges in addition to RLS. These grants do
-- not authorize non-admin users because the following policies use the
-- active-admin check.
GRANT INSERT, UPDATE ON TABLE
    public.academic_levels,
    public.academic_years,
    public.kebeles,
    public.villages
TO authenticated;

GRANT UPDATE ON TABLE public.profiles TO authenticated;

CREATE OR REPLACE FUNCTION public.is_active_admin()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.profiles AS profile
        WHERE profile.id = (SELECT auth.uid())
          AND profile.role = 'admin'
          AND profile.account_status = 'active'
    );
$$;

REVOKE ALL ON FUNCTION public.is_active_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_active_admin() TO authenticated;

-- Keep profile authorization decisions independent of recursive RLS reads.
-- Row-level policies decide which row a user may update; this trigger guards
-- fields that only an active administrator may change.
CREATE OR REPLACE FUNCTION public.guard_profile_admin_fields()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
    IF public.is_active_admin() THEN
        RETURN NEW;
    END IF;

    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.gender IS DISTINCT FROM OLD.gender
       OR NEW.academic_level_id IS DISTINCT FROM OLD.academic_level_id
       OR NEW.academic_year_id IS DISTINCT FROM OLD.academic_year_id
       OR NEW.kebele_id IS DISTINCT FROM OLD.kebele_id
       OR NEW.village_id IS DISTINCT FROM OLD.village_id
       OR NEW.account_status IS DISTINCT FROM OLD.account_status
       OR NEW.status_changed_at IS DISTINCT FROM OLD.status_changed_at
       OR NEW.status_changed_by IS DISTINCT FROM OLD.status_changed_by
       OR NEW.status_reason IS DISTINCT FROM OLD.status_reason THEN
        RAISE EXCEPTION 'Only an active administrator can change protected profile fields'
            USING ERRCODE = '42501';
    END IF;

    RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.guard_profile_admin_fields()
    FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS guard_profile_admin_fields ON public.profiles;
CREATE TRIGGER guard_profile_admin_fields
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.guard_profile_admin_fields();

DROP POLICY IF EXISTS "Admin full manage academic levels"
    ON public.academic_levels;
CREATE POLICY "Active admins manage academic levels"
    ON public.academic_levels FOR ALL TO authenticated
    USING (public.is_active_admin())
    WITH CHECK (public.is_active_admin());

DROP POLICY IF EXISTS "Admins manage academic years"
    ON public.academic_years;
CREATE POLICY "Active admins manage academic years"
    ON public.academic_years FOR ALL TO authenticated
    USING (public.is_active_admin())
    WITH CHECK (public.is_active_admin());

DROP POLICY IF EXISTS "Admin full manage kebeles"
    ON public.kebeles;
CREATE POLICY "Active admins manage kebeles"
    ON public.kebeles FOR ALL TO authenticated
    USING (public.is_active_admin())
    WITH CHECK (public.is_active_admin());

DROP POLICY IF EXISTS "Admin full manage villages"
    ON public.villages;
CREATE POLICY "Active admins manage villages"
    ON public.villages FOR ALL TO authenticated
    USING (public.is_active_admin())
    WITH CHECK (public.is_active_admin());

DROP POLICY IF EXISTS "Users can view own profile or admin views all"
    ON public.profiles;
CREATE POLICY "Users can view own profile or active admin views all"
    ON public.profiles FOR SELECT TO authenticated
    USING (id = (SELECT auth.uid()) OR public.is_active_admin());

DROP POLICY IF EXISTS "Users update own profile without role elevation"
    ON public.profiles;
CREATE POLICY "Users update own profile without role elevation"
    ON public.profiles FOR UPDATE TO authenticated
    USING (id = (SELECT auth.uid()) OR public.is_active_admin())
    WITH CHECK (
        id = (SELECT auth.uid()) OR public.is_active_admin()
    );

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
        gender,
        academic_level_id,
        academic_year_id,
        kebele_id,
        village_id,
        role
    ) VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
        COALESCE(NEW.raw_user_meta_data ->> 'phone_number', NEW.phone, ''),
        NULLIF(NEW.raw_user_meta_data ->> 'gender', ''),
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

REVOKE ALL ON FUNCTION public.handle_new_student_profile()
    FROM PUBLIC, anon, authenticated;

COMMIT;
