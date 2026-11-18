# Final Stage 1 — Consolidated Master Correction Plan

## A. Executive summary

This plan consolidates Batches A–G for the MAADDAA HARAASHII Flutter + Supabase application.

The audits identify a strong security direction, but implementation and production readiness are not yet established.

The highest-risk areas are:

1. Untrusted offline paid-content access.
2. Inconsistent demo and fallback behavior.
3. Direct lesson-table metadata access.
4. Lack of complete shared authorization between lessons and Storage media.
5. Incomplete account-status enforcement.
6. Unverified registration/Auth profile creation behavior.
7. Unreliable migration history.
8. Missing decisions about offline entitlement and initial account status.
9. Incomplete Arabic RTL and localization coverage.

No correction should be implemented until the production schema, migration history, function definitions, grants, Storage linkage, and product decisions are reconciled.

Current readiness:

| Readiness area                   | Status                        |
| -------------------------------- | ----------------------------- |
| Audit review                     | Substantially completed       |
| Architecture design              | Mostly defined                |
| Production evidence              | Incomplete                    |
| Migration readiness              | Not ready                     |
| Flutter implementation readiness | Blocked by database contracts |
| Deployment readiness             | Not ready                     |
| Security fixed                   | No                            |

---

# B. Scope and source reports used

The consolidated plan uses the findings retained from:

- Batch A — Final Evidence Reconciliation.
- Batch B — Safe Lesson Metadata and Protected-Column Design.
- Batch C — Shared Lesson and Storage Authorization.
- Batch D — Account Status and Administrative Profile Protection.
- Batch E — Registration Validation and Account Creation Security.
- Batch F — Storage, Offline Access, and Trusted Lesson Entitlement.
- Batch G — Flutter Integration, Localization, and Demo Fallback Removal.

The full text of some earlier reports is not available as a separate local report file in the current workspace. Their findings are therefore treated as previously reported evidence, not as newly reverified production facts. Any such item is marked accordingly.

Evidence labels used:

- **CONFIRMED PRODUCTION FACT**
- **CONFIRMED LOCAL CODE OR MIGRATION**
- **PARTIALLY VERIFIED**
- **NOT VERIFIED**
- **RECOMMENDED TARGET DESIGN**
- **PRODUCT-OWNER DECISION REQUIRED**

---

# C. Authoritative findings register

All implementation status values are currently **NOT STARTED**.

## C.1 Database, migration, and authorization findings

| ID     | Batch | Severity | Finding and affected objects                                                                           | Evidence status                                     | Target correction                                                                                                                 |
| ------ | ----- | -------- | ------------------------------------------------------------------------------------------------------ | --------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| DB-001 | A     | Critical | Production migration history does not reliably match local migrations.                                 | CONFIRMED production observation                    | Create a read-only reconciliation manifest before preparing migrations.                                                           |
| DB-002 | A     | Critical | Four duplicate local migration versions beginning `20261105` create ordering and history ambiguity.    | CONFIRMED local evidence                            | Rename/resequence only after approval and after production history is independently reconciled.                                   |
| DB-003 | A     | High     | Migration versions from `20261110` through `20261116` have unmatched or uncertain production status.   | PARTIALLY VERIFIED                                  | Do not infer deployment from filenames. Produce an object-by-object comparison.                                                   |
| DB-004 | B     | High     | Direct `lessons` SELECT access may expose protected columns.                                           | PARTIALLY VERIFIED production evidence              | Introduce a safe metadata view or RPC and restrict protected-column access.                                                       |
| DB-005 | B     | High     | Lesson listing is not yet guaranteed to exclude `content_text`, `storage_path`, and unrestricted URLs. | CONFIRMED local code / production status incomplete | Enforce a metadata-only interface.                                                                                                |
| DB-006 | B     | High     | Lesson metadata lacks enforced pagination.                                                             | CONFIRMED local code                                | Default page size 20; maximum 30; stable ordering.                                                                                |
| DB-007 | B/C   | Critical | Protected lesson content must be RPC-only, but direct metadata queries remain in Flutter. The lesson-listing query is `academic_service.dart:547–556`; the single-lesson metadata lookup at `:611–618` also precedes the secure-content RPC and must not be confused with the RPC itself. | CONFIRMED local code | Use safe metadata interface before calling protected-content RPC. |
| DB-008 | C     | Critical | `get_lesson_secure_content()` does not have confirmed enforcement for every approved rule.             | PARTIALLY VERIFIED production evidence              | Enforce account status, free/paid access, teacher assignment, active admin status, expiry, and entitlement rules in the database. |
| DB-009 | C     | Critical | `can_access_lesson_media()` does not fully mirror lesson-content authorization.                        | CONFIRMED production evidence from prior audit      | Replace with shared authorization logic.                                                                                          |
| DB-010 | C     | High     | Storage object-to-lesson linkage is not fully verified.                                                | NOT VERIFIED                                        | Require exact validated object paths tied to lesson UUIDs.                                                                        |
| DB-011 | C     | High     | Signed URL creation and expiry are not verified.                                                       | NOT VERIFIED                                        | Use short-lived server-created media access.                                                                                      |
| DB-012 | D     | Critical | `is_admin()` checks role but active account status is not confirmed.                                   | PARTIALLY VERIFIED production evidence              | Require `role = admin` and active account status for every administrative operation.                                              |
| DB-013 | D     | Critical | Student and teacher account-status enforcement is not fully verified across all RPCs and policies.     | PARTIALLY VERIFIED                                  | Centralize active-account checks in authorization functions.                                                                      |
| DB-014 | D     | High     | Protected profile fields may be reachable through ordinary self-update paths.                          | PARTIALLY VERIFIED                                  | Separate ordinary profile fields from administrative fields and protect them with policies/triggers/RPCs.                         |
| DB-015 | D     | High     | Administrative profile audit history is incomplete or not fully verified.                              | NOT VERIFIED                                        | Add immutable audit records for role, status, teacher verification, and administrative changes.                                   |
| DB-016 | E     | Critical | Auth profile creation trigger/function is not verified in production.                                  | NOT VERIFIED                                        | Verify trusted Auth-to-profile creation path before changing registration.                                                        |
| DB-017 | E     | High     | Registration validation evidence differs between earlier and later reports.                            | PARTIALLY VERIFIED                                  | Reconcile the actual production trigger and function definitions.                                                                 |
| DB-018 | E     | High     | Initial student account status is undecided: `active` versus `pending`.                                | PRODUCT-OWNER DECISION REQUIRED                     | Decide before implementing registration and access rules.                                                                         |
| DB-019 | F     | Critical | Previous-open paid-lesson entitlement has no confirmed production implementation.                      | NOT VERIFIED                                        | Define and implement trusted entitlement storage and authorization.                                                               |
| DB-020 | F     | High     | Offline entitlement expiry behavior is not fully defined.                                              | PRODUCT-OWNER DECISION REQUIRED                     | Decide entitlement duration, expiry, revocation, and suspension behavior.                                                         |
| DB-021 | F     | High     | Storage policies may not fully enforce the same rules as lesson content.                               | PARTIALLY VERIFIED                                  | Use the same database authorization helper for lesson and media access.                                                           |
| DB-022 | A–F   | High     | Q&A, notifications, announcements, and teacher operations may use different authorization paths.       | PARTIALLY VERIFIED                                  | Inventory and standardize active-account and role checks across every module.                                                     |
| DB-023 | B     | High     | The local lesson access-level audit trigger reads `lesson_access_reason` from `current_setting('request.jwt.claims', true)` and no secure Flutter/admin RPC workflow is confirmed. | CONFIRMED local migration; production not verified | Replace claim-dependent changes with an active-admin RPC accepting explicit `p_reason`, deriving the actor from `auth.uid()`, validating the reason server-side, and writing immutable audit history. |
| DB-024 | B     | High     | Guest lesson metadata access across academic years is not established by the local cloud-core grants. | CONFIRMED local migration; production not verified | Provide controlled anonymous metadata access without protected content or private fields. |
| DB-025 | B/C   | High     | The distinction and authorization order for `public_free`, `authenticated_free`, and `subscription_required` must be enforced by the database. | CONFIRMED target requirement; production not verified | Check existence/publication first; allow public-free under policy; otherwise require authentication, account-status, eligibility, and the applicable authorization. |
| DB-026 | D     | High     | A suspended administrator must not reactivate their own account. | APPROVED target policy; production not verified | Require another authorized active administrator, server-side actor/target checks, reason, and audit history. |
| DB-027 | G     | Critical | Flutter directly writes lesson records and publication/storage fields instead of using the approved RPC-only administrator boundary. | CONFIRMED local code, `academic_service.dart:696–710, 733, 762–765`; production exploitability not verified | Deny ordinary users, allow only active authorized administrators through controlled RPCs, derive actor from authentication, and audit sensitive changes. |
| DB-028 | C/D   | High     | The relevant assignment table is `teaching_assignments`, not `teacher_assignments`. | CONFIRMED local migration and local code; production not verified | Preserve the correct name and verify production existence independently. |
| DB-029 | G     | Medium   | The admin overview directly selects `id, publication_status, access_level` from lessons. | CONFIRMED local code, `admin_overview_service.dart:15`; production grants/RLS not verified | Verify active-admin authorization, RLS, grants, scope, and protected-column exclusion; use a restricted RPC if direct access is unsafe. |
| DB-030 | A–F   | High     | Q&A question/answer ownership, assignment, teacher verification, subject permissions, history, and feedback are not verified in production. | CONFIRMED local migration; production not verified | Enforce ownership, active verified teacher/assignment rules, account-status rules for privileged writes, and audit/history boundaries. |
| DB-031 | C/F   | High     | Q&A attachment ownership and Storage authorization are not verified. | CONFIRMED local migration; production Storage not verified | Bind attachments to questions and authorized users, use private Storage, and prevent object substitution. |
| DB-032 | D/F   | High     | Q&A moderation and reporting authority, including any separate moderator role and reason requirements, are incomplete. | PARTIALLY VERIFIED; production not verified | Define approved moderator/admin authority and audit moderation actions without inventing a role. |
| DB-033 | A–F   | High     | Notification creation, recipient ownership, read-state updates, and system/admin creation paths are not fully verified. | PARTIALLY VERIFIED local code/migrations; production not verified | Use trusted server functions/triggers or authorized admin RPCs with server-validated recipients and restricted updates. |
| DB-034 | A–F   | High     | Announcement direct writes, broadcast interaction, audience targeting, duplicate delivery, and audit behavior are not fully verified. | PARTIALLY VERIFIED local code/migrations; production not verified | Require active-admin authorization, server-side audience validation, controlled publication, duplicate prevention, and audit history. |
| DB-035 | D/F   | High     | `teacher_permissions`, `qa_teacher_subject_permissions`, and `teaching_assignments` are distinct but their production separation and uses are not verified. | CONFIRMED local migration; production not verified | Do not substitute one table for another; verify each purpose and authorization dependency independently. |

---

## C.2 Flutter integration findings

| ID     | Batch | Severity | Finding and affected files                                                                                   | Evidence status                                                                            | Target correction                                                                    |
| ------ | ----- | -------- | ------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------ |
| FL-001 | G     | High     | `academic_service.dart` directly queries lessons: the listing query is at lines 547–556, while lines 611–618 are the single-lesson metadata lookup before the secure RPC. | CONFIRMED local code | Replace both direct metadata paths with the safe metadata interface. |
| FL-002 | G     | High     | `LessonModel` contains metadata, protected content, media paths, authorization, and download state together. | CONFIRMED local code, `lesson_model.dart:100–141, 321–427`                                 | Split metadata, authorized content, media, and offline models.                       |
| FL-003 | G     | Critical | Offline downloads are not bound to a user.                                                                   | CONFIRMED local code, `download_service.dart:109–140`                                      | Include user identity and entitlement binding.                                       |
| FL-004 | G     | Critical | Offline screens can reconstruct and open local paid content without fresh entitlement verification.          | CONFIRMED local code, `offline_downloads_screen.dart:371–418`                              | Enforce trusted offline entitlement and expiry.                                      |
| FL-005 | G     | High     | `authorizedByBackend` is only a client boolean.                                                              | CONFIRMED local code, `download_service.dart:190–201`                                      | Replace boolean-only authorization with trusted entitlement data.                    |
| FL-006 | G     | High     | Logout does not clear or invalidate protected downloads.                                                     | CONFIRMED local code                                                                       | Clear or cryptographically invalidate user-bound protected offline content.          |
| FL-007 | G     | High     | Demo lessons contain protected content and external media URLs.                                              | CONFIRMED local code, `academic_service.dart:52–131`                                       | Isolate fixtures from production-capable code paths.                                 |
| FL-008 | G     | High     | Academic-level fallback can return demo data after backend failure.                                          | CONFIRMED local code, `academic_service.dart:480–502`                                      | Return unavailable state instead of demo production fallback.                        |
| FL-009 | G     | High     | Profile service returns an active demo profile on failure.                                                   | CONFIRMED local code, `profile_service.dart:22–60`                                         | Remove authorization-relevant demo profile fallback.                                 |
| FL-010 | G     | High     | Local staff records can be used when cloud staff data is unavailable.                                        | CONFIRMED local code, `staff_permission_service.dart` and `admin_management_provider.dart` | Never treat local staff records as authoritative.                                    |
| FL-011 | G     | Medium   | Admin and lesson write paths can mutate local demo data when Supabase is unavailable.                        | CONFIRMED local code                                                                       | Show unavailable/error state; do not simulate success.                               |
| FL-012 | G     | High     | No global route guard verifies active status and trusted role.                                               | CONFIRMED local architecture                                                               | Add UI route guard while retaining database enforcement.                             |
| FL-013 | G     | High     | Arabic directionality is applied only to selected screens.                                                   | CONFIRMED local code                                                                       | Apply global RTL behavior for Arabic.                                                |
| FL-014 | G     | Medium   | Many visible strings and errors are hard-coded.                                                              | CONFIRMED local code                                                                       | Localize labels, validation, errors, and empty states.                               |
| FL-015 | G     | High     | Missing translations can expose keys or Oromo fallback text unexpectedly.                                    | CONFIRMED local code, `app_localizations.dart:2556–2565`                                   | Complete translation coverage and define safe fallback behavior.                     |
| FL-016 | E/G   | High     | Registration still contains direct fallback profile insertion and client-only validation.                    | CONFIRMED local code, `supabase_auth_service.dart:194–356`                                 | Use trusted Auth/profile creation and database validation.                           |
| FL-017 | D/G   | High     | Profile update methods may report success after failure.                                                     | CONFIRMED local code, `profile_service.dart:63–96`                                         | Return and display actual failures.                                                  |
| FL-018 | G     | Medium   | Payment receipt upload remains simulated.                                                                    | CONFIRMED local code, `payment_submission_screen.dart:69–80`                               | Implement real private Storage upload only after payment/storage design is approved. |
| FL-019 | C/G   | High     | Actual media plugin and signed-URL usage are not fully verified.                                             | NOT VERIFIED                                                                               | Complete media-path inspection before implementation.                                |
| FL-020 | G     | High     | Release-build exclusion of demo data is not directly verified.                                               | NOT VERIFIED                                                                               | Add release-build validation and automated checks.                                   |
| FL-021 | G     | Critical | Flutter directly performs administrator lesson creation, storage-path updates, and publication-status changes. | CONFIRMED local code, `academic_service.dart:696–710, 733, 762–765`; production exploitability not verified | Move all lesson administration to controlled server-side RPCs and retain separate production RLS/grant verification. |
| FL-022 | G     | Medium   | Religious/course content language handling is not fully enforced by the Flutter layer. | CONFIRMED local requirement; implementation not verified | Do not automatically translate; show requested-language content only when it exists, otherwise show an explicit unavailable state. |

---

# D. Final target architecture

## D.1 Database remains authoritative

The database must be the only authority for:

- authentication-linked identity;
- account status;
- role;
- teacher verification;
- teacher assignment;
- payment approval;
- subscription status;
- subscription expiry;
- lesson access level;
- free/paid lesson status;
- previous-open entitlement;
- Storage media authorization.

Flutter may display states, but must not create or promote them.

---

## D.2 Safe lesson metadata boundary

Recommended interface:

- a security-invoker metadata view, if production PostgreSQL and grants support it; or
- a metadata RPC if the view cannot safely interact with existing RLS and grants.

The interface must expose only approved metadata fields and must exclude:

- `content_text`;
- raw `storage_path`;
- unrestricted external media URLs;
- subscription data;
- authorization booleans;
- administrative fields.

Pagination:

- default: 20;
- maximum: 30;
- stable order by course, month, lesson, and ID.

---

## D.3 Protected content boundary

`get_lesson_secure_content(uuid)` must:

The authorization order must be explicit:

1. Confirm that the lesson exists and is published.
2. Determine its authoritative access level. If it is `public_free`, allow access under the approved public-free policy, including for guests and suspended users.
3. For every other access level, require authentication.
4. Validate account status before protected access.
5. Apply the appropriate academic eligibility, teacher verification and assignment, active-administrator, subscription, or previous-open entitlement checks.
6. Return protected fields only after authorization and record audit information where required.

The three access levels remain distinct:

- `public_free`: may be opened by guests and suspended users under the public-free policy.
- `authenticated_free`: requires an authenticated, active, eligible user.
- `subscription_required`: requires an active valid subscription for first access, or a server-recorded previous-open entitlement for the same lesson after expiry.

An active valid subscription authorizes a student's first opening of a paid lesson. A previous-open entitlement cannot authorize a different paid lesson or first-time access. Suspension or deactivation blocks authenticated protected access. The effect of an academic-level change or lesson archival on an existing entitlement remains a pending product decision.

---

## D.4 Shared Storage authorization

Lesson content and media must use one policy model.

The media path must be:

```
Flutter
  → safe lesson metadata
  → protected lesson-content authorization
  → short-lived media authorization
  → private Storage object
  → player/reader
```

Direct object-path guessing, substitution, public paid URLs, and permanent external paid URLs must be prohibited.

---

## D.5 Offline entitlement

Offline storage must be separate from ordinary metadata.

A trusted offline record must be:

- bound to the authenticated user;
- bound to a lesson;
- bound to a resource type;
- issued only after authorized online access;
- protected against account switching;
- subject to an approved expiry rule;
- invalidated on logout, account change, suspension, or entitlement expiry as required;
- stored securely.

A local `isAuthorized` or `authorizedByBackend` boolean is not sufficient.

---

## D.6 Payment authorization matrix

The following payment and subscription boundaries are required. Local Flutter and migration paths are evidence of current design/code only; production behavior remains unverified until the relevant database objects, grants, RLS, Storage policies, and RPC definitions are inspected.

| Operation | Permitted actor and ownership | Required server-side controls | Evidence status | Required tests |
| --- | --- | --- | --- | --- |
| Submit payment | Authenticated active student submitting their own payment | Derive student from `auth.uid()`; validate amount, method, academic year, and pending state; reject another user's owner ID | Local service and payment migrations; production not verified | Student submits own payment; another user's ID is rejected; suspended/deactivated student behavior follows account policy |
| Upload receipt | Authenticated student for their own pending payment | Private receipt Storage; validate file type, size, path, payment ownership, and one-to-one linkage; prevent object substitution | Receipt upload is currently simulated in `payment_submission_screen.dart:69–80`; production Storage behavior not verified | Invalid file rejected; another payment path rejected; public URL unavailable; replacement is audited/controlled |
| View payment | Student views own records; active administrator views authorized records | RLS/RPC must restrict student ownership; admin access must verify actual active administrator from `auth.uid()` | Local payment service/migrations; production not verified | Student cannot view another student's payment; suspended administrator denied |
| Approve payment | Active administrator only | Server derives actor from `auth.uid()`; locks the payment row; validates pending state; validates amount and student; creates subscription transactionally; audits actor | Local approval RPC design exists; production definition/grants not verified | Student cannot approve own payment; teacher cannot approve; suspended admin denied; duplicate approval is rejected or idempotent |
| Reject payment | Active administrator only | Server derives actor from `auth.uid()`; requires non-empty rejection reason; validates state; audits actor, timestamp, and reason | Local rejection path exists; production not verified | Student cannot reject; blank reason rejected; repeated rejection handled safely |
| Create subscription | Trusted database operation after valid approval | No client insert or local approval; status and expiry generated from trusted database rules; payment and subscription update are atomic | Production transaction not verified | Client cannot create approved subscription; expiry cannot be supplied or extended by student |
| Change subscription | Controlled server operation by authorized active administrator or approved system process | Validate allowed transition; derive actor; preserve audit history; prevent arbitrary expiry changes | Production function/policy status not verified | Student cannot change status/expiry; unauthorized admin cannot change another record |
| Prevent duplicate approval | Database transaction/row-locking boundary | Process only one approval; enforce state transition and uniqueness/idempotency | Local migration hardening exists; production not verified | Concurrent approvals produce one subscription and one authoritative audit event |

Payment approval must never be represented as a local subscription state. A student must not be able to approve their own payment, set an approved status, or manipulate a subscription expiry date.

---

## D.7 Teacher administration authorization matrix

The following objects remain distinct:

- `teacher_permissions`: broad permission-key records proposed by the local migration; actual production purpose and usage are **NOT VERIFIED**.
- `qa_teacher_subject_permissions`: Q&A subject-specific teacher authorization; production status is **NOT VERIFIED**.
- `teaching_assignments`: course/lesson teaching scope with start/end dates and active state; production status is **NOT VERIFIED**.

None may substitute for another without an explicitly approved authorization design.

| Operation | Permitted actor | Required server-side controls | Evidence status | Required tests |
| --- | --- | --- | --- | --- |
| Verify teacher | Active administrator | Actor from `auth.uid()`; validate target teacher; record approved/rejected status, timestamp, and reason | Local `teacher_verifications` migration; production not verified | Student cannot verify; suspended admin denied; audit identifies administrator |
| Reject teacher | Active administrator | Actor from `auth.uid()`; mandatory decision reason; preserve history | Local migration design; production not verified | Blank reason rejected; unauthorized actor denied |
| Suspend teacher | Active administrator | Actor from `auth.uid()`; status transition validation; reason and audit required | Local admin services/migrations; production not verified | Teacher cannot self-suspend; suspended admin denied; teaching access stops |
| Reactivate teacher | Active administrator | Actor from `auth.uid()`; validate prior state; audit reason | Production behavior not verified | Suspended teacher cannot self-reactivate; active admin can reactivate |
| Grant `teacher_permissions` | Active administrator | Use only for the broad permission-key purpose defined by the approved design; derive grantor from `auth.uid()`; audit | Local `20261114170000_teacher_permissions.sql`; production purpose not verified | Student/teacher cannot grant permissions; Q&A/lesson access is not silently granted |
| Revoke `teacher_permissions` | Active administrator | Validate permission key and target; derive actor; audit | Local migration; production not verified | Revocation is audited and does not alter unrelated assignment tables |
| Grant Q&A subject permission | Active administrator | Use `qa_teacher_subject_permissions`; require active verified teacher; derive actor; audit | Local `20261110_qa_module.sql`; production not verified | General teacher permission alone cannot grant Q&A subject access |
| Assign course-level teaching scope | Active administrator | Use `teaching_assignments`; validate course; require valid start/end period; derive actor; audit | Local `20261115_lesson_access_authorization.sql`; production not verified | Teacher sees only assigned scope; invalid dates rejected |
| Remove course-level assignment | Active administrator | Controlled status/removal; preserve history; derive actor; audit | Production not verified | Removal stops new teaching access and does not alter Q&A permissions |
| Assign lesson-level teaching scope | Active administrator | Use `teaching_assignments` with lesson ID; validate lesson/course match; start/end dates; derive actor; audit | Local migration; production not verified | Cross-course lesson assignment rejected; expiry enforced |
| Remove lesson-level assignment | Active administrator | Controlled removal/deactivation; preserve audit history | Production not verified | Teacher loses only the removed scope |
| Assignment expiry | Database authorization check | Require `starts_at <= now()`, active state, and `ends_at` null or in the future | Local helper design; production not verified | Before-start and after-end access denied |

All privileged teacher operations require an active administrator and must derive the actor from `auth.uid()`. Client-supplied administrator IDs, role strings, and booleans are not authoritative.

---

## D.8 Entitlement design versus implementation authorization

The online previous-open entitlement architecture may be reviewed and documented now, but its implementation is not authorized yet.

The server may create an entitlement only after independently validating:

1. authenticated user identity;
2. active account status;
3. academic-level eligibility;
4. lesson existence and publication status;
5. authoritative access level;
6. active valid subscription;
7. successful authorization for the requested lesson; and
8. successful granting/returning of that lesson.

The client must never create, modify, or claim an entitlement. The entitlement must authorize only the same lesson after expiry and must not grant first-time access or another paid lesson.

Actual entitlement creation and lifecycle implementation remains blocked until the unresolved suspension/deactivation and revocation rules are decided, or an explicit safe interim policy is approved. This restriction applies to database work, Flutter work, offline work, and production deployment.

---

# E. Reconciled contradictions and missing evidence

## E.1 Registration-validation trigger

Earlier evidence indicates a registration-validation trigger exists for academic year, academic level, kebele, and village links. Later evidence does not fully confirm that the same trigger/function is currently deployed.

Status: **PARTIALLY VERIFIED**

Required evidence:

- exact production trigger definition;
- exact function definition;
- trigger timing;
- Auth profile creation sequence;
- failure behavior.

No migration should be prepared until this is known.

---

## E.2 Account-status columns and defaults

The existence and default values of:

- `account_status`;
- `status_changed_at`;
- `status_changed_by`;
- `status_reason`;

are not fully verified in production.

Status: **NOT VERIFIED / PRODUCT DECISION REQUIRED**

Required decision:

- Should a new student begin as `active` or `pending`?

Recommended default, not yet approved: new registrations should begin as `pending` if administrative approval is required before protected access.

---

## E.3 Auth profile creation

The production Auth trigger and profile-creation function are not verified.

Required evidence:

- trigger on `auth.users`;
- function definition;
- `SECURITY DEFINER` settings;
- safe `search_path`;
- execution permissions;
- behavior if profile creation fails;
- rollback/orphan-account behavior.

---

## E.4 Storage object linkage

The exact relationship between an object path and a lesson UUID is not fully verified.

Required evidence:

- production object naming convention;
- lesson-to-object linkage;
- Storage policies;
- path validation function;
- behavior for substituted UUIDs;
- behavior for reused paths.

---

## E.5 Signed URLs

Signed URL creation, lifetime, renewal, revocation, and leakage behavior are not verified.

Required evidence:

- Flutter caller;
- server-side function or Storage API call;
- expiration duration;
- whether URLs are reusable after suspension or expiry;
- whether the URL exposes direct public access.

---

## E.6 Previous-open entitlement

The following online policy is approved:

> A paid lesson successfully opened during an active subscription remains accessible online after subscription expiry.

The approved architecture is not the same as implementation authorization. There is no confirmed production table or function, and the implementation remains blocked until the unresolved revocation and suspension rules are decided or an explicit safe interim policy is approved.

The server may create the entitlement only after independently validating user identity, active account status, academic-level eligibility, lesson publication status, authoritative access level, active subscription authorization, and successful access to the requested lesson. The client must never create, modify, or claim an entitlement.

Required technical design:

- entitlement table;
- opening event;
- user/lesson/academic-year binding;
- audit of successful authorization and entitlement creation;
- prevention of first-time access or access to another paid lesson through the entitlement.

Required product decisions remain:

- whether entitlement survives lesson archival;
- whether entitlement survives academic-level changes;
- whether suspension temporarily blocks or permanently revokes an entitlement;
- whether an administrator may revoke an individual entitlement;
- revocation and reinstatement rules.

Gate 2 may finalize the entitlement contract and tests, but it must not implement entitlement creation or lifecycle handling before these decisions are resolved or an explicit interim policy is approved.

---

## E.7 Offline expiry

The audits identify conflicting product implications:

- online previous-open content may remain accessible after subscription expiry;
- offline paid access should stop after expiry.

This requires explicit product-owner confirmation.

---

## E.8 Q&A and administrative modules

Q&A, notifications, announcements, and some administrative operations have partially verified authorization paths.

Required evidence:

- every RPC and direct table operation;
- active account checks;
- admin checks;
- teacher verification checks;
- RLS policies;
- Flutter callers.

### E.8.1 Q&A operation-level authorization

Relevant local objects are:

- `qa_subjects`;
- `qa_teacher_subject_permissions`;
- `qa_questions`;
- `qa_answers`;
- `qa_answer_versions`;
- `qa_question_history`;
- `qa_answer_feedback`;
- `qa_public_comments`;
- `qa_reports`;
- `qa_attachments`;
- `qa_settings`.

Local evidence is in `20261110_qa_module.sql:21–28` and `:518–817`, with teacher-verification enforcement proposed in `20261114180000_qa_teacher_verification_enforcement.sql:5–33`. Production deployment is **NOT VERIFIED**.

Policy-status clarification:

| Policy area | Approved policy | Local evidence | Production status | Decision required |
| --- | --- | --- | --- | --- |
| Separate moderator role | Not approved | Exact role and enforcement evidence not established | Not verified | Yes |

Required authorization map:

| Operation | Required boundary | Evidence/status |
| --- | --- | --- |
| Student creates a question | Authenticated active student; own `student_id`; valid initial state and subject | Local RLS proposed; production not verified |
| Student reads own private question | Own question only; suspended-user read behavior remains a product decision | Local RLS proposed; production not verified |
| Student reads public Q&A | Approved/sanitized public content only; no private identity or attachments | Local public view/policies; production not verified |
| Teacher views assigned questions | Active, verified teacher with the required assignment and `qa_teacher_subject_permissions` | Local policies/helpers; production not verified |
| Teacher answers or revises an answer | Assigned authorized teacher or approved administrator; preserve answer versions | Local policies/history tables; production not verified |
| Student submits feedback | Student owns the related question and answer is published | Local policy; production not verified |
| Student creates a public comment | Authenticated eligible student; approved public question | Local policy; suspended-user behavior undecided |
| Upload/read/download attachment | Uploader owns the question, or assigned authorized teacher/active administrator; private Storage | Local relational policies; Storage not verified |
| Moderator reviews or changes reports/content | Moderator role is not established; do not invent one; active authorized actor and audit are required | Not verified; product decision required |
| Administrator manages Q&A settings/permissions | Active administrator only; actor from `auth.uid()` | Local policies; production not verified |

The approved rule that suspended/deactivated users cannot perform privileged operations applies to Q&A writes and moderation. It must not automatically be expanded to every Q&A read until the project owner decides whether suspended users may read their own private records or public Q&A.

### E.8.2 Permission-table distinction

The following tables are not interchangeable:

1. `teacher_permissions` — broad permission-key/admin-console permissions, as apparently intended by `20261114170000_teacher_permissions.sql:6–27`. Its actual production purpose and usage are **NOT VERIFIED**.
2. `qa_teacher_subject_permissions` — subject-specific Q&A authorization, defined locally in `20261110_qa_module.sql:21–28`. Production status is **NOT VERIFIED**.
3. `teaching_assignments` — course/lesson teaching scope with active dates, defined locally in `20261115_lesson_access_authorization.sql:114–130`. Production status is **NOT VERIFIED**.

Teacher verification alone must not silently grant every permission, and one table must not substitute for another without an explicitly approved authorization design.

### E.8.3 Notifications

System-generated notifications may originate from Q&A, payment, lesson-publication, or assignment events. The server must validate the recipient, category, related entity, actor, and intended audience. Users may read only their own notifications and may update only permitted read-state fields.

The Flutter service contains a direct notification-insert path at `lib/features/notifications/services/notifications_service.dart:180`. This must be replaced or protected by a trusted server function, trigger, or authorized administrator RPC. Production definitions, grants, RLS, recipient validation, retention, and suspended-user read behavior are **NOT VERIFIED**. Notification retention/deletion remains a product decision.

### E.8.4 Announcements

The Flutter service directly inserts announcements at `lib/features/notifications/services/announcements_service.dart:263–265` and directly edits/publication-updates them at `:307–333`. It also calls `broadcast_announcement()`.

Audience types include:

- all users;
- academic level;
- course;
- kebele;
- village;
- student group.

The server must validate the audience, derive the creator from `auth.uid()`, require an active administrator, prevent draft visibility, prevent duplicate broadcast delivery, and record publication/audience changes. The interaction between `broadcast_announcement()` and direct publication updates, production authorization, audit history, course/group targeting, and suspended-recipient behavior are **NOT VERIFIED**. Suspended/deactivated recipient behavior requires a product decision and must not be silently inferred from the privileged-operation rule.

### E.8.5 Migration and dependency evidence

The local migration set contains four files sharing version `20261105`:

- `20261105_academic_and_learning_materials.sql`;
- `20261105_auth_and_locations_schema.sql`;
- `20261105_notifications_and_announcements.sql`;
- `20261105_payment_and_subscriptions.sql`.

`20261113180000_cloud_core_bundle.sql` references `academic_years`, while `academic_years` is created by `20261116_registration_academic_years.sql`, creating a dependency-order conflict. `20261114180000_qa_teacher_verification_enforcement.sql` depends on Q&A objects from `20261110_qa_module.sql` and teacher-verification objects from the later lesson-access migration. `20261114170000_teacher_permissions.sql` also states a dependency on teacher-verification tables defined in a later migration.

Previously observed production evidence showed a remote/local migration-list mismatch and absence of `supabase_migrations.schema_migrations` in the inspected environment. These observations do not prove which local migrations were applied. Migration repair, replay, and database push remain prohibited until read-only reconciliation and explicit approval.

### E.8.6 Flutter administration and content-language observations

`FL-021` is a confirmed local architecture violation, not a confirmed production exploit. The current local Flutter service performs:

- lesson creation through `academic_service.dart:696–710`;
- Storage-path update through `academic_service.dart:733`;
- publication-status update through `academic_service.dart:762–765`.

The approved target requires lesson creation, editing, publication, unpublication, access-level changes, content/media linking, archival, and deletion to use a controlled server-side authorization boundary. Ordinary authenticated users must be denied; active authorized administrators may proceed; suspended administrators must be denied; actor identity must come from authentication; and sensitive changes must be audited. Production RLS, grants, and actual exploitability remain separately **NOT VERIFIED**.

`FL-022` preserves the religious/course content-language rule: the app must not automatically translate religious or course content. It may display a requested-language version only when that version exists. If it does not exist, it must show an explicit unavailable state rather than silently substituting machine-translated or another-language content. Implementation and complete content-variant availability are **NOT VERIFIED**.

---

## E.9 Demo code in release builds

The local source contains demo data and fallback paths. It is not yet directly verified whether all demo paths are excluded from release builds.

Required evidence:

- release build configuration;
- compile-time flags;
- generated APK/AAB inspection;
- automated test proving demo data cannot authorize content.

---

# F. Database implementation dependency map

## F.1 Existing conceptual objects

Known or expected objects include:

- `profiles`;
- `academic_years`;
- `academic_levels`;
- `kebeles`;
- `villages`;
- `courses`;
- `lessons`;
- `teacher_verifications`;
- `teaching_assignments`;
- `teacher_permissions`;
- `payments`;
- `payment_methods`;
- `annual_subscriptions`;
- `subscription_settings`;
- `announcements`;
- `notifications`;
- Q&A tables;
- `lesson_access_level_audit`;
- private `lesson-media` Storage bucket.

Known functions include:

- `get_lesson_secure_content`;
- `approve_student_payment`;
- `reject_student_payment`;
- `has_active_annual_subscription`;
- `can_access_lesson_media`;
- `has_active_teaching_assignment`;
- `is_admin`;
- registration-validation functions;
- profile role-protection functions.

---

## F.2 New conceptual objects recommended

These are design concepts, not implemented objects:

1. Safe lesson metadata view or RPC.
2. Shared lesson authorization helper.
3. Shared media authorization helper.
4. Account-status authorization helper.
5. Previous-open entitlement table.
6. Offline entitlement issuance or verification mechanism.
7. Media access audit records, if required.
8. Administrative profile-change audit table.
9. Registration failure/recovery mechanism for Auth/profile consistency.
10. Explicit lesson access-policy constraints.

---

## F.3 Database dependency order

Recommended dependency order:

1. Verify production schema and migration history.
2. Verify profiles/account-status model.
3. Verify Auth profile creation.
4. Finalize lesson access-level model.
5. Finalize safe metadata interface.
6. Finalize shared authorization helper.
7. Finalize `get_lesson_secure_content()`.
8. Finalize teacher verification and `teaching_assignments` checks.
9. Finalize the online previous-open entitlement contract and server validation requirements.
10. Resolve entitlement suspension/deactivation and revocation decisions, or approve a safe interim policy, before implementing entitlement creation or lifecycle handling.
11. Finalize Storage object linkage and policies.
12. Finalize signed media access.
13. Finalize audit records.
14. Then update Flutter.

---

## F.4 Migration-history safety

The migration history is not trusted.

Known issues:

- four duplicate local `20261105` versions;
- later versions including `20261110` through `20261116` have uncertain production correspondence;
- remote and local history previously failed to match;
- production history cannot be inferred from file names.

Do not:

- blindly replay migrations;
- run `migration repair`;
- run `db push`;
- rename migrations based only on timestamps;
- assume an existing production object came from a particular local file.

Required safe reconciliation procedure:

1. Preserve all local migration files unchanged.
2. Inventory every local version and filename.
3. Obtain read-only production object evidence.
4. Compare object definitions, not just migration names.
5. Identify duplicate versions and dependency conflicts.
6. Create a proposed canonical migration sequence.
7. Review destructive or conflicting statements separately.
8. Prepare additive migrations only after approval.
9. Apply only with explicit production approval and backup/recovery planning.

---

# G. Flutter implementation dependency map

## G.1 Must be finalized before Flutter changes

The following database contracts are prerequisites:

- safe metadata fields;
- pagination contract;
- metadata view/RPC name and parameters;
- protected-content RPC return shape;
- account-status behavior;
- active-admin behavior;
- teacher assignment behavior;
- previous-open entitlement behavior;
- entitlement creation, suspension, and revocation contract;
- Storage object naming;
- signed URL lifetime;
- offline entitlement behavior;
- registration/Auth profile creation behavior.

---

## G.2 Flutter dependency order

1. Supabase configuration and unavailable-state model.
2. Authentication/profile/account-status state.
3. Registration and profile creation.
4. Safe metadata service.
5. Separate lesson models.
6. Protected content service.
7. Shared media access service.
8. Course and lesson providers.
9. PDF/audio/video/text screens.
10. Subscription/payment state display.
11. Teacher/admin services.
12. Q&A, announcements, notifications.
13. Offline entitlement and downloads.
14. Route guards.
15. Localization and RTL.
16. Release/demo isolation.
17. Integrated testing.

---

## G.3 Stage 3.1 release gates and evidence requirements

These gates preserve the prior release-gate intent. No gate is considered passed merely because it is documented.

### Gate 0 — Read-only evidence and contract reconciliation

Required evidence:

- administrator overview grants and RLS;
- `teacher_permissions`, `qa_teacher_subject_permissions`, and `teaching_assignments` as separate objects;
- Q&A policies and function privileges;
- notification and announcement policies and functions;
- production migration conflicts, duplicate versions, and remote-history limitations;
- current production definitions of relevant functions, triggers, and Storage policies.

Gate 0 is complete only when the evidence is directly recorded or explicitly marked unavailable.

### Gate 1 — Identity and administrative authorization

Required contracts:

- active administrator rules;
- suspended-administrator self-reactivation denial;
- moderator model, without inventing a separate role;
- active, verified teacher behavior;
- separate purposes for the three teacher permission/assignment tables;
- notification and announcement actor rules;
- administrative audit requirements.

Gate 1 must not be passed while account-status or active-admin behavior remains unverified for privileged operations.

### Gate 2 — Lesson metadata and protected lesson administration

Required contracts:

- RPC-only lesson creation, updating, publishing, unpublishing, access-level changes, content/media linking, archival, and deletion;
- guest metadata access across academic years;
- protected-column exclusion;
- mandatory access-level reason and confirmation workflow;
- lesson access audit;
- safe administrator overview boundary;
- explicit public-free authorization order;
- online previous-open entitlement contract and server validation requirements.

Gate 2 may review and test the entitlement contract, but entitlement creation and lifecycle implementation remain blocked until suspension/deactivation and revocation rules are decided or an explicitly approved safe interim policy is recorded.

### Gate 3 — Shared Storage and media authorization

Required evidence and tests:

- Q&A attachment ownership and private Storage policy;
- lesson media authorization parity;
- exact object-to-lesson/question linkage;
- object-substitution protection;
- signed URL lifetime and expiry.

### Gate 4 — Flutter integration boundaries

Required application changes, after database contracts are finalized:

- administrator lesson writes use RPCs;
- announcement creation/edit/publication uses controlled authorization;
- Q&A writes and reads follow verified ownership/assignment rules;
- notification writes and read-state updates are ownership-safe;
- administrator overview reads use a verified direct boundary or restricted RPC.

### Gate 5 — Offline and account-transition validation

Required tests:

- offline Q&A attachment behavior where offline attachment storage exists;
- account switching;
- logout;
- suspension/deactivation;
- subscription expiry;
- user-bound local records;
- no local boolean or cached model authorizes protected content.

No Gate 0–5 result is a production approval. Each gate requires evidence, tests, and explicit review.

---

# H. Ordered implementation work packages

## WP-00 — Evidence and contract lock

Objective:

- Complete read-only production reconciliation.
- Confirm all database contracts.
- Resolve product decisions.

Prerequisites:

- Batch A–G review.
- Production access for read-only inspection.

Affected areas:

- None initially.

Tests:

- Evidence checklist complete.
- No implementation yet.

Rollback:

- Not applicable.

Completion evidence:

- Signed-off production manifest.
- Approved contract document.
- Product decisions recorded.

---

## WP-01 — Migration reconciliation

Objective:

- Establish a canonical migration plan without applying it.

Prerequisites:

- WP-00.

Affected areas:

- Local migration inventory.
- Production schema comparison.

Tests:

- Duplicate version report.
- Dependency graph.
- No destructive statements hidden in additive migrations.

Rollback:

- No production change.

---

## WP-02 — Database authorization foundation

Objective:

- Implement account-status, role, teacher, admin, and protected-profile rules.

Prerequisites:

- WP-00 and product decisions.

Affected objects:

- `profiles`;
- authorization helpers;
- RLS policies;
- triggers;
- audit tables/functions.

Tests:

- self-escalation;
- suspended admin;
- suspended student;
- suspended teacher;
- teacher assignment;
- audit preservation.

Rollback:

- Reversible additive policies/functions only.
- Never restore unrestricted access.

---

## WP-03 — Safe lesson metadata and protected content

Objective:

- Separate metadata from protected content.

Prerequisites:

- WP-02.
- Approved online previous-open entitlement contract.
- Resolved entitlement suspension/deactivation and revocation rules, or an explicitly approved safe interim policy.

Affected objects:

- lessons metadata interface;
- `get_lesson_secure_content()`;
- grants;
- RLS;
- indexes.

Tests:

- protected columns absent from metadata;
- pagination;
- all access levels;
- direct table access denied where required.

Entitlement implementation is not authorized merely because the protected-content RPC is ready. Gate 2 may test the contract, but entitlement creation and lifecycle handling remain blocked until the prerequisite decisions are resolved.

---

## WP-04 — Shared Storage authorization

Objective:

- Make PDF, audio, video, and text obey the same policy.

Prerequisites:

- WP-03.

Affected objects:

- Storage policies;
- media authorization functions;
- object linkage;
- signed URL mechanism.

Tests:

- object substitution;
- path guessing;
- expired URL;
- suspended account;
- expired subscription;
- teacher/admin access.

---

## WP-05 — Registration and profile integration

Objective:

- Make Auth user creation and profile creation consistent.

Prerequisites:

- WP-02 and product decision on initial status.

Affected files:

- `supabase_auth_service.dart`;
- registration screens;
- profile providers;
- Auth trigger integration.

Tests:

- invalid academic references;
- duplicate account;
- Auth success/profile failure;
- profile creation failure;
- orphan recovery;
- role escalation.

---

## WP-06 — Flutter model and service boundary

Objective:

- Separate metadata, authorized content, media, and offline models.

Prerequisites:

- WP-03 and WP-04.

Affected files:

- `lesson_model.dart`;
- `academic_service.dart`;
- course providers;
- media services.

Tests:

- no protected fields in metadata;
- RPC-only protected access;
- unavailable state;
- no local authorization booleans.

---

## WP-07 — Offline entitlement

Objective:

- Implement trusted user-bound offline access.

Prerequisites:

- WP-04;
- product decision on offline expiry;
- trusted entitlement design.

Affected files:

- `download_service.dart`;
- `offline_downloads_screen.dart`;
- lesson media screens;
- authentication/logout handling.

Tests:

- user binding;
- account switch;
- logout;
- expiry;
- suspension;
- deletion and reinstallation behavior.

---

## WP-08 — Demo fallback removal and release hardening

Objective:

- Prevent demo data from affecting production authorization.

Prerequisites:

- WP-06 and WP-07.

Affected files:

- `supabase_config.dart`;
- `academic_service.dart`;
- `profile_service.dart`;
- staff/admin services;
- payment services.

Tests:

- release build without Supabase configuration;
- backend timeout;
- no demo subscription;
- no simulated admin success;
- no protected demo lesson access.

---

## WP-09 — Localization, RTL, and error states

Objective:

- Complete localization and global Arabic RTL behavior.

Prerequisites:

- Flutter screen changes stabilized.

Affected files:

- localization provider;
- localization catalog;
- all affected screens;
- global app layout.

Tests:

- Oromo;
- Amharic;
- Arabic RTL;
- English;
- missing translations;
- backend failures;
- validation errors.

---

## WP-10 — Integrated security testing

Objective:

- Run all database, Flutter, Storage, offline, and release tests.

Prerequisites:

- WP-01 through WP-09.

Completion requires:

- test evidence;
- production read-only verification;
- no unresolved critical findings;
- explicit deployment approval.

---

# I. Security and regression test strategy

## I.1 Lesson access

| Scenario                                | Expected result                            | Environment                                   |
| --------------------------------------- | ------------------------------------------ | --------------------------------------------- |
| Guest/public-free lesson                | Allowed                                    | Local/non-production and production read-only |
| Guest/authenticated-free lesson         | Denied until authenticated                 | Non-production                                |
| Pending subscription                    | Denied for paid lesson                     | Non-production                                |
| Rejected subscription                   | Denied                                     | Non-production                                |
| Expired subscription                    | Denied for newly opened paid lesson        | Non-production                                |
| Approved unexpired subscription         | Allowed                                    | Non-production                                |
| Suspended student                       | Denied                                     | Non-production                                |
| Teacher without assignment              | Denied                                     | Non-production                                |
| Verified active teacher with assignment | Allowed only for assigned content          | Non-production                                |
| Suspended teacher                       | Denied                                     | Non-production                                |
| Active admin                            | Allowed only for approved admin operations | Non-production                                |
| Suspended admin                         | Denied                                     | Non-production                                |
| RPC failure                             | Denied for protected content               | Local integration                             |
| Direct table query                      | Protected fields unavailable               | Non-production/production read-only           |

---

## I.2 Entitlement and expiry

1. Open paid lesson while subscription is active.
2. Expire subscription.
3. Reopen online.
4. Verify approved previous-open behavior.
5. Attempt first access after expiry.
6. Verify denial.
7. Attempt offline access after expiry.
8. Verify approved offline-expiry policy.
9. Suspend account.
10. Verify required revocation behavior.

---

## I.3 Storage

1. Use a valid object path.
2. Substitute another lesson UUID.
3. Guess an object path.
4. Use a path from another course.
5. Reuse an expired signed URL.
6. Access media after suspension.
7. Access media after subscription expiry.
8. Attempt external paid URL bypass.
9. Confirm public-free behavior remains available according to policy.

---

## I.4 Registration and profile protection

1. Invalid academic year.
2. Inactive academic level.
3. Mismatched kebele/village.
4. Duplicate phone/email identity.
5. Auth user created but profile creation fails.
6. Profile creation succeeds but registration response fails.
7. Student attempts role escalation.
8. Student attempts account-status change.
9. Teacher attempts verification change.
10. Admin change is audited.
11. Suspended administrator attempts profile administration.

---

## I.5 Demo and release behavior

1. Missing Supabase URL.
2. Missing publishable key.
3. Invalid configuration.
4. Backend timeout.
5. Database permission denial.
6. Empty production dataset.
7. Release build with demo fixture references.
8. Demo approved subscription.
9. Demo local profile.
10. Demo course containing protected text.
11. Local admin permission fallback.
12. Simulated payment receipt upload.

Expected result: unavailable or denied state, never trusted production authorization.

---

## I.6 Localization and accessibility

1. Afaan Oromo default.
2. Language persistence.
3. Arabic global RTL.
4. Arabic mixed-direction content.
5. Amharic labels and errors.
6. English labels and errors.
7. Validation messages.
8. Backend errors.
9. Empty states.
10. Offline/unavailable states.
11. Native Material and Cupertino labels.
12. Screen-reader labels.

---

## I.7 Payment and subscription authorization

1. An authenticated active student can submit only their own payment.
2. A student cannot submit a payment for another user.
3. Receipt upload requires ownership of the payment, a private Storage path, and validated file type and size.
4. A student cannot read another student's payment records.
5. An active administrator can view authorized payment records.
6. A student cannot approve their own payment.
7. A teacher cannot approve a payment.
8. A suspended administrator cannot approve or reject a payment.
9. Payment approval derives the actor from `auth.uid()` on the server.
10. Payment rejection requires a non-empty reason.
11. A subscription is created only after valid database approval.
12. A student cannot create an approved subscription directly.
13. A student cannot change subscription status or expiry.
14. A client-supplied expiry date is ignored or rejected.
15. Duplicate concurrent approvals create at most one authoritative subscription and one approval event.
16. Rejected, pending, approved, and expired states remain distinct.
17. Payment and subscription changes preserve audit history.

---

## I.8 Teacher administration authorization

1. Only an active administrator can verify or reject a teacher.
2. Verification rejection requires the required decision reason.
3. Only an active administrator can suspend or reactivate a teacher.
4. A teacher cannot change their own verification or account status.
5. Granting and revoking `teacher_permissions` is restricted to active administrators.
6. `teacher_permissions` does not grant Q&A subject access unless explicitly authorized by design.
7. Granting and revoking `qa_teacher_subject_permissions` is separately authorized and audited.
8. Assigning and removing course-level `teaching_assignments` requires an active administrator.
9. Assigning and removing lesson-level `teaching_assignments` requires an active administrator.
10. Invalid assignment start/end dates are rejected.
11. Assignment access is denied before its start date and after its end date.
12. Cross-course lesson assignments are rejected.
13. Every privileged teacher operation records the responsible administrator, timestamp, target, old state, new state, and reason where required.
14. A client-supplied administrator ID cannot replace `auth.uid()`.

---

# J. Product-owner decision register

These decisions must not be invented by engineering.

## PO-001 — Initial student status

Question:

- Should a newly registered student be `active` immediately?
- Or should the account start as `pending` until administrative approval?

Recommended safe default: `pending` if protected access requires review.

Status: **Requires approval**

---

## PO-002 — Offline access after subscription expiry

Question:

- Should downloaded paid content stop immediately when the subscription expires?
- Is a grace period permitted?
- Does online previous-open access differ from offline access?

Recommended security default: offline paid access stops at expiry unless a trusted entitlement explicitly grants a defined period.

Status: **Requires approval**

---

## PO-003 — Offline entitlement duration

Question:

- How long may a device retain offline paid access?
- Does entitlement renew only online?
- Can administrators revoke it?

Status: **Requires approval**

---

## PO-004 — Entitlement after academic-level change

Question:

- Does changing academic level invalidate previous paid lesson access?
- Are previously opened lessons retained?

Status: **Requires approval**

---

## PO-005 — Entitlement after lesson archival

Question:

- Does archiving a lesson revoke existing entitlements?
- Should previously opened content remain available?

Status: **Requires approval**

---

## PO-006 — Account-status transitions

Question:

- Who may suspend, deactivate, reactivate, or approve students and teachers?
- Is a reason mandatory?
- Should suspension immediately revoke offline access?

Status: **Requires approval**

---

## PO-007 — Teacher access scope

Question:

- May teachers access only assigned courses?
- May they access all lessons in an assigned course?
- Are unpublished lessons included?

Status: **Requires approval if not already documented**

---

## PO-008 — Online previous-open entitlement revocation and suspension

The online previous-open entitlement itself is an approved architecture, but its lifecycle and revocation rules remain unresolved.

Questions:

- Does suspension temporarily block an existing online entitlement or permanently revoke it?
- Does deactivation permanently revoke all online entitlements?
- May an active administrator revoke an individual entitlement?
- Is revocation reversible, and under what authority?
- What happens when an entitlement was created after an incorrect payment approval?
- Does lesson archival revoke an entitlement or only prevent new openings?
- Does an academic-level change affect an existing entitlement?
- Must every revocation and reinstatement record an actor, timestamp, old state, new state, and reason?

Implementation status: **Blocked until these rules are decided or an explicitly approved safe interim policy is recorded.**

---

# K. Production verification checklist

Before implementation:

- Confirm exact production PostgreSQL version.
- Confirm whether `security_invoker` views are supported.
- Confirm actual `lessons` columns and protected fields.
- Confirm table and column grants.
- Confirm lessons RLS.
- Confirm profiles/account-status columns.
- Confirm active-admin logic.
- Confirm teacher verification and assignment tables.
- Confirm `teaching_assignments` is the production assignment table name.
- Confirm `teacher_permissions` and `qa_teacher_subject_permissions` are separate production objects with separate purposes.
- Confirm teacher verification, suspension, reactivation, permission, and assignment authorization paths.
- Confirm payment submission, receipt Storage, payment viewing, approval, rejection, and subscription-creation authorization.
- Confirm duplicate-approval transaction safety and payment audit records.
- Confirm Auth profile creation trigger.
- Confirm registration-validation trigger.
- Confirm all authorization function definitions.
- Confirm `SECURITY DEFINER` search paths.
- Confirm function ownership.
- Confirm EXECUTE permissions.
- Confirm Storage bucket privacy.
- Confirm Storage object path linkage.
- Confirm Storage policy behavior.
- Confirm signed URL implementation.
- Confirm previous-open entitlement evidence.
- Confirm entitlement creation validates identity, account status, academic eligibility, publication, subscription, and successful lesson access.
- Confirm entitlement creation is server-only and the client cannot create, modify, or claim entitlements.
- Confirm unresolved entitlement revocation and suspension decisions, or the explicitly approved interim policy, before implementation.
- Confirm Q&A, notification, and announcement authorization paths separately from lesson access.
- Confirm production migration history.
- Confirm all duplicate local migration versions.
- Confirm release build demo exclusion.

---

# L. Migration reconciliation and deployment safety

## L.1 Before migration preparation

Do not run:

- `supabase db push`;
- `supabase migration repair`;
- migration replay;
- destructive SQL;
- production data updates.

First create a read-only reconciliation package containing:

- local migration inventory;
- production object inventory;
- differences;
- duplicate versions;
- dependency order;
- conflicting statements;
- data-preservation requirements;
- rollback design.

---

## L.2 Migration rules

Future migrations should:

- be additive where possible;
- preserve existing student, payment, subscription, lesson, and Storage data;
- use explicit dependency order;
- avoid assuming prior migrations were applied;
- avoid silently replacing policies;
- separate schema, authorization, Storage, and data backfill concerns;
- include validation queries;
- include rollback or forward-fix strategy.

---

## L.3 Production deployment gates

Deployment requires:

1. Approved migration reconciliation.
2. Approved product decisions.
3. Non-production migration test.
4. Database authorization tests.
5. Flutter integration tests.
6. Storage tests.
7. Offline tests.
8. Release build audit.
9. Backup/recovery confirmation.
10. Explicit production approval.

For entitlement implementation specifically, deployment also requires:

- resolved online entitlement suspension/deactivation behavior;
- resolved online entitlement revocation and reinstatement rules, or an explicitly approved safe interim policy;
- tests proving server-only entitlement creation after successful authorization;
- tests proving that an entitlement cannot authorize another paid lesson, first-time access, or unauthorized offline access.

---

# M. Rollback and recovery plan

## M.1 Database rollback

- Prefer forward-fix migrations over destructive rollback.
- Do not restore unrestricted protected-content access.
- Preserve audit history.
- Preserve payments, subscriptions, lessons, and Storage objects.
- If an authorization RPC fails, deny protected content and show an unavailable message.
- Maintain a documented emergency administrative path for legitimate recovery.

---

## M.2 Flutter rollback

- Keep old and new API contracts versioned where necessary.
- Do not fall back to direct protected-column reads.
- Do not fall back to local approved subscriptions.
- Do not restore public paid-media URLs.
- Preserve free-content access where its status can be authoritatively verified.
- Keep explicit unavailable states during backend incompatibility.

---

## M.3 Mixed-version operation

When old and new application versions coexist:

- old clients must not receive newly exposed protected fields;
- new database functions must tolerate old clients where safe;
- new clients must not assume new columns exist until verified;
- Storage policies must remain secure for both versions;
- deployment sequencing must prevent authorization gaps.

---

# N. Remaining risks and unresolved questions

1. Exact production migration history remains unreliable.
2. Full production schema manifest is incomplete.
3. Account-status columns/defaults are not fully verified.
4. Auth profile creation is not verified.
5. Registration validation is inconsistent across reports.
6. Previous-open entitlement is not confirmed in production; its architecture is documented, but implementation remains blocked by unresolved revocation and suspension rules.
7. Offline expiry is not fully defined.
8. Storage-to-lesson linkage is not confirmed.
9. Signed URL behavior is not verified.
10. Direct lesson-column grants require final verification.
11. Q&A and notification authorization is incomplete.
12. Demo code exclusion from release builds is not verified.
13. Actual media plugin usage is not fully verified.
14. Full localization coverage is not verified.
15. Product decisions remain open.
16. Payment approval, subscription creation, expiry protection, and duplicate-approval behavior remain unverified in production.
17. Teacher verification, permission grants, and `teaching_assignments` administration remain unverified in production.
18. Online entitlement revocation, reinstatement, and suspension behavior remain undecided.

---

# O. Final readiness assessment

## Audit completion

**SUBSTANTIALLY COMPLETE**, subject to the evidence limitations identified above.

## Design readiness

**PARTIALLY READY.**

Architecture D is coherent, but metadata, Storage, offline entitlement, and account-status contracts need final production evidence.

## Production evidence readiness

**NOT READY.**

Migration history, Auth profile creation, Storage linkage, signed URLs, and entitlement evidence remain incomplete.

## Implementation readiness

**NOT READY FOR FULL IMPLEMENTATION.**

The entitlement architecture may be reviewed now, but entitlement creation and lifecycle implementation remain blocked until the unresolved revocation and suspension rules are decided or an explicitly approved safe interim policy is recorded. The first safe implementation step must be a read-only contract and production reconciliation package, not Flutter editing.

## Deployment readiness

**NOT READY.**

No production migration, setting change, Storage policy change, or deployment should occur yet.

## First implementation step after approval

After the user explicitly approves implementation, the first implementation step should be:

> Freeze and document the verified database contracts, then prepare a non-production-only additive migration plan for the safe lesson metadata boundary and shared authorization functions.

No production migration should be executed until that plan passes review and testing.

This Master Correction Plan is ready for independent review. Implementation must wait for explicit approval.

2:47 AM
