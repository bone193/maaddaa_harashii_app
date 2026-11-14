-- ============================================================================
-- MAADDAA HARAASHII SHEEKH ADAM TUULA
-- Database Migration: Notifications, Announcements, Device Tokens & Preferences
-- Target: Supabase / PostgreSQL
-- ============================================================================

-- ============================================================================
-- 1. NOTIFICATIONS TABLE
-- Stores in-app notifications for students and teachers/admins.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    category TEXT NOT NULL CHECK (category IN (
        'qa_reply',
        'learning_material',
        'exam_meeting',
        'payment',
        'announcement',
        'general'
    )),
    related_entity_type TEXT,
    related_entity_id TEXT,
    is_read BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    read_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_notifications_recipient ON public.notifications(recipient_user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_unread ON public.notifications(recipient_user_id, is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created ON public.notifications(created_at DESC);

-- ============================================================================
-- 2. ANNOUNCEMENTS TABLE
-- Managed by authorized administrators.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    created_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    audience_type TEXT NOT NULL DEFAULT 'all' CHECK (audience_type IN (
        'all',
        'academic_level',
        'course',
        'kebele',
        'village',
        'student_group'
    )),
    audience_reference_id UUID,
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN (
        'draft',
        'published',
        'scheduled',
        'archived'
    )),
    scheduled_at TIMESTAMPTZ,
    published_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_announcements_status ON public.announcements(status);
CREATE INDEX IF NOT EXISTS idx_announcements_audience ON public.announcements(audience_type, audience_reference_id);

CREATE TRIGGER set_announcements_updated_at
    BEFORE UPDATE ON public.announcements
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 3. USER DEVICE TOKENS TABLE (Push Notification tokens)
-- Supports FCM tokens across Android and iOS.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.user_device_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    device_token TEXT NOT NULL,
    platform TEXT NOT NULL DEFAULT 'android' CHECK (platform IN ('android', 'ios', 'web')),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT user_device_token_unique UNIQUE (user_id, device_token)
);

CREATE INDEX IF NOT EXISTS idx_user_device_tokens_user ON public.user_device_tokens(user_id);

CREATE TRIGGER set_user_device_tokens_updated_at
    BEFORE UPDATE ON public.user_device_tokens
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 4. NOTIFICATION PREFERENCES TABLE
-- User control over categories of notifications.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.notification_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    category TEXT NOT NULL,
    is_enabled BOOLEAN NOT NULL DEFAULT true,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT user_category_pref_unique UNIQUE (user_id, category)
);

CREATE INDEX IF NOT EXISTS idx_notification_preferences_user ON public.notification_preferences(user_id);

-- ============================================================================
-- 5. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_device_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_preferences ENABLE ROW LEVEL SECURITY;

-- Notifications Policies:
-- Students can only view their own notifications; admins can view all
CREATE POLICY "Students view own notifications"
    ON public.notifications FOR SELECT
    TO authenticated
    USING (recipient_user_id = auth.uid() OR public.is_admin());

-- Students can mark their own notifications as read
CREATE POLICY "Students update own notifications read status"
    ON public.notifications FOR UPDATE
    TO authenticated
    USING (recipient_user_id = auth.uid() OR public.is_admin())
    WITH CHECK (recipient_user_id = auth.uid() OR public.is_admin());

-- Admins or secure triggers can insert notifications
CREATE POLICY "Admins insert notifications"
    ON public.notifications FOR INSERT
    TO authenticated
    WITH CHECK (public.is_admin());

-- Announcements Policies:
-- Students view published announcements matching their audience
CREATE POLICY "Students view targeted published announcements"
    ON public.announcements FOR SELECT
    TO authenticated
    USING (
        status = 'published' AND (
            audience_type = 'all'
            OR (audience_type = 'academic_level' AND audience_reference_id IN (
                SELECT academic_level_id FROM public.profiles WHERE id = auth.uid()
            ))
            OR (audience_type = 'kebele' AND audience_reference_id IN (
                SELECT kebele_id FROM public.profiles WHERE id = auth.uid()
            ))
            OR (audience_type = 'village' AND audience_reference_id IN (
                SELECT village_id FROM public.profiles WHERE id = auth.uid()
            ))
        )
        OR public.is_admin()
    );

-- Only admins can manage (create, edit, archive, delete) announcements
CREATE POLICY "Admins full manage announcements"
    ON public.announcements FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Device Tokens Policies:
CREATE POLICY "Users manage own device tokens"
    ON public.user_device_tokens FOR ALL
    TO authenticated
    USING (user_id = auth.uid() OR public.is_admin())
    WITH CHECK (user_id = auth.uid());

-- Notification Preferences Policies:
CREATE POLICY "Users manage own notification preferences"
    ON public.notification_preferences FOR ALL
    TO authenticated
    USING (user_id = auth.uid() OR public.is_admin())
    WITH CHECK (user_id = auth.uid());

-- ============================================================================
-- 6. AUDIENCE BROADCAST FUNCTION
-- Safely dispatches in-app notifications without duplicate delivery
-- ============================================================================
CREATE OR REPLACE FUNCTION public.broadcast_announcement(p_announcement_id UUID)
RETURNS INT AS $$
DECLARE
    v_announcement public.announcements%ROWTYPE;
    v_inserted_count INT := 0;
BEGIN
    -- Verify announcement exists
    SELECT * INTO v_announcement FROM public.announcements WHERE id = p_announcement_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Announcement not found';
    END IF;

    -- Only allow admins or creators to broadcast
    IF NOT public.is_admin() THEN
        RAISE EXCEPTION 'Only administrators can broadcast announcements';
    END IF;

    -- Insert distinct notification for each target recipient without duplicates
    INSERT INTO public.notifications (
        recipient_user_id,
        title,
        message,
        category,
        related_entity_type,
        related_entity_id,
        is_read,
        created_at
    )
    SELECT DISTINCT
        p.id,
        v_announcement.title,
        v_announcement.message,
        'announcement',
        'announcement',
        v_announcement.id::text,
        false,
        now()
    FROM public.profiles p
    WHERE p.role = 'student'
      AND (
          v_announcement.audience_type = 'all'
          OR (v_announcement.audience_type = 'academic_level' AND p.academic_level_id = v_announcement.audience_reference_id)
          OR (v_announcement.audience_type = 'kebele' AND p.kebele_id = v_announcement.audience_reference_id)
          OR (v_announcement.audience_type = 'village' AND p.village_id = v_announcement.audience_reference_id)
      );

    GET DIAGNOSTICS v_inserted_count = ROW_COUNT;

    -- Update announcement status to published
    UPDATE public.announcements
    SET status = 'published',
        published_at = now(),
        updated_at = now()
    WHERE id = p_announcement_id;

    RETURN v_inserted_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
