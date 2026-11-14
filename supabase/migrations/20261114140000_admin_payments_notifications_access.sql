-- Admin payment details and announcement/notification access.
-- Prepare locally; apply to the hosted project only after review.
BEGIN;

ALTER TABLE public.payment_methods
  ADD COLUMN IF NOT EXISTS account_number TEXT,
  ADD COLUMN IF NOT EXISTS account_holder TEXT,
  ADD COLUMN IF NOT EXISTS bank_name TEXT,
  ADD COLUMN IF NOT EXISTS reference_instructions TEXT;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
  public.announcements,
  public.notifications,
  public.payment_methods
TO authenticated;

GRANT EXECUTE ON FUNCTION public.broadcast_announcement(UUID)
TO authenticated;

ALTER FUNCTION public.broadcast_announcement(UUID)
  SET search_path = pg_catalog, public, auth, pg_temp;

COMMIT;
