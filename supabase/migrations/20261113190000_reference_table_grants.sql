-- Additive privilege correction for public registration reference data.
-- Prepare locally; do not apply to production without explicit approval.

BEGIN;

GRANT SELECT ON TABLE
    public.academic_levels,
    public.academic_years,
    public.kebeles,
    public.villages
TO anon, authenticated;

-- RLS still limits a student to their own profile/subscription row.
GRANT SELECT ON TABLE
    public.profiles,
    public.annual_subscriptions
TO authenticated;

COMMIT;
