# MAADDAA HARAASHII Database Design

All target additions in this document are **PROPOSED**, not live verified.

## Confirmed hosted baseline

Read-only inspection of the linked hosted project found `academic_levels`, `kebeles`, `villages`, and `profiles`. It did not find `academic_years`, `courses`, `lessons`, `annual_subscriptions`, `subscription_settings`, `payment_methods`, or `payments`. The hosted database also has no `supabase_migrations.schema_migrations` relation, so local migration filenames cannot be assumed to represent deployed history.

The hosted `profiles` UPDATE policy currently permits a user to pass `id = auth.uid()` without preserving registration authority fields. A role-protection trigger exists, but academic-level and location integrity are not enforced by the observed trigger set. The prepared registration migration is intended to close this gap additively.

## Existing local foundation

Local migrations define profiles, locations, academic levels, courses, lessons, notifications, Q&A, payments, annual subscriptions, and security functions. The migration set contains overlapping subscription definitions and does not prove deployment.

## Required target entities

The target design needs academic years, scoped courses, lessons with an authoritative three-value access level, subscriptions/plans, immutable payment submissions, lesson unlocks, audited grace grants, teacher verification, teaching assignments, progress, notifications/reminders, and immutable audit events.

## Registration data integrity

`academic_years` is the authoritative source for the registration academic-year selection. Student profiles reference it through `profiles.academic_year_id`. Registration must also reference active, matching Kebele/Village and academic-level rows. The prepared local trigger validates those relationships server-side and the Auth profile trigger forces newly created student profiles to `role = 'student'`; client metadata is not a privilege boundary.

## Lesson authorization

`lessons.access_level` should be constrained to `public_free`, `authenticated_free`, and `subscription_required`, default to `subscription_required`, and be changeable only through an Admin-authorized audited operation. `get_lesson_secure_content()` must enforce this value and return protected fields only after authorization.

## Migration policy

Migration work must be additive and tested in an isolated environment first. Before production execution, reconcile live schema/history, back up or verify recovery, list exact SQL effects, and obtain explicit owner approval. No migration is applied by this record.

## Prepared local migration

`supabase/migrations/20261115_lesson_access_authorization.sql` is a local preparation artifact. It adds the three-level lesson policy, an access-change audit table/trigger, teacher verification and assignment tables, and an assignment-aware `get_lesson_secure_content()` implementation. It has not been executed; SQL tooling is unavailable locally and the live schema is not verified.

`supabase/migrations/20261116_registration_academic_years.sql` is also a local preparation artifact. It adds academic years, the profile relationship, registration-link validation, an Auth-to-profile trigger, restrictive profile update policy changes, and explicit revocation of client execution on its `SECURITY DEFINER` trigger functions. It has not been executed or validated against PostgreSQL.

`supabase/migrations/20261113180000_cloud_core_bundle.sql` is a proposed additive cloud-core bundle. It adds courses, lessons with three-level access, payment/subscription tables, secure authorization functions, metadata-only lesson grants, and a private `lesson-media` Storage bucket with authorization policies. It contains no demo data and has not been executed or validated against PostgreSQL.
