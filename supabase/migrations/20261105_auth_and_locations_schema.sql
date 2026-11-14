-- ============================================================================
-- MAADDAA HARAASHII SHEEKH ADAM TUULA
-- Database Migration: Authentication, Profiles, and Location Hierarchies
-- Target: Supabase / PostgreSQL
-- ============================================================================

-- 1. Create or replace updated_at trigger helper
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 2. KEBELES TABLE
-- Only active kebeles appear in the registration dropdown.
-- Admin managed only.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.kebeles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT kebeles_name_unique UNIQUE (name)
);

CREATE TRIGGER set_kebeles_updated_at
    BEFORE UPDATE ON public.kebeles
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 3. VILLAGES TABLE (Dependent on Kebeles)
-- Each village belongs to one kebele.
-- Unique per kebele to prevent duplicate village names within the same kebele.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.villages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    kebele_id UUID NOT NULL REFERENCES public.kebeles(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT villages_kebele_name_unique UNIQUE (kebele_id, name)
);

CREATE INDEX IF NOT EXISTS idx_villages_kebele_id ON public.villages(kebele_id);

CREATE TRIGGER set_villages_updated_at
    BEFORE UPDATE ON public.villages
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 4. ACADEMIC LEVELS TABLE
-- Admin managed academic tiers/levels for Islamic curriculum.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.academic_levels (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    code TEXT NOT NULL UNIQUE,
    display_order INT NOT NULL DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================================
-- 5. STUDENT PROFILES TABLE
-- Extends auth.users. Never allows students to self-assign admin roles.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    phone_number TEXT NOT NULL UNIQUE,
    academic_level_id UUID REFERENCES public.academic_levels(id) ON DELETE SET NULL,
    kebele_id UUID REFERENCES public.kebeles(id) ON DELETE SET NULL,
    village_id UUID REFERENCES public.villages(id) ON DELETE SET NULL,
    role TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'teacher', 'admin')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER set_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 6. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS
ALTER TABLE public.kebeles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.villages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.academic_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Helper function to check if current user is admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid() AND role = 'admin'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Kebeles Policies:
-- Unauthenticated and authenticated students can read active kebeles
CREATE POLICY "Public read active kebeles"
    ON public.kebeles FOR SELECT
    USING (is_active = true);

-- Only admins can mutate kebeles
CREATE POLICY "Admin full manage kebeles"
    ON public.kebeles FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Villages Policies:
-- Unauthenticated and authenticated students can read active villages
CREATE POLICY "Public read active villages"
    ON public.villages FOR SELECT
    USING (is_active = true);

-- Only admins can mutate villages
CREATE POLICY "Admin full manage villages"
    ON public.villages FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Academic Levels Policies:
CREATE POLICY "Public read active academic levels"
    ON public.academic_levels FOR SELECT
    USING (is_active = true);

CREATE POLICY "Admin full manage academic levels"
    ON public.academic_levels FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Profiles Policies:
-- Users can view their own profile; admins can view all profiles
CREATE POLICY "Users can view own profile or admin views all"
    ON public.profiles FOR SELECT
    TO authenticated
    USING (id = auth.uid() OR public.is_admin());

-- Authenticated users can insert their own profile with role 'student' ONLY
CREATE POLICY "Users insert own profile as student"
    ON public.profiles FOR INSERT
    TO authenticated
    WITH CHECK (id = auth.uid() AND role = 'student');

-- Users can update own profile, but cannot elevate their role unless already admin
CREATE POLICY "Users update own profile without role elevation"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (id = auth.uid() OR public.is_admin())
    WITH CHECK (
        id = auth.uid() AND (
            role = (SELECT role FROM public.profiles WHERE id = auth.uid())
            OR public.is_admin()
        )
    );

-- ============================================================================
-- 7. INITIAL SEED DATA (Admin-Configured Active Data)
-- Real starter data for MAADDAA HARAASHII SHEEKH ADAM TUULA
-- ============================================================================

-- Insert Academic Levels
INSERT INTO public.academic_levels (name, code, display_order, is_active)
VALUES
    ('Sadarkaa 1ffaa - Bu''uura (Foundation Level)', 'LEVEL_1', 1, true),
    ('Sadarkaa 2ffaa - Giddu-galeessa (Intermediate Level)', 'LEVEL_2', 2, true),
    ('Sadarkaa 3ffaa - Olaanaa (Advanced Sharia & Hadith)', 'LEVEL_3', 3, true),
    ('Waliigala - Barnoota Idilee (General Islamic Learning)', 'LEVEL_GENERAL', 4, true)
ON CONFLICT (code) DO NOTHING;

-- Insert Sample Kebeles (Admin-activated)
INSERT INTO public.kebeles (id, name, is_active)
VALUES
    ('a0000000-0000-0000-0000-000000000001', 'Ganda 01 (Tuula Magaalaa)', true),
    ('a0000000-0000-0000-0000-000000000002', 'Ganda 02 (Baha Tuula)', true),
    ('a0000000-0000-0000-0000-000000000003', 'Ganda 03 (Dhiha Tuula)', true),
    ('a0000000-0000-0000-0000-000000000004', 'Ganda Biyya Alaa (Diaspora & International)', true)
ON CONFLICT (name) DO NOTHING;

-- Insert Villages for Ganda 01
INSERT INTO public.villages (kebele_id, name, is_active)
VALUES
    ('a0000000-0000-0000-0000-000000000001', 'Mandhee Masjiida Guddaa (Central)', true),
    ('a0000000-0000-0000-0000-000000000001', 'Mandhee Maddaa Haraashii', true),
    ('a0000000-0000-0000-0000-000000000001', 'Mandhee Qubsuma 1ffaa', true)
ON CONFLICT (kebele_id, name) DO NOTHING;

-- Insert Villages for Ganda 02
INSERT INTO public.villages (kebele_id, name, is_active)
VALUES
    ('a0000000-0000-0000-0000-000000000002', 'Mandhee Bahaa A', true),
    ('a0000000-0000-0000-0000-000000000002', 'Mandhee Bahaa B', true)
ON CONFLICT (kebele_id, name) DO NOTHING;

-- Insert Villages for Ganda 03
INSERT INTO public.villages (kebele_id, name, is_active)
VALUES
    ('a0000000-0000-0000-0000-000000000003', 'Mandhee Dhihaa 01', true),
    ('a0000000-0000-0000-0000-000000000003', 'Mandhee Dhihaa 02', true)
ON CONFLICT (kebele_id, name) DO NOTHING;

-- Insert Villages for Diaspora
INSERT INTO public.villages (kebele_id, name, is_active)
VALUES
    ('a0000000-0000-0000-0000-000000000004', 'Middle East / Arab Gulf', true),
    ('a0000000-0000-0000-0000-000000000004', 'North America (USA & Canada)', true),
    ('a0000000-0000-0000-0000-000000000004', 'Europe & UK', true),
    ('a0000000-0000-0000-0000-000000000004', 'Other International Locations', true)
ON CONFLICT (kebele_id, name) DO NOTHING;
