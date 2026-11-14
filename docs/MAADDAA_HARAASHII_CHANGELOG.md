# MAADDAA HARAASHII Changelog

## 14 November 2026 — Separated administrator navigation

### Changed

- Administrator login now opens the unified administrator dashboard instead of the five-tab student navigation shell.
- Added direct administrator shortcuts for course/lesson management and payment/subscription management.
- Added administrator logout from the unified dashboard.

## 14 November 2026 — Removed conflicting phone-only signup trigger

### Changed

- Diagnosed `Database error saving new user` during temporary email signup as a legacy phone-required Auth trigger still running alongside the newer profile trigger.
- Prepared a development-only compatibility migration that removes the conflicting trigger and permits a null profile phone while email/password testing is active.
- Production must restore the phone-required constraint and phone-only trigger before release.

## 14 November 2026 — Added authenticated profile read privileges

### Changed

- Identified the email registration 403 as missing `SELECT` privilege on `public.profiles`.
- Added least-privilege authenticated `SELECT` grants for profiles and annual subscriptions to the local privilege migration.
- Existing RLS policies remain the row-level security boundary.

## 14 November 2026 — Temporary email authentication for development

### Changed

- Added a temporary email/password path for hosted development while SMS Phone Auth is unavailable.
- Registration and login now submit email credentials directly; no fabricated phone or email identity is generated.
- Password recovery uses Supabase email recovery in this temporary mode.
- Phone authentication remains the intended production path and must be restored before release.

## 14 November 2026 — Phone-only authentication enforcement

### Changed

- Removed the fabricated `phone@maaddaaharashii.edu` fallback from signup and login.
- Authentication now sends only the normalized phone number to Supabase Auth.
- If phone authentication is disabled, the app reports that configuration error instead of attempting email authentication.

## 13 November 2026 — Prepared reference-table privilege correction

### Changed

- Identified the hosted registration failure as missing `SELECT` privileges on `public.academic_levels` (SQLSTATE 42501).
- Prepared the additive migration `supabase/migrations/20261113190000_reference_table_grants.sql` for the four public registration reference tables.
- The migration has not been executed against production.

## 13 November 2026 — Prevented demo registration IDs in cloud mode

### Changed

- Removed debug fallback data when a configured Supabase request fails.
- Registration now fails closed instead of submitting demo IDs to UUID-backed tables.
- Added safe PostgREST error details to registration diagnostics without exposing credentials.

### Verification

- `flutter analyze` passed for the authentication location service and registration screen.
- Authentication and location tests passed: 10 tests.

## 13 November 2026 — Cloud authorization deployment and player hardening

### Changed

- Confirmed the cloud-core bundle is deployed in the hosted Supabase project.
- Verified the six core course/payment/subscription tables, five `SECURITY DEFINER` functions with safe search paths, private `lesson-media` storage, and lesson/payment/subscription RLS policies.
- Updated `LessonPlayerScreen` to require the authoritative `get_lesson_secure_content()` response before rendering lesson content or enabling downloads.
- Removed the player’s client-only subscription and admin/teacher bypass from the authorization decision.
- Added an administrator-only lesson access-policy selector to the content-management form; new lessons can be explicitly marked public-free, authenticated-free, or subscription-required.

### Verification

- Cloud verification confirmed the `lesson-media` bucket is private and has authorized-read/admin-manage policies.
- Focused learning and subscription tests passed: 23 tests.
- Learning and admin-management regression tests passed: 33 tests.
- Full Flutter test suite passed: 134 tests.
- No production course, lesson, payment, subscription, or media data was created.

## 13 November 2026 — Local security hardening

### Changed

- Removed local approved-subscription creation from payment approval fallback.
- Removed synthetic approved-subscription return when subscription verification is unavailable.
- Required a real future expiry for `AnnualSubscriptionModel.isApproved`.
- Removed local Auth subscription status/expiry mutation from payment screens and provider.
- Removed demo protected-content access from `AcademicService.getSecureLessonContent()`.
- Removed client-side preauthorization from the Supabase lesson path.
- Updated brand color and project-support text/test expectations.
- Added `LessonAccessLevel` to the Flutter model and removed the lesson-number-one free assumption.
- Prepared local migration `20261115_lesson_access_authorization.sql` for database-level access policy, auditing, teacher assignments, and secure RPC enforcement.

### Verification

- Academic/material and payment/subscription focused tests passed.
- Project-support and dashboard focused tests passed.
- Full Flutter test suite passed: 130 tests.
- Debug APK build passed: `build/app/outputs/flutter-apk/app-debug.apk`.
- Analyzer still reports existing warnings/info and requires cleanup before release.
- The cloud bundle was later applied by the owner in the hosted Supabase SQL Editor and verified read-only.

### Pending

- Live schema/RLS/function/Storage verification.
- Authoritative lesson access-level migration.
- Assignment-aware teacher authorization.
- Full-suite rerun and database/RLS integration testing.

## 13 November 2026 — Registration and administration foundation

### Changed

- Added `AcademicYearModel` and `profiles.academic_year_id` integration in the Flutter profile model.
- Added academic-year selection to student registration and backend validation for academic year, level, Kebele, and Village relationships.
- Restricted fallback registration data to debug builds and made production registration fail closed when Supabase is unavailable.
- Added explicit registration duplicate-submit protection.
- Added backend-backed registration administration for Kebeles, Villages, Academic Years, and Students.
- Prepared local-only `20261116_registration_academic_years.sql` with academic years, registration-link validation, Auth profile creation, and student profile update protections.
- Hardened the prepared registration migration by revoking client execution on its `SECURITY DEFINER` trigger functions and retaining explicit safe search paths.
- Added focused model and Ethiopian phone validation tests.
- Added a lesson authorization state marker, secure-payload loading gate in lesson details, and backend-authorization requirement for downloads.

### Verification

- Full Flutter test suite passed after the implementation changes: 132 tests.
- Focused authentication/location regression suite passed: 10 tests.
- Focused learning/access regression suite passed: 13 tests, including unauthorized-download rejection and redaction-state checks.
- Prepared local-only `20261113180000_cloud_core_bundle.sql`; static checks confirm it contains no `DROP TABLE`, `DELETE`, demo seed data, or service-role secret and creates a private lesson-media bucket.
- No SQL was executed and no production Supabase change was made.
- Isolated PostgreSQL/RLS integration and live schema verification remain pending.
- `psql`, Supabase CLI, and Docker remain unavailable in the local environment.

## 13 November 2026 — Hosted registration foundation deployed

- Applied the reviewed registration-security migration to hosted Supabase project `homfmlpcdakupdolncpm` through the SQL Editor.
- Verified that `academic_years` and `profiles.academic_year_id` now exist.
- Courses, lessons, payment/subscription tables, and Storage authorization remain intentionally undeployed.
## 14 November 2026 — Admin content, payment methods, and announcements

- Added an admin payment-method editor for account number, account holder, bank/service, instructions, reference instructions, and active state.
- Added secure lesson file selection and upload flow for PDF, audio, and video content to the private `lesson-media` bucket.
- Changed lesson creation to use the database-generated UUID before uploading media, and removed the incorrect hardcoded `student_001` notification recipient.
- Added a direct announcements shortcut to the unified administrator dashboard.
- Removed demo notification/announcement results when a configured cloud request fails, so production failures are visible instead of showing misleading local data.
- Prepared `supabase/migrations/20261114140000_admin_payments_notifications_access.sql`; it is not applied to production.

## 14 November 2026 — Cloud-backed administrator overview

- Added an administrator overview model/service that reads student, teacher, course, lesson, subscription, payment, and revenue metrics from Supabase.
- Added overview cards to the administrator dashboard community tab.
- The overview fails closed to an unavailable state when the cloud cannot be verified; it does not display fabricated counts.
- Focused admin and subscription tests pass after this change.

## 14 November 2026 — Student account administration

- Added cloud-backed student search by name or phone in Registration Administration.
- Added student detail view and administrator-only activate, suspend, and deactivate actions.
- Added `20261114160000_student_account_controls.sql` to prepare account lifecycle fields and status history metadata.
- Status changes use the authenticated administrator ID and preserve a reason/timestamp in the database.

## 14 November 2026 — Database-backed teacher administration

- Added a cloud teacher administration service that loads teachers, verification status, account status, and permissions from Supabase.
- Added administrator verification/rejection actions in the roles tab.
- Added persistent teacher permission storage and account lifecycle updates.
- Prepared `20261114170000_teacher_permissions.sql`; it depends on the teacher verification tables in `20261115_lesson_access_authorization.sql`.

## 14 November 2026 — Teacher course assignment

- Added an administrator course-assignment dialog for verified teachers.
- Added cloud-backed `teaching_assignments` inserts with the authenticated administrator as `created_by`.
- Teacher lesson authorization continues to require both approved verification and an active assignment.
- Admin regression tests pass after this change.

## 14 November 2026 — Q&A authorization and admin shortcuts

- Added direct Q&A and exam-management shortcuts to the administrator dashboard.
- Restricted qualified Q&A teacher selection to active, approved teachers.
- Prepared `20261114180000_qa_teacher_verification_enforcement.sql` to enforce the same rule in the database authorization function.
- Q&A and admin regression tests pass.

## 14 November 2026 — Q&A and exam cloud-safety hardening

- Added direct administrator Q&A and exam-management entry points.
- Q&A teacher discovery now requires an active account and approved teacher verification.
- Prepared `20261114180000_qa_teacher_verification_enforcement.sql` to enforce the same rule in PostgreSQL.
- Exam discovery, attempts, grading queues, and question-bank operations no longer fall back to local demo data after a configured Supabase failure.
- Cloud exam grading now fails closed until a cloud attempt is available, preventing accidental grading of a local demo record.

## 14 November 2026 — Android build compatibility

- Updated Android `compileSdk` to API 36 because the selected `file_picker` dependency requires it at compile time.
- Kept the app minimum SDK and target SDK unchanged.
- Verified that a debug APK is generated successfully at `build/app/outputs/flutter-apk/app-debug.apk`.

