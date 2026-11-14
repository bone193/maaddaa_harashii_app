-- ============================================================================
-- MAADDAA HARAASHII SHEEKH ADAM TUULA
-- Database Migration: Task 4 - Payment Methods, Payments, Subscriptions & Admin Verification
-- Target: Supabase / PostgreSQL
-- ============================================================================

-- 1. SUBSCRIPTION SETTINGS TABLE
-- Admin configurable annual fee, currency, and subscription policy.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.subscription_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    annual_fee NUMERIC(10, 2),
    currency TEXT NOT NULL DEFAULT 'ETB',
    is_configured BOOLEAN NOT NULL DEFAULT false,
    duration_months INT NOT NULL DEFAULT 12,
    subscription_start_policy TEXT NOT NULL DEFAULT 'approval_date' CHECK (
        subscription_start_policy IN ('approval_date', 'payment_date', 'fixed_academic_year')
    ),
    notes TEXT,
    updated_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed default setting: Unconfigured fee until administrator sets it
INSERT INTO public.subscription_settings (annual_fee, currency, is_configured, duration_months, notes)
VALUES (null, 'ETB', false, 12, 'Annual fee to be decided and activated by institution administration')
ON CONFLICT DO NOTHING;

-- ============================================================================
-- 2. PAYMENT METHODS TABLE (Administrator-Configured)
-- Telebirr, CBE Birr, Bank Transfer, Cash, etc.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.payment_methods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    code TEXT NOT NULL UNIQUE,
    account_number TEXT,
    account_holder TEXT,
    bank_name TEXT,
    instructions TEXT,
    reference_instructions TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_payment_methods_active ON public.payment_methods(is_active);

CREATE TRIGGER set_payment_methods_updated_at
    BEFORE UPDATE ON public.payment_methods
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- Seed institutional proposal payment methods
INSERT INTO public.payment_methods (name, code, account_number, account_holder, bank_name, instructions, is_active, display_order)
VALUES
    (
        'Telebirr',
        'telebirr',
        '0911223344',
        'Sheekh Dawid Mohammed Shune',
        'Ethio Telecom Telebirr',
        'Kaffaltii raawwachuuf gara lakkoofsa kanaatti Telebirr fayyadamaa ergaa, nagahee qabadhaa.',
        true,
        1
    ),
    (
        'Commercial Bank of Ethiopia (CBE)',
        'cbe',
        '1000123456789',
        'MAADDAA HARAASHII SHEEKH ADAM TUULA',
        'Commercial Bank of Ethiopia',
        'Baankii daldala Itoophiyaa (CBE) lakkoofsa herregaa kanaan kaffalaa.',
        true,
        2
    ),
    (
        'CBE Birr',
        'cbe_birr',
        '0911223344',
        'MAADDAA HARAASHII',
        'CBE Birr Mobile Banking',
        'CBE Birr fayyadamuun kaffaltii waggaa raawwadhaa.',
        true,
        3
    ),
    (
        'Awash Bank',
        'awash',
        '01320987654321',
        'MAADDAA HARAASHII',
        'Awash International Bank',
        'Baankii Awaash kaffaltii nagahee qabaachuu mirkaneessaa.',
        true,
        4
    ),
    (
        'Kaffaltii Callaa (Cash Payment)',
        'cash',
        NULL,
        'Biiroo Dhaabbataa',
        'Biiroo Maddaa Haraashii',
        'Biiroo dhaabbataatti qaamaan dhiyaachuun nagahee kaffaltii callaa fudhadhaa.',
        true,
        5
    )
ON CONFLICT (code) DO NOTHING;

-- ============================================================================
-- 3. PAYMENTS TABLE
-- Stores student payment submissions. A student cannot self-approve.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    payment_method_id UUID REFERENCES public.payment_methods(id) ON DELETE SET NULL,
    payment_method_name TEXT NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'ETB',
    transaction_reference TEXT NOT NULL,
    payment_date TIMESTAMPTZ NOT NULL DEFAULT now(),
    receipt_storage_path TEXT,
    student_note TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN (
        'unpaid',
        'pending',
        'approved',
        'rejected',
        'expired'
    )),
    rejection_reason TEXT,
    verified_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_payments_student ON public.payments(student_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON public.payments(status);
CREATE INDEX IF NOT EXISTS idx_payments_created ON public.payments(created_at DESC);

CREATE TRIGGER set_payments_updated_at
    BEFORE UPDATE ON public.payments
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 4. ANNUAL SUBSCRIPTIONS TABLE (Enhanced)
-- Directly activated upon administrator verification.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.annual_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    payment_id UUID REFERENCES public.payments(id) ON DELETE SET NULL,
    amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    currency TEXT NOT NULL DEFAULT 'ETB',
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN (
        'none',
        'pending',
        'approved',
        'rejected',
        'expired'
    )),
    start_date TIMESTAMPTZ,
    expiry_date TIMESTAMPTZ,
    rejection_reason TEXT,
    approved_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT unique_student_active_sub UNIQUE (student_id)
);

CREATE INDEX IF NOT EXISTS idx_annual_subscriptions_student ON public.annual_subscriptions(student_id);
CREATE INDEX IF NOT EXISTS idx_annual_subscriptions_status ON public.annual_subscriptions(status);

CREATE TRIGGER set_annual_subscriptions_updated_at
    BEFORE UPDATE ON public.annual_subscriptions
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 5. ATOMIC ADMIN VERIFICATION FUNCTIONS & NOTIFICATIONS
-- ============================================================================

-- Function: Approve Student Payment
CREATE OR REPLACE FUNCTION public.approve_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_duration_months INT DEFAULT 12
)
RETURNS JSONB AS $$
DECLARE
    v_payment RECORD;
    v_start_date TIMESTAMPTZ;
    v_expiry_date TIMESTAMPTZ;
    v_student_name TEXT;
BEGIN
    -- 1. Verify admin role
    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = p_admin_id AND role = 'admin') THEN
        RAISE EXCEPTION 'Access denied. Only authorized administrators can approve payments.';
    END IF;

    -- 2. Fetch payment record
    SELECT * INTO v_payment FROM public.payments WHERE id = p_payment_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment record not found.';
    END IF;

    IF v_payment.status = 'approved' THEN
        RETURN jsonb_build_object('success', false, 'message', 'Payment is already approved.');
    END IF;

    -- 3. Calculate start and expiry dates (default 12 months)
    v_start_date := now();
    v_expiry_date := v_start_date + (p_duration_months || ' months')::interval;

    -- 4. Update payment record
    UPDATE public.payments
    SET status = 'approved',
        verified_by = p_admin_id,
        verified_at = now(),
        updated_at = now()
    WHERE id = p_payment_id;

    -- 5. Upsert active annual subscription
    INSERT INTO public.annual_subscriptions (
        student_id,
        payment_id,
        amount,
        currency,
        status,
        start_date,
        expiry_date,
        approved_by,
        approved_at
    )
    VALUES (
        v_payment.student_id,
        v_payment.id,
        v_payment.amount,
        v_payment.currency,
        'approved',
        v_start_date,
        v_expiry_date,
        p_admin_id,
        now()
    )
    ON CONFLICT (student_id) DO UPDATE SET
        payment_id = EXCLUDED.payment_id,
        amount = EXCLUDED.amount,
        currency = EXCLUDED.currency,
        status = 'approved',
        start_date = EXCLUDED.start_date,
        expiry_date = EXCLUDED.expiry_date,
        approved_by = EXCLUDED.approved_by,
        approved_at = EXCLUDED.approved_at,
        rejection_reason = NULL,
        updated_at = now();

    -- 6. Trigger Task 2 Private Notification to student
    INSERT INTO public.notifications (
        recipient_user_id,
        title,
        message,
        category,
        related_entity_type,
        related_entity_id,
        is_read
    )
    VALUES (
        v_payment.student_id,
        'Kaffaltiin Keessan Mirkanaa''eera! (Payment Approved)',
        'Kaffaltiin waggaa ' || v_payment.amount || ' ' || v_payment.currency || ' milkaa''inaan mirkanaa''eera. Darsiileen hundi isiniif banamaniiru.',
        'payment',
        'subscription',
        p_payment_id::text,
        false
    );

    RETURN jsonb_build_object(
        'success', true,
        'payment_id', p_payment_id,
        'status', 'approved',
        'expiry_date', v_expiry_date
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function: Reject Student Payment
CREATE OR REPLACE FUNCTION public.reject_student_payment(
    p_payment_id UUID,
    p_admin_id UUID,
    p_rejection_reason TEXT
)
RETURNS JSONB AS $$
DECLARE
    v_payment RECORD;
BEGIN
    -- 1. Verify admin role
    IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = p_admin_id AND role = 'admin') THEN
        RAISE EXCEPTION 'Access denied. Only authorized administrators can reject payments.';
    END IF;

    -- 2. Fetch payment record
    SELECT * INTO v_payment FROM public.payments WHERE id = p_payment_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payment record not found.';
    END IF;

    -- 3. Update payment record
    UPDATE public.payments
    SET status = 'rejected',
        rejection_reason = p_rejection_reason,
        verified_by = p_admin_id,
        verified_at = now(),
        updated_at = now()
    WHERE id = p_payment_id;

    -- 4. Update annual subscription record
    UPDATE public.annual_subscriptions
    SET status = 'rejected',
        rejection_reason = p_rejection_reason,
        updated_at = now()
    WHERE student_id = v_payment.student_id;

    -- 5. Trigger Task 2 Private Notification to student
    INSERT INTO public.notifications (
        recipient_user_id,
        title,
        message,
        category,
        related_entity_type,
        related_entity_id,
        is_read
    )
    VALUES (
        v_payment.student_id,
        'Kaffaltiin Hin Fudhatamne (Payment Rejected)',
        'Kaffaltiin keessan sababa kanaan hin fudhatamne: ' || p_rejection_reason || '. Maaloo sirreessuun deebisaa yaalaa.',
        'payment',
        'subscription',
        p_payment_id::text,
        false
    );

    RETURN jsonb_build_object(
        'success', true,
        'payment_id', p_payment_id,
        'status', 'rejected'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- 6. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.subscription_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.annual_subscriptions ENABLE ROW LEVEL SECURITY;

-- Subscription Settings Policies:
CREATE POLICY "Public read subscription settings"
    ON public.subscription_settings FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Admin manage subscription settings"
    ON public.subscription_settings FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Payment Methods Policies:
CREATE POLICY "Students read active payment methods"
    ON public.payment_methods FOR SELECT
    TO authenticated
    USING (is_active = true OR public.is_admin());

CREATE POLICY "Admin manage payment methods"
    ON public.payment_methods FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Payments Policies:
-- Students view only their own payments; admins view all
CREATE POLICY "Users view own payments or admin views all"
    ON public.payments FOR SELECT
    TO authenticated
    USING (student_id = auth.uid() OR public.is_admin());

-- Students can insert a payment with status = 'pending' only
CREATE POLICY "Students submit payment with pending status"
    ON public.payments FOR INSERT
    TO authenticated
    WITH CHECK (
        student_id = auth.uid()
        AND status = 'pending'
        AND verified_by IS NULL
        AND verified_at IS NULL
    );

-- Only admins can update payment records
CREATE POLICY "Admin update payments"
    ON public.payments FOR UPDATE
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Annual Subscriptions Policies:
CREATE POLICY "Students view own annual subscription"
    ON public.annual_subscriptions FOR SELECT
    TO authenticated
    USING (student_id = auth.uid() OR public.is_admin());

CREATE POLICY "Admin manage annual subscriptions"
    ON public.annual_subscriptions FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());
