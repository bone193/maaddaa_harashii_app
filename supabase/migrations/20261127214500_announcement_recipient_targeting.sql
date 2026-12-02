-- Local-only announcement targeting and publication boundary.
-- Depends on 20261127090000_student_gender_and_admin_registration.sql
-- (profiles.gender and public.is_active_admin()).
-- Production migration history is not reconciled: do not apply remotely until
-- WP-11 evidence review and explicit production approval are complete.

BEGIN;

ALTER TABLE public.announcements
    ADD COLUMN IF NOT EXISTS audience_gender TEXT,
    ADD COLUMN IF NOT EXISTS audience_academic_level_id UUID
        REFERENCES public.academic_levels(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS audience_academic_year_id UUID
        REFERENCES public.academic_years(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS audience_kebele_id UUID
        REFERENCES public.kebeles(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS audience_village_id UUID
        REFERENCES public.villages(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS recipient_account_statuses TEXT[]
        NOT NULL DEFAULT ARRAY['active', 'pending', 'suspended', 'deactivated']::TEXT[],
    ADD COLUMN IF NOT EXISTS broadcasted_at TIMESTAMPTZ;

-- Preserve the historical recipient behavior for existing rows. New clients
-- default to active recipients, and the composer supplies its explicit choice.
ALTER TABLE public.announcements
    ALTER COLUMN recipient_account_statuses
    SET DEFAULT ARRAY['active']::TEXT[];

DO $migration$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.announcements'::regclass
          AND conname = 'announcements_audience_gender_allowed'
    ) THEN
        ALTER TABLE public.announcements
            ADD CONSTRAINT announcements_audience_gender_allowed
            CHECK (audience_gender IS NULL OR audience_gender IN ('male', 'female'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.announcements'::regclass
          AND conname = 'announcements_recipient_statuses_allowed'
    ) THEN
        ALTER TABLE public.announcements
            ADD CONSTRAINT announcements_recipient_statuses_allowed
            CHECK (
                cardinality(recipient_account_statuses) > 0
                AND recipient_account_statuses <@
                    ARRAY['active', 'pending', 'suspended', 'deactivated']::TEXT[]
                AND array_remove(recipient_account_statuses, NULL)
                    = recipient_account_statuses
            );
    END IF;
END;
$migration$;

CREATE INDEX IF NOT EXISTS idx_profiles_student_announcement_target
    ON public.profiles (
        account_status,
        gender,
        academic_level_id,
        academic_year_id,
        kebele_id,
        village_id
    )
    WHERE role = 'student';

CREATE INDEX IF NOT EXISTS idx_notifications_announcement_recipient
    ON public.notifications (recipient_user_id, related_entity_id)
    WHERE related_entity_type = 'announcement';

CREATE OR REPLACE FUNCTION public.guard_announcement_writes()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $function$
BEGIN
    IF NOT public.is_active_admin() THEN
        RAISE EXCEPTION 'Only an active administrator can manage announcements'
            USING ERRCODE = '42501';
    END IF;

    IF TG_OP = 'INSERT' THEN
        IF NEW.created_by IS DISTINCT FROM (SELECT auth.uid()) THEN
            RAISE EXCEPTION 'Announcement creator must match the signed-in administrator'
                USING ERRCODE = '42501';
        END IF;
        IF NEW.status <> 'draft' OR NEW.broadcasted_at IS NOT NULL THEN
            RAISE EXCEPTION 'Announcements must be saved as drafts before server publication';
        END IF;
        RETURN NEW;
    END IF;

    IF NEW.created_by IS DISTINCT FROM OLD.created_by THEN
        RAISE EXCEPTION 'Announcement creator cannot be changed'
            USING ERRCODE = '42501';
    END IF;
    IF NEW.broadcasted_at IS DISTINCT FROM OLD.broadcasted_at
       AND NOT (OLD.broadcasted_at IS NULL AND NEW.broadcasted_at IS NOT NULL) THEN
        RAISE EXCEPTION 'Announcement broadcast timestamp cannot be rewritten'
            USING ERRCODE = '42501';
    END IF;
    IF NEW.status = 'scheduled' THEN
        RAISE EXCEPTION 'Scheduled announcements are unavailable until a scheduler is configured';
    END IF;
    IF NEW.status = 'published'
       AND OLD.status IS DISTINCT FROM NEW.status
       AND NEW.broadcasted_at IS NULL
       AND NOT (OLD.status = 'archived' AND OLD.published_at IS NOT NULL) THEN
        RAISE EXCEPTION 'Announcements must be published through broadcast_announcement()';
    END IF;

    RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION public.guard_announcement_writes()
    FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS guard_announcement_writes ON public.announcements;
CREATE TRIGGER guard_announcement_writes
    BEFORE INSERT OR UPDATE ON public.announcements
    FOR EACH ROW
    EXECUTE FUNCTION public.guard_announcement_writes();

-- Explicit column grants keep the broadcast timestamp server-controlled.
-- RLS below still decides which authenticated users may use these grants.
REVOKE INSERT, UPDATE ON TABLE public.announcements
    FROM PUBLIC, anon, authenticated;
GRANT INSERT (
    title,
    message,
    created_by,
    audience_type,
    audience_reference_id,
    audience_gender,
    audience_academic_level_id,
    audience_academic_year_id,
    audience_kebele_id,
    audience_village_id,
    recipient_account_statuses,
    status,
    scheduled_at
) ON TABLE public.announcements TO authenticated;
GRANT UPDATE (
    title,
    message,
    audience_type,
    audience_reference_id,
    audience_gender,
    audience_academic_level_id,
    audience_academic_year_id,
    audience_kebele_id,
    audience_village_id,
    recipient_account_statuses,
    status,
    scheduled_at
) ON TABLE public.announcements TO authenticated;

DROP POLICY IF EXISTS "Students view targeted published announcements"
    ON public.announcements;
DROP POLICY IF EXISTS "Admins full manage announcements"
    ON public.announcements;

-- Preserve historical read behavior for legacy published rows that have never
-- been broadcast through this function. New broadcasts of any supported audience
-- are visible only to their server-recorded recipient snapshot; this does not
-- decide other suspended-user read or retention policies.
CREATE POLICY "Users read published announcements for their audience"
    ON public.announcements FOR SELECT
    TO authenticated
    USING (
        public.is_admin()
        OR (
            status = 'published'
            AND (
                (
                    broadcasted_at IS NOT NULL
                    AND EXISTS (
                        SELECT 1
                        FROM public.notifications AS notification
                        WHERE notification.recipient_user_id = (SELECT auth.uid())
                          AND notification.related_entity_type = 'announcement'
                          AND notification.related_entity_id = announcements.id::TEXT
                    )
                )
                OR (
                    broadcasted_at IS NULL
                    AND audience_type IN ('all', 'academic_level', 'kebele', 'village')
                    AND EXISTS (
                        SELECT 1
                        FROM public.profiles AS profile
                        WHERE profile.id = (SELECT auth.uid())
                          AND profile.role = 'student'
                          AND (
                              audience_type = 'all'
                              OR (
                                  audience_type = 'academic_level'
                                  AND profile.academic_level_id = audience_reference_id
                              )
                              OR (
                                  audience_type = 'kebele'
                                  AND profile.kebele_id = audience_reference_id
                              )
                              OR (
                                  audience_type = 'village'
                                  AND profile.village_id = audience_reference_id
                              )
                          )
                    )
                )
            )
        )
    );

-- Reads retain the existing is_admin() behavior; writes require an active admin.
CREATE POLICY "Active admins manage announcements"
    ON public.announcements FOR ALL
    TO authenticated
    USING (public.is_active_admin())
    WITH CHECK (public.is_active_admin());

CREATE OR REPLACE FUNCTION public.broadcast_announcement(p_announcement_id UUID)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, auth, pg_temp
AS $function$
DECLARE
    v_announcement public.announcements%ROWTYPE;
    v_inserted_count INTEGER := 0;
BEGIN
    IF NOT public.is_active_admin() THEN
        RAISE EXCEPTION 'Only an active administrator can broadcast announcements'
            USING ERRCODE = '42501';
    END IF;

    SELECT *
    INTO v_announcement
    FROM public.announcements
    WHERE id = p_announcement_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Announcement not found';
    END IF;
    IF v_announcement.broadcasted_at IS NOT NULL THEN
        RETURN 0;
    END IF;
    IF v_announcement.status = 'archived' THEN
        RAISE EXCEPTION 'Archived announcements cannot be broadcast';
    END IF;
    IF v_announcement.status = 'scheduled'
       AND (v_announcement.scheduled_at IS NULL OR v_announcement.scheduled_at > now()) THEN
        RAISE EXCEPTION 'Announcement is not due for publication';
    END IF;
    IF v_announcement.audience_type = 'course' THEN
        RAISE EXCEPTION 'Course targeting is not configured for announcements';
    END IF;
    IF v_announcement.audience_type NOT IN (
        'all', 'academic_level', 'kebele', 'village', 'student_group'
    ) THEN
        RAISE EXCEPTION 'Unsupported announcement audience type';
    END IF;
    IF v_announcement.audience_type IN ('academic_level', 'kebele', 'village')
       AND v_announcement.audience_reference_id IS NULL THEN
        RAISE EXCEPTION 'The selected audience requires a target reference';
    END IF;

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
    SELECT
        profile.id,
        v_announcement.title,
        v_announcement.message,
        'announcement',
        'announcement',
        v_announcement.id::TEXT,
        false,
        now()
    FROM public.profiles AS profile
    WHERE profile.role = 'student'
      AND profile.account_status = ANY (v_announcement.recipient_account_statuses)
      AND (
          v_announcement.audience_type <> 'academic_level'
          OR profile.academic_level_id = v_announcement.audience_reference_id
      )
      AND (
          v_announcement.audience_type <> 'kebele'
          OR profile.kebele_id = v_announcement.audience_reference_id
      )
      AND (
          v_announcement.audience_type <> 'village'
          OR profile.village_id = v_announcement.audience_reference_id
      )
      AND (
          v_announcement.audience_gender IS NULL
          OR profile.gender = v_announcement.audience_gender
      )
      AND (
          v_announcement.audience_academic_level_id IS NULL
          OR profile.academic_level_id = v_announcement.audience_academic_level_id
      )
      AND (
          v_announcement.audience_academic_year_id IS NULL
          OR profile.academic_year_id = v_announcement.audience_academic_year_id
      )
      AND (
          v_announcement.audience_kebele_id IS NULL
          OR profile.kebele_id = v_announcement.audience_kebele_id
      )
      AND (
          v_announcement.audience_village_id IS NULL
          OR profile.village_id = v_announcement.audience_village_id
      )
      AND NOT EXISTS (
          SELECT 1
          FROM public.notifications AS existing_notification
          WHERE existing_notification.recipient_user_id = profile.id
            AND existing_notification.related_entity_type = 'announcement'
            AND existing_notification.related_entity_id = v_announcement.id::TEXT
      );

    GET DIAGNOSTICS v_inserted_count = ROW_COUNT;

    IF v_inserted_count = 0 AND NOT EXISTS (
        SELECT 1
        FROM public.notifications AS existing_notification
        WHERE existing_notification.related_entity_type = 'announcement'
          AND existing_notification.related_entity_id = v_announcement.id::TEXT
    ) THEN
        RAISE EXCEPTION 'No student accounts match the selected announcement recipients';
    END IF;

    UPDATE public.announcements
    SET status = 'published',
        published_at = COALESCE(published_at, now()),
        broadcasted_at = now(),
        updated_at = now()
    WHERE id = p_announcement_id;

    RETURN v_inserted_count;
END;
$function$;

REVOKE ALL ON FUNCTION public.broadcast_announcement(UUID)
    FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.broadcast_announcement(UUID)
    TO authenticated;

COMMIT;
