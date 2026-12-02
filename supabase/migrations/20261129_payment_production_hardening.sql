-- ============================================================================
-- Production Hardening: Payment Receipts Storage, Quarterly Fee, Unique Ref ID
-- ============================================================================

BEGIN;

-- 1. Add optional quarterly_fee (3-month plan) to subscription_settings
ALTER TABLE public.subscription_settings
  ADD COLUMN IF NOT EXISTS quarterly_fee NUMERIC(10, 2);

-- 2. Prevent duplicate active/pending transaction references across all students
CREATE UNIQUE INDEX IF NOT EXISTS idx_payments_unique_active_ref
  ON public.payments (lower(trim(transaction_reference)))
  WHERE status IN ('pending', 'approved');

-- 3. Private Storage bucket for student payment receipts
INSERT INTO storage.buckets (id, name, public)
VALUES ('payment-receipts', 'payment-receipts', false)
ON CONFLICT (id) DO NOTHING;

-- Students can upload receipts only inside their own <student_id>/ folder
DROP POLICY IF EXISTS "Students upload own payment receipts" ON storage.objects;
CREATE POLICY "Students upload own payment receipts"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'payment-receipts'
    AND (storage.foldername(name))[1] = auth.uid()::text
  );

-- Students can view their own uploaded receipts; admins can view all receipts
DROP POLICY IF EXISTS "Students and admins view payment receipts" ON storage.objects;
CREATE POLICY "Students and admins view payment receipts"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'payment-receipts'
    AND (
      (storage.foldername(name))[1] = auth.uid()::text
      OR public.is_active_admin()
    )
  );

COMMIT;
