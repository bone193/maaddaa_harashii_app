-- Database-backed teacher permissions for the administrator console.
-- Requires the teacher_verifications tables from 20261115_lesson_access_authorization.sql.
-- Prepare locally; do not apply to production without review.
BEGIN;

CREATE TABLE IF NOT EXISTS public.teacher_permissions (
    teacher_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    permission_key TEXT NOT NULL,
    granted_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (teacher_id, permission_key)
);

ALTER TABLE public.teacher_permissions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Teachers view own permissions" ON public.teacher_permissions;
CREATE POLICY "Teachers view own permissions"
    ON public.teacher_permissions FOR SELECT TO authenticated
    USING (teacher_id = auth.uid() OR public.is_admin());

DROP POLICY IF EXISTS "Admins manage teacher permissions" ON public.teacher_permissions;
CREATE POLICY "Admins manage teacher permissions"
    ON public.teacher_permissions FOR ALL TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

GRANT SELECT, INSERT, UPDATE, DELETE ON public.teacher_permissions TO authenticated;

COMMIT;
