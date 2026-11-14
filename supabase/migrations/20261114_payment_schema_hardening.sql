-- ============================================================================
-- MAADDAA HARAASHII SHEEKH ADAM TUULA
-- Migration: Payment Schema Hardening
-- Addresses: A-1 (schema consolidation), B-2 (row-lock), B-3 (unique tx ref)
-- Target: Supabase / PostgreSQL
-- AUDIT-APPROVED: 2026-11-13
-- ============================================================================

-- ============================================================================
-- A-1: Consolidate annual_subscriptions schema
--
-- The academic_learning migration (20261105) and the payment migration (20261105)
-- define this table differently. Whichever ran first wins via IF NOT EXISTS.
-- This migration ensures ALL required columns and constraints exist regardless
-- of execution order.
-- ============================================================================

-- Add columns present in academic migration but absent from payment migration.
ALTER TABLE public.annual_subscriptions
  ADD COLUMN IF NOT EXISTS bank_name TEXT,
  ADD COLUMN IF NOT EXISTS transaction_reference TEXT,
  ADD COLUMN IF NOT EXISTS receipt_storage_path TEXT;

-- Add column present in payment migration but absent from academic migration.
ALTER TABLE public.annual_subscriptions
  ADD COLUMN IF NOT EXISTS payment_id UUID REFERENCES public.payments(id) ON DELETE SET NULL;

-- Ensure the UNIQUE (student_id) constraint exists (required for ON CONFLICT upsert).
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'unique_student_active_sub'
      AND conrelid = 'public.annual_subscriptions'::regclass
  ) THEN
    ALTER TABLE public.annual_subscriptions
      ADD CONSTRAINT unique_student_active_sub UNIQUE (student_id);
  END IF;
END $$;

-- ============================================================================
-- B-3: Prevent duplicate payment submissions for the same transaction reference
--
-- A student could previously submit the same receipt multiple times, creating
-- multiple pending payment rows for one real payment.
-- Using per-student uniqueness: same reference from the same student is blocked,
-- but two different students can have the same reference number.
-- ============================================================================

CREATE UNIQUE INDEX IF NOT EXISTS payments_student_txref_unique
  ON public.payments (student_id, transaction_reference);

-- ============================================================================
-- B-2: Add row-level lock to prevent concurrent duplicate payment approval
--
-- Two admins approving the same payment simultaneously caused a race condition.
-- Adding FOR UPDATE to the payment SELECT inside approve_student_payment() locks
-- the row during the transaction, preventing concurrent approvals.
--
-- This replaces the function from 20261113_auth_and_content_security_hardening.sql
-- which already has the correct auth.uid() check. We preserve that check and add
-- the FOR UPDATE lock.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.approve_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_duration_months INT DEFAULT 12
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_payment RECORD;
    v_settings RECORD;
    v_start_date TIMESTAMPTZ;
    v_expiry_date TIMESTAMPTZ;
    v_policy TEXT;
BEGIN
    -- 1. Verify the calling user IS the declared admin and has admin role in DB.
    IF auth.uid() IS NULL
       OR auth.uid() <> p_admin_id
       OR NOT EXISTS (
           SELECT 1 FROM public.profiles
           WHERE id = auth.uid() AND role = 'admin'
       ) THEN
        RAISE EXCEPTION 'Access denied. Only the authenticated administrator can approve payments.';
    END IF;

    -- 2. Lock the payment row to prevent concurrent approval (B-2).
    SELECT * INTO v_payment
    FROM public.payments
    WHERE id = p_payment_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment record not found.';
    END IF;

    -- 3. Guard against re-approving an already-approved payment.
    IF v_payment.status = 'approved' THEN
        RAISE EXCEPTION 'Payment % is already approved.', p_payment_id;
    END IF;

    -- 4. Read subscription_start_policy from settings (C-4).
    SELECT subscription_start_policy, duration_months
    INTO v_policy, _
    FROM public.subscription_settings
    ORDER BY updated_at DESC
    LIMIT 1;

    -- Default to approval_date if no settings row exists yet.
    v_policy := COALESCE(v_policy, 'approval_date');

    v_start_date := CASE v_policy
        WHEN 'payment_date' THEN v_payment.payment_date
        ELSE now()  -- 'approval_date' and 'fixed_academic_year' both use now() for simplicity
    END;

    v_expiry_date := v_start_date + (p_duration_months || ' months')::INTERVAL;

    -- 5. Update payment status.
    UPDATE public.payments
    SET status = 'approved',
        verified_by = p_admin_id,
        verified_at = now(),
        updated_at = now()
    WHERE id = p_payment_id;

    -- 6. Atomically upsert annual subscription (single row per student via UNIQUE constraint).
    INSERT INTO public.annual_subscriptions (
        student_id, payment_id, amount, currency, status, start_date,
        expiry_date, approved_by, approved_at
    )
    VALUES (
        v_payment.student_id, v_payment.id, v_payment.amount, v_payment.currency,
        'approved', v_start_date, v_expiry_date, p_admin_id, now()
    )
    ON CONFLICT (student_id) DO UPDATE SET
        payment_id    = EXCLUDED.payment_id,
        amount        = EXCLUDED.amount,
        currency      = EXCLUDED.currency,
        status        = 'approved',
        start_date    = EXCLUDED.start_date,
        expiry_date   = EXCLUDED.expiry_date,
        approved_by   = EXCLUDED.approved_by,
        approved_at   = EXCLUDED.approved_at,
        rejection_reason = NULL,
        updated_at    = now();

    -- 7. Notify the student.
    INSERT INTO public.notifications (
        recipient_user_id, title, message, category,
        related_entity_type, related_entity_id, is_read
    )
    VALUES (
        v_payment.student_id,
        'Kaffaltiin Keessan Mirkanaa''eera! (Payment Approved)',
        'Kaffaltiin waggaa ' || v_payment.amount || ' ' || v_payment.currency ||
            ' milkaa''inaan mirkanaa''eera. Darsiileen hundi isiniif banamaniiru.',
        'payment',
        'subscription',
        p_payment_id::text,
        false
    );

    RETURN jsonb_build_object(
        'success',      true,
        'payment_id',   p_payment_id,
        'status',       'approved',
        'expiry_date',  v_expiry_date
    );
END;
$$;

-- Re-apply permissions (function was replaced, grants need re-applying).
REVOKE ALL ON FUNCTION public.approve_student_payment(UUID, UUID, INT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.approve_student_payment(UUID, UUID, INT) TO authenticated;

-- ============================================================================
-- Keep reject_student_payment consistent (re-declare with same hardening).
-- Only change: add FOR UPDATE lock (B-2 parity).
-- ============================================================================

CREATE OR REPLACE FUNCTION public.reject_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_rejection_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $$
DECLARE
    v_payment RECORD;
BEGIN
    -- 1. Verify authenticated admin identity.
    IF auth.uid() IS NULL
       OR auth.uid() <> p_admin_id
       OR NOT EXISTS (
           SELECT 1 FROM public.profiles
           WHERE id = auth.uid() AND role = 'admin'
       ) THEN
        RAISE EXCEPTION 'Access denied. Only the authenticated administrator can reject payments.';
    END IF;

    -- 2. Lock the payment row (B-2).
    SELECT * INTO v_payment
    FROM public.payments
    WHERE id = p_payment_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment record not found.';
    END IF;

    -- 3. Update payment status.
    UPDATE public.payments
    SET status = 'rejected',
        rejection_reason = p_rejection_reason,
        verified_by = p_admin_id,
        verified_at = now(),
        updated_at = now()
    WHERE id = p_payment_id;

    -- 4. Update annual subscription to rejected.
    UPDATE public.annual_subscriptions
    SET status = 'rejected',
        rejection_reason = p_rejection_reason,
        updated_at = now()
    WHERE student_id = v_payment.student_id;

    -- 5. Notify the student.
    INSERT INTO public.notifications (
        recipient_user_id, title, message, category,
        related_entity_type, related_entity_id, is_read
    )
    VALUES (
        v_payment.student_id,
        'Kaffaltiin Hin Fudhatamne (Payment Rejected)',
        'Kaffaltiin keessan sababa kanaan hin fudhatamne: ' || p_rejection_reason ||
            '. Maaloo sirreessuun deebisaa yaalaa.',
        'payment',
        'subscription',
        p_payment_id::text,
        false
    );

    RETURN jsonb_build_object(
        'success',    true,
        'payment_id', p_payment_id,
        'status',     'rejected'
    );
END;
$$;

REVOKE ALL ON FUNCTION public.reject_student_payment(UUID, UUID, TEXT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.reject_student_payment(UUID, UUID, TEXT) TO authenticated;

-- ============================================================================
-- RLS: Ensure students cannot INSERT into annual_subscriptions from Flutter.
-- Subscription state is set only by admin RPC functions (B-5).
-- Drop the student INSERT policy if it exists; only admin ALL policy remains.
-- ============================================================================

DROP POLICY IF EXISTS "Students create subscription with pending status" ON public.annual_subscriptions;
DROP POLICY IF EXISTS "Students insert own subscription" ON public.annual_subscriptions;

-- Keep: "Students view own annual subscription" (SELECT only)
-- Keep: "Admin manage annual subscriptions" (ALL — covers INSERT/UPDATE/DELETE)
