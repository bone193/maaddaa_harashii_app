-- Topic 16 Security Reconciliation Migration (Local Only — Review & Approve Before Remote Rollout)
-- Grounded in live cloud audit of homfmlpcdakupdolncpm (2026-11-29).
-- 1. Enforce active-admin check in public.is_admin() so suspended/deactivated admins lose privileges.
-- 2. Restrict direct SELECT on public.lessons to safe metadata columns only (keep content_text, storage_path, external_url server-only via get_lesson_secure_content).
-- 3. Harden search_path on qa_* SECURITY DEFINER functions.

BEGIN;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = auth.uid()
      AND role = 'admin'
      AND COALESCE(account_status, 'active') = 'active'
  );
END;
$$;

REVOKE ALL ON FUNCTION public.is_admin() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated;

DO $$
BEGIN
  IF to_regclass('public.lessons') IS NOT NULL THEN
    REVOKE SELECT ON TABLE public.lessons FROM PUBLIC, anon, authenticated;
    -- Column-level ACLs are independent of table-level SELECT grants, and
    -- the production audit found explicit SELECT grants on these fields.
    REVOKE SELECT (content_text, storage_path, external_url)
      ON TABLE public.lessons FROM PUBLIC, anon, authenticated;
    GRANT SELECT (
      id,
      course_id,
      title,
      description,
      content_type,
      month_number,
      lesson_number,
      duration,
      access_level,
      publication_status,
      published_at,
      created_at,
      updated_at
    ) ON TABLE public.lessons TO authenticated;

    IF EXISTS (
      SELECT 1
      FROM information_schema.columns
      WHERE table_schema = 'public'
        AND table_name = 'lessons'
        AND column_name = 'academic_year_id'
    ) THEN
      GRANT SELECT (academic_year_id) ON TABLE public.lessons TO authenticated;
    END IF;
  END IF;
END;
$$;

ALTER FUNCTION public.qa_is_public_question(UUID)
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_notify_answered_student()
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_notify_question_assignment()
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_protect_attachment_metadata()
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_record_question_history()
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_set_question_answered()
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_validate_answer()
  SET search_path = pg_catalog, public, auth, pg_temp;
ALTER FUNCTION public.qa_validate_question_update()
  SET search_path = pg_catalog, public, auth, pg_temp;

COMMIT;
