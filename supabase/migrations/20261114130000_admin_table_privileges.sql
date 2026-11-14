-- Required table privileges for admin CRUD. RLS remains the authorization
-- boundary through public.is_admin(). Prepare locally; apply to production
-- only after review in the hosted SQL Editor.

BEGIN;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
    public.courses,
    public.lessons,
    public.subscription_settings,
    public.payment_methods
TO authenticated;

COMMIT;
