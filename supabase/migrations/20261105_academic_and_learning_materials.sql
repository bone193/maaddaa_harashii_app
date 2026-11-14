-- ============================================================================
-- MAADDAA HARAASHII SHEEKH ADAM TUULA
-- Database Migration: Academic Levels, Courses, Monthly Lessons, Subscriptions & Content Access
-- Target: Supabase / PostgreSQL
-- ============================================================================

-- 1. Ensure academic_levels table has description and updated_at
ALTER TABLE IF EXISTS public.academic_levels
    ADD COLUMN IF NOT EXISTS description TEXT,
    ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT now();

-- Trigger for academic_levels updated_at
DROP TRIGGER IF EXISTS set_academic_levels_updated_at ON public.academic_levels;
CREATE TRIGGER set_academic_levels_updated_at
    BEFORE UPDATE ON public.academic_levels
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 2. COURSES TABLE
-- Courses are assigned to academic levels.
-- Only active courses for a student's academic level are accessible.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    academic_level_id UUID NOT NULL REFERENCES public.academic_levels(id) ON DELETE RESTRICT,
    title TEXT NOT NULL,
    description TEXT,
    instructor TEXT NOT NULL DEFAULT 'Sheikh Dawid Mohammed Shune',
    category TEXT NOT NULL DEFAULT 'Aqiidaa fi Fiqhii',
    academic_year TEXT NOT NULL DEFAULT '2026/2027',
    cover_image_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_courses_academic_level ON public.courses(academic_level_id);
CREATE INDEX IF NOT EXISTS idx_courses_is_active ON public.courses(is_active);

CREATE TRIGGER set_courses_updated_at
    BEFORE UPDATE ON public.courses
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 3. LESSONS TABLE (Monthly Learning Materials)
-- Supports PDF, Text, Image, Audio, Video, and Approved External Links.
-- Organized by course and month number.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.lessons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
    month_number INT NOT NULL DEFAULT 1 CHECK (month_number >= 1 AND month_number <= 12),
    lesson_number INT NOT NULL DEFAULT 1 CHECK (lesson_number >= 1),
    title TEXT NOT NULL,
    description TEXT,
    content_type TEXT NOT NULL CHECK (content_type IN (
        'pdf',
        'text',
        'image',
        'audio',
        'video',
        'external_link'
    )),
    content_text TEXT,                    -- Lesson notes, transcripts, or full text
    storage_path TEXT,                    -- Path in private Supabase storage bucket
    external_url TEXT,                    -- Administrator-approved educational link
    duration TEXT DEFAULT '00:00',
    publication_status TEXT NOT NULL DEFAULT 'published' CHECK (publication_status IN (
        'draft',
        'published',
        'archived'
    )),
    published_at TIMESTAMPTZ DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT unique_course_month_lesson UNIQUE (course_id, month_number, lesson_number)
);

CREATE INDEX IF NOT EXISTS idx_lessons_course_month ON public.lessons(course_id, month_number);
CREATE INDEX IF NOT EXISTS idx_lessons_publication ON public.lessons(publication_status);

CREATE TRIGGER set_lessons_updated_at
    BEFORE UPDATE ON public.lessons
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 4. ANNUAL SUBSCRIPTIONS TABLE
-- Non-negotiable business rule: A student must have an approved annual
-- subscription before accessing any actual learning content.
-- Students CANNOT self-approve subscriptions or change expiry dates.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.annual_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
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
    bank_name TEXT,
    transaction_reference TEXT,
    receipt_storage_path TEXT,
    approved_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_student ON public.annual_subscriptions(student_id);
CREATE INDEX IF NOT EXISTS idx_subscriptions_status ON public.annual_subscriptions(status);

CREATE TRIGGER set_subscriptions_updated_at
    BEFORE UPDATE ON public.annual_subscriptions
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_updated_at();

-- ============================================================================
-- 5. SYSTEM SETTINGS TABLE (Configured by Administrator)
-- Stores annual fee configuration. When not configured, system indicates fee is unset.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.system_settings (
    key TEXT PRIMARY KEY,
    value JSONB NOT NULL,
    description TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed default setting indicating annual fee is not yet set
INSERT INTO public.system_settings (key, value, description)
VALUES (
    'annual_fee',
    '{"is_configured": false, "amount": null, "currency": "ETB", "message": "Kaffaltiin waggaa bulchiinsaan hin murtoofne"}'::jsonb,
    'Annual subscription fee set by administrator'
)
ON CONFLICT (key) DO NOTHING;

-- ============================================================================
-- 6. SECURITY HELPER FUNCTIONS
-- ============================================================================

-- Function to check if a student has an active approved annual subscription
CREATE OR REPLACE FUNCTION public.has_active_annual_subscription(p_student_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    -- Admins and teachers bypass student subscription checks
    IF EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = p_student_id AND role IN ('admin', 'teacher')
    ) THEN
        RETURN true;
    END IF;

    -- Check approved subscription that is not expired
    RETURN EXISTS (
        SELECT 1 FROM public.annual_subscriptions
        WHERE student_id = p_student_id
          AND status = 'approved'
          AND (expiry_date IS NULL OR expiry_date > now())
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Secure Content Retrieval Function:
-- Returns full lesson content, text, storage_path, and URL ONLY if user is subscribed or admin.
-- If user is NOT subscribed, throws an error or returns redacted metadata.
CREATE OR REPLACE FUNCTION public.get_lesson_secure_content(p_lesson_id UUID)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_lesson RECORD;
    v_course RECORD;
    v_is_authorized BOOLEAN;
BEGIN
    v_user_id := auth.uid();
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Unauthenticated request. Please log in.';
    END IF;

    -- Fetch lesson details
    SELECT * INTO v_lesson FROM public.lessons WHERE id = p_lesson_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Lesson not found.';
    END IF;

    -- Fetch course details to check academic level
    SELECT * INTO v_course FROM public.courses WHERE id = v_lesson.course_id;

    -- Verify that student belongs to course academic level (or is admin/teacher)
    IF NOT EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = v_user_id
          AND (academic_level_id = v_course.academic_level_id OR role IN ('admin', 'teacher'))
    ) THEN
        RAISE EXCEPTION 'Access denied. This lesson belongs to another academic level.';
    END IF;

    -- Check annual payment approval
    v_is_authorized := public.has_active_annual_subscription(v_user_id);
    IF NOT v_is_authorized THEN
        RAISE EXCEPTION 'Access denied. Approved annual subscription required to access learning content.';
    END IF;

    -- Return protected content
    RETURN jsonb_build_object(
        'id', v_lesson.id,
        'course_id', v_lesson.course_id,
        'title', v_lesson.title,
        'description', v_lesson.description,
        'content_type', v_lesson.content_type,
        'content_text', v_lesson.content_text,
        'storage_path', v_lesson.storage_path,
        'external_url', v_lesson.external_url,
        'duration', v_lesson.duration,
        'is_locked', false
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- 7. AUTOMATIC NOTIFICATION TRIGGER ON LESSON PUBLISHING
-- When an admin publishes a lesson, broadcast a notification to students
-- enrolled in that course's academic level!
-- ============================================================================
CREATE OR REPLACE FUNCTION public.notify_students_on_lesson_publish()
RETURNS TRIGGER AS $$
DECLARE
    v_course RECORD;
BEGIN
    -- Only trigger when newly published or updated to published
    IF NEW.publication_status = 'published' AND (TG_OP = 'INSERT' OR OLD.publication_status != 'published') THEN
        SELECT * INTO v_course FROM public.courses WHERE id = NEW.course_id;

        -- Broadcast notifications to students registered in that academic level
        INSERT INTO public.notifications (
            recipient_user_id,
            title,
            message,
            category,
            related_entity_type,
            related_entity_id,
            is_read
        )
        SELECT
            p.id,
            'Mata duree Barnootaa Haaraa: ' || NEW.title,
            'Darsiin haaraan koorsii "' || v_course.title || '" keessatti ji''a ' || NEW.month_number || 'ffaadhaaf dhiyaateera.',
            'learning_material',
            'lesson',
            NEW.id::text,
            false
        FROM public.profiles p
        WHERE p.academic_level_id = v_course.academic_level_id
          AND p.role = 'student';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trigger_notify_on_lesson_publish ON public.lessons;
CREATE TRIGGER trigger_notify_on_lesson_publish
    AFTER INSERT OR UPDATE ON public.lessons
    FOR EACH ROW
    EXECUTE FUNCTION public.notify_students_on_lesson_publish();

-- ============================================================================
-- 8. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.annual_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.system_settings ENABLE ROW LEVEL SECURITY;

-- Courses Policies:
-- Students can only read active courses belonging to their registered academic level
-- Admins and teachers can read and manage all courses
CREATE POLICY "Students view courses for their registered academic level"
    ON public.courses FOR SELECT
    TO authenticated
    USING (
        is_active = true AND (
            academic_level_id = (SELECT academic_level_id FROM public.profiles WHERE id = auth.uid())
            OR public.is_admin()
            OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'teacher')
        )
    );

CREATE POLICY "Admins full manage courses"
    ON public.courses FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Lessons Policies:
-- Students can read lesson public metadata only for published courses of their academic level
CREATE POLICY "Students view lessons for their academic level courses"
    ON public.lessons FOR SELECT
    TO authenticated
    USING (
        (publication_status = 'published' OR publication_status = 'archived') AND (
            course_id IN (
                SELECT id FROM public.courses
                WHERE academic_level_id = (SELECT academic_level_id FROM public.profiles WHERE id = auth.uid())
            )
            OR public.is_admin()
            OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'teacher')
        )
    );

CREATE POLICY "Admins full manage lessons"
    ON public.lessons FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- Annual Subscriptions Policies:
-- Students can view only their own subscription records
CREATE POLICY "Students view own subscription records"
    ON public.annual_subscriptions FOR SELECT
    TO authenticated
    USING (student_id = auth.uid() OR public.is_admin());

-- Students can insert a subscription request with status = 'pending' only
CREATE POLICY "Students create subscription with pending status"
    ON public.annual_subscriptions FOR INSERT
    TO authenticated
    WITH CHECK (
        student_id = auth.uid()
        AND status = 'pending'
        AND approved_by IS NULL
        AND approved_at IS NULL
    );

-- Only admins can update subscriptions (to approve, reject, or set expiry dates)
CREATE POLICY "Admins full manage subscriptions"
    ON public.annual_subscriptions FOR UPDATE
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

CREATE POLICY "Admins delete subscriptions"
    ON public.annual_subscriptions FOR DELETE
    TO authenticated
    USING (public.is_admin());

-- System Settings Policies:
-- Anyone authenticated can view system settings (e.g. annual fee amount)
CREATE POLICY "Authenticated users view system settings"
    ON public.system_settings FOR SELECT
    TO authenticated
    USING (true);

-- Only admins can mutate system settings
CREATE POLICY "Admins full manage system settings"
    ON public.system_settings FOR ALL
    TO authenticated
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

-- ============================================================================
-- 9. INITIAL SEED DATA FOR COURSES AND LESSONS
-- ============================================================================

-- Insert sample courses for Level 1 (Bu'uura)
INSERT INTO public.courses (id, academic_level_id, title, description, instructor, category, academic_year, is_active, display_order)
SELECT
    'c0000000-0000-0000-0000-000000000001',
    al.id,
    'Aqiidaa: Usuul Al-Thalaatha (Usuul Sadan)',
    'Bu''uuraalee amantii Islaamaa sadan: Rabbii kee beekuu, Diin kee beekuu, fi Nabiyyii kee beekuu.',
    'Sheikh Dawid Mohammed Shune',
    'Aqiidaa',
    '2026/2027',
    true,
    1
FROM public.academic_levels al
WHERE al.code = 'LEVEL_1'
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.courses (id, academic_level_id, title, description, instructor, category, academic_year, is_active, display_order)
SELECT
    'c0000000-0000-0000-0000-000000000002',
    al.id,
    'Fiqhii: Safiinatu An-Najaa',
    'Seerota wudhuu, dhiqannaa, qulqullinaa, fi salaata haala sirriin raawwachuu.',
    'Sheikh Dawid Mohammed Shune',
    'Fiqhii',
    '2026/2027',
    true,
    2
FROM public.academic_levels al
WHERE al.code = 'LEVEL_1'
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.courses (id, academic_level_id, title, description, instructor, category, academic_year, is_active, display_order)
SELECT
    'c0000000-0000-0000-0000-000000000003',
    al.id,
    'Siiraa fi Akhlaaqa Nabiyyii (SAW)',
    'Dhaloota fi seenaa ergamaa Rabbii (SAW) fi fakkeenya jireenya isaanii.',
    'Sheikh Dawid Mohammed Shune',
    'Siiraa',
    '2026/2027',
    true,
    3
FROM public.academic_levels al
WHERE al.code = 'LEVEL_1'
ON CONFLICT (id) DO NOTHING;

-- Insert sample lessons across different content types for Course 1
INSERT INTO public.lessons (id, course_id, month_number, lesson_number, title, description, content_type, content_text, duration, publication_status)
VALUES
    (
        'l0000000-0000-0000-0000-000000000001',
        'c0000000-0000-0000-0000-000000000001',
        1,
        1,
        'Darsii 1: Seensa fi Eenyummaa Sheekh Adam Tuulaa',
        'Barbaachisummaa beekumsa amantii fi seenaa barsiisummaa Sheekh Adam Tuulaa.',
        'audio',
        'Bismillaahir Rahmaanir Rahiim. Darsiin kun seensa aqiidaa Usuul Al-Thalaatha ti.',
        '35:20',
        'published'
    ),
    (
        'l0000000-0000-0000-0000-000000000002',
        'c0000000-0000-0000-0000-000000000001',
        1,
        2,
        'Darsii 2: Qabxii 1ffaa - Beekumsa (Al-Ilm)',
        'Wanta beekuun dirqama ta''e barachuu fi faayidaa isaa.',
        'text',
        'Darsii 2: Qabxii Tokkoffaa - Beekumsa (Al-Ilm). Beekumsi bu''uura waan hundaa ti. Namni hin beekne qajeelloo irra jiraachuu hin danda''u.',
        '15:00',
        'published'
    ),
    (
        'l0000000-0000-0000-0000-000000000003',
        'c0000000-0000-0000-0000-000000000001',
        1,
        3,
        'Darsii 3: Kitaaba Qulqulluu PDF (Usuul Sadan)',
        'Barreeffama kitaaba Usuul Al-Thalaatha afaan Arabaa fi Afaan Oromootiin.',
        'pdf',
        NULL,
        '25:00',
        'published'
    ),
    (
        'l0000000-0000-0000-0000-000000000004',
        'c0000000-0000-0000-0000-000000000001',
        2,
        1,
        'Darsii 4: Qabxii 2ffaa - Hojii (Al-Amal)',
        'Beekumsaan hojjechuu fi bu''aa isaa.',
        'audio',
        'Beekumsi qofti osoo hojiin hin deggeramin bu''aa hin qabu.',
        '42:15',
        'published'
    )
ON CONFLICT (id) DO NOTHING;
