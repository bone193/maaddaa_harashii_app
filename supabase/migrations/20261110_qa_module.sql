-- Secure question and answer foundation. Student identity is never exposed by
-- the public discovery view; only moderator-approved, sanitized text is shown.

CREATE TABLE public.qa_subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO public.qa_subjects (name) VALUES
    ('Qur''ana'),
    ('Safinaa'),
    ('Mukhtasar'),
    ('Shujaa'),
    ('Hadisa'),
    ('Aqidaa')
ON CONFLICT (name) DO NOTHING;

CREATE TABLE public.qa_teacher_subject_permissions (
    teacher_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    subject_id UUID NOT NULL REFERENCES public.qa_subjects(id) ON DELETE RESTRICT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    granted_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (teacher_id, subject_id)
);

CREATE TABLE public.qa_questions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    subject_id UUID REFERENCES public.qa_subjects(id) ON DELETE RESTRICT,
    course_id UUID REFERENCES public.courses(id) ON DELETE SET NULL,
    lesson_id UUID REFERENCES public.lessons(id) ON DELETE SET NULL,
    topic TEXT,
    question_text TEXT NOT NULL CHECK (char_length(btrim(question_text)) BETWEEN 10 AND 6000),
    status TEXT NOT NULL DEFAULT 'sent' CHECK (status IN (
        'sent', 'pending', 'assigned', 'in_progress', 'answered',
        'rejected', 'returned_for_clarification', 'closed'
    )),
    visibility TEXT NOT NULL DEFAULT 'private' CHECK (visibility IN (
        'private', 'pending_review', 'approved', 'rejected'
    )),
    public_question_text TEXT,
    assigned_teacher_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    preferred_teacher_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    requires_verification BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT qa_public_text_requires_approval CHECK (
        visibility <> 'approved' OR public_question_text IS NOT NULL
    )
);

CREATE INDEX qa_questions_student_created_idx
    ON public.qa_questions (student_id, created_at DESC);
CREATE INDEX qa_questions_teacher_status_idx
    ON public.qa_questions (assigned_teacher_id, status, created_at DESC);
CREATE INDEX qa_questions_subject_created_idx
    ON public.qa_questions (subject_id, created_at DESC);

CREATE TABLE public.qa_answers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question_id UUID NOT NULL UNIQUE REFERENCES public.qa_questions(id) ON DELETE RESTRICT,
    author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    answer_text TEXT NOT NULL CHECK (char_length(btrim(answer_text)) BETWEEN 1 AND 12000),
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN (
        'draft', 'pending_verification', 'published', 'rejected'
    )),
    reviewer_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMPTZ,
    review_note TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.qa_answer_versions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    answer_id UUID NOT NULL REFERENCES public.qa_answers(id) ON DELETE RESTRICT,
    previous_text TEXT NOT NULL,
    updated_text TEXT NOT NULL,
    changed_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    change_reason TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.qa_question_history (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    question_id UUID NOT NULL REFERENCES public.qa_questions(id) ON DELETE RESTRICT,
    previous_status TEXT,
    new_status TEXT NOT NULL,
    changed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    details JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.qa_answer_feedback (
    question_id UUID NOT NULL REFERENCES public.qa_questions(id) ON DELETE RESTRICT,
    student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    is_helpful BOOLEAN NOT NULL,
    feedback_text TEXT CHECK (feedback_text IS NULL OR char_length(feedback_text) <= 2000),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (question_id, student_id)
);

CREATE TABLE public.qa_public_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question_id UUID NOT NULL REFERENCES public.qa_questions(id) ON DELETE RESTRICT,
    author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    comment_text TEXT NOT NULL CHECK (char_length(btrim(comment_text)) BETWEEN 1 AND 4000),
    moderation_status TEXT NOT NULL DEFAULT 'visible' CHECK (moderation_status IN (
        'visible', 'hidden', 'reported', 'removed'
    )),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE public.qa_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    comment_id UUID NOT NULL REFERENCES public.qa_public_comments(id) ON DELETE RESTRICT,
    reporter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    reason TEXT NOT NULL CHECK (char_length(btrim(reason)) BETWEEN 3 AND 1000),
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'reviewed', 'dismissed')),
    reviewed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (comment_id, reporter_id)
);

CREATE TABLE public.qa_settings (
    id BOOLEAN PRIMARY KEY DEFAULT true CHECK (id),
    default_response_hours INTEGER NOT NULL DEFAULT 72 CHECK (default_response_hours > 0),
    max_attachment_bytes BIGINT NOT NULL DEFAULT 10485760 CHECK (max_attachment_bytes > 0),
    allowed_attachment_mime_types TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    updated_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO public.qa_settings (id) VALUES (true);

CREATE TABLE public.qa_attachments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question_id UUID NOT NULL REFERENCES public.qa_questions(id) ON DELETE RESTRICT,
    uploader_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    storage_path TEXT NOT NULL UNIQUE,
    mime_type TEXT NOT NULL,
    size_bytes BIGINT NOT NULL CHECK (size_bytes > 0),
    deletion_requested_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION public.qa_is_authorized_teacher(
    p_teacher_id UUID,
    p_subject_id UUID
)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.qa_teacher_subject_permissions permission
        JOIN public.profiles profile ON profile.id = permission.teacher_id
        WHERE permission.teacher_id = p_teacher_id
          AND permission.subject_id = p_subject_id
          AND permission.is_active
          AND profile.role = 'teacher'
    );
$$;

CREATE OR REPLACE FUNCTION public.qa_is_public_question(p_question_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.qa_questions question
        JOIN public.qa_answers answer ON answer.question_id = question.id
        WHERE question.id = p_question_id
          AND question.visibility = 'approved'
          AND question.status IN ('answered', 'closed')
          AND answer.status = 'published'
    );
$$;

CREATE OR REPLACE FUNCTION public.qa_record_question_history()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.qa_question_history (
        question_id, previous_status, new_status, changed_by, details
    ) VALUES (
        NEW.id,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.status ELSE NULL END,
        NEW.status,
        auth.uid(),
        jsonb_build_object(
            'assigned_teacher_id', NEW.assigned_teacher_id,
            'visibility', NEW.visibility
        )
    );
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.qa_validate_question_update()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF NEW.student_id IS DISTINCT FROM OLD.student_id THEN
            RAISE EXCEPTION 'Question ownership cannot be changed';
        END IF;

        IF NOT public.is_admin()
           AND (
               NEW.subject_id IS DISTINCT FROM OLD.subject_id
               OR NEW.visibility IS DISTINCT FROM OLD.visibility
               OR NEW.public_question_text IS DISTINCT FROM OLD.public_question_text
               OR NEW.requires_verification IS DISTINCT FROM OLD.requires_verification
               OR NEW.preferred_teacher_id IS DISTINCT FROM OLD.preferred_teacher_id
           ) THEN
            RAISE EXCEPTION 'Only an administrator may change protected Q&A fields';
        END IF;

        IF NEW.assigned_teacher_id IS DISTINCT FROM OLD.assigned_teacher_id
           AND NOT public.is_admin() THEN
            RAISE EXCEPTION 'Only an administrator may assign a question';
        END IF;

        IF NEW.status IS DISTINCT FROM OLD.status
           AND NOT public.is_admin()
           AND NOT (
               OLD.assigned_teacher_id = auth.uid()
               AND public.qa_is_authorized_teacher(auth.uid(), OLD.subject_id)
               AND NEW.status IN ('in_progress', 'returned_for_clarification')
           )
           AND NOT (
               NEW.status = 'answered'
               AND EXISTS (
                   SELECT 1 FROM public.qa_answers answer
                   WHERE answer.question_id = NEW.id
                     AND answer.status = 'published'
               )
           ) THEN
            RAISE EXCEPTION 'This role cannot set the requested question status';
        END IF;
    END IF;

    IF NEW.assigned_teacher_id IS NOT NULL
       AND (
           NEW.assigned_teacher_id IS DISTINCT FROM OLD.assigned_teacher_id
           OR NEW.subject_id IS DISTINCT FROM OLD.subject_id
       )
       AND NOT public.qa_is_authorized_teacher(NEW.assigned_teacher_id, NEW.subject_id) THEN
        RAISE EXCEPTION 'Teacher is not authorized for this question subject';
    END IF;

    IF NEW.preferred_teacher_id IS NOT NULL
       AND NOT public.qa_is_authorized_teacher(NEW.preferred_teacher_id, NEW.subject_id) THEN
        RAISE EXCEPTION 'Preferred teacher is not authorized for this question subject';
    END IF;

    IF NEW.visibility = 'approved'
       AND (NEW.public_question_text IS NULL OR btrim(NEW.public_question_text) = '')
       AND auth.uid() IS NOT NULL THEN
        RAISE EXCEPTION 'A moderator-approved, sanitized public question is required';
    END IF;

    IF NEW.visibility = 'approved'
       AND NOT public.is_admin()
       AND auth.uid() IS NOT NULL THEN
        RAISE EXCEPTION 'Only an authorized moderator may approve public questions';
    END IF;

    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.qa_validate_answer()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_question public.qa_questions%ROWTYPE;
BEGIN
    SELECT * INTO v_question
    FROM public.qa_questions
    WHERE id = NEW.question_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Question not found';
    END IF;

    IF TG_OP = 'INSERT' THEN
        IF NEW.author_id IS DISTINCT FROM auth.uid()
           OR (
               NOT public.is_admin()
               AND (
                   v_question.assigned_teacher_id IS DISTINCT FROM auth.uid()
                   OR NOT public.qa_is_authorized_teacher(auth.uid(), v_question.subject_id)
               )
           ) THEN
            RAISE EXCEPTION 'Only the assigned, subject-authorized teacher may answer';
        END IF;
    ELSE
        IF NEW.author_id IS DISTINCT FROM OLD.author_id THEN
            RAISE EXCEPTION 'Answer ownership cannot be changed';
        END IF;
        IF NOT public.is_admin()
           AND OLD.author_id IS DISTINCT FROM auth.uid() THEN
            RAISE EXCEPTION 'Only the answer author or an administrator may edit this answer';
        END IF;
        IF NOT public.is_admin()
           AND NEW.reviewer_id IS DISTINCT FROM OLD.reviewer_id THEN
            RAISE EXCEPTION 'Only an administrator may set the answer reviewer';
        END IF;
    END IF;

    IF v_question.requires_verification
       AND NEW.status = 'published'
       AND NOT public.is_admin() THEN
        RAISE EXCEPTION 'This answer requires administrator verification';
    END IF;

    IF NEW.status = 'published'
       AND v_question.requires_verification
       AND public.is_admin() THEN
        NEW.reviewer_id = auth.uid();
        NEW.reviewed_at = now();
    END IF;

    IF TG_OP = 'UPDATE' THEN
        NEW.updated_at = now();
        IF NEW.answer_text IS DISTINCT FROM OLD.answer_text THEN
            INSERT INTO public.qa_answer_versions (
                answer_id, previous_text, updated_text, changed_by
            ) VALUES (OLD.id, OLD.answer_text, NEW.answer_text, auth.uid());
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.qa_set_question_answered()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF NEW.status = 'published' THEN
        UPDATE public.qa_questions
        SET status = 'answered'
        WHERE id = NEW.question_id
          AND status <> 'answered';
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.qa_notify_question_assignment()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF NEW.assigned_teacher_id IS NOT NULL
       AND NEW.assigned_teacher_id IS DISTINCT FROM OLD.assigned_teacher_id THEN
        INSERT INTO public.notifications (
            recipient_user_id, title, message, category,
            related_entity_type, related_entity_id
        ) VALUES (
            NEW.assigned_teacher_id, 'qaAssignmentNotificationTitle',
            'qaAssignmentNotificationMessage', 'qa_reply',
            'qa_question', NEW.id::TEXT
        );
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.qa_notify_answered_student()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_student_id UUID;
BEGIN
    IF NEW.status = 'published'
       AND (TG_OP = 'INSERT' OR OLD.status IS DISTINCT FROM NEW.status) THEN
        SELECT student_id INTO v_student_id
        FROM public.qa_questions
        WHERE id = NEW.question_id;
        INSERT INTO public.notifications (
            recipient_user_id, title, message, category,
            related_entity_type, related_entity_id
        ) VALUES (
            v_student_id, 'qaAnswerNotificationTitle',
            'qaAnswerNotificationMessage', 'qa_reply',
            'qa_question', NEW.question_id::TEXT
        );
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.qa_protect_attachment_metadata()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF NOT public.is_admin() THEN
        IF NEW.question_id IS DISTINCT FROM OLD.question_id
           OR NEW.uploader_id IS DISTINCT FROM OLD.uploader_id
           OR NEW.storage_path IS DISTINCT FROM OLD.storage_path
           OR NEW.mime_type IS DISTINCT FROM OLD.mime_type
           OR NEW.size_bytes IS DISTINCT FROM OLD.size_bytes
           OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
            RAISE EXCEPTION 'Only an administrator may change attachment metadata or delete an attachment';
        END IF;
    END IF;

    IF NEW.deletion_requested_at IS DISTINCT FROM OLD.deletion_requested_at
       OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
        INSERT INTO public.qa_question_history (
            question_id, previous_status, new_status, changed_by, details
        )
        SELECT
            question.id, question.status, question.status, auth.uid(),
            jsonb_build_object(
                'attachment_id', NEW.id,
                'deletion_requested_at', NEW.deletion_requested_at,
                'deleted_at', NEW.deleted_at
            )
        FROM public.qa_questions question
        WHERE question.id = NEW.question_id;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER qa_questions_updated_at
    BEFORE UPDATE ON public.qa_questions
    FOR EACH ROW EXECUTE FUNCTION public.qa_validate_question_update();
CREATE TRIGGER qa_questions_history
    AFTER INSERT OR UPDATE
    ON public.qa_questions
    FOR EACH ROW EXECUTE FUNCTION public.qa_record_question_history();
CREATE TRIGGER qa_questions_assignment_notification
    AFTER UPDATE OF assigned_teacher_id ON public.qa_questions
    FOR EACH ROW EXECUTE FUNCTION public.qa_notify_question_assignment();
CREATE TRIGGER qa_answers_validate
    BEFORE INSERT OR UPDATE ON public.qa_answers
    FOR EACH ROW EXECUTE FUNCTION public.qa_validate_answer();
CREATE TRIGGER qa_answers_notification
    AFTER INSERT OR UPDATE OF status ON public.qa_answers
    FOR EACH ROW EXECUTE FUNCTION public.qa_notify_answered_student();
CREATE TRIGGER qa_answers_mark_question_answered
    AFTER INSERT OR UPDATE OF status ON public.qa_answers
    FOR EACH ROW EXECUTE FUNCTION public.qa_set_question_answered();
CREATE TRIGGER qa_attachments_protect_metadata
    BEFORE UPDATE ON public.qa_attachments
    FOR EACH ROW EXECUTE FUNCTION public.qa_protect_attachment_metadata();

REVOKE ALL ON FUNCTION public.qa_is_authorized_teacher(UUID, UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.qa_is_public_question(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.qa_is_authorized_teacher(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.qa_is_public_question(UUID) TO authenticated;

CREATE OR REPLACE VIEW public.qa_public_questions
WITH (security_barrier = true)
AS
SELECT
    question.id,
    question.subject_id,
    subject.name AS subject_name,
    question.course_id,
    question.lesson_id,
    question.topic,
    question.public_question_text AS question_text,
    answer.answer_text,
    answer.updated_at AS answered_at,
    'answered'::TEXT AS status,
    'approved'::TEXT AS visibility,
    question.created_at
FROM public.qa_questions question
LEFT JOIN public.qa_subjects subject ON subject.id = question.subject_id
JOIN public.qa_answers answer
  ON answer.question_id = question.id AND answer.status = 'published'
WHERE question.visibility = 'approved'
  AND question.public_question_text IS NOT NULL
  AND question.status IN ('answered', 'closed');

ALTER TABLE public.qa_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_teacher_subject_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_answer_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_question_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_answer_feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_public_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qa_attachments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Read active Q&A subjects"
    ON public.qa_subjects FOR SELECT USING (is_active OR public.is_admin());
CREATE POLICY "Admins manage Q&A subjects"
    ON public.qa_subjects FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Teachers read own subject permissions"
    ON public.qa_teacher_subject_permissions FOR SELECT TO authenticated
    USING (teacher_id = auth.uid() OR public.is_admin());
CREATE POLICY "Admins manage teacher subject permissions"
    ON public.qa_teacher_subject_permissions FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Read own or assigned Q&A questions"
    ON public.qa_questions FOR SELECT TO authenticated
    USING (
        student_id = auth.uid()
        OR (
            assigned_teacher_id = auth.uid()
            AND public.qa_is_authorized_teacher(auth.uid(), subject_id)
        )
        OR public.is_admin()
    );
CREATE POLICY "Students submit own private Q&A questions"
    ON public.qa_questions FOR INSERT TO authenticated
    WITH CHECK (
        student_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.profiles profile
            WHERE profile.id = auth.uid() AND profile.role = 'student'
        )
        AND status = 'sent'
        AND assigned_teacher_id IS NULL
        AND visibility IN ('private', 'pending_review')
        AND public_question_text IS NULL
        AND (
            subject_id IS NULL
            OR EXISTS (
                SELECT 1 FROM public.qa_subjects subject
                WHERE subject.id = subject_id AND subject.is_active
            )
        )
    );
CREATE POLICY "Students edit own unanswered questions"
    ON public.qa_questions FOR UPDATE TO authenticated
    USING (
        student_id = auth.uid()
        AND status IN ('sent', 'pending', 'returned_for_clarification')
        AND EXISTS (
            SELECT 1 FROM public.profiles profile
            WHERE profile.id = auth.uid() AND profile.role = 'student'
        )
    )
    WITH CHECK (
        student_id = auth.uid()
        AND status IN ('sent', 'pending', 'returned_for_clarification')
        AND EXISTS (
            SELECT 1 FROM public.profiles profile
            WHERE profile.id = auth.uid() AND profile.role = 'student'
        )
    );
CREATE POLICY "Assigned teachers update question workflow"
    ON public.qa_questions FOR UPDATE TO authenticated
    USING (
        assigned_teacher_id = auth.uid()
        AND public.qa_is_authorized_teacher(auth.uid(), subject_id)
    )
    WITH CHECK (
        assigned_teacher_id = auth.uid()
        AND public.qa_is_authorized_teacher(auth.uid(), subject_id)
    );
CREATE POLICY "Admins manage Q&A questions"
    ON public.qa_questions FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Read answers for own or assigned questions"
    ON public.qa_answers FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND (
                  (
                      question.student_id = auth.uid()
                      AND qa_answers.status = 'published'
                  )
                  OR (
                      question.assigned_teacher_id = auth.uid()
                      AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
                  )
                  OR public.is_admin()
              )
        )
    );
CREATE POLICY "Assigned teacher answers question"
    ON public.qa_answers FOR INSERT TO authenticated
    WITH CHECK (
        author_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND question.assigned_teacher_id = auth.uid()
              AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
        )
    );
CREATE POLICY "Assigned teacher edits answer"
    ON public.qa_answers FOR UPDATE TO authenticated
    USING (
        author_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND question.assigned_teacher_id = auth.uid()
              AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
        )
    )
    WITH CHECK (
        author_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND question.assigned_teacher_id = auth.uid()
              AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
        )
    );
CREATE POLICY "Admins review answers"
    ON public.qa_answers FOR UPDATE TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Authorized users read answer revisions"
    ON public.qa_answer_versions FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.qa_answers answer
            JOIN public.qa_questions question ON question.id = answer.question_id
            WHERE answer.id = answer_id
              AND (
                  (
                      question.assigned_teacher_id = auth.uid()
                      AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
                  )
                  OR public.is_admin()
              )
        )
    );

CREATE POLICY "Authorized users read question history"
    ON public.qa_question_history FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND (
                  question.student_id = auth.uid()
                  OR (
                      question.assigned_teacher_id = auth.uid()
                      AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
                  )
                  OR public.is_admin()
              )
        )
    );

CREATE POLICY "Student manages own answer feedback"
    ON public.qa_answer_feedback FOR ALL TO authenticated
    USING (student_id = auth.uid() OR public.is_admin())
    WITH CHECK (
        student_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.profiles profile
            WHERE profile.id = auth.uid() AND profile.role = 'student'
        )
        AND EXISTS (
            SELECT 1 FROM public.qa_questions question
            JOIN public.qa_answers answer ON answer.question_id = question.id
            WHERE question.id = question_id
              AND question.student_id = auth.uid()
              AND answer.status = 'published'
        )
    );
CREATE POLICY "Authorized users read answer feedback"
    ON public.qa_answer_feedback FOR SELECT TO authenticated
    USING (
        student_id = auth.uid()
        OR public.is_admin()
        OR EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND question.assigned_teacher_id = auth.uid()
              AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
        )
    );

CREATE POLICY "Read visible public comments"
    ON public.qa_public_comments FOR SELECT TO authenticated
    USING (
        (moderation_status = 'visible' AND public.qa_is_public_question(question_id))
        OR author_id = auth.uid()
        OR public.is_admin()
    );
CREATE POLICY "Authenticated students comment on approved questions"
    ON public.qa_public_comments FOR INSERT TO authenticated
    WITH CHECK (
        author_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.profiles profile
            WHERE profile.id = auth.uid() AND profile.role = 'student'
        )
        AND EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND public.qa_is_public_question(question.id)
        )
    );
CREATE POLICY "Moderators manage public comments"
    ON public.qa_public_comments FOR UPDATE TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Users submit and read own reports"
    ON public.qa_reports FOR SELECT TO authenticated
    USING (reporter_id = auth.uid() OR public.is_admin());
CREATE POLICY "Users report public comments"
    ON public.qa_reports FOR INSERT TO authenticated
    WITH CHECK (
        reporter_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.profiles profile
            WHERE profile.id = auth.uid() AND profile.role = 'student'
        )
        AND EXISTS (
            SELECT 1 FROM public.qa_public_comments comment
            WHERE comment.id = comment_id
              AND comment.moderation_status = 'visible'
              AND public.qa_is_public_question(comment.question_id)
        )
    );
CREATE POLICY "Admins review reports"
    ON public.qa_reports FOR UPDATE TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Read Q&A response settings"
    ON public.qa_settings FOR SELECT TO authenticated USING (true);
CREATE POLICY "Admins manage Q&A response settings"
    ON public.qa_settings FOR ALL TO authenticated
    USING (public.is_admin()) WITH CHECK (public.is_admin());

CREATE POLICY "Read authorized question attachments"
    ON public.qa_attachments FOR SELECT TO authenticated
    USING (
        uploader_id = auth.uid()
        OR public.is_admin()
        OR EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id
              AND question.assigned_teacher_id = auth.uid()
              AND public.qa_is_authorized_teacher(auth.uid(), question.subject_id)
        )
    );
CREATE POLICY "Upload own question attachments"
    ON public.qa_attachments FOR INSERT TO authenticated
    WITH CHECK (
        uploader_id = auth.uid()
        AND EXISTS (
            SELECT 1 FROM public.qa_questions question
            WHERE question.id = question_id AND question.student_id = auth.uid()
        )
    );
CREATE POLICY "Request own attachment deletion"
    ON public.qa_attachments FOR UPDATE TO authenticated
    USING (uploader_id = auth.uid() OR public.is_admin())
    WITH CHECK (
        (uploader_id = auth.uid() AND deleted_at IS NULL)
        OR public.is_admin()
    );

GRANT SELECT ON public.qa_public_questions TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.qa_subjects TO authenticated;
GRANT SELECT ON public.qa_subjects TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.qa_teacher_subject_permissions TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.qa_questions TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.qa_answers TO authenticated;
GRANT SELECT ON public.qa_answer_versions, public.qa_question_history TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.qa_answer_feedback TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.qa_public_comments TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.qa_reports TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.qa_attachments TO authenticated;
GRANT SELECT, UPDATE ON public.qa_settings TO authenticated;
GRANT SELECT ON public.qa_teacher_subject_permissions TO authenticated;
