# MAADDAA HARAASHII SHEEKH ADAM TUULA

## Master Project Documentation

**Document status:** Consolidated planning and audit baseline  
**Prepared:** 13 November 2026  
**Evidence rule:** Local source and migration findings are evidence of repository contents only. The live Supabase observations in this document are owner-supplied observations and are not proof that local migrations are deployed.

## 1. Executive summary

MAADDAA HARAASHII SHEEKH ADAM TUULA is a Flutter mobile learning application backed by Supabase Auth and PostgreSQL. Its purpose is to extend the institution's Islamic education process with multilingual lesson delivery, teacher support, examinations, progress tracking, notifications, and controlled subscription access.

The repository contains a substantial Flutter prototype and local SQL design, including authentication, course, lesson, payment, subscription, Q&A, notification, exam, community, and administrative modules. Some flows are backed by Supabase calls; several others intentionally contain in-memory or demo fallbacks. Those fallbacks are suitable only for controlled development and must not decide production authorization.

The highest-priority production risks are subscription/content fail-open behavior, incomplete lesson access classification, direct or externally hosted media URLs, incomplete teacher scope enforcement, uncertain live migration state, and the absence of a verified live schema/policy inventory. The database must remain authoritative for roles, lesson access, subscription approval, expiry, unlocks, and administrative actions.

## 2. Project identity and vision

- **Organization:** MAADDAA HARAASHII SHEEKH ADAM TUULA
- **Platform:** Flutter Android and iOS application
- **Backend:** Supabase Auth, PostgreSQL, RLS, database functions, and private media delivery to be verified/configured
- **Default language:** Afaan Oromoo
- **Planned languages:** Amharic, Arabic, English; Arabic requires RTL support
- **Design direction:** dark/emerald green, light green, white, restrained gold, simple accessible interactions
- **Educational purpose:** support Qur'ana, Safinaa, Mukhtasar, Shujaa, Hadisa, Aqidaa, and other institution-approved subjects

The organization and teaching-history descriptions are documented only as supplied requirements. No biography, date, quotation, or historical claim should be published without institutional confirmation.

## 3. Problem statement and learning context

The existing learning process distributes monthly written materials, allows independent study, gathers students for discussion after roughly three weeks, and conducts monthly examinations. The app should help students who cannot attend in person without weakening teacher, administrator, payment, privacy, or content controls.

Students may study one or two subjects in an academic year. The final academic-year, course, enrollment, subscription, and transfer rules require institutional confirmation before implementation.

## 4. Scope and status vocabulary

- **Verified local:** directly observed in the checked repository.
- **Owner-supplied live observation:** reported from a manual Supabase Dashboard inspection; not independently queried by this audit.
- **Proposed:** design recommendation, not deployed evidence.
- **Unknown / not verified:** evidence is unavailable or incomplete.
- **Unresolved:** a product or policy decision still needs an authorized decision.

No local migration is assumed to have been applied to production.

## 5. Users and permissions

### Student

Students may manage their own profile, view their own progress and payment history, submit questions and payment receipts, access public-free lessons without login, access authenticated-free lessons after login, and access subscription-required content only when the trusted backend authorizes it.

### Teacher

Teachers must be verified by an Admin and have an active teaching assignment. A teacher should receive only the content and workflows needed for that assignment. Teacher status must not itself grant unrestricted paid-content access.

### Admin

Admins manage users, verified teachers, courses, lessons, access levels, payments, subscriptions, announcements, reports, grace periods, and approved exceptions within their authorized scope. Sensitive actions must be auditable. The database role, not a client-supplied role or boolean, must authorize these actions.

These are intended boundaries. The current local implementation does not yet prove that all boundaries are enforced.

## 6. Functional requirements and module inventory

| Module | Current repository evidence | Status |
|---|---|---|
| Language selection/localization | `lib/core/localization/`, language provider, localization tests | Partially implemented; translation completeness requires review |
| Auth and profiles | `lib/features/auth/`, `lib/features/profile/`, Supabase Auth calls and profile models | Implemented in part; live configuration and full lifecycle are not verified |
| Locations | `kebeles`, `villages`, profile fields and location service | Local design/implementation present; live state unknown |
| Academic levels/courses/lessons | course models, providers, screens, `academic_service.dart` | Implemented with demo fallback and local schema; production authority incomplete |
| PDF/text/audio/video | lesson screens, player screens, download service | Prototype paths present; private storage and unified authorization are not verified |
| Free/paid authorization | secure RPC design exists locally, but no authoritative lesson access field exists locally | Security design incomplete |
| Q&A/community | `qa`, `community`, and `20261110_qa_module.sql` | Partially implemented; voice/storage and some moderation scope remain incomplete |
| Exams/results/progress | exam services/screens/models and tests | Mock/prototype flows present; official result authority requires confirmation |
| Payments/subscriptions | subscription services/screens/models and local migrations | Partially implemented; demo fail-open paths are a production blocker |
| Notifications/reminders | notification services/models and migration | Partially implemented; scheduling/provider details incomplete |
| Teacher management | UI concepts and staff permission service exist | Verification/assignment schema not found in local migrations |
| Administration/reporting | admin screens and local service abstractions | Partially implemented; audit and scope controls incomplete |
| About/logo/welcome/home | app screens/assets/theme | Present in part; institutional content requires confirmation |
| SMS | no verified provider integration | Planned and dependent on provider/cost decision |

## 7. Current application architecture

The Flutter project uses a feature-first structure under `lib/features/` and shared models, localization, theme, constants, and widgets under `lib/core/`. Provider is used for state management. `lib/main.dart` wires the application and providers. Supabase configuration is centralized in `lib/core/config/supabase_config.dart`.

The current architecture has three data modes in several services:

1. Supabase-backed production-shaped calls.
2. In-memory/demo data when Supabase is unavailable.
3. Local UI/cache behavior for offline presentation.

The final architecture must make these modes explicit. A demo or offline source must never be allowed to satisfy a production authorization decision.

### Proposed request flow

```mermaid
flowchart LR
  UI[Flutter screens] --> P[Provider/state]
  P --> R[Repository/service]
  R --> A[Supabase Auth session]
  R --> RPC[Security-definer authorization RPC]
  RPC --> DB[(PostgreSQL + RLS)]
  DB --> RPC
  RPC --> MEDIA[Private Storage / signed delivery]
  RPC --> R
  R --> P
  P --> UI
```

The UI may display a lock or loading/error state, but it must not decide whether protected content is authorized.

## 8. Current authentication and subscription flow

1. `lib/main.dart` initializes the app and providers.
2. `AuthProvider` observes/restores the Supabase session and calls `SupabaseAuthService.loadUser()`.
3. `loadUser()` loads the authenticated user's profile and maps the database role/profile into application state.
4. `AuthProvider` exposes subscription state and `updateSubscriptionStatus()` can currently mutate that state locally.
5. `SubscriptionProvider` calls `SubscriptionService.fetchStudentSubscription()` and related payment methods.
6. Course services/screens load course and lesson metadata.
7. `AcademicService.getSecureLessonContent()` is intended to obtain protected lesson content, with local demo logic when Supabase is unavailable.
8. Lesson details, players, PDF/text readers, and downloads consume lesson content or media paths.

### Exact current findings

- `lib/features/auth/providers/auth_provider.dart`: `logout()` calls `client.auth.signOut()` and clears local authenticated state on the normal path. Error-path behavior and complete state reset require regression testing.
- `lib/features/auth/services/supabase_auth_service.dart`: `loadUser(User authUser)` restores an Auth identity and loads its profile. Missing profile/configuration/backend failures are surfaced as failures rather than silently creating an authorized profile.
- `lib/features/subscriptions/services/subscription_service.dart`: `fetchStudentSubscription()` returns an in-memory/demo subscription when Supabase is unavailable and can synthesize an approved subscription with a future expiry. This is not safe for production authorization.
- The same service's `approvePayment()` has a local/demo branch that marks payment/subscription state approved without a trusted database transaction.
- `lib/features/auth/providers/auth_provider.dart`: `updateSubscriptionStatus()` can set an approved status and create a one-year expiry locally.
- `lib/features/courses/services/academic_service.dart`: `getSecureLessonContent()` accepts client booleans `isStudentSubscribed` and `isAdminOrTeacher`; its debug/demo branch can return protected demo content. The Supabase branch calls `get_lesson_secure_content()`.
- `lib/features/courses/presentation/monthly_curriculum_screen.dart`: lesson number 1 is treated as free. This is a client-side policy and is not an acceptable security boundary.
- `lib/features/courses/presentation/courses_list_screen.dart` and related lesson screens can navigate to lesson details before a complete server authorization decision is demonstrated.
- `lib/features/courses/services/download_service.dart` handles local downloads but does not itself establish server authorization or guarantee revocation of copied files.

## 9. Security and authorization baseline

### Required lesson access levels

The authoritative lesson classification must be a database value with three states:

1. `public_free`: accessible without login.
2. `authenticated_free`: accessible to an authenticated student without subscription.
3. `subscription_required`: requires an applicable active subscription, except for an approved, recorded online unlock or grace rule.

New lessons must default to `subscription_required`. Existing lessons remain paid until individually reviewed. Lesson number, course position, client booleans, demo state, and hidden UI controls must never determine access.

Only an authorized Admin may change the access level. The change must record lesson ID, old value, new value, actor, timestamp, and reason where required.

### Secure content function

`public.get_lesson_secure_content()` in `supabase/migrations/20261113_auth_and_content_security_hardening.sql` is the intended database gate. The deployed version is **not verified**. The final function must:

- resolve the caller from `auth.uid()`;
- load the lesson's authoritative access level and publication status;
- allow `public_free` without login;
- allow `authenticated_free` only to an authenticated eligible user;
- require a trusted, applicable approved and unexpired subscription for `subscription_required`;
- apply only database-recorded unlocks/grace periods;
- avoid exposing protected `content_text`, `storage_path`, or external media URLs before authorization;
- enforce teacher assignment and verification rather than a blanket teacher bypass;
- record a successful paid authorization/unlock only after server-side authorization;
- use a safe fixed `search_path` and restricted `EXECUTE` privileges.

The same policy must govern lesson detail, text, PDF, audio, video, streaming, download, archive, and any alternate endpoint. A public external URL cannot protect paid content.

### RLS and role boundary

Local migrations show `public.is_admin()` and profile-based role checks. Admin-only database functions must verify the authenticated database identity and role from PostgreSQL, not accept `p_admin_id`, role strings, or client booleans as proof. RLS must protect profiles, payments, subscriptions, progress, questions, audit records, and media metadata.

## 10. Subscription and payment rules

- Subscription status is authoritative only when read from the trusted database.
- Approved status must not be synthesized locally.
- Expiry dates must not be generated locally.
- Pending, approved, rejected, and expired states must remain distinguishable.
- A backend/configuration failure must fail closed for paid content.
- Payment approval must be an atomic, audited, admin-authorized database transaction.
- After approval, the client must re-fetch the authoritative subscription record before presenting paid content.
- Monthly, annual, and Admin-configured custom durations are requirements for the target system; the current local schema is primarily annual and must be redesigned before claiming support.
- Academic-year/course scope, overlapping subscriptions, transfers, and null-expiry semantics require explicit policy decisions.
- Previously unlocked online lessons may remain accessible after expiry only if the database records that unlock and the organization confirms revocation rules. Offline downloads require separate local validation and cannot guarantee revocation of copied files.

## 11. Proposed database design (all items in this section are PROPOSED)

The following is an architecture target, not a migration and not live evidence.

| Table | Purpose and important columns | Keys/constraints | RLS expectation |
|---|---|---|---|
| `profiles` | Auth-linked identity; `id`, `full_name`, `phone_number`, role, academic level, locations, timestamps | PK/FK to `auth.users`; unique phone; role allow-list | Student owns own profile; Admin reads/manages according to scope; role changes protected by trigger/function |
| `academic_years` | Named academic periods and active state | PK; unique name/code; valid dates | Public read only when published; Admin manage |
| `academic_levels` | Level metadata and active state | PK; controlled lifecycle | Published read; Admin manage |
| `courses` | Subject/course, academic year/level, instructor/ownership, publication state | PK/FKs; active/publication constraints | Published metadata read; content changes Admin/assigned staff |
| `lessons` | Lesson metadata, content type, publication state, `access_level` enum, course relation | PK/FK; access enum; default `subscription_required`; publication checks | Metadata may be limited; protected content only through secure function |
| `lesson_access_audit` | Every access-level change | PK; lesson FK; actor FK; old/new values; reason/time | Insert only through trusted function; Admin audit read |
| `subscriptions` | General subscription lifecycle: student, academic year/course scope, plan, status, start/end, approved actor | PK/FKs; status enum; date checks; no client approval | Student sees own; Admin manages through RPC |
| `subscription_plans` | Monthly/annual/custom duration and price configuration | PK; positive duration/price; active flag | Public read of active plan fields; Admin manage |
| `payments` | Receipt submissions and decisions | PK; student FK; payment method; status; reason; timestamps | Student own history; Admin review; no student approval update |
| `payment_submissions` | Immutable resubmission history | PK; payment parent; receipt reference; submitted time | Student own; Admin review |
| `lesson_unlocks` | Server-authorized online unlocks | PK; student/lesson/subscription FKs; authorized time; revoke state | Student own online result; insert through secure RPC |
| `subscription_grants` | Admin-approved grace/exception records | PK; student/scope/admin FKs; start/end; reason | Admin RPC only; student may read applicable own grant |
| `teacher_verifications` | Admin verification lifecycle | PK; teacher/admin FKs; status; decision reason/time | Teacher own status; Admin manage |
| `teaching_assignments` | Teacher-to-course/lesson scope | PK; teacher/course/lesson FKs; active interval | Assigned teacher only; Admin manage |
| `student_lesson_progress` | Completion/bookmark/progress | PK or unique student+lesson; timestamps | Student owns own; server-authorized lesson relation |
| `audit_events` | Immutable sensitive-action audit trail | PK; actor/action/entity/time; structured metadata | No client writes; Admin/auditor read |
| `notifications` / `reminder_schedules` | Targeted messages and configurable reminders | PK/FKs; schedule validation | Recipient read; Admin/service write |
| private Storage objects | PDFs/audio/video/receipts | Paths scoped by entity; no public bucket for protected media | Storage policies tied to secure authorization/signed delivery |

### Proposed ER diagram

```mermaid
erDiagram
  AUTH_USERS ||--|| PROFILES : owns
  PROFILES ||--o{ SUBSCRIPTIONS : has
  ACADEMIC_YEARS ||--o{ COURSES : contains
  COURSES ||--o{ LESSONS : contains
  LESSONS ||--o{ LESSON_UNLOCKS : unlocks
  PROFILES ||--o{ LESSON_UNLOCKS : receives
  SUBSCRIPTIONS ||--o{ LESSON_UNLOCKS : authorizes
  SUBSCRIPTION_PLANS ||--o{ SUBSCRIPTIONS : configures
  PROFILES ||--o{ PAYMENTS : submits
  PAYMENTS ||--o{ PAYMENT_SUBMISSIONS : has
  PROFILES ||--o{ TEACHING_ASSIGNMENTS : teacher
  COURSES ||--o{ TEACHING_ASSIGNMENTS : scope
  LESSONS ||--o{ TEACHING_ASSIGNMENTS : optional_scope
  PROFILES ||--o{ AUDIT_EVENTS : acts
  LESSONS ||--o{ LESSON_ACCESS_AUDIT : changes
```

## 12. Storage and media delivery

Protected PDFs, audio, and video must reside in private Storage or an equivalent controlled delivery service. The app should request a short-lived, authorization-checked delivery result only after the secure database function authorizes the lesson. Storage object paths must not be treated as secrets, and direct external URLs must not be used for paid media.

The local migrations inspected do not establish a complete `storage.objects` policy or bucket inventory. Live buckets and policies are **NOT VERIFIED**.

## 13. Notifications and reminders

Notifications should support lesson announcements, question answers, payment decisions, subscription reminders, examinations, and relevant student groups. Admin-configured schedules such as 7, 3, or 1 days before expiry are examples, not fixed values. SMS depends on provider, cost, consent, and regional delivery decisions.

## 14. Localization and accessibility

The app should retain Afaan Oromoo as the default, support Amharic/Arabic/English, implement Arabic RTL, avoid hard-coded authorization messages, and provide localized pending/denied/unavailable states. Buttons, locks, errors, payment status, and offline behavior should be understandable to users with limited digital literacy. Accessibility review must include contrast, text scaling, focus order, touch targets, audio alternatives, and network failure messaging.

## 15. Live Supabase observations supplied by the owner

The owner reported a manual inspection of project `APP` in organization `maaddaa_haraashii`, reference `homfmlpcdakupdolncpm`, URL `https://homfmlpcdakupdolncpm.supabase.co`, with environment displayed as `PRODUCTION`. This identity is consistent with the project description, but ownership and intended deployment remain dependent on the project owner.

Reported public tables: `academic_levels`, `kebeles`, `profiles`, and `villages`. `academic_levels` displayed zero rows.

Reported `profiles` definition includes Auth-linked UUID primary key, required full name and unique phone number, optional academic/location foreign keys, role default `student`, and timestamps. Role values were reported as `student`, `teacher`, and `admin`. Reported triggers include `prevent_profile_role_escalation()` and `handle_updated_at()`.

Reported RLS policies:

- SELECT: “Users can view own profile or admin views all”; own row or `is_admin()`.
- INSERT: “Users insert own profile as student”; own Auth ID and `role = 'student'`.
- UPDATE: “Users update own profile without role elevation”; the complete `WITH CHECK` expression was not supplied.

The dashboard reportedly displayed “API DISABLED” for `profiles`; cause and intended configuration are **NOT VERIFIED**. No setting was changed.

## 16. Local migrations and exact security findings

Inspected local files:

- `supabase/migrations/20261105_auth_and_locations_schema.sql`
- `supabase/migrations/20261105_academic_and_learning_materials.sql`
- `supabase/migrations/20261105_notifications_and_announcements.sql`
- `supabase/migrations/20261105_payment_and_subscriptions.sql`
- `supabase/migrations/20261110_qa_module.sql`
- `supabase/migrations/20261113_auth_and_content_security_hardening.sql`
- `supabase/migrations/20261114_payment_schema_hardening.sql`

Findings:

1. `lessons` has publication/content fields but no authoritative three-level access classification.
2. `get_lesson_secure_content()` requires an annual subscription for students and has a broad teacher/admin bypass; teacher assignment scope is not represented in the inspected local schema.
3. `has_active_annual_subscription()` treats an approved subscription with a null expiry as active. The intended null-expiry policy is unresolved.
4. `annual_subscriptions` definitions and related policy names are duplicated or hardened across migrations and need a deployment-order/schema review.
5. The 20261114 filename is future-dated relative to earlier audit work; presence in the repository does not prove deployment.
6. Hardened functions set an explicit search path locally, but live function definitions and execute grants are unknown.
7. The local payment approval/rejection functions include database-side admin checks and row-locking improvements, but live definitions/grants are unknown.
8. Storage bucket and `storage.objects` policy coverage was not found in the inspected local migrations.
9. The Flutter `AuditLogService` is in-memory/demo-only; no authoritative audit table was found in the inspected migrations.

## 17. Confirmed risks versus unresolved risks

### Confirmed from local source

- Production-shaped subscription reads can fall back to synthetic/demo approved state.
- Payment approval has a local/demo branch that can create approved state.
- `AuthProvider.updateSubscriptionStatus()` can locally create approved status and expiry.
- Lesson number 1 is used as a free-content assumption in a screen.
- Secure lesson service accepts client authorization booleans and has a demo protected-content path.
- Direct external media URLs exist in demo lesson data.
- Download handling is not a complete authorization/revocation boundary.
- Local lesson schema lacks the required access-level authority.

### Potential or not verified

- Whether the live database contains different lesson, subscription, storage, or function definitions.
- Whether live RLS blocks all unauthorized profile/payment/subscription access.
- Whether live SECURITY DEFINER functions have safe search paths and restricted execute grants.
- Whether live Storage is private and authorization-coupled.
- Whether profile UPDATE `WITH CHECK` prevents every role escalation path.
- Whether authentication, phone recovery, registration cleanup, and session restoration work against the deployed Supabase project.
- Whether `academic_levels` is intentionally empty or indicates incomplete deployment.

## 18. Master correction plan

### Priority 0 — Evidence and release stop

1. Obtain an authorized, read-only live schema/RLS/function/storage inventory.
2. Record migration history and reconcile duplicate/overlapping local migrations.
3. Do not release paid content while any client fallback can grant approval or protected content.
4. Confirm the intended production project and environment with the owner.

### Priority 1 — Authorization foundation

1. Design and review the three-level lesson access model.
2. Define academic-year/course subscription scope, status transitions, expiry semantics, unlock/grace policy, teacher assignments, and admin scope.
3. Implement database authorization functions, RLS, audit records, safe search paths, and least-privilege execute grants in a reviewed migration phase.
4. Make secure content and media delivery database-authorized for every format.

### Priority 2 — Flutter integration

1. Remove production fail-open subscription/content fallbacks.
2. Represent loading, unavailable/error, pending, rejected, expired, approved, and locked states without converting failures into approval.
3. Re-fetch authoritative state after payment approval.
4. Route every lesson/player/download path through one authorization result.
5. Keep genuinely free content accessible according to the server-returned access level.
6. Gate demo data behind an unmistakable development-only build/configuration boundary and ensure it cannot run as production authorization.

### Priority 3 — Operational completeness

1. Configure private media storage and signed/authorized delivery.
2. Add immutable audit reporting and monitoring.
3. Complete teacher verification/assignment, payment resubmission, reminders, notification provider, and reporting workflows.
4. Validate multilingual/accessibility behavior and limited-connectivity UX.

## 19. Phased roadmap and acceptance criteria

### Phase 0 — Verification

**Deliverable:** live inventory and migration reconciliation.  
**Acceptance:** every production table, policy, function, grant, bucket, and relevant trigger has a recorded source and status; no secret keys are exposed.

### Phase 1 — Approved policy and schema design

**Deliverable:** organization-approved access, subscription, payment, teacher, unlock, audit, and offline policies.  
**Acceptance:** unresolved decisions are signed off; proposed tables and constraints map to each requirement.

### Phase 2 — Database security implementation

**Deliverable:** reviewed migrations, RLS, RPCs, triggers, audit trail, and private media policy.  
**Acceptance:** anonymous/authenticated/student/teacher/admin negative tests pass; unauthorized direct table, RPC, and Storage access fails.

### Phase 3 — Flutter authorization integration

**Deliverable:** one fail-closed authorization path used by all content surfaces.  
**Acceptance:** backend failure denies paid content, free access follows authoritative level, and no local status/expiry can unlock paid content.

### Phase 4 — Payments, subscriptions, and operations

**Deliverable:** payment submission/resubmission, admin review, authoritative refresh, reminders, audit, reports.  
**Acceptance:** approval/rejection/expiry/overlap/transfer cases are atomic, visible, and auditable.

### Phase 5 — QA and release

**Deliverable:** security, integration, offline, accessibility, localization, performance, and deployment evidence.  
**Acceptance:** all release-blocking tests pass in a production-like environment with separate test data and verified rollback/monitoring procedures.

## 20. Regression and security tests

Required tests include:

- Supabase unavailable at startup: no paid authorization; authenticated state is not fabricated.
- Subscription fetch timeout/error/malformed response: paid content remains locked and an unavailable state is shown.
- Pending payment: paid content remains locked.
- Rejected payment: paid content remains locked and the rejection reason is appropriately visible.
- Expired subscription: new paid lessons are denied.
- Approved, unexpired, correctly scoped subscription: paid content is returned only after server authorization.
- Approved subscription for another academic year/course: access is denied.
- Previously recorded online unlock after expiry: behavior matches the approved revocation policy.
- Anonymous `public_free`: accessible.
- Anonymous `authenticated_free`: denied.
- Authenticated student `authenticated_free`: accessible even when subscription verification is unavailable, provided the access level was authoritatively verified.
- Authenticated student `subscription_required` with backend unavailable: denied.
- No client lesson number, boolean, role string, demo flag, or modified local model can unlock paid content.
- Lesson detail, text, PDF, audio, video, stream, archive, and download all return the same authorization result.
- Payment approval is followed by a fresh authoritative subscription fetch.
- Non-admin cannot change lesson access level, approve payments, change roles, or read another student's payment/subscription data.
- Unverified teacher, or verified teacher without assignment, cannot use a blanket paid-content bypass.
- SECURITY DEFINER functions reject unsafe caller paths, use fixed search paths, and are not executable by unintended roles.
- Profile role escalation and RLS `WITH CHECK` paths are tested directly against the live-like database.
- Demo configuration is impossible in production builds and demo media cannot be used as production authorization.
- Logout revokes/clears local session state and subsequent protected requests do not use stale authorization.
- Registration failure cleanup, session restoration, phone login/recovery, and configuration failure are tested.
- Arabic RTL, localized errors, loading/unavailable states, offline transitions, and accessibility semantics are tested.

## 21. Confirmed decisions and decisions requiring confirmation

### Confirmed by the supplied requirements

- Three lesson access levels; new lessons default to subscription-required.
- Existing lessons remain paid until individually reviewed.
- Only Admin changes lesson access level, with an audit trail.
- Subscription status is database-authoritative; no local approval or local expiry.
- Paid content fails closed when backend verification is unavailable.
- Public-free and authenticated-free content should remain available under their respective rules.
- Payment is manually reviewed initially; rejected payments may be corrected through new submissions.
- Students may subscribe at any time; transfer and overlap decisions are case by case and audited.
- Paid downloads require active authorization; copied files cannot be guaranteed to be revoked.

### Still requiring owner/organization confirmation

- Whether `NULL` expiry on an approved subscription is ever valid.
- Whether an Admin may revoke a previously unlocked online lesson.
- Exact academic-year/course scope and transfer rules.
- Whether teacher assignment is course-level, lesson-level, or both.
- Which existing lessons are `public_free`, `authenticated_free`, or `subscription_required`.
- Final subscription prices, currencies, payment methods, and custom-duration rules.
- Production Storage provider/buckets, retention, signed URL lifetime, and download policy.
- Official examination/result authority and publication rules.
- SMS provider, cost, consent, and fallback strategy.
- Final biographies, organizational wording, logo assets, and public About Us content.
- Intended meaning and remediation of the dashboard's “API DISABLED” display.

## 22. Files inspected and documentation inventory

### Local source and tests

The inspection covered `lib/main.dart`, Supabase configuration, authentication services/providers/screens, profile and subscription models/providers/services/screens, course/lesson models/providers/services/screens, media players/readers/downloads, admin/payment screens, notification/Q&A/exam/community modules, localization/theme/core widgets, and the relevant `test/` suites.

### Local SQL

The seven migrations listed in Section 16 were inspected as repository files only. No SQL was executed and no migration was applied.

### Existing documentation

The `docs/` directory contains the extracted planning content for the existing technical specification, architecture/database design, UI/UX specification, API/business logic, QA plan, operations plan, roadmap/budget framework, and requirements traceability/checklist documents, plus their DOCX originals. Those documents remain historical/proposed inputs; this file is the consolidated source of truth for future review.

## 23. Recommended next phase

The next phase is a read-only, authorized live Supabase verification and migration reconciliation. After that evidence is recorded and the unresolved policy decisions are approved, the first implementation step should be a reviewed database authorization design for lesson access levels and subscription scope. No Flutter authorization change should be treated as complete until the database and Storage boundaries are confirmed.

This document does not authorize production execution of any correction plan item.

## 24. Development baseline update — 13 November 2026

Local security-hardening work completed in this session:

- Removed the local approved-subscription fallback from `SubscriptionService.approvePayment()`.
- Made `fetchStudentSubscription()` return unknown/unavailable when the backend cannot be queried.
- Made `AnnualSubscriptionModel.isApproved` require a non-null, future expiry date.
- Removed `AuthProvider.updateSubscriptionStatus()` and its payment-screen callers so payment submission cannot fabricate local subscription state or expiry.
- Made secure lesson fetching fail closed when Supabase is unavailable and removed the local demo protected-content return path.
- Removed the client-side preauthorization gate from the Supabase lesson path; the database RPC remains the intended authority.
- Added `LessonAccessLevel` to the Flutter lesson model and removed the hard-coded lesson-number-one free rule from the monthly curriculum UI.
- Prepared the local-only `supabase/migrations/20261115_lesson_access_authorization.sql` migration with authoritative lesson access levels, access-change auditing, teacher verification/assignment scope, and an updated secure lesson RPC.
- Aligned the primary brand color and project-support test labels with the current product requirements/UI.

Verification:

- Focused academic and payment security tests: passed.
- Focused project-support and dashboard tests: passed.
- Full `flutter analyze`: no compile errors, but existing warnings/info remain; the analyzer reported 259 issues, primarily deprecations and style/lifecycle warnings.
- Full `flutter test`: passed, 130 tests.
- `flutter build apk --debug`: passed; output at `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter analyze`: no compile errors; existing warnings/info remain, including duplicate localization keys, deprecations, unused code, and lifecycle/style warnings.
- SQL migration validation was not executable locally because `psql`, Supabase CLI, and Docker are unavailable. The migration has not been run against any database.

No production Supabase change was made. No SQL was executed or applied.

## 25. Registration and administration implementation update — 13 November 2026

The next local implementation dependency is now prepared in code, while production remains unchanged:

- Added `AcademicYearModel` and connected student profiles to `academic_year_id`.
- Student registration now loads academic levels, active academic years, Kebeles, and dependent Villages from the backend; selected records are revalidated before Auth signup.
- Production builds do not use location or academic-year fallback data. Debug-only fallback data is explicitly labeled and cannot complete registration without Supabase.
- Added duplicate-submit protection and removed the misleading “ready to link Supabase” registration message.
- Added `RegistrationAdminService` and `RegistrationAdministrationScreen` for backend-backed Kebele, Village, Academic Year, and Student administration. Database RLS remains the authority for admin access.
- Prepared local-only `supabase/migrations/20261116_registration_academic_years.sql`. It adds `academic_years`, the profile academic-year relationship, server-side validation of registration links, student-only profile creation, and update protections against student role/location/academic-record elevation.
- Added a secure lesson-payload loading gate to `LessonDetailsScreen`; resource cards are not rendered until the database RPC succeeds, and `DownloadService` rejects downloads without that authorization result.

Verification after this update:

- Full Flutter test suite passed: 132 tests after the lesson authorization gate and targeted coverage additions.
- No SQL was executed, no migration was applied, and no production Supabase setting or data was changed.
- PostgreSQL/Supabase integration, live RLS, trigger behavior, and deployment compatibility remain unverified until an isolated database environment or authorized read-only production inventory is available.

The first implementation step for the next phase is to validate the two prepared migrations in an isolated PostgreSQL/Supabase environment, then reconcile their assumptions with the live schema before any production proposal.

## 26. Authorized cloud schema verification — 13 November 2026

Read-only verification was performed against the linked hosted Supabase project `homfmlpcdakupdolncpm` through the owner's Supabase SQL Editor. Confirmed public tables are currently limited to `academic_levels`, `kebeles`, `villages`, and `profiles`. The cloud schema does not currently contain `academic_years`, `courses`, `lessons`, `annual_subscriptions`, or the payment tables required by the Flutter application. `profiles` also lacks `academic_year_id`.

Confirmed live policies allow authenticated students to update their own profile whenever `id = auth.uid()`; the `WITH CHECK` clause does not preserve academic level, Kebele, or Village values. The live profile trigger `prevent_profile_role_escalation()` protects role changes, but no live trigger was observed for registration-link integrity or academic-year validation. Timestamp triggers exist for profiles, Kebeles, and Villages.

The linked project has no `supabase_migrations.schema_migrations` relation, so the hosted database was not established through tracked Supabase CLI migrations. Local migration files also contain four separate `20261105` versions, which cannot be safely pushed as-is. No migration repair, SQL write, database migration, or production setting change has been performed.

The next production proposal must therefore be an additive, cloud-baseline rollout: first registration/profile integrity, then curriculum and lesson authorization, then payment/subscription schema, followed by Storage/RLS verification. Each step requires an exact reviewed change set and rollback plan.

Registration foundation deployment status:

- The reviewed registration-security migration was applied to hosted project `homfmlpcdakupdolncpm` through the Supabase SQL Editor.
- Read-only verification confirmed `academic_years` and `profiles.academic_year_id` exist.
- Policy verification confirmed public reads only active academic years, administrators manage academic years, and student profile updates preserve role, academic level, academic year, Kebele, and Village values.
- Trigger verification confirmed `validate_student_registration_links` runs on profile INSERT and UPDATE, alongside existing role-protection and timestamp triggers.
- The migration did not create courses, lessons, payments, subscriptions, or Storage policies; those remain separate pending rollout items.


---

## Course & Lesson Management Implementation Update (2026-11-29)

| Requirement / Feature | Implementation Status | Files Changed | Tests Executed | Test Outcome | Remaining Blocker | Production Verification |
|---|---|---|---|---|---|---|
| Admin Course CRUD (create, edit, archive/restore, delete, cover URL, level/year assignment) | Complete (Local) | `academic_service.dart`, `courses_provider.dart`, `admin_content_management_screen.dart` | `course_and_lesson_management_test.dart` | Passed (5/5) | Remote Supabase verification pending | Unverified in production |
| Persistent Course Ordering & Move Between Levels | Complete (Local) | `academic_service.dart`, `courses_provider.dart`, `course_model.dart`, `admin_content_management_screen.dart` | `course_and_lesson_management_test.dart` | Passed (5/5) | Remote Supabase verification pending | Unverified in production |
| Admin Lesson CRUD, Move Course, Media Replace/Remove & 50MB Validation | Complete (Local) | `academic_service.dart`, `courses_provider.dart`, `lesson_media_upload_rules.dart`, `admin_content_management_screen.dart` | `course_and_lesson_management_test.dart` | Passed (5/5) | Remote Supabase `lesson-media` upload pending | Unverified in production |
| Persistent Lesson Ordering & Bulk Publish/Archive | Complete (Local) | `academic_service.dart`, `courses_provider.dart`, `course_model.dart`, `admin_content_management_screen.dart` | `course_and_lesson_management_test.dart` | Passed (5/5) | Remote Supabase verification pending | Unverified in production |
| Course & Lesson Search, Filters, Student Preview & Role Guard | Complete (Local) | `admin_content_management_screen.dart` | `course_and_lesson_management_test.dart`, `admin_route_guard_test.dart` | Passed | None locally | Unverified in production |
| Student Ordering Integration & Access Control | Complete (Local) | `courses_provider.dart`, `course_model.dart`, `academic_service.dart` | `academic_and_learning_materials_test.dart`, `lesson_authorization_migration_contract_test.dart` | Passed (16/16) | Remote Supabase RPC/RLS verification pending | Unverified in production |

---

## Announcements & Notifications Implementation Update (2026-11-29)

| Requirement / Feature | Implementation Status | Files Changed | Tests Executed | Test Outcome | Remaining Blocker | Production Verification |
|---|---|---|---|---|---|---|
| Admin Announcements CRUD (create, edit, publish/unpublish, archive/restore, delete with confirmation) | Complete (Local) | `announcements_service.dart`, `admin_announcements_screen.dart` | `notifications_and_announcements_test.dart`, `announcement_targeting_model_test.dart` | Passed (15/15) | Remote Supabase RPC/RLS verification pending | Unverified in production |
| Admin Announcements Search, Audience Filter, Student Preview & Read/Ack Stats | Complete (Local) | `admin_announcements_screen.dart` | `notifications_and_announcements_test.dart` | Passed (15/15) | Remote Supabase verification pending | Unverified in production |
| Student Announcements (`BeeksisaScreen`), Course Targeting & Read/Acknowledge Flow | Complete (Local) | `announcements_service.dart`, `beeksisa_screen.dart` | `notifications_and_announcements_test.dart` | Passed (15/15) | Remote Supabase RLS verification pending | Unverified in production |
| Notification Center Search, Preferences Persistence, Deep Links & Duplicate Guard | Complete (Local) | `notifications_service.dart`, `notifications_provider.dart`, `notification_center_screen.dart` | `notifications_and_announcements_test.dart` | Passed (15/15) | Remote Supabase `notifications` & `notification_preferences` pending | Unverified in production |
| Push Token & SMS Delivery Boundaries | Isolated / Safe | `push_notification_service.dart` | `notifications_and_announcements_test.dart` | Passed | External FCM/SMS provider credentials & remote migration | Blocked on production credentials |

---

## Topic 16 Cloud Database & Storage Verification Update (2026-11-29)

- **Applied in Hosted Supabase (`homfmlpcdakupdolncpm`) via SQL Editor (in order):**
  1. `20261127090000_student_gender_and_admin_registration.sql`
  2. `20261127214500_announcement_recipient_targeting.sql`
  3. `20261127223000_student_lesson_academic_year_authorization.sql` (including `student_lesson_entitlements` with `1: revoke, 2: revoke` triggers on academic level/year change and lesson archive/unpublish, plus `can_access_lesson_media`)
  4. `20261129_payment_production_hardening.sql`
  5. `20261129120000_active_admin_and_security_reconciliation.sql`
- **Verified Live (Read-Only Post-Migration Audit):**
  - `profiles_has_gender = true`, `lessons_has_academic_year = true`.
  - `payment-receipts` bucket exists and is private (`public: false`).
  - `authenticated` has no direct `SELECT` grant on `lessons.content_text`, `lessons.storage_path`, or `lessons.external_url`.
  - `storage.objects` policies verified: `Students upload own payment receipts` (`authenticated`, `INSERT`), `Students and admins view payment receipts` (`authenticated`, `SELECT`), `Authorized users read lesson media` (`public`, `SELECT` via `can_access_lesson_media(name)` -> `get_lesson_secure_content()`), `Admins manage lesson media` (`authenticated`, `ALL` via active `is_admin()`).
- **Remaining Follow-Ups:**
  - Reconcile `supabase_migrations.schema_migrations` if switching back to `supabase db push`.
  - Phone smoke testing against live backend & external FCM/SMS credentials.

---

## Master Completion & Modernization Update (2026-11-30)

- **Backup created:** `docs/MAADDAA_HARAASHII_MASTER_PROJECT_DOCUMENTATION.backup-20261130-1653EAT.md`

| Module / Requirement | Status | Files Modified / Created | Tests Executed | Outcome | Remaining Blockers |
|---|---|---|---|---|---|
| Announcements (Student `BeeksisaScreen`, search, filters, unread/important badges, attachments, course link, full 4-language localization) | Complete (Local) | `announcement_model.dart`, `announcements_service.dart`, `beeksisa_screen.dart`, `app_localizations.dart` | `master_completion_rtl_and_modules_test.dart`, `notifications_and_announcements_test.dart` | Passed | Remote schema columns for optional `priority`/`attachment_url`/`related_course_id` if added to production |
| Notifications (Realtime duplicate prevention, offline `SharedPreferences` fallback cache, dark mode & RTL modal) | Complete (Local) | `notifications_provider.dart`, `notifications_service.dart`, `notification_center_screen.dart`, `notification_bell_icon.dart` | `notifications_and_announcements_test.dart`, `master_completion_rtl_and_modules_test.dart` | Passed | External FCM/SMS provider credentials & live push verification |
| Q&A (Student pending-question edit, localized Admin stats, RTL `Directionality` on detail view) | Complete (Local) | `qa_service.dart`, `qa_provider.dart`, `qa_question_detail_screen.dart`, `qa_admin_dashboard_screen.dart`, `app_localizations.dart` | `qa_module_test.dart`, `master_completion_rtl_and_modules_test.dart` | Passed | Live multi-user Q&A smoke test on device |
| Arabic RTL & Multilingual Support (Removed hardcoded Oromo/English strings, `PositionedDirectional`, `AlignmentDirectional`, Arabic line height) | Complete (Local) | `beeksisa_screen.dart`, `notification_bell_icon.dart`, `home_dashboard_screen.dart`, `qa_question_detail_screen.dart`, `app_localizations.dart` | `master_completion_rtl_and_modules_test.dart`, `multilingual_localization_test.dart` | Passed | Live phone RTL visual check |
| 2030 UI/UX & Student Engagement (Continue Learning card backed by real progress, modernized headers & cards) | Complete (Local) | `home_dashboard_screen.dart`, `beeksisa_screen.dart`, `app_localizations.dart` | `student_home_dashboard_redesign_test.dart`, `flutter test --no-pub` (179/179) | Passed | Live device smoke test |
| Production Operations & WP-11 | Open / Blocked | No remote SQL, migrations, broadcasts, or deployments executed | N/A | Preserved | Requires explicit owner approval and WP-11 production evidence |
