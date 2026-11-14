-- Require verified, active teachers before they can answer assigned Q&A.
-- Prepare locally; do not apply to production without review.
BEGIN;

CREATE OR REPLACE FUNCTION public.qa_is_authorized_teacher(
    p_teacher_id UUID,
    p_subject_id UUID
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.qa_teacher_subject_permissions permission
        JOIN public.profiles profile
          ON profile.id = permission.teacher_id
        JOIN public.teacher_verifications verification
          ON verification.teacher_id = permission.teacher_id
        WHERE permission.teacher_id = p_teacher_id
          AND permission.subject_id = p_subject_id
          AND permission.is_active
          AND profile.role = 'teacher'
          AND COALESCE(profile.account_status, 'active') = 'active'
          AND verification.status = 'approved'
    );
$$;

REVOKE ALL ON FUNCTION public.qa_is_authorized_teacher(UUID, UUID)
FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.qa_is_authorized_teacher(UUID, UUID)
TO authenticated;

COMMIT;
