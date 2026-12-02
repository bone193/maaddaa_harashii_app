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

---

# PHASE 2 — READ-ONLY PRODUCTION EVIDENCE VERIFICATION

Audit date: 2026-11-16 (Africa/Nairobi)

Audit mode: read-only inspection and documentation update only.

## Phase 2 scope and evidence rules

This section records the complete safe Phase 2 verification possible from the current workspace. The local application, migration files, and master plan were inspected. The currently open browser could not be safely bound to a verified Supabase production dashboard, and no verified production database connection was available. Therefore, production facts are not inferred from local filenames, local SQL, Flutter code, or earlier user-provided observations.

Historical user-provided terminal evidence referred to a project whose masked reference is homf…ncpm. That historical reference was not reconnected or independently verified during this audit. Production identity is therefore BLOCKED for this Phase 2 run.

Evidence classifications used here:

- PRODUCTION VERIFIED — directly observed from the identified production system.
- PRODUCTION PARTIALLY VERIFIED — direct evidence exists but does not cover the full object or rule.
- LOCAL SOURCE VERIFIED ONLY — confirmed in the current repository, not in production.
- HISTORICAL EVIDENCE ONLY — previously supplied observation retained but not rechecked.
- UNVERIFIED — the requested fact was not established.
- BLOCKED — the required production evidence could not be safely obtained.
- CONTRADICTED BY NEW EVIDENCE — direct new evidence conflicts with an earlier claim.
- RESOLVED BY VERIFIED EVIDENCE — reserved for direct evidence that proves the control in the identified production system.

No finding is marked RESOLVED BY VERIFIED EVIDENCE in this Phase 2 section.

## 1. Phase 2 completion table

| Audit area | Completed? | Evidence obtained | Blockers | Result |
| --- | --- | --- | --- | --- |
| Production database schema | Local inspection complete; production no | 17 local migrations and relevant table definitions | Production identity and read-only catalog connection unavailable | LOCAL SOURCE VERIFIED ONLY / production BLOCKED |
| Production migration history | Local inventory complete; production no | 17 local migration files; four duplicate 20261105 versions | No safe verified production migration-history connection | LOCAL SOURCE VERIFIED ONLY / production BLOCKED |
| Database security | Local policy, grant, function, and trigger inspection complete; production no | Local RLS, grants, RPCs, SECURITY DEFINER declarations, and triggers | Production definitions and execution privileges unavailable | LOCAL SOURCE VERIFIED ONLY / production BLOCKED |
| Storage security | Local bucket and policy declarations plus Flutter paths inspected; production no | Private lesson-media declaration and object policies in local migration | Production bucket metadata/policies and end-to-end behavior unavailable | LOCAL SOURCE VERIFIED ONLY / production BLOCKED |
| Authentication and application authorization | Local Flutter inspection complete; production no | Auth restoration/logout, registration, subscriptions, roles, Q&A, notifications, announcements, and direct writes | Production Auth settings, roles, grants, and runtime behavior unavailable | LOCAL SOURCE VERIFIED ONLY / production BLOCKED |
| Consolidated comparison and master-plan update | Yes, within evidence limits | Existing master plan preserved and this Phase 2 section appended | No production comparison can be finalized | Documentation complete; production evidence NOT READY |

## 2. Authoritative master plan verification

The authoritative document was identified as:

C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.md

It contains:

- DB-001 through DB-035;
- FL-001 through FL-022;
- WP-00 through WP-10;
- Gates 0 through 5;
- Stage 2, Stage 3.1, and Stage 3.2 material;
- migration conflicts, evidence classifications, decisions, pending decisions, tests, rollback rules, and implementation gates.

The existing finding IDs and historical content were preserved. The five previously required corrections remain present:

1. Payment/subscription operation-level authorization matrix.
2. Teacher-administration authorization matrix.
3. Explicit authorization order for get_lesson_secure_content().
4. DB-007 distinction between lesson listing and the single-lesson metadata lookup before the secure RPC.
5. Server-side entitlement creation only after identity, account status, eligibility, publication, subscription, and successful access validation.

The separate objects teacher_permissions, qa_teacher_subject_permissions, and teaching_assignments remain distinct. The local evidence names teaching_assignments as the teaching-scope table; production existence and use remain NOT VERIFIED.

The Phase 2 backup created before this documentation update is:

C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-phase2-20261116-210341.md

## 3. Production identity and inspection limitations

| Item | Evidence status | Finding |
| --- | --- | --- |
| Production project identity | BLOCKED | No safely bound production dashboard or read-only database session was available during this run |
| Historical project reference | HISTORICAL EVIDENCE ONLY | Earlier user-provided terminal evidence showed homf…ncpm; it was not reverified |
| Production PostgreSQL version | BLOCKED | Local supabase/config.toml declares local major_version = 17; this is not production evidence |
| Production migration history | BLOCKED | No production catalog result was obtained |
| Production schema, RLS, grants, functions, triggers | BLOCKED | No production catalog result was obtained |
| Production Storage bucket and policies | BLOCKED | No production Storage metadata result was obtained |
| Production runtime authorization behavior | BLOCKED | No production function was executed and no end-to-end production test was performed |

The missing production evidence is a limitation, not proof that any production object is absent.

## 4. Local production-schema expectation manifest

The following objects are established by local migration source only. Their production existence, columns, constraints, indexes, grants, RLS state, and current definitions remain BLOCKED or NOT VERIFIED.

| Object | Local source | Important local fields or relationships | Production status |
| --- | --- | --- | --- |
| profiles | 20261105_auth_and_locations_schema.sql:74–84; later registration migrations | auth user ID, full_name, phone_number, academic_level_id, kebele_id, village_id, role, timestamps; later migrations reference academic_year_id and account controls | BLOCKED |
| academic_years | 20261116_registration_academic_years.sql:5–17 | UUID, name, start_date, end_date, is_active, timestamps; active-date index | BLOCKED |
| academic_levels | 20261105_auth_and_locations_schema.sql:61–68 | name, code, display_order, is_active | BLOCKED |
| kebeles | 20261105_auth_and_locations_schema.sql:21–28 | name, is_active, timestamps; unique name | BLOCKED |
| villages | 20261105_auth_and_locations_schema.sql:40–50 | kebele_id, name, is_active, timestamps; kebele/name uniqueness | BLOCKED |
| courses | 20261105_academic_and_learning_materials.sql:24–40 | academic_level_id, title, active/publication-related metadata, ordering | BLOCKED |
| lessons | 20261105_academic_and_learning_materials.sql:52–88; 20261115_lesson_access_authorization.sql:5–33 | course_id, month_number, lesson_number, metadata, protected content fields, publication_status, access_level; unique course/month/lesson | BLOCKED |
| lesson_access_level_audit | 20261115_lesson_access_authorization.sql:36–47 | lesson, old/new access level, actor, reason, timestamp | BLOCKED |
| teacher_verifications | 20261115_lesson_access_authorization.sql:102–112 | teacher_id, pending/approved/rejected/suspended status, verifier, reason, timestamps | BLOCKED |
| teaching_assignments | 20261115_lesson_access_authorization.sql:114–130 | teacher, course, optional lesson, start/end, active, creator, valid-period constraint | BLOCKED |
| teacher_permissions | 20261114170000_teacher_permissions.sql:6–27 | broad permission-key structure as apparently intended locally | BLOCKED; actual production purpose NOT VERIFIED |
| payment_methods | 20261105_payment_and_subscriptions.sql:33–55 | payment method identity, active state, display/configuration fields | BLOCKED |
| payments | 20261105_payment_and_subscriptions.sql:114–149 | student, method, amount/currency, payment state, verification and receipt fields | BLOCKED |
| annual_subscriptions | 20261105_academic_and_learning_materials.sql:96–126; payment migrations | student, status including pending/approved/rejected/expired, start/expiry, approval/rejection audit fields | BLOCKED |
| subscription_settings | 20261105_payment_and_subscriptions.sql:10–31 | fee, currency, duration, configuration/start policy | BLOCKED |
| Q&A tables | 20261110_qa_module.sql:4–140 and 518–817 | subjects, subject permissions, questions, answers, versions, history, feedback, comments, reports, settings, attachments | BLOCKED |
| notifications | 20261105_notifications_and_announcements.sql:11–37 | recipient, category, related entity, read state, timestamps | BLOCKED |
| announcements | 20261105_notifications_and_announcements.sql:39–74 | creator, audience, publication state, body, timestamps | BLOCKED |
| lesson-media bucket | 20261113180000_cloud_core_bundle.sql:410–413 | local declaration is private | BLOCKED |
| Storage object policies | 20261113180000_cloud_core_bundle.sql:451–459 | local read helper and admin management policy | BLOCKED |

No private application rows, payment records, student records, or lesson content were retrieved.

## 5. Local migration inventory and production-history reconciliation

The repository contains 17 migration files. Four share the version prefix 20261105, which is a local migration-history ambiguity and an ordering conflict. Production records were not available in this run.

| Migration | Local file | Production record | Schema evidence | Dependency/conflict | Status |
| --- | --- | --- | --- | --- | --- |
| 20261105 | 20261105_academic_and_learning_materials.sql | BLOCKED | Local tables/functions/policies present | Competes with three other 20261105 files; depends on auth/location objects | LOCAL ONLY |
| 20261105 | 20261105_auth_and_locations_schema.sql | BLOCKED | Local profiles/location schema present | Same duplicate version; baseline for later references | LOCAL ONLY |
| 20261105 | 20261105_notifications_and_announcements.sql | BLOCKED | Local notification/announcement schema present | Same duplicate version; functions reference other objects | LOCAL ONLY |
| 20261105 | 20261105_payment_and_subscriptions.sql | BLOCKED | Local payment/subscription schema and RPCs present | Same duplicate version; later hardening replaces RPCs | LOCAL ONLY |
| 20261110 | 20261110_qa_module.sql | BLOCKED | Local Q&A schema, RLS, and triggers present | Later teacher-verification enforcement depends on it | LOCAL ONLY |
| 20261113 | 20261113_auth_and_content_security_hardening.sql | BLOCKED | Local column grants, RPC hardening, auth profile trigger | Competes with other definitions and later access migration | LOCAL ONLY |
| 20261113180000 | 20261113180000_cloud_core_bundle.sql | BLOCKED | Local cloud-core tables, RPCs, private bucket policy | References academic_years before its local creation in 20261116 | LOCAL ONLY; dependency conflict |
| 20261113190000 | 20261113190000_reference_table_grants.sql | BLOCKED | Local reference-table grants | Production grants unknown | LOCAL ONLY |
| 20261114 | 20261114_payment_schema_hardening.sql | BLOCKED | Local payment RPC replacements | Earlier payment definitions remain in duplicate/older files | LOCAL ONLY |
| 20261114120000 | 20261114120000_email_dev_auth_compatibility.sql | BLOCKED | Local auth/profile compatibility function | Registration behavior depends on deployment order | LOCAL ONLY |
| 20261114130000 | 20261114130000_admin_table_privileges.sql | BLOCKED | Local admin table grants | Production grants unknown | LOCAL ONLY |
| 20261114140000 | 20261114140000_admin_payments_notifications_access.sql | BLOCKED | Local admin payment/notification access controls | Production application of grants/policies unknown | LOCAL ONLY |
| 20261114160000 | 20261114160000_student_account_controls.sql | BLOCKED | Local account-control definitions | Production account-status enforcement unknown | LOCAL ONLY |
| 20261114170000 | 20261114170000_teacher_permissions.sql | BLOCKED | Local teacher_permissions table and policies | States dependency on teacher-verification structures defined later | LOCAL ONLY; dependency conflict |
| 20261114180000 | 20261114180000_qa_teacher_verification_enforcement.sql | BLOCKED | Local Q&A teacher helper replacement | Depends on Q&A and teacher-verification objects from other migrations | LOCAL ONLY; dependency conflict |
| 20261115 | 20261115_lesson_access_authorization.sql | BLOCKED | Local access levels, audit, teacher verification/assignments, secure RPC | Proposed local migration explicitly says do not apply without live reconciliation | LOCAL ONLY |
| 20261116 | 20261116_registration_academic_years.sql | BLOCKED | Local academic_years and profile-link trigger | Cloud-core migration references academic_years earlier | LOCAL ONLY; dependency conflict |

Previously observed production migration-list mismatch and the missing supabase_migrations.schema_migrations relation remain HISTORICAL EVIDENCE ONLY. They were not independently rechecked here. The absence of that relation, if reproduced, would not prove that migrations were never applied.

## 6. Local database security findings

### 6.1 RLS and grants

Local migrations enable RLS on profiles, academic/location tables, courses, lessons, subscriptions, payments, notifications, announcements, Q&A tables, teacher permissions, teacher verification, assignments, academic years, and lesson access audit. This is LOCAL SOURCE VERIFIED ONLY.

The local policy set is not a single stable production definition. It contains repeated CREATE POLICY and replacement statements across migrations. Examples include:

- profiles self-view/admin-view, self-insert as student, and self-update policies in 20261105_auth_and_locations_schema.sql:149–172;
- published lesson metadata policy in 20261113180000_cloud_core_bundle.sql:353–359;
- Q&A policies in 20261110_qa_module.sql:530–797;
- teacher_permissions policies in 20261114170000_teacher_permissions.sql:17–27;
- teacher verification and teaching assignment policies in 20261115_lesson_access_authorization.sql:135–163;
- academic-year policies in 20261116_registration_academic_years.sql:35–44.

The hardened local migration revokes broad lesson SELECT and grants only approved metadata columns at 20261113_auth_and_content_security_hardening.sql:101–116, then the lesson-access migration adds access_level at 20261115_lesson_access_authorization.sql:31–33. Whether these grants exist in production is BLOCKED.

The local profile self-update policy protects role only in its WITH CHECK expression. Account-status columns and active-administrator enforcement are not established in the baseline profile definition and production status is NOT VERIFIED.

### 6.2 Functions and RPCs

The repository contains multiple definitions of core functions. The final local lesson-access migration defines:

- has_active_teaching_assignment at 20261115_lesson_access_authorization.sql:165–189;
- get_lesson_secure_content at 20261115_lesson_access_authorization.sql:195–275;
- SECURITY DEFINER and search_path = pg_catalog, public, auth, pg_temp;
- EXECUTE revoked from PUBLIC, anon, authenticated and not re-granted by that local file after the revoke at lines 277–280, while earlier migrations grant EXECUTE to anon/authenticated.

The 20261115 local secure-content function checks publication, active course, public_free guest handling, profile role, teacher assignment, student academic-level match, and active subscription. It does not establish a production implementation of previous-open entitlement, and it does not show an account-status check in the inspected function body. Production definition and grants are BLOCKED.

Earlier local definitions differ materially:

- 20261105_academic_and_learning_materials.sql:153–218 contains an earlier subscription/content function;
- 20261113_auth_and_content_security_hardening.sql:118–180 contains a different authenticated-only function;
- 20261113180000_cloud_core_bundle.sql:190–246 contains a different access-level function that does not show the same academic-level, teacher-assignment, or account-status checks.

This is a confirmed local definition conflict, not a production conclusion.

The local can_access_lesson_media function at 20261113180000_cloud_core_bundle.sql:415–449 validates only the path shape, published lesson, access_level, authentication, and active subscription. It does not show the full shared lesson authorization sequence, academic-level eligibility, account-status enforcement, teacher assignment, previous-open entitlement, or signed-URL revocation. Production status is BLOCKED.

The local is_admin helper at 20261105_auth_and_locations_schema.sql:102–110 checks only profiles.role = admin. It does not show an active account-status requirement. Production status is BLOCKED.

Payment approval/rejection functions have multiple local definitions. The hardened local approval function checks auth.uid() = p_admin_id and role = admin at 20261113_auth_and_content_security_hardening.sql:182–226, while the earlier 20261105 function checks the supplied administrator ID without the same authenticated-actor equality at :188–225. Production definition and privileges are BLOCKED.

### 6.3 Triggers and audit paths

Local trigger evidence includes:

- updated_at triggers on core tables;
- auth profile creation triggers in 20261113_auth_and_content_security_hardening.sql:339–385 and later registration compatibility definitions;
- lesson access-level audit trigger in 20261115_lesson_access_authorization.sql:61–96;
- Q&A history, answer validation, attachment, and notification triggers in 20261110_qa_module.sql:154–449;
- registration link validation in 20261116_registration_academic_years.sql:48–109.

DB-023 remains LOCAL SOURCE VERIFIED ONLY because the local audit trigger obtains the reason from request.jwt.claims at 20261115_lesson_access_authorization.sql:73–85. Production trigger presence, policy bypassability, and the actual reason source are BLOCKED.

## 7. Local Storage and media findings

The local cloud-core migration declares lesson-media private at 20261113180000_cloud_core_bundle.sql:410–413. It defines read access through can_access_lesson_media and admin management on storage.objects at lines 451–459. This is LOCAL SOURCE VERIFIED ONLY.

Flutter uploads lesson media using the path lessons/{lessonId}/{fileName} and then directly updates lessons.storage_path at lib/features/courses/services/academic_service.dart:718–734. The path convention is visible locally, but production object-to-lesson linkage, ownership, filename substitution resistance, and Storage policy behavior are BLOCKED.

The scanned Flutter source did not establish a complete createSignedUrl implementation. Media screens consume lesson URLs and the download service uses an authorizedByBackend boolean at lib/features/courses/services/download_service.dart:192–201. This is not sufficient production evidence that URL issuance, expiration, suspension, revocation, PDF, audio, and video access share one server-side authorization decision.

No private file, object, signed URL, or Storage record was downloaded or generated.

## 8. Local authentication, role, subscription, and application findings

### Authentication and account state

- Supabase configuration is compile-time dart-define based. Placeholder values and a safe unavailable state are defined at lib/core/config/supabase_config.dart:13–62. The file does not prove that the production build was given valid values.
- Session restoration and auth-state subscription are local source verified at lib/features/auth/providers/auth_provider.dart:30–45.
- Logout calls Supabase signOut() and resets the local visitor state at lib/features/auth/providers/auth_provider.dart:178–194.
- loadUser reads profiles, annual_subscriptions, and registration reference data at lib/features/auth/services/supabase_auth_service.dart:133–181. It locally derives expired from expiry_date; production authority is not verified.
- The current auth service calls signInWithPassword with the entered value as email at :85–115 and uses resetPasswordForEmail at :366–384. Phone-number-only production behavior is therefore not established by this local implementation.
- Registration calls auth.signUp and then may insert profiles directly if the profile trigger/recovery path does not find a profile at :275–331. This can leave an Auth account needing administrator recovery if profile creation fails; production trigger behavior is BLOCKED.

### Subscription and payment

- fetchStudentSubscription fails closed when Supabase is unavailable or the query fails at lib/features/subscriptions/services/subscription_service.dart:584–610.
- approvePayment is RPC-only and fails when the backend is unavailable at :491–518.
- rejectPayment still mutates in-memory demo payment/subscription state when the backend is unavailable at :521–578.
- Demo approved subscription state, including a locally generated expiry window, exists at :141–153. It is local demo state and remains a release-security risk if reachable in a production build.
- submitPayment uses a local demo path when the backend is unavailable at :351–371 and a direct payments insert when configured at :374–386.

The database remains the intended authority for approval, but production RPC definitions, table grants, duplicate approval behavior, and expiry enforcement are BLOCKED.

### Lesson access and direct writes

- Lesson listing directly queries public.lessons metadata at lib/features/courses/services/academic_service.dart:547–556.
- Single-lesson metadata is queried before the secure RPC at :611–618.
- Protected content is requested through get_lesson_secure_content at :625–638, but the client still passes subscription and role booleans into the service signature at :594–599; the database must remain the authority.
- Flutter directly inserts lessons at :696–710, uploads Storage objects and updates storage_path at :718–734, and directly updates publication_status at :741–770. These are the local paths preserved by DB-027 and FL-021.
- Course and academic-level services return demo data after configuration failure or empty/error responses at :480–590. This is local-only fallback behavior, not production evidence.

### Q&A, notifications, announcements

- qa_service.dart directly reads and writes questions, answers, permissions, reports, attachments, and related objects across the inspected service.
- notifications_service.dart directly reads, updates, deletes, and inserts notifications; the insert path is at :175–180.
- announcements_service.dart directly inserts at :245–265, calls broadcast_announcement and directly updates publication fields at :287–333, and directly deletes at :348–353.
- UI role checks exist in Flutter, but they cannot be treated as authorization. Production RLS, grants, RPCs, and active-account checks are BLOCKED.

### Demo and client authorization

Local demo/fallback values remain in subscription, profile, academic, notification, announcement, exam, and course paths. Examples include:

- profile fallback at lib/features/profile/services/profile_service.dart:18–60;
- demo profile records and default account values at :147 and related presentation fallback paths;
- download authorization boolean at lib/features/courses/services/download_service.dart:192–201;
- demo lesson/course data at lib/features/courses/services/academic_service.dart:52–131;
- demo notification and announcement records in their respective services.

These are confirmed local observations and do not by themselves prove a production bypass. They do require release-build exclusion and fail-closed tests.

## 9. Production-versus-local comparison

| Area | Local evidence | Production evidence | Classification | Impact |
| --- | --- | --- | --- | --- |
| Core tables and columns | 17 migrations define or alter the objects | None obtained | BLOCKED | Cannot confirm schema compatibility |
| Migration records | Duplicate and conflicting local files | None obtained | BLOCKED | Cannot determine applied order |
| Lesson RLS and grants | Competing local metadata and direct-table definitions | None obtained | BLOCKED | Cannot confirm protected-column boundary |
| get_lesson_secure_content | Several local definitions; 20261115 is the latest local access design | None obtained | BLOCKED | Cannot confirm actual access sequence |
| Payment RPCs | Multiple local definitions, including hardened and older variants | None obtained | BLOCKED | Cannot confirm admin actor validation |
| Account status | Local plan/migrations reference controls, but baseline function bodies vary | None obtained | BLOCKED | Cannot confirm suspension/deactivation denial |
| Teacher permissions | Three distinct local objects/designs | None obtained | BLOCKED | Cannot confirm production separation |
| Q&A | Local tables, policies, triggers, and direct Flutter service paths | None obtained | BLOCKED | Cannot confirm ownership/moderation boundaries |
| Notifications/announcements | Local policies/functions and direct Flutter paths | None obtained | BLOCKED | Cannot confirm server-side actor/audience checks |
| Storage | Local private bucket and policy declarations | None obtained | BLOCKED | Cannot confirm direct object bypass resistance |
| Entitlements | Architecture and client restrictions documented; no confirmed local entitlement table/function | None obtained | UNVERIFIED/BLOCKED | Cannot confirm previous-open implementation |

## 10. Existing finding reconciliation

All existing IDs remain preserved in the master register. No existing finding is marked resolved by this Phase 2 run.

| Register | Preserved IDs | Phase 2 evidence result |
| --- | --- | --- |
| Database findings | DB-001–DB-035 | Existing local and historical evidence preserved; production status remains UNVERIFIED or BLOCKED unless a prior direct production observation was explicitly retained |
| Flutter findings | FL-001–FL-022 | Current local source confirms the direct paths, fallback paths, and media/download observations cited by the register; production exploitability remains unverified |
| Work packages | WP-00–WP-10 | Dependencies and gates remain active; no implementation gate is passed by documentation alone |
| Gates | Gates 0–5 | Gate evidence requirements remain open where production schema, grants, Storage, or runtime authorization evidence is missing |

Specific Phase 2 cross-references:

- DB-002, DB-003: duplicate local versions and unavailable production history.
- DB-007, FL-001: listing and single-lesson metadata queries remain distinct from the secure RPC.
- DB-008, DB-009, DB-019, DB-021: secure content, media, entitlement, and Storage behavior remain production BLOCKED.
- DB-023: local JWT-claim reason source; production enforcement BLOCKED.
- DB-024 and DB-025: guest metadata and public-free authorization remain target rules, not production proof.
- DB-026: suspended-admin self-reactivation production paths BLOCKED.
- DB-027 and FL-021: direct Flutter lesson writes confirmed locally; production RLS/grants BLOCKED.
- DB-028 and DB-035: teaching_assignments and the two separate permission structures remain distinct; production use BLOCKED.
- DB-029–DB-034 and FL-022: administrator overview, Q&A, notifications, announcements, and language policy remain local-only or unverified for production.

## 11. New findings

No additional unique security finding was created in Phase 2. The newly collected local observations map to existing DB-001–DB-035 and FL-001–FL-022 findings. Creating a new ID solely for the inability to obtain production evidence would duplicate the existing migration-history, Storage, entitlement, and production-verification findings.

## 12. Unverified evidence and blockers

The following remain unavailable and must not be inferred:

1. Actual production project identity and PostgreSQL version.
2. Production schemas, columns, constraints, indexes, and foreign keys.
3. Production migration-history table and recorded versions.
4. Production RLS enabled/forced status and exact policies.
5. Production table, column, Storage, and function grants.
6. Production function definitions, owners, search_path, SECURITY DEFINER state, and EXECUTE privileges.
7. Production triggers for profile creation, account status, lesson access reasons, entitlement lifecycle, Q&A, notifications, and announcements.
8. Production Storage bucket privacy, MIME/size configuration, object policies, and direct-object behavior.
9. Production Auth provider configuration and session/account status behavior.
10. Production payment approval, subscription expiry, entitlement creation/revocation, and active-admin behavior.
11. Production teacher verification, teacher_permissions, qa_teacher_subject_permissions, and teaching_assignments relationships.
12. Production behavior for suspended/deactivated users across lesson content, Q&A reads, notifications, announcements, and Storage.
13. Production signed URL issuance, lifetime, leakage, and revocation behavior.

Safe evidence required later is a verified read-only production catalog inspection and dashboard inspection under the correct project identity. No business RPC invocation is required for that evidence.

## 13. Pending business and security decisions

The existing decision register remains authoritative. Phase 2 does not settle:

- initial student account status;
- suspended/deactivated read behavior for Q&A, notifications, and announcements;
- separate moderator role;
- online previous-open entitlement behavior after suspension, academic-level change, archival, revocation, or reinstatement;
- offline entitlement duration and expiry;
- teacher access scope;
- subscription transfer, refund, duplicate approval, and cancellation behavior;
- notification retention/deletion;
- announcement recipient behavior for suspended/deactivated accounts.

## 14. Recommended remediation priorities

1. Re-establish verified production identity and obtain a read-only schema/RLS/grants/functions/triggers/Storage evidence package.
2. Reconcile the 17 local migrations against production before any push, repair, replay, or migration creation.
3. Resolve the duplicate 20261105 versions and dependency ordering conflicts in a non-production plan.
4. Confirm the one authoritative production definition and grants for get_lesson_secure_content, can_access_lesson_media, payment RPCs, is_admin, teacher authorization, and profile creation.
5. Confirm the lesson metadata/protected-column boundary and the Storage-to-lesson authorization linkage.
6. Confirm active account-status enforcement for students, teachers, and administrators.
7. Replace or protect direct Flutter lesson, Storage, notification, announcement, and Q&A writes with approved server-side authorization boundaries.
8. Remove production-capable demo fallback paths and ensure unavailable states fail closed for paid content.
9. Resolve entitlement revocation/suspension decisions before implementing entitlement lifecycle or offline access.
10. Run the complete security and regression plan only against a controlled non-production environment before production deployment review.

## 15. Master-plan documentation update

Updated authoritative file:

C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.md

Backup created before this update:

C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-phase2-20261116-210341.md

This Phase 2 section records:

- audit date and inspection limitations;
- authoritative-plan verification;
- six-area completion table;
- local production-schema expectation manifest;
- complete 17-file migration reconciliation;
- local RLS, grants, RPC, function, trigger, Storage, Auth, role, subscription, Q&A, notification, announcement, and Flutter evidence;
- production-versus-local classifications;
- existing finding cross-reconciliation;
- blockers, pending decisions, remediation order, and readiness status.

The earlier master-plan sections, finding IDs, evidence classifications, decisions, pending decisions, dependencies, tests, gates, and rollback requirements were not deleted, renumbered, merged, or silently downgraded.

## 16. Safety confirmation

| Action | Performed? |
| --- | --- |
| Production data modified | NO |
| SQL write executed against production | NO |
| Migration applied, repaired, replayed, or pushed | NO |
| RLS policy or database grant changed | NO |
| Function or trigger changed | NO |
| Storage bucket, object, or policy changed | NO |
| Authentication setting changed | NO |
| Application source code modified | NO |
| SQL migration file modified | NO |
| Production secrets, tokens, or private records exposed | NO |

Only the existing local master-plan documentation was updated, and the timestamped local backup above was created.

## 17. Final Phase 2 readiness status

| Readiness dimension | Status | Reason |
| --- | --- | --- |
| Documentation readiness | READY FOR REVIEW | Phase 2 evidence section is recorded without overwriting historical findings |
| Local implementation readiness | PARTIALLY READY | Local conflicts and paths are identified, but product decisions and contract lock remain |
| Production security evidence readiness | NOT READY | Production identity and catalog/Storage evidence were blocked |
| Full implementation readiness | NOT READY | Authorization boundaries, entitlement lifecycle, and production comparisons are unresolved |
| Deployment readiness | NOT READY | No production migration or deployment is authorized |

Phase 2 is complete to the maximum safe evidence boundary for this run. The application must not be called secure or production-ready based on this documentation-only result.

---

# PHASE 3.1 — IMPLEMENTATION ROADMAP PREPARATION

Roadmap date: 2026-11-16 (Africa/Nairobi)

Status: planning only. No implementation, migration execution, production write, deployment, or Supabase configuration change is authorized by this section.

## 3.1.1 Roadmap purpose and preservation rules

This roadmap uses the existing consolidated master plan and the complete Phase 2 read-only evidence section. It does not restart the audit and does not replace historical findings.

The following remain unchanged and preserved:

- DB-001 through DB-035;
- FL-001 through FL-022;
- WP-00 through WP-10;
- Gates 0 through 5;
- all severity levels, evidence classifications, dependencies, approved decisions, unresolved decisions, tests, rollback requirements, and production restrictions.

Production behavior is not inferred from local SQL or Flutter code. All production evidence requirements below remain open until the correct production project is identified and inspected safely.

## 3.1.2 Roadmap status vocabulary

- PREPARE LOCALLY — documentation, contract design, test design, static inspection, and non-production scaffolding may be prepared without changing production.
- PRODUCTION EVIDENCE REQUIRED — implementation must wait for direct production schema, grant, policy, function, trigger, Storage, or Auth evidence.
- BUSINESS/SECURITY DECISION REQUIRED — implementation must wait for the relevant project-owner decision.
- EXPLICIT EXECUTION APPROVAL REQUIRED — even after design and evidence gates pass, the owner must explicitly approve the actual file, database, Supabase, or deployment change.
- BLOCKED — the prerequisite evidence or decision is currently unavailable.

No package in this roadmap is considered complete merely because its design is documented.

## 3.1.3 Priority and dependency overview

| Priority | Work package | Main purpose | Criticality | Security impact | Depends on | Current status |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | WP-11 | Freeze contracts and reconcile production evidence | Critical | Prevents implementing against the wrong schema or project | Phase 2; correct production identity | PREPARE LOCALLY / PRODUCTION BLOCKED |
| 1 | WP-12 | Normalize migration and function order | Critical | Prevents conflicting definitions and unsafe replay | WP-11; production manifest | PREPARE LOCALLY; execution approval required |
| 2 | WP-13 | Establish account, role, active-admin, RLS, and RPC foundation | Critical | Protects every privileged operation | WP-11, WP-12, PO-001/006 | PRODUCTION EVIDENCE and DECISIONS REQUIRED |
| 3 | WP-14 | Implement shared lesson, metadata, and Storage authorization | Critical | Protects paid lesson text, PDF, audio, and video | WP-13; Batch B/C decisions | PRODUCTION EVIDENCE REQUIRED |
| 4 | WP-15 | Harden payments, subscriptions, expiry, and entitlements | Critical | Prevents fabricated approval or cross-lesson access | WP-13/14; PO-002–PO-008 | DECISIONS and PRODUCTION EVIDENCE REQUIRED |
| 5 | WP-16 | Harden Auth, registration, configuration, and fallback boundaries | High | Prevents orphan accounts, role drift, and unsafe unavailable states | WP-13; PO-001/006 | PRODUCTION EVIDENCE REQUIRED |
| 6 | WP-17 | Secure teacher administration and Q&A authorization | High | Prevents unauthorized teaching scope, answers, attachments, and moderation | WP-13/14; PO-007 and moderator decision | DECISIONS and PRODUCTION EVIDENCE REQUIRED |
| 7 | WP-18 | Secure notifications and announcements | High | Prevents forged recipients, unauthorized broadcasts, and direct publication bypass | WP-13; Q&A/payment event contracts | PRODUCTION EVIDENCE REQUIRED |
| 8 | WP-19 | Integrate Flutter with trusted boundaries and remove production fallbacks | High | Prevents UI/client booleans or demo data from becoming authorization | WP-14–WP-18 | LOCAL PREPARATION SAFE; implementation gated |
| 9 | WP-20 | Integrated security, regression, release, and rollback validation | Critical | Demonstrates the complete system is fail-closed | WP-11–WP-19 | BLOCKED until preceding packages |

## 3.1.4 Dependency map

The required dependency order is:

WP-11 → WP-12 → WP-13 → WP-14 → WP-15 → WP-16 → WP-17/WP-18 → WP-19 → WP-20

WP-17 and WP-18 may be designed in parallel after WP-13, but their implementation must use the active-account and active-administrator boundaries established by WP-13.

WP-15 cannot create entitlement tables, lifecycle functions, or offline behavior until the product owner resolves the online revocation/suspension decisions in PO-008 and the related PO-002–PO-006 decisions.

WP-19 cannot remove or replace Flutter authorization paths safely until the server contracts from WP-13–WP-18 are stable and tested in a controlled non-production environment.

WP-20 cannot certify deployment while production migration history, schema, grants, Storage, and RPC evidence remain blocked.

## 3.1.5 Unresolved implementation register

| Issue area | Findings | Criticality | Security impact | Dependencies | Production evidence required | Testing required | Rollback concern |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Migration history and duplicate versions | DB-002, DB-003 | Critical | Wrong order can leave weaker policies or older RPCs active | WP-11 before WP-12 | Remote migration records and object definitions | History/object comparison; no repair | Never replay or repair without backup and approval |
| Core function competition | DB-008, DB-009, DB-023, DB-027 | Critical | A weaker function or grant may replace the intended boundary | WP-12, WP-13, WP-14 | Exact production definitions, owners, search_path, EXECUTE grants | Function contract tests and negative authorization tests | Preserve prior definitions until replacement is verified |
| Profile and account status | DB-011, DB-012, DB-013, DB-026 | Critical | Self-escalation, suspended access, and self-reactivation risk | WP-13; PO-001/006 | profiles columns, policies, triggers, active-admin logic | Role/status mutation and suspended-access tests | Preserve existing users and audit history |
| Lesson metadata/protected content | DB-005, DB-007, DB-024, DB-025, FL-001, FL-002 | Critical | Direct table access can expose paid content fields | WP-13, WP-14 | lessons grants, columns, RLS, metadata interface | Guest/free/paid metadata and content tests | Keep old protected columns inaccessible during cutover |
| Shared media authorization | DB-009, DB-010, DB-021, FL-003–FL-006, FL-019 | Critical | PDF/audio/video or direct objects may bypass lesson policy | WP-14 | bucket privacy, object policies, path linkage, URL issuance | Cross-user/path/subscription/suspension tests | Revoke or disable unsafe media paths before enabling new path |
| Payments and subscription state | DB-014, DB-015, DB-016, DB-019, DB-020 | Critical | Client or weak RPC could grant approval or expiry | WP-13, WP-15; PO-002–PO-006 | payment/subscription schema, RPC definitions, grants, audit | pending/rejected/expired/approved, duplicate approval, admin actor tests | Preserve statuses and approval audit; no destructive data rewrite |
| Online entitlement | DB-019, DB-020, PO-004, PO-005, PO-008 | Critical | Entitlement could grant another lesson or bypass suspension | WP-13–WP-15; decisions first | Existing tables/functions/triggers or confirmed absence | First-open, same-lesson reopen, other-lesson denial, suspension/revocation | Entitlement issuance must be reversible and audited |
| Registration/Auth | DB-016–DB-018, FL-014, FL-016, FL-017 | High | Orphan Auth accounts, wrong academic links, or role drift | WP-13, WP-16; PO-001 | Auth trigger, profile policies, provider behavior | Signup failure, duplicate, missing profile, session restoration | Do not delete users; use recovery/administrative reconciliation |
| Teacher permissions and assignments | DB-028, DB-035, FL-011, FL-012 | High | Teacher may obtain unrelated course/Q&A scope | WP-13, WP-17; PO-007 | Three production tables and their grants/policies | Verification, assignment dates, cross-scope denial | Preserve verification and assignment history |
| Q&A | DB-030–DB-032, FL-013 | High | Private questions, attachments, reports, or moderation may leak | WP-13, WP-14, WP-17; moderator decision | Q&A tables, policies, functions, Storage | Ownership, teacher subject scope, private/public, attachment tests | Preserve question/answer/version/history records |
| Notifications | DB-033 | High | Client could forge recipient or notification category | WP-13, WP-18 | Insert grants, triggers/RPCs, recipient policies | Own-read, recipient spoofing, read-state, event tests | Keep existing records; disable unsafe insert path before cutover |
| Announcements | DB-034 | High | Unauthorized publication, targeting, duplicate broadcast | WP-13, WP-18 | broadcast function, direct-write grants, audience policies | Active-admin, audience, draft, duplicate delivery tests | Preserve drafts and publication audit |
| Demo/fallback behavior | FL-007–FL-010, FL-020 | High | Local demo data may appear as real authorization/content | WP-19 | Release configuration and build pipeline evidence | Production-build scan and backend-unavailable tests | Keep fixtures isolated; do not restore fallback authorization |
| Content language policy | FL-022 | Medium | Silent machine translation may misrepresent religious content | WP-19 | Available language variants and release behavior | Missing-language and RTL tests | Preserve original content and explicit unavailable state |

## 3.1.6 Work-package register

### WP-11 — Contract freeze and production-evidence reconciliation

Objective:

Create the implementation contract from the Phase 2 evidence without changing the application or database.

Existing problems and findings:

DB-002, DB-003, DB-008–DB-010, DB-019–DB-021, DB-023–DB-035, FL-001–FL-022, and Phase 2 production BLOCKED classifications.

Exact scope:

- Reconfirm the target Supabase project identity.
- Produce a read-only production schema, migration, RLS, grants, function, trigger, Storage, and Auth manifest.
- Compare production objects with the 17 local migration files.
- Record the actual PostgreSQL version.
- Record which local definitions are historical, local-only, conflicting, or reflected in production.
- Freeze approved versus unresolved product decisions.

Files and objects involved:

- Existing master plan at the authoritative path.
- supabase/config.toml.
- All files under supabase/migrations.
- public.profiles, lessons, courses, subscriptions, payments, Q&A, notifications, announcements, Storage metadata, and relevant functions.

Proposed changes:

No production or source change. Prepare only a read-only evidence package, manifest, and contract matrix.

Required tests/validation:

- All DB-001–DB-035 and FL-001–FL-022 remain present.
- Production identity matches the owner-confirmed project.
- No private rows or secrets are retrieved.
- Every production classification has a direct evidence source.

Acceptance criteria:

- Production identity and database version are verified.
- Migration history is directly observed or explicitly marked unavailable.
- Each critical object is MATCH, DIFFERENT, MISSING, or UNKNOWN.
- No implementation gate is passed by assumption.

Rollback:

Documentation-only. Restore the Phase 3.1 backup if the roadmap text is incorrect. No database rollback applies.

Required approval:

Read-only production inspection approval is required before obtaining direct production catalog evidence.

Status:

PREPARE LOCALLY: yes. PRODUCTION EVIDENCE: required. IMPLEMENTATION: not authorized.

### WP-12 — Migration and competing-definition normalization

Objective:

Prepare a safe, non-production migration plan after WP-11 identifies the actual production state.

Existing problems and findings:

DB-002, DB-003, DB-008, DB-009, DB-023, DB-027, DB-028, DB-035, and the Phase 2 migration table.

Exact scope:

- Resolve the four duplicate 20261105 version files.
- Resolve the cloud-core dependency on academic_years from 20261116.
- Reconcile Q&A and teacher-permission dependencies.
- Identify the final intended definition of every repeated RPC and policy.
- Separate additive changes from destructive or data-migration changes.
- Prepare a migration order and rollback plan without executing it.

Files and objects involved:

- All 17 files under supabase/migrations.
- Duplicate 20261105 files.
- 20261113180000_cloud_core_bundle.sql.
- 20261114170000_teacher_permissions.sql.
- 20261114180000_qa_teacher_verification_enforcement.sql.
- 20261115_lesson_access_authorization.sql.
- 20261116_registration_academic_years.sql.

Proposed changes:

Only prepare a reviewed migration sequence and a non-production replay plan. Do not rename, edit, apply, repair, or replay migrations in this package.

Required tests/validation:

- Static dependency graph.
- Duplicate-version detection.
- Shadow/non-production migration replay after explicit approval.
- Schema diff against the WP-11 production manifest.
- Function signature and grant diff.

Acceptance criteria:

- No duplicate migration version remains in the proposed sequence.
- Every migration dependency is ordered before its consumer.
- Every replacement function has one final definition.
- A tested rollback/recovery plan exists.

Rollback:

Discard the proposed sequence. Do not alter the current migration directory until a separate implementation approval is granted.

Required approval:

Explicit approval is required before editing migration filenames or contents, replaying locally, or applying anything to Supabase.

Status:

PREPARE LOCALLY: design only. EXECUTION: blocked pending WP-11 and approval.

### WP-13 — Database identity, account status, RLS, grants, and active-admin foundation

Objective:

Create one authoritative server-side identity and account-status boundary for all later operations.

Existing problems and findings:

DB-011–DB-013, DB-026, DB-030–DB-035, FL-011–FL-014, and the local is_admin/account-status evidence.

Exact scope:

- Protect role, account_status, status_changed_at, status_changed_by, and status_reason.
- Define active administrator checks.
- Prevent self-role escalation and suspended-admin self-reactivation.
- Define active student and teacher access behavior.
- Restrict direct table grants and privileged RPC EXECUTE grants.
- Preserve audit history.

Files and objects involved:

- Local profile model and AuthProvider.
- supabase migrations defining profiles and account controls.
- public.profiles, is_admin(), profile triggers, account-status RPCs, teacher verification, and administrative audit objects.

Proposed changes:

- Use auth.uid() as the actor.
- Require active account status for privileged operations.
- Move sensitive profile changes behind controlled server functions.
- Keep public-free read rules separate from authenticated protected rules.
- Apply least-privilege table, column, and function grants.

Required tests:

- Student cannot change role or protected registration fields.
- Teacher cannot grant permissions or assignments.
- Suspended student/teacher/admin behavior is tested separately.
- Suspended admin cannot self-reactivate.
- Active admin can perform only approved administrative operations.
- Audit records contain actor, target, old state, new state, timestamp, and reason where required.

Acceptance criteria:

- One verified active-admin predicate is used consistently.
- All privileged writes derive actor identity from auth.uid().
- Direct client role/status writes are denied.
- Account status is enforced server-side for protected content and privileged operations.

Rollback:

Use additive policy/RPC deployment with old paths retained until the new path is verified. Restore the prior policy/function definition only through an approved non-production rollback rehearsal; preserve audit records and user data.

Required approval:

PO-001 and PO-006 decisions plus explicit database/security implementation approval.

Status:

PRODUCTION EVIDENCE and BUSINESS DECISIONS REQUIRED.

### WP-14 — Safe lesson metadata, shared lesson authorization, and private media

Objective:

Make one server-side decision control text, PDF, audio, video, downloads, and external media.

Existing problems and findings:

DB-005, DB-007–DB-010, DB-024, DB-025, DB-029, DB-031, FL-001–FL-006, FL-019, and Batch B/C design requirements.

Exact scope:

- Expose metadata without content_text, storage_path, or unrestricted external_url.
- Enforce public_free, authenticated_free, and subscription_required in the database.
- Require publication and course eligibility.
- Apply active account, academic-level, teacher-assignment, admin, subscription, and entitlement rules consistently.
- Validate Storage object path to lesson UUID.
- Prevent direct public object access and object substitution.
- Define signed URL issuance and expiration.

Files and objects involved:

- public.lessons and its metadata/protected columns.
- get_lesson_secure_content().
- can_access_lesson_media() or its approved replacement.
- lesson-media bucket and storage.objects policies.
- lib/features/courses/services/academic_service.dart.
- lesson model, lesson details/player/readers, audio/video/PDF services, and download_service.dart.

Proposed changes:

- Use a safe metadata view or approved metadata RPC after production compatibility is verified.
- Use a shared authorization helper or coordinated functions.
- Return protected content only after successful authorization.
- Keep free content available only where its access level is authoritatively known.
- Remove client subscription/admin booleans from the authorization boundary.
- Deny external paid-content bypasses or require an approved server-controlled external-media policy.

Required tests:

- Guest public_free access.
- Guest denial for authenticated_free and subscription_required.
- Authenticated active student authenticated_free access.
- Academic-level mismatch denial.
- Pending, rejected, expired, and absent subscription denial for paid first-open.
- Approved unexpired subscription access.
- Teacher assignment and admin access.
- Suspended/deactivated protected-content denial.
- Cross-lesson Storage path substitution denial.
- PDF/audio/video/download parity.
- Signed URL expiry and post-revocation behavior.

Acceptance criteria:

- Ordinary listings never return protected columns.
- The same decision controls text and all media.
- Paid content fails closed when the backend cannot verify access.
- Free content remains available under its authoritative policy.
- No client field, lesson number, demo flag, or boolean is sufficient to unlock paid content.

Rollback:

Deploy metadata and secure-content boundaries compatibly. Keep protected columns unavailable to ordinary roles throughout migration. Revert the client only to an already secure contract, never to public paid-media URLs or direct protected-column reads.

Required approval:

Explicit database, Storage, and Flutter security approval after WP-11 production evidence. No production policy or grant change is authorized here.

Status:

PRODUCTION EVIDENCE REQUIRED.

### WP-15 — Payment, subscription, and entitlement authority

Objective:

Ensure only the trusted database can approve, expire, reject, or create a same-lesson previous-open entitlement.

Existing problems and findings:

DB-014–DB-020, DB-025, FL-005, FL-006, FL-010, and PO-002–PO-008.

Exact scope:

- Payment submission remains pending until server/admin approval.
- Approval/rejection requires active authenticated administrator identity.
- Preserve pending, approved, rejected, and expired status.
- Re-fetch authoritative subscription state after approval.
- Never generate approved status or expiry locally.
- Define online previous-open entitlement lifecycle.
- Prevent entitlement transfer, first-time post-expiry access, other-lesson access, or automatic offline access.

Files and objects involved:

- public.payments, annual_subscriptions, subscription_settings.
- approve_student_payment(), reject_student_payment(), has_active_annual_subscription().
- Future entitlement table/function only after decisions.
- lib/features/subscriptions/services/subscription_service.dart.
- subscription_provider.dart, AuthProvider/profile loading, payment screens, lesson access.

Proposed changes:

- Keep approval/rejection RPC-only.
- Derive actor from auth.uid() and verify active admin status.
- Use database timestamps and expiry values.
- Create an entitlement only after independently validating identity, active account, academic eligibility, publication, access level, subscription, and successful access to that exact lesson.
- Keep entitlement creation, modification, and claiming server-only.
- Re-fetch status from the database after successful payment approval.

Required decisions:

PO-002 offline expiry, PO-003 offline duration, PO-004 academic-level changes, PO-005 archival, PO-006 account transitions, and PO-008 online entitlement revocation/suspension/reinstatement.

Required tests:

- Pending, rejected, expired, approved, absent, and duplicate payment states.
- Non-admin, inactive-admin, and mismatched-admin approval attempts.
- Approval failure does not create local approval.
- Backend unavailable denies paid content.
- Same-lesson reopen after expiry only when entitlement policy permits.
- First-time post-expiry and different-lesson access denied.
- Suspended/deactivated behavior matches the approved decision.
- Entitlement cannot be created or changed by the client.

Acceptance criteria:

- No local approval or expiry can unlock paid content.
- Database status remains authoritative.
- Every entitlement is bound to user, exact lesson, academic context as approved, and audit record.
- Payment approval is followed by authoritative status fetch.

Rollback:

Do not delete subscription or payment records. Use additive state transitions, preserve audit history, and disable new entitlement issuance if validation fails. Offline content must remain inaccessible when its trusted entitlement cannot be verified.

Required approval:

All listed product decisions plus explicit security and database implementation approval.

Status:

BLOCKED until decisions and production evidence are complete.

### WP-16 — Authentication, registration, configuration, and fallback boundary

Objective:

Make Auth lifecycle, profile creation, configuration failure, and unavailable states consistent and fail closed.

Existing problems and findings:

DB-016–DB-018, FL-007–FL-010, FL-014, FL-016, FL-017, and the configuration audit.

Exact scope:

- Confirm the intended phone/email Auth provider and recovery method.
- Ensure Auth profile creation is atomic or has a safe recovery process.
- Validate academic-level, academic-year, kebele, and village relationships server-side.
- Restore sessions only after loading a database-authorized profile.
- Clear local state on logout and account transitions.
- Remove authorization-relevant demo fallbacks from production builds.
- Define explicit unavailable/error state for missing configuration.

Files and objects involved:

- lib/core/config/supabase_config.dart.
- lib/main.dart.
- lib/features/auth/services/supabase_auth_service.dart.
- lib/features/auth/providers/auth_provider.dart.
- registration screens and location service.
- profile service/models.
- Auth profile triggers and profile RLS/policies.

Proposed changes:

- Supply configuration only through an approved build pipeline.
- Do not place secrets or service-role credentials in Flutter.
- Keep the anon/public key limited to client use.
- Fail closed for registration and paid access when Supabase is unavailable.
- Make Auth/profile creation behavior explicit for confirmation-required flows.

Required tests:

- Missing configuration.
- Invalid configuration.
- Session restoration with valid profile.
- Auth user with missing profile.
- Registration validation and duplicate submission.
- Profile creation failure recovery without silent orphan acceptance.
- Logout and account switching.
- Password/phone recovery according to the approved provider.
- Release build contains no demo authorization path.

Acceptance criteria:

- Production builds cannot silently use demo authorization.
- Every authenticated user has a database-authorized profile before protected access.
- Auth failure messages preserve important failure categories without exposing secrets.

Rollback:

Retain the old safe unavailable behavior while replacing fallback flows. Do not delete Auth users or profiles during rollback; use controlled reconciliation.

Required approval:

Provider/recovery product decision and explicit Auth/configuration implementation approval.

Status:

PRODUCTION EVIDENCE and provider decision REQUIRED.

### WP-17 — Teacher administration and Q&A authorization

Objective:

Separate teacher verification, broad permission keys, Q&A subject permissions, teaching assignments, and moderation authority.

Existing problems and findings:

DB-028, DB-030–DB-032, DB-035, FL-011–FL-013, PO-007, and the unresolved moderator-role decision.

Exact scope:

- Verify teacher registration and approval.
- Enforce active verified teacher status.
- Keep teacher_permissions, qa_teacher_subject_permissions, and teaching_assignments separate.
- Restrict assignment changes to active administrators.
- Apply start/end dates and lesson/course matching.
- Protect Q&A ownership, private visibility, answer history, feedback, reports, and attachments.
- Do not invent a moderator role.

Files and objects involved:

- public.teacher_verifications.
- public.teacher_permissions.
- public.qa_teacher_subject_permissions.
- public.teaching_assignments.
- Q&A tables, functions, triggers, and Storage attachments.
- teacher_admin_service.dart, staff_permission_service.dart, qa_service.dart, and Q&A screens.

Proposed changes:

- Use server-side checks for active verified teacher and exact subject/assignment scope.
- Require active admin for grants/revocations and preserve audit history.
- Keep suspended users denied for privileged operations.
- Leave suspended-user read behavior and moderator role as explicit decisions.

Required tests:

- Teacher verification states.
- Assignment before start, during active period, and after expiry.
- Cross-course and cross-subject denial.
- Teacher cannot grant self-permissions.
- Student ownership and private Q&A visibility.
- Public approval and sanitized content.
- Attachment ownership and object substitution.
- Report/review paths without assuming a moderator role.

Acceptance criteria:

- No permission table substitutes for another.
- Teacher access is limited to verified active assignments.
- Q&A writes and moderation are server-authorized and audited.
- Unresolved read/moderator decisions are not silently implemented.

Rollback:

Keep existing assignments and verification records. Disable new grants or route to the previous verified-safe path if the new checks fail; never broaden teacher access during rollback.

Required approval:

PO-007 and moderator-role/read-policy decisions plus explicit security implementation approval.

Status:

DECISIONS and PRODUCTION EVIDENCE REQUIRED.

### WP-18 — Notifications and announcements authorization

Objective:

Move notification and announcement authority from direct client mutation to validated server-side paths.

Existing problems and findings:

DB-033, DB-034, and the direct Flutter paths preserved in Phase 2.

Exact scope:

- Validate notification recipient, actor, category, related entity, and read-state ownership.
- Restrict announcement creation, editing, publication, audience targeting, and broadcast.
- Prevent draft visibility and duplicate broadcast delivery.
- Preserve notification and publication audit history.
- Keep suspended/deactivated recipient behavior undecided until explicitly approved.

Files and objects involved:

- public.notifications, announcements, device tokens, notification preferences.
- broadcast_announcement().
- notification and announcement triggers/RPCs.
- lib/features/notifications/services/notifications_service.dart.
- lib/features/notifications/services/announcements_service.dart.
- notification providers and screens.

Proposed changes:

- Use trusted server functions/triggers for system notifications.
- Use active-admin RPCs for announcement management.
- Derive actor from auth.uid().
- Validate audience membership server-side.
- Restrict ordinary users to their own read-state updates.

Required tests:

- Recipient spoofing denial.
- Own-notification read/update boundary.
- System event notification creation.
- Active-admin announcement creation/edit/publication.
- Suspended-admin denial.
- Audience targeting, draft visibility, duplicate prevention, and broadcast audit.

Acceptance criteria:

- Direct client inserts/edits cannot bypass server authorization.
- Notification and announcement records preserve actor/audience auditability.
- Pending suspended-recipient decisions remain explicitly unresolved.

Rollback:

Preserve existing records and draft states. Disable unsafe direct paths before enabling the replacement RPCs; do not bulk-delete notifications or announcements.

Required approval:

Explicit database and Flutter implementation approval after production policy evidence.

Status:

PRODUCTION EVIDENCE REQUIRED.

### WP-19 — Flutter integration and production fallback removal

Objective:

Make the Flutter client consume trusted server results without becoming an authorization authority.

Existing problems and findings:

FL-001–FL-022, DB-005, DB-007, DB-027, DB-029, and all Phase 2 local fallback observations.

Exact scope:

- Replace direct lesson metadata reads with the approved safe interface.
- Keep protected content behind the secure RPC.
- Route PDF, audio, video, text, downloads, and external media through the same authorization result.
- Remove client authorization booleans as security decisions.
- Replace direct lesson/Storage/admin notification/announcement writes with approved RPCs.
- Remove production-capable demo data and local approved-subscription paths.
- Preserve free content and explicit unavailable/error states.

Files and objects involved:

- academic_service.dart.
- lesson_model.dart and related providers.
- lesson details/player, text/PDF/audio/video screens.
- download_service.dart and audio_player_provider.dart.
- subscription_service.dart and subscription_provider.dart.
- profile, Auth, Q&A, notification, announcement, admin, and teacher services.

Proposed changes:

- Introduce typed metadata, protected-content, media-access, and unavailable states.
- Carry server-returned authorization context only as UI state, never as a self-asserted grant.
- Ensure production configuration cannot activate demo authorization.
- Keep localization and FL-022 language behavior separate from authorization.

Required tests:

- Backend unavailable for free and paid content.
- Every media type follows the same allow/deny result.
- Stale client booleans, altered lesson numbers, modified role strings, and demo IDs do not unlock paid content.
- Logout/account switch clears protected local state.
- Release build excludes demo protected content.
- Arabic RTL, Afaan Oromoo, localized errors, loading, unavailable, and accessibility states.

Acceptance criteria:

- No production screen can render protected content before server authorization.
- No direct protected-column query remains in ordinary listing paths.
- No local demo or status/expiry path unlocks paid content.

Rollback:

Use compatibility adapters only if they retain the secure server boundary. Never roll back to direct paid-content queries, public paid-media paths, or local approved subscriptions.

Required approval:

Explicit Flutter implementation approval after WP-14–WP-18 contracts are tested.

Status:

LOCAL PREPARATION SAFE; implementation depends on server packages.

### WP-20 — Integrated security, regression, release, and rollback validation

Objective:

Prove that the complete system satisfies the master-plan security acceptance criteria before deployment.

Existing problems and findings:

All DB-001–DB-035, FL-001–FL-022, WP-00–WP-19, and Gates 0–5.

Exact scope:

- Run static, unit, widget, integration, database, Storage, and controlled end-to-end tests.
- Validate migration order and rollback in non-production.
- Validate all role/account/subscription/content/media/Q&A/notification/announcement paths.
- Recheck production evidence after implementation, without using production writes as tests.

Required tests:

- Guest, student, teacher, administrator, suspended, deactivated, inactive, and expired-session states.
- Public-free, authenticated-free, subscription-required, pending, rejected, expired, and approved subscription states.
- Same-lesson previous-open entitlement and unauthorized other-lesson denial.
- Registration, profile, role, assignment, Q&A, attachment, notification, announcement, and Storage tests.
- Backend unavailable and configuration failure tests.
- Migration replay/diff/rollback tests in controlled non-production.
- Release artifact inspection for secrets, demo data, and unsafe URLs.

Acceptance criteria:

- Every critical finding has direct evidence of correction in the target environment.
- No Gate 0–5 condition is marked passed without its required evidence.
- Paid access fails closed and free access follows authoritative policy.
- Audit history and rollback procedures are demonstrated.
- Production deployment checklist is explicitly approved.

Rollback:

Use tested database and app rollback plans from WP-12–WP-19. Stop promotion if any security regression appears. Do not repair production migration history as an emergency shortcut.

Required approval:

Explicit release approval after test evidence, production verification, and all required product decisions are complete.

Status:

BLOCKED until WP-11–WP-19 are complete and evidence is reviewed.

## 3.1.7 Approval and decision matrix

| Work item | Safe to prepare locally | Requires production evidence | Requires business/security decision | Requires explicit execution approval |
| --- | --- | --- | --- | --- |
| WP-11 contract and evidence templates | Yes | Yes, to complete | Project identity confirmation | Yes before production inspection |
| WP-12 migration normalization plan | Yes | Yes, before final order | No new product decision, but security review required | Yes before file/migration changes |
| WP-13 account/RLS/grants design | Yes | Yes | PO-001, PO-006 | Yes before SQL or policy changes |
| WP-14 lesson/Storage design | Yes | Yes | Existing access and media decisions | Yes before RPC/RLS/Storage changes |
| WP-15 payment/entitlement design | Yes | Yes | PO-002–PO-008 | Yes before entitlement or subscription changes |
| WP-16 Auth/config/fallback design | Yes | Yes | Provider/recovery and initial-status decisions | Yes before app/Auth changes |
| WP-17 teacher/Q&A design | Yes | Yes | PO-007 and moderator/read-policy decisions | Yes before database/app changes |
| WP-18 notification/announcement design | Yes | Yes | Suspended-recipient and retention decisions | Yes before database/app changes |
| WP-19 Flutter integration plan | Yes | Contract evidence required | Depends on prior decisions | Yes before source edits |
| WP-20 test/release plan | Yes | Final production evidence required | All required decisions | Yes before deployment |

## 3.1.8 Recommended first implementation package

The recommended first package is WP-11, but only its preparation work is currently authorized.

WP-11 must come first because:

1. Production identity has not been reverified.
2. Production migration history is unavailable.
3. Four local migrations share version 20261105.
4. Core functions have competing local definitions.
5. RLS, grants, Storage, and Auth behavior cannot safely be inferred from local files.
6. Later packages would otherwise risk implementing against the wrong production schema or replacing a stronger production control with a weaker local definition.

The first production-bound code or SQL change must not begin until WP-11 produces a reviewed production manifest, WP-12 reconciles the migration/function order, and the owner explicitly approves the first implementation package. An independently isolated local-only slice may proceed only when the owner explicitly authorizes it and it does not depend on unresolved production state or product decisions.

## 3.1.9 Phase 3.1 readiness decision

Roadmap preparation: COMPLETE.

Implementation authorization: NOT GRANTED.

Production deployment authorization: NOT GRANTED.

The next safe action is to obtain the owner-approved, read-only production evidence required by WP-11, then return to the roadmap for package-level approval. No application code, SQL migration, Supabase setting, Storage policy, production record, or deployment was changed by this Phase 3.1 documentation update.

---

# PHASE 3.2 — WP-11 RESULTS: CONTRACT FREEZE AND PRODUCTION-EVIDENCE RECONCILIATION

Execution date: 2026-11-16 (Africa/Nairobi)

Scope executed: WP-11 only.

WP-12 through WP-20 were not executed. No application code, SQL, migration, database, Supabase, Storage, Auth, or production-data change was performed.

## 3.2.1 WP-11 acceptance status

| Acceptance criterion | Result | Evidence classification |
| --- | --- | --- |
| Production identity and database version are verified | Project identity is partially reconciled from prior direct owner-supplied evidence; current identity/session and PostgreSQL version were not reverified | PARTIALLY VERIFIED for identity; BLOCKED for database version |
| Migration history is directly observed or explicitly marked unavailable | Prior direct evidence recorded that supabase_migrations.schema_migrations was absent; current migration history was not re-observed | HISTORICAL EVIDENCE ONLY / current BLOCKED |
| Each critical object is classified MATCH, DIFFERENT, MISSING, or UNKNOWN | Historical cloud evidence classifies a limited baseline; later registration evidence shows a time-sequenced schema change; the complete current manifest remains unavailable | PARTIALLY COMPLETE |
| No implementation gate is passed by assumption | Confirmed; no implementation or deployment gate was marked passed | VERIFIED |

WP-11 status: **PARTIALLY COMPLETE — NOT ACCEPTED AS COMPLETE**.

Mandatory production evidence remains unavailable. The implementation contract is not frozen for execution.

## 3.2.2 Production project identity reconciliation

Available historical direct evidence identifies the intended hosted project as the owner-linked production project in the MAADDAA HARAASHII organization, with the masked reference homf…ncpm.

Evidence sources:

- docs/MAADDAA_HARAASHII_MASTER_PROJECT_DOCUMENTATION.md:241–243 records the owner-supplied project, organization, hosted URL, and production environment label.
- docs/MAADDAA_HARAASHII_MASTER_PROJECT_DOCUMENTATION.md:490–498 records prior read-only inspection through the owner's Supabase SQL Editor against the linked hosted project.
- docs/MAADDAA_HARAASHII_MASTER_PROJECT_DOCUMENTATION.md:500–506 records later registration-foundation verification against the same hosted project.
- docs/MAADDAA_HARAASHII_CHANGELOG.md:137–141 records the hosted registration-foundation deployment and its verified schema result.

Classification:

- Intended production project identity: **PRODUCTION PARTIALLY VERIFIED — HISTORICAL DIRECT EVIDENCE**.
- Current live session identity during this WP-11 run: **UNVERIFIED**. No current dashboard or database session was safely available.
- supabase/config.toml:6 project_id = maaddaa_harashii_app is a local Supabase CLI project identifier, not proof of the hosted project reference.
- No alternative production project was selected or connected.

Impact:

The historical project identity is sufficiently identified for evidence reconciliation, but a current production catalog snapshot is still required before implementation. The project reference must be rechecked at the beginning of any production operation.

## 3.2.3 Available production evidence and chronology

The evidence is time-sequenced and must not be collapsed into one timeless schema state.

| Evidence period/source | Observed production evidence | Classification | Implementation meaning |
| --- | --- | --- | --- |
| Prior direct cloud inspection recorded in master plan: lines 490–498 | Public tables were recorded as academic_levels, kebeles, villages, and profiles; academic_years, courses, lessons, payments, and subscriptions were recorded as absent; profiles lacked academic_year_id; migration-history relation was recorded absent | HISTORICAL EVIDENCE ONLY | This was a limited baseline, not a current complete schema |
| Later registration-foundation verification: master plan lines 500–506 and changelog lines 137–141 | academic_years and profiles.academic_year_id were recorded present; active-year policies, protected profile update behavior, and registration-link trigger were recorded verified | PRODUCTION PARTIALLY VERIFIED — HISTORICAL DIRECT EVIDENCE | Registration foundation appears to have changed the earlier baseline; exact migration-file mapping and current state still require recheck |
| Courses, lessons, payment/subscription tables, and Storage | The same later record states these remained intentionally undeployed | HISTORICAL EVIDENCE ONLY | WP-14 and WP-15 cannot assume these objects exist in production |
| PostgreSQL version | No direct production SHOW server_version evidence is available | BLOCKED | Local major_version = 17 cannot be used as production evidence |
| Current production state | No current read-only catalog result was obtained in this run | BLOCKED | No implementation may rely on the historical snapshot as current |

The earlier profile-policy observation and the later registration-foundation observation are treated as different points in time. They are not silently merged or discarded.

## 3.2.4 Migration reconciliation result

The local repository contains 17 migration files and four files with the duplicate 20261105 version:

- 20261105_academic_and_learning_materials.sql
- 20261105_auth_and_locations_schema.sql
- 20261105_notifications_and_announcements.sql
- 20261105_payment_and_subscriptions.sql

The remaining local versions are:

- 20261110_qa_module.sql
- 20261113_auth_and_content_security_hardening.sql
- 20261113180000_cloud_core_bundle.sql
- 20261113190000_reference_table_grants.sql
- 20261114_payment_schema_hardening.sql
- 20261114120000_email_dev_auth_compatibility.sql
- 20261114130000_admin_table_privileges.sql
- 20261114140000_admin_payments_notifications_access.sql
- 20261114160000_student_account_controls.sql
- 20261114170000_teacher_permissions.sql
- 20261114180000_qa_teacher_verification_enforcement.sql
- 20261115_lesson_access_authorization.sql
- 20261116_registration_academic_years.sql

| Migration group | Available production evidence | Classification | Impact |
| --- | --- | --- | --- |
| Four duplicate 20261105 files | Historical evidence says the hosted project was not tracked by supabase_migrations.schema_migrations; no current record is available | CONFLICTING LOCAL/HISTORICAL EVIDENCE | Cannot infer applied order or safely push the local directory |
| 20261110 Q&A module | No production Q&A catalog evidence | UNVERIFIED | WP-17 cannot assume Q&A tables or policies exist |
| 20261113 hardening and cloud-core files | No complete current production object/function/grant evidence; historical baseline said curriculum/payment/Storage objects were absent | UNVERIFIED / HISTORICAL EVIDENCE ONLY | Cannot treat local hardening as deployed |
| 20261114 payment/admin/teacher files | No production migration record or current object evidence | UNVERIFIED | Payment and teacher implementation remain blocked |
| 20261115 lesson-access authorization | Local file is explicitly a proposed/local migration; no production lesson/access evidence | LOCAL SOURCE VERIFIED ONLY | WP-14 cannot begin implementation |
| 20261116 registration academic years | Historical direct evidence records the registration foundation as applied and verified, but does not provide a current migration-history record or exact file checksum | SCHEMA EVIDENCE SUGGESTS APPLIED; MIGRATION RECORD UNVERIFIED | Recheck current object definitions before relying on it |

The production migration history is not trusted. No migration repair, push, replay, rename, or SQL write was performed.

## 3.2.5 Competing local definitions of critical RPCs

The following competing definitions were identified locally:

| Function | Local definitions | Material differences | Classification |
| --- | --- | --- | --- |
| get_lesson_secure_content(UUID) | 20261105_academic_and_learning_materials.sql:177; 20261113_auth_and_content_security_hardening.sql:118; 20261113180000_cloud_core_bundle.sql:190; 20261115_lesson_access_authorization.sql:195 | Earlier versions require broad subscription or use simple access levels; the 20261115 version adds course, role, academic-level, and teacher-assignment checks; none establishes confirmed production entitlement lifecycle | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| approve_student_payment(UUID, UUID, integer) | 20261105_payment_and_subscriptions.sql:188; 20261113_auth_and_content_security_hardening.sql:182; 20261113180000_cloud_core_bundle.sql:248; 20261114_payment_schema_hardening.sql:65 | Later local versions add authenticated-actor checks and hardened grants; older versions rely more heavily on the supplied administrator ID | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| reject_student_payment(UUID, UUID, text) | 20261105_payment_and_subscriptions.sql:292; 20261113_auth_and_content_security_hardening.sql:272; 20261113180000_cloud_core_bundle.sql:300; 20261114_payment_schema_hardening.sql:187 | Multiple bodies and grant definitions exist; production winner is unknown | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| has_active_annual_subscription(UUID) | 20261105_academic_and_learning_materials.sql:153; 20261113180000_cloud_core_bundle.sql:163 | Repeated definitions and unresolved null-expiry semantics | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| is_admin() | 20261105_auth_and_locations_schema.sql:102 | Local helper checks role = admin; active account status is not established in the body | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| can_access_lesson_media(text) | 20261113180000_cloud_core_bundle.sql:415 | Local helper checks path shape, publication, access level, authentication, and subscription but not the complete shared authorization contract | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| has_active_teaching_assignment(UUID, UUID, UUID) | 20261115_lesson_access_authorization.sql:165 | Local assignment helper checks approved teacher verification, active dates, course, and optional lesson | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| broadcast_announcement(UUID) | 20261105_notifications_and_announcements.sql:185 | Local broadcast function and direct Flutter publication paths coexist | LOCAL SOURCE VERIFIED ONLY; production UNKNOWN |
| Auth profile creation functions | 20261113_auth_and_content_security_hardening.sql:339; 20261114120000_email_dev_auth_compatibility.sql:13; 20261116_registration_academic_years.sql:116 | Multiple trigger/function approaches exist; historical evidence confirms a later registration trigger but current body is not verified | PARTIALLY VERIFIED HISTORICAL; current UNKNOWN |

No local definition was promoted to production authority. The final definition can only be identified through a current production catalog query or an owner-provided, verifiable deployment artifact.

## 3.2.6 RLS, grants, Storage, and Auth evidence

| Area | Available evidence | Classification | Remaining limitation |
| --- | --- | --- | --- |
| Profiles RLS | Historical direct evidence recorded self-update and role-protection behavior; later registration evidence recorded preservation of role and registration-link fields | PRODUCTION PARTIALLY VERIFIED — HISTORICAL | Current policy expressions and all column grants require recheck |
| Academic-year RLS | Historical direct evidence recorded public active-year reads and administrator management | PRODUCTION PARTIALLY VERIFIED — HISTORICAL | Current policy and grants require recheck |
| Courses/lessons RLS | No current direct production evidence; historical baseline recorded these objects absent | BLOCKED / HISTORICAL | Cannot implement lesson access against assumed production objects |
| Payment/subscription RLS | No current direct production evidence; historical baseline recorded objects absent | BLOCKED / HISTORICAL | Cannot confirm status protection or admin RPC execution |
| Q&A RLS | No direct production evidence | BLOCKED | WP-17 blocked |
| Notifications/announcements RLS | No current direct production evidence | BLOCKED | WP-18 blocked |
| Function definitions and EXECUTE grants | No current catalog evidence; local search_path/grant hardening is not production evidence | BLOCKED | Cannot identify the active RPC implementation |
| Storage bucket and object policies | Historical baseline states curriculum, payment, and Storage authorization remained undeployed; no current bucket/policy evidence | BLOCKED / HISTORICAL | WP-14 blocked |
| Auth provider and profile trigger | Historical registration trigger evidence exists; current Auth settings/provider/session behavior unavailable | PARTIALLY VERIFIED HISTORICAL | Phone/email provider and current trigger body require recheck |

No production function, security-definer RPC, Storage policy, or business RPC was invoked during WP-11.

## 3.2.7 Frozen implementation contract and blockers

The following contract points are frozen for design purposes only:

- Database authority remains required for role, account status, lesson access, subscription approval, expiry, entitlement, teacher scope, Q&A moderation, notifications, and announcements.
- Public-free, authenticated-free, and subscription-required remain separate access categories.
- Protected lesson content and all associated media require one shared server-side decision.
- Entitlements, if implemented, must be created only by the server after successful identity, account, eligibility, publication, subscription, and lesson-access validation.
- teacher_permissions, qa_teacher_subject_permissions, and teaching_assignments remain distinct.
- No client boolean, lesson number, demo record, or local subscription state is an authorization boundary.

Remaining blockers and implementation impact:

1. Current production project/session is not reverified. Impact: no production operation may begin.
2. Production PostgreSQL version is unknown. Impact: view/RPC/migration compatibility cannot be finalized.
3. Current migration history is unavailable and historically untracked. Impact: WP-12 cannot safely normalize or apply migrations.
4. Current schema after the registration-foundation change is unknown. Impact: WP-13–WP-18 cannot assume object presence.
5. Active production definitions of critical RPCs are unknown. Impact: no function replacement or client integration can be approved.
6. Current RLS, table/column grants, function EXECUTE grants, and Storage policies are unknown. Impact: protected-content and admin boundaries remain unverified.
7. Current Auth provider and trigger behavior are unknown. Impact: WP-16 registration and login changes remain blocked.
8. Product decisions PO-001–PO-008 remain unresolved where identified in the master plan. Impact: entitlement, offline, suspension, teacher, moderator, and notification behavior cannot be finalized.

## 3.2.8 WP-11 validation performed

- Confirmed the authoritative master plan contains DB-001–DB-035, FL-001–FL-022, WP-00–WP-20, Gates 0–5, and Phase 2.
- Reused existing Phase 2 production observations instead of repeating the same live investigation.
- Reconciled the historical production identity, earlier baseline schema, later registration verification, and local project identifier.
- Enumerated all 17 local migration files and the four duplicate 20261105 versions.
- Enumerated competing definitions of critical RPCs.
- Classified available RLS, grants, Storage, Auth, schema, and migration evidence.
- Created the required WP-11 backup before this documentation update.
- Did not retrieve private rows, secrets, tokens, payment records, or lesson content.

## 3.2.9 WP-11 decision

WP-11 is **NOT COMPLETE** because mandatory current production evidence remains unavailable.

WP-12 is **NOT SAFE TO EXECUTE**.

Limited WP-12 preparation may be performed locally only as documentation or dependency analysis. Editing migration files, renaming versions, replaying migrations, repairing history, applying SQL, or changing production objects remains prohibited without a separate approval and a completed current production manifest.

---

# LOCAL IMPLEMENTATION PROGRESS — WP-16 CONFIGURATION BOUNDARY SLICE

## Scope and authorization

On 2026-11-16, the project workflow was changed to permit the first safe local implementation slice while keeping WP-11 open. The selected scope is the production-configuration and backend-unavailable boundary from WP-16 only.

This slice does not implement the Auth provider decision, registration workflow, profile trigger, subscription authorization, lesson authorization, Storage policy, migration, or any production operation. WP-16 as a whole remains incomplete.

WP-12 through WP-20 were not executed. WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**.

## Implemented local changes

Files changed:

- `lib/core/config/supabase_config.dart`
- `test/supabase_config_test.dart`

The local configuration boundary now:

1. Validates that `SUPABASE_URL` is a valid HTTPS URL without user information.
2. Rejects missing, placeholder, or whitespace-containing public-key values without logging their contents.
3. Tracks explicit backend states: `notConfigured`, `invalidConfiguration`, `initializing`, `ready`, and `unavailable`.
4. Exposes `isBackendReady` separately from credential presence.
5. Returns a Supabase client only after successful initialization.
6. Reports unavailable configuration without describing or enabling a mock database.
7. Accepts opaque public-key formats without assuming a JWT or a specific key prefix.

This change is fail-closed for Supabase client initialization. It does **not** claim that all existing service-level demo data branches have been removed. Those branches remain separate work under the later Flutter fallback and trusted-boundary packages and must not be treated as authorization.

## Local validation evidence

- Focused test: `test/supabase_config_test.dart` — 5 tests passed.
- Full local Flutter suite — 137 tests passed.
- Static analysis of the changed Dart files reported no errors. One existing SDK deprecation warning remains for the `Supabase.initialize(... anonKey: ...)` API; changing the key API is outside this slice because the project build configuration still names the value `SUPABASE_ANON_KEY`.

## Slice acceptance status

| Check | Status |
| --- | --- |
| Local configuration validation implemented | COMPLETE |
| Missing/invalid configuration fails closed at initialization | COMPLETE |
| No secret values logged or added | COMPLETE |
| Local tests written and passing | COMPLETE |
| Production project identity verified | NOT VERIFIED; WP-11 remains open |
| Auth provider or recovery behavior changed | NOT IMPLEMENTED |
| Subscription, lesson, Storage, RLS, grant, or migration behavior changed | NOT IMPLEMENTED |

## Safety record

No application database operation, SQL migration, Supabase setting, production database object, RLS policy, grant, Storage policy, Auth provider, production record, or deployment was modified. A timestamped backup was created before this documentation update.

## Remaining dependency decision

This local slice does not release WP-12 or any later package. The next implementation work must remain local-only unless its scope is independently isolated from the unresolved WP-11 production evidence and product decisions. No production operation is authorized by this progress entry.

2:47 AM

# LOCAL IMPLEMENTATION PROGRESS — FAIL-CLOSED FALLBACK AND DEMO BOUNDARY SLICE

## Scope and authorization

On 2026-11-16, local implementation was authorized while WP-11 remained OPEN. This entry records a second isolated local slice within the WP-16/WP-19 dependency area. It does not close WP-16, WP-19, WP-11, or any production gate.

The work was limited to preventing unavailable Supabase states from being presented as authoritative application data, and to making local fixtures explicit and test-only. No production schema assumption was introduced. WP-12 through WP-20 remain unexecuted as production work, and WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**.

## Implemented local changes

The following local source changes were made:

- `lib/core/config/supabase_config.dart`
  - Added explicit backend lifecycle states and strict build-time configuration validation.
  - A Supabase client is exposed only after successful initialization.
  - Demo fixtures require debug/test context and are disabled whenever real Supabase credentials are configured, so a configured-but-unavailable backend cannot fall back to protected demo content.
  - No credential values are logged.
- `lib/features/auth/services/location_service.dart`
  - Registration reference data returns empty/unavailable results when the backend is unavailable unless an explicit local fixture context is active.
- `lib/features/auth/presentation/student_register_screen.dart`
  - The development-data notice is shown only for the explicit fixture context, not for every debug build.
- `lib/features/auth/services/supabase_auth_service.dart`
  - Removed the direct client-side profile insertion recovery path after Auth signup when the trusted profile is missing; the flow now reports the missing profile/backend recovery condition instead of silently accepting it.
- `lib/features/courses/services/academic_service.dart`
  - Course, lesson, and academic-level fallback data is restricted to explicit local fixtures.
  - Secure lesson content remains unavailable without the backend and is not authorized from client subscription or role booleans.
- `lib/features/courses/presentation/lesson_details_screen.dart`
  - Removed the implicit debug authorization bypass. The only remaining local fixture path requires the explicit fixture gate and is never available in a production build or when real credentials are configured.
- `lib/features/profile/services/profile_service.dart`
  - Profile, change-request, preference, and password operations no longer claim success after unavailable or failed backend operations, except for explicitly isolated local fixture behavior.
- `lib/features/profile/presentation/profile_screen.dart` and `lib/features/exams/presentation/exams_list_screen.dart`
  - Removed non-demo placeholder identity usage from normal unauthenticated flows; demo identifiers are now limited to explicit fixture contexts.
- `lib/features/subscriptions/services/subscription_service.dart`
  - Subscription status, payment methods, payment submission, and administrative transitions fail closed when Supabase is unavailable. No local approved status or expiry is generated for production-capable flows.
- `lib/features/notifications/services/notifications_service.dart` and `lib/features/notifications/services/announcements_service.dart`
  - Unavailable reads return empty/unavailable results and unavailable writes return failure unless explicit fixtures are active.
  - Announcement publication no longer falls back to a direct client update after the broadcast RPC fails.
- `lib/features/community/services/staff_permission_service.dart` and `lib/features/admin/providers/admin_management_provider.dart`
  - Local staff records and local administrative mutations are not used when the backend is unavailable. Administrative data and operations now surface an unavailable state unless explicitly running isolated fixtures.

These changes address local portions of FL-007–FL-011, FL-016–FL-017, FL-020 preparation, and the configuration/fallback parts of WP-16. They do not prove or replace database authorization.

## Test isolation changes

- Added `test/test_bootstrap.dart` as the explicit local fixture opt-in helper.
- Existing fixture-dependent tests now opt in explicitly rather than relying on application behavior to fabricate data.
- Added `test/fail_closed_fallback_boundary_test.dart`, covering unavailable registration data, secure lesson denial, subscription non-approval, profile absence, notification non-fabrication, and announcement non-fabrication.
- Updated the password-change test to require a real backend for a successful password change; local validation alone no longer reports a password change as successful.

## Local validation evidence

- `flutter test --no-pub`: **143 tests passed**.
- Focused boundary/configuration tests: **11 tests passed**.
- Dart analysis of the project: no compilation or type errors were reported. Existing warnings remain, including SDK deprecations and unrelated unused/deprecated code; the Supabase `anonKey` deprecation is intentionally unchanged because the project’s approved build variable is still named `SUPABASE_ANON_KEY`.

## Evidence classification and remaining blockers

All evidence in this entry is **LOCAL SOURCE VERIFIED ONLY**. No production behavior is inferred.

The following remain open and were not implemented:

- WP-11 production project identity, current migration history, schema, RLS, grants, RPC definitions, Storage policies, Auth provider settings, and trigger evidence.
- WP-12 migration normalization and duplicate-version reconciliation.
- Database enforcement for account status, active administrators, lesson access levels, shared content/media authorization, previous-open entitlements, and audit history.
- Safe lesson metadata interface and replacement of direct lesson metadata/admin write paths (DB-005, DB-007, DB-027, DB-029, FL-001, FL-021).
- Trusted user-bound offline entitlements and expiry/invalidation behavior (FL-003–FL-006).
- Production payment receipt Storage upload and shared Storage authorization (FL-018 and Batch C/F requirements).
- Phone/email provider and recovery decisions, server-side registration atomicity, and production Auth trigger verification.
- Q&A, teacher assignment, notification, announcement, and moderator authorization changes requiring production evidence or unresolved product decisions.
- Release artifact scanning required by FL-020; local debug/test gating is implemented, but a release artifact has not been inspected in this slice.

## Safety record

No application database operation, SQL migration, Supabase setting, production database object, RLS policy, grant, Storage policy, Auth provider, production record, or deployment was modified. The authoritative plan was backed up before this documentation update at:

`docs/Pasted%20markdown%286%29.backup-implementation-20261116-225601.md`

The authoritative master plan remains:

`docs/Pasted%20markdown%286%29.md`

WP-11 remains OPEN. No production operation or remote migration is authorized by this progress entry.

# LOCAL IMPLEMENTATION PROGRESS — MEDIA READER AND OFFLINE BOUNDARY SLICE

## Scope and safety

This local-only slice closes the remaining client-side media-reader and download fallback paths identified during the lesson authorization review. It does not claim that the production database, RPCs, Storage policies, or entitlement contract are corrected. WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**; WP-12 remains preparation-only and **NOT SAFE TO EXECUTE**.

No production Supabase project, database object, migration history, RLS policy, grant, Storage policy, Auth setting, production data, or deployment was changed.

## Implemented local changes

- `lib/core/widgets/protected_content_gate.dart`
  - Added a shared fail-closed reader boundary for lessons that do not carry a server-authorized payload.
- `lib/core/models/lesson_model.dart`
  - Removed the client-generated hardcoded audio URL fallback. `audioUrl` now returns only a server-provided source (`audioStorageUrl`, `storagePath`, or `externalUrl`).
- `lib/features/courses/presentation/audio_player_screen.dart`
- `lib/features/courses/presentation/pdf_reader_screen.dart`
- `lib/features/courses/presentation/text_reader_screen.dart`
- `lib/features/courses/presentation/video_player_screen.dart`
  - Each reader now refuses to render protected content when `lesson.isAuthorized` is false.
- `lib/features/courses/services/download_service.dart`
  - Downloads still require backend authorization. Binary media additionally requires a non-empty server-provided source; a missing source is not recorded as a downloaded item.
- `lib/features/courses/presentation/offline_downloads_screen.dart`
  - Removed reconstruction of an authorized lesson from a persisted local path. Existing cached items now fail closed with a server-verification message until the trusted offline-entitlement contract is implemented.
- `test/offline_media_player_test.dart`
- `test/student_learning_module_test.dart`
  - Updated fixtures to represent server-authorized lesson payloads and real server media sources, added missing-source rejection coverage, and added a protected PDF reader regression test.

## Security effect and limitations

This prevents direct/stale local reader navigation, client-generated audio URLs, and unauthorized binary download records from unlocking protected media in the local Flutter client. It does not replace server authorization: production `get_lesson_secure_content()`, the shared Storage decision, signed URL lifecycle, previous-open entitlement, and account-status enforcement remain required. Offline opening is intentionally unavailable until the server creates and validates the approved entitlement contract; the client still cannot create or modify an entitlement.

## Validation evidence

- Focused media, metadata, and fail-closed tests: **26 tests passed** before the final reader regression test; affected lesson/download tests then passed **19 tests**.
- Complete local Flutter suite after all fixture and regression updates: `flutter test --no-pub` — **151 tests passed**.
- Focused Dart analysis of all changed production and test files: no analyzer errors reported.
- Evidence classification: **LOCAL SOURCE VERIFIED ONLY**. No SQL, migration, Supabase, Storage, Auth, production-data, or deployment operation was performed.

## Remaining blockers and next dependency

- WP-11 remains open because mandatory current production evidence and reconciliation are not complete.
- WP-12 remains local preparation-only: migration history is untrusted, duplicate versions remain, and competing production/local RPC definitions still require evidence and product decisions before any migration execution.
- The final online/offline entitlement behavior still requires a server-side design that records a previous-open entitlement only after identity, account status, academic eligibility, publication status, subscription authorization, and successful lesson access are independently validated.
- Existing offline downloads may need to be cleared or revalidated by a later approved entitlement migration; this slice does not delete user files or change data.

## Documentation safety record

The authoritative master plan was backed up before this documentation update at:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-media-boundary-20261117-015159.md`

The authoritative master plan remains:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.md`

No code outside the listed local Flutter/test files, no SQL or migration file, no Supabase setting, and no production system was modified by this documentation entry. No production operation or remote migration is authorized by it.

# LOCAL VALIDATION PROGRESS — ANDROID DEBUG BUILD

## Validation result

The local Android project was verified after the compile SDK dependency correction already present in `android/app/build.gradle.kts`:

- `compileSdk = 36` is present and the installed local Android SDK includes platform 36.
- `flutter build apk --debug` completed successfully.
- Output artifact: `build/app/outputs/flutter-apk/app-debug.apk`.

This is a local build result only. It does not verify production Supabase authorization, migration state, Storage policy behavior, Auth settings, or release signing. No production operation or deployment was performed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-android-build-20261117-015946.md`

# LOCAL VALIDATION PROGRESS — CONNECTED DEVICE STARTUP

The debug APK was installed and launched on the connected device `SM A566B` (`RRCY607KZXM`). Startup completed successfully. This verification intentionally used no Supabase build defines, so the app reported placeholder configuration and remained backend-unavailable as designed; no authenticated or protected feature was treated as available. A real cloud-connected device test still requires the approved build-time URL and public key configuration and must not print or commit those values.

This is **LOCAL DEVICE VERIFIED ONLY**. It does not establish production RLS, grants, RPC, Storage, Auth, migration, or data behavior.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-device-startup-20261117-021938.md`

# LOCAL IMPLEMENTATION PREPARATION — WP-12 MIGRATION AND FUNCTION RECONCILIATION

## Scope and status

This entry records the approved local-only WP-12 preparation performed on 2026-11-17. It does not apply, replay, repair, rename, delete, or execute any migration. WP-11 remains **OPEN** and WP-12 remains **PREPARATION ONLY**.

## Local inventory confirmed

- The repository contains **17 migration files**.
- The version prefix `20261105` is duplicated across four different files:
  - `20261105_academic_and_learning_materials.sql`
  - `20261105_auth_and_locations_schema.sql`
  - `20261105_notifications_and_announcements.sql`
  - `20261105_payment_and_subscriptions.sql`
- Later timestamped migrations include `20261110`, `20261113`, `20261113180000`, `20261113190000`, `20261114`, `20261114120000`, `20261114130000`, `20261114140000`, `20261114160000`, `20261114170000`, `20261114180000`, `20261115`, and `20261116`.

## Dependency and ordering findings

| Finding | Classification | Local evidence | Impact |
| --- | --- | --- | --- |
| Duplicate `20261105` versions | CONFIRMED — LOCAL SOURCE VERIFIED ONLY | Four files share the same migration version prefix. | Remote history cannot safely map one version to one local migration. |
| Academic-year dependency inversion | CONFIRMED — LOCAL SOURCE VERIFIED ONLY | `20261113180000_cloud_core_bundle.sql` references `public.academic_years`; `20261116_registration_academic_years.sql` creates that table later. | A clean replay would fail or require an already-existing table; production state must not be inferred. |
| Base-table dependency chain | CONFIRMED — LOCAL SOURCE VERIFIED ONLY | Profiles and reference tables are prerequisites for courses, lessons, payments, notifications, Q&A, and registration validation. | Migration order must establish base schema before dependent foreign keys, policies, and functions. |
| Lesson authorization dependency | CONFIRMED — LOCAL SOURCE VERIFIED ONLY | `20261115_lesson_access_authorization.sql` depends on profiles, courses, lessons, `is_admin()`, subscription checks, and account/teacher data. | It cannot be replayed or treated as standalone. |
| Teacher/Q&A dependency | CONFIRMED — LOCAL SOURCE VERIFIED ONLY | Teacher verification, teaching assignments, and Q&A enforcement reference distinct tables and functions. | `teacher_permissions`, `qa_teacher_subject_permissions`, and `teaching_assignments` must remain separate. |
| Production migration history | NOT VERIFIED / BLOCKED | The remote migration relation was not available and CLI output did not establish a trusted local-to-remote mapping. | No migration repair, replay, push, or destructive reconciliation is safe. |

## Competing critical function definitions

| Function | Local definitions found | Planned canonical source |
| --- | --- | --- |
| `public.is_admin()` | `20261105_auth_and_locations_schema.sql`; reworked in `20261113_auth_and_content_security_hardening.sql` | One final active-account-aware definition, selected only after production comparison. |
| `public.has_active_annual_subscription(uuid)` | `20261105_academic_and_learning_materials.sql`; `20261113180000_cloud_core_bundle.sql` | One database-authoritative definition that preserves statuses and approved expiry/entitlement rules. |
| `public.get_lesson_secure_content(uuid)` | `20261105_academic_and_learning_materials.sql`; `20261113_auth_and_content_security_hardening.sql`; `20261113180000_cloud_core_bundle.sql`; `20261115_lesson_access_authorization.sql` | One shared authorization contract for public-free, authenticated-free, subscription-required, teacher, admin, suspension, academic eligibility, and entitlement behavior. |
| `public.approve_student_payment(...)` | `20261105_payment_and_subscriptions.sql`; `20261113_auth_and_content_security_hardening.sql`; `20261113180000_cloud_core_bundle.sql`; `20261114_payment_schema_hardening.sql` | One audited server-side approval transition with no client-generated approval or expiry. |
| `public.reject_student_payment(...)` | Same four local definition families as approval | One audited rejection transition preserving the rejection reason and subscription status. |
| `public.can_access_lesson_media(text)` | `20261113180000_cloud_core_bundle.sql` | A media decision that is bound to the authoritative lesson path and shares the content authorization contract. |
| `public.has_active_teaching_assignment(...)` | `20261115_lesson_access_authorization.sql` | A verified-teacher, active-account, date-bounded assignment check. |

The local migration files are source evidence only. They do not prove that any one definition is active in production.

## WP-12 local deliverable and acceptance status

- Dependency map: **PREPARED**.
- Duplicate-version register: **PREPARED**.
- Competing-function register: **PREPARED**.
- Canonical-definition selection: **BLOCKED** until the complete production definitions, owners, search paths, grants, and migration history are verified and product decisions are resolved.
- Migration rename/rewrite/replay: **NOT PERFORMED**.
- SQL execution, `db push`, `migration repair`, remote migration, and production data change: **NOT PERFORMED**.

## Required next gate

Before WP-12 execution, obtain or verify a complete production manifest for migration history, table/column definitions, constraints, RLS, grants, function definitions, triggers, Storage policies, and Auth triggers. Then prepare a non-production replay plan with rollback and object-by-object validation. No production migration is authorized by this entry.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-wp12-prep-20261117-012557.md`

# LOCAL IMPLEMENTATION PROGRESS — EXAM FALLBACK BOUNDARY SLICE

## Scope and authorization

On 2026-11-16, the local fallback review found that the exam service still exposed in-memory exams, question-bank records, and attempts whenever Supabase was unavailable. This slice hardens that boundary locally. WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**; no production package, migration, database object, Storage policy, Auth setting, or deployment was changed.

## Implemented local changes

- `lib/features/exams/services/exam_service.dart`
  - Demo exams, seeded attempts, question-bank records, pending grading, and local attempt history are available only when the explicit demo/test fixture gate is enabled.
  - An unavailable or unconfigured backend now returns empty exam metadata/history/question-bank results instead of exposing demo records.
  - Mock and official submissions fail when no usable backend or explicit fixture context exists.
  - When Supabase is configured, failed attempt persistence is surfaced as failure rather than being reported as a successful local-only attempt.
  - Local question-bank mutations fail closed unless the explicit fixture context is active; configured-backend writes remain subject to the remote database contract.
- `test/exams_mock_and_results_test.dart`
  - Existing exam behavior tests now opt into fixtures explicitly.
- `test/fail_closed_fallback_boundary_test.dart`
  - Added coverage proving that an unavailable backend exposes no demo exam, question-bank, student-attempt, or pending-grading data.

This is a client-side fallback boundary. It does not establish exam RLS, teacher assignment authorization, account-status enforcement, or production grading permissions; those remain server-side requirements.

## Local validation evidence

- Exam and fail-closed focused tests: **18 tests passed**.
- Full local suite: `flutter test --no-pub` — **148 tests passed**.
- All evidence in this entry is **LOCAL SOURCE VERIFIED ONLY**. No Supabase connection, SQL, migration, remote database write, Storage operation, Auth setting, or deployment was performed.

## Remaining blockers

- WP-11 production identity, migration history, schema, RLS, grants, RPC definitions, Storage policies, Auth provider settings, and triggers remain unverified.
- Exam access still requires a production database contract for student eligibility, teacher assignment, administrator access, account status, and grading authorization.
- Offline media/entitlement behavior remains blocked by the trusted server-created entitlement design and unresolved production evidence.
- Lesson content/media, payments/subscriptions, Q&A, teachers, notifications, announcements, and profile/account administration remain dependent on the production security foundation and unresolved product decisions listed elsewhere in this plan.

## Safety record and documentation backup

No application database operation, SQL migration, Supabase setting, production database object, RLS policy, grant, Storage policy, Auth provider, production record, or deployment was modified. The authoritative plan was backed up before this documentation update at:

`docs/Pasted%20markdown%286%29.backup-exam-fallback-20261116-231428.md`

The authoritative master plan remains:

`docs/Pasted%20markdown%286%29.md`

WP-11 remains OPEN. No production operation or remote migration is authorized by this progress entry.

# LOCAL IMPLEMENTATION PROGRESS — ADMIN ENTRY-POINT GUARD SLICE

## Scope and authorization

On 2026-11-16, a further local-only implementation slice was completed under the approved implementation workflow. WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE** because mandatory current production evidence is still unavailable. This slice does not execute WP-12 through WP-20 as production work and does not change any remote system.

## Implemented local changes

- `lib/features/admin/presentation/unified_admin_dashboard_screen.dart`
  - The unified administrative dashboard now renders only for an authenticated user whose loaded role is `admin`, or for the explicit local fixture context.
  - Untrusted visitors no longer trigger the dashboard data load and receive the localized access-denied state.
- `lib/features/qa/presentation/qa_admin_dashboard_screen.dart`
  - Q&A administrative statistics and question loading are no longer requested for non-administrators.
  - The screen now fails closed for visitors and non-admin users, with the fixture-only exception used by isolated local tests.
- `lib/features/project_support/presentation/admin/personal_project_support_admin_screen.dart`
  - The project-support administrative console now requires the loaded administrator role outside explicit local fixtures.
- `lib/features/admin/presentation/registration_administration_screen.dart`
  - Registration administration data is not requested for non-administrators, and the screen is gated before its administrative controls render.
- `lib/features/auth/presentation/register_screen.dart`
  - The legacy public registration path no longer presents a teacher-role selector. It submits only the student role; teacher access remains an administrator-controlled workflow.

These are client-side safety boundaries only. They do not replace database authorization, active-account checks, RLS, RPC checks, or Storage policies.

## Tests and local evidence

- Added `test/admin_route_guard_test.dart` with four widget tests covering the unified dashboard, Q&A administration, project-support administration, and registration administration for an unauthenticated visitor.
- Focused admin/QA/intro tests: **16 tests passed** after the guard changes.
- Full local suite: `flutter test --no-pub` — **147 tests passed**.
- The tests ran against the local project only. No Supabase connection, SQL, migration, remote database write, Storage operation, Auth setting, or deployment was performed.

## Evidence classification

All evidence in this entry is **LOCAL SOURCE VERIFIED ONLY**. The role values used by these UI guards come from the app's loaded `AuthProvider` model; they are not evidence that production role, account-status, or active-administrator policies are correctly enforced. Production verification remains assigned to WP-11 and the later database/RPC work packages.

## Remaining blockers

- WP-11 production identity, migration history, schema, RLS, grants, RPC definitions, Storage policies, Auth provider settings, and triggers remain unverified.
- Server-side enforcement is still required for every administrative operation; a client UI guard cannot secure direct API/RPC/Storage calls.
- Active administrator and suspended/deactivated account enforcement remains dependent on the production database/RPC design.
- Lesson metadata/content/media authorization, trusted entitlements, payment receipt Storage, Q&A/teacher authorization, notifications, announcements, and offline expiry behavior remain blocked where their server contracts or product decisions are unresolved.

## Safety record and documentation backup

No application database operation, SQL migration, Supabase setting, production database object, RLS policy, grant, Storage policy, Auth provider, production record, or deployment was modified. The authoritative plan was backed up before this documentation update at:

`docs/Pasted%20markdown%286%29.backup-admin-guards-20261116-230852.md`

The authoritative master plan remains:

`docs/Pasted%20markdown%286%29.md`

WP-11 remains OPEN. No production operation or remote migration is authorized by this progress entry.

# READ-ONLY LIVE EVIDENCE RECONCILIATION — 2026-11-17

This addendum records the current read-only evidence obtained from the Supabase Dashboard for the project shown as `APP`, branch `main`, production project reference `homfmlpcdakupdolncpm`. It supplements, but does not erase, the earlier Phase 2 blocked-evidence record. Earlier historical findings remain historical; this addendum is the newer direct observation.

## Evidence classification

| Area | Current classification | Evidence summary |
| --- | --- | --- |
| Project identity | PRODUCTION VERIFIED for this session | Dashboard showed APP / main / PRODUCTION and the project reference above. |
| PostgreSQL version | PRODUCTION VERIFIED | `server_version = 17.11`; `server_version_num = 170011`. |
| Lesson data | PRODUCTION PARTIALLY VERIFIED | Two lesson rows were observed: one published `authenticated_free` text lesson and one archived `public_free` external-link lesson. This is not a complete schema/data inventory. |
| Public views | PRODUCTION VERIFIED for inspected result | `public.qa_public_questions` was present; its definition exposed public answered Q&A fields and no protected lesson content. Other views were not treated as absent. |
| Critical RPC privileges | PRODUCTION VERIFIED for inspected result | `approve_student_payment`, `can_access_lesson_media`, `get_lesson_secure_content`, `has_active_annual_subscription`, `has_active_teaching_assignment`, `is_admin`, and `reject_student_payment` were observed as SECURITY DEFINER functions owned by `postgres`; their observed execution grants are recorded in the live evidence report. |
| Storage | PRODUCTION PARTIALLY VERIFIED | The `lesson-media` bucket was private. The inspected Storage policies allowed administrator management and delegated reads to `can_access_lesson_media(name)`. No private lesson-media objects were present in the inspected count. |
| Selected table grants | PRODUCTION VERIFIED for inspected result | Direct inspection showed authenticated lesson table privileges including SELECT/INSERT/UPDATE/DELETE and authenticated profile SELECT. The result was not a complete column-grant manifest. |
| Migration history | BLOCKED / UNTRUSTED | `to_regclass('supabase_migrations.schema_migrations')` returned NULL, and CLI migration comparison showed local versions with blank remote counterparts. No repair, replay, push, or migration-history write was performed. |

## Live security implications retained as open findings

- `is_admin()` did not verify an active account status.
- The observed lesson-content RPC and media-access function did not yet share the complete approved account-status, academic-level, year, entitlement, and previous-open rules.
- `can_access_lesson_media(name)` validated a canonical-looking path but did not prove that the path matched the lesson's stored authoritative media path.
- The observed direct lesson grants remain inconsistent with the planned protected-column metadata boundary.
- The observed subscription check was approval/expiry based and did not establish the approved previous-open entitlement lifecycle.
- WP-11 remains **OPEN**. These observations do not authorize a migration, policy change, function replacement, data change, or deployment.

# LOCAL IMPLEMENTATION PROGRESS — SINGLE-LESSON METADATA BOUNDARY SLICE

## Scope and safety

This isolated local slice addresses the client portion of DB-007, DB-024, FL-001, and FL-002. It does not execute WP-12 through WP-20, and it does not claim that the production metadata interface or server authorization functions are corrected.

## Implemented local changes

- `lib/features/courses/services/academic_service.dart`
  - `getSecureLessonContent()` now requires the safe `LessonModel` metadata already returned by the lesson listing.
  - The second direct `public.lessons` lookup was removed from the secure-content path.
  - A lesson-ID/metadata mismatch fails closed.
  - Protected fields are still accepted only from `get_lesson_secure_content()`.
- `lib/features/courses/providers/courses_provider.dart`
  - The lesson-access request forwards the listing metadata explicitly.
- `lib/features/courses/presentation/lesson_player_screen.dart` and `lesson_details_screen.dart`
  - Both callers pass the lesson metadata they already received from the listing.
- Test fixtures and access-control tests were updated to exercise the new contract.

## Validation evidence

- Focused lesson, payment, and fail-closed tests: **31 passed**.
- Full Flutter test suite: **150 passed**.
- Focused Dart analysis: no analyzer errors in the changed files. Existing repository warnings and informational diagnostics remain outside this slice.
- No SQL, migration, database, Storage, Auth, Supabase setting, production data, or deployment was changed.

## Boundary and remaining limitations

This change removes the extra client metadata lookup; it does not replace the production lessons SELECT policy, protected-column grants, secure metadata view/RPC, shared Storage authorization, or offline entitlement checks. Those remain dependent on the verified production contract and the approved database work packages.

WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**. WP-12 remains **NOT SAFE TO EXECUTE** until migration history and the complete production manifest are reconciled.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-lesson-boundary-20261117-010816.md`

# LOCAL IMPLEMENTATION PROGRESS — COMMUNITY FALLBACK BOUNDARY SLICE

## Scope and authorization

On 2026-11-16, a local fallback review found that the community, moderation, and audit-log services initialized demo records and accepted local mutations independently of backend availability. This slice restricts those records to the explicit fixture boundary. WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**; no production package, migration, database object, Storage policy, Auth setting, or deployment was changed.

## Implemented local changes

- `lib/features/community/services/community_service.dart`
  - Demo posts, comments, reactions, saved posts, pending approvals, and local community mutations are now available only under the explicit demo/test fixture gate.
  - With no verified backend or explicit fixture context, feed and community data return empty/unavailable results and write operations fail closed.
- `lib/features/community/services/moderation_service.dart`
  - Demo reports, disciplinary records, suspension state, report submission, moderation, and appeal mutations are restricted to explicit fixtures.
- `lib/features/community/services/audit_log_service.dart`
  - Demo audit history and local audit writes are restricted to explicit fixtures; no fake audit record is shown in a non-fixture build.
- `test/community_module_test.dart`
  - Existing community behavior tests now opt into fixtures explicitly.
- `test/fail_closed_fallback_boundary_test.dart`
  - Added coverage proving that an unavailable backend exposes no demo community posts, moderation reports, or audit records.

This is a client-side fallback boundary. It does not establish production community/Q&A RLS, moderation RPCs, notification policies, teacher permissions, or audit-table guarantees.

## Local validation evidence

- Community and fail-closed focused tests: **14 tests passed**.
- Final full local suite: `flutter test --no-pub` — **149 tests passed**.
- All evidence in this entry is **LOCAL SOURCE VERIFIED ONLY**. No Supabase connection, SQL, migration, remote database write, Storage operation, Auth setting, or deployment was performed.

## Remaining blockers

- WP-11 production identity, migration history, schema, RLS, grants, RPC definitions, Storage policies, Auth provider settings, and triggers remain unverified.
- Production community, Q&A, moderation, notifications, announcements, teacher assignment, and audit history still require server-authoritative implementations and policy validation.
- Offline media/entitlement behavior, lesson metadata/content/media authorization, payments/subscriptions, and profile/account administration remain dependent on the production security foundation and unresolved product decisions.

## Safety record and documentation backup

No application database operation, SQL migration, Supabase setting, production database object, RLS policy, grant, Storage policy, Auth provider, production record, or deployment was modified. The authoritative plan was backed up before this documentation update at:

`docs/Pasted%20markdown%286%29.backup-community-fallback-20261116-231825.md`

The authoritative master plan remains:

`docs/Pasted%20markdown%286%29.md`

WP-11 remains OPEN. No production operation or remote migration is authorized by this progress entry.

# LOCAL IMPLEMENTATION PROGRESS — TEACHER EXAM ENTRY-POINT GUARD

## Scope and authorization

On 2026-11-16, a direct-entry gap was found in the teacher exam management screen: its parent navigation button was role-filtered, but the screen itself did not verify the loaded role. This local correction adds the missing fail-closed guard. WP-11 remains **OPEN** and **NOT ACCEPTED AS COMPLETE**; no production package, migration, database object, Storage policy, Auth setting, or deployment was changed.

## Implemented local changes

- `lib/features/exams/presentation/teacher_exam_management_screen.dart`
  - The screen now permits only loaded teacher/admin users or explicit local fixtures.
  - Visitors do not trigger the pending-grading load and receive an access-denied state.
- `test/admin_route_guard_test.dart`
  - Added a direct-entry regression test for visitors opening teacher exam management.

The guard is a UI boundary only. Teacher verification, active assignment, account status, and grading authorization must still be enforced by the production database/RPC layer.

## Local validation evidence

- Admin/teacher route guard tests: **5 tests passed**.
- Final full local suite: `flutter test --no-pub` — **150 tests passed**.
- All evidence in this entry is **LOCAL SOURCE VERIFIED ONLY**. No Supabase connection, SQL, migration, remote database write, Storage operation, Auth setting, or deployment was performed.

## Remaining blockers

- WP-11 production identity, migration history, schema, RLS, grants, RPC definitions, Storage policies, Auth provider settings, and triggers remain unverified.
- Teacher assignment/verification and all privileged exam operations remain dependent on production server-side authorization.
- Lesson access, subscriptions/payments, Storage/media, offline entitlements, profiles/account status, Q&A, notifications, announcements, and community production contracts remain open as documented elsewhere in this plan.

## Safety record and documentation backup

No application database operation, SQL migration, Supabase setting, production database object, RLS policy, grant, Storage policy, Auth provider, production record, or deployment was modified. The authoritative plan was backed up before this documentation update at:

`docs/Pasted%20markdown%286%29.backup-teacher-exam-20261116-233350.md`

The authoritative master plan remains:

`docs/Pasted%20markdown%286%29.md`

WP-11 remains OPEN. No production operation or remote migration is authorized by this progress entry.

# LOCAL IMPLEMENTATION PROGRESS — ADMIN LESSON CREATION FEEDBACK

## Implemented local correction

The admin lesson form in `lib/features/courses/presentation/admin_content_management_screen.dart` previously closed the form and displayed a success message even when `adminAddLesson()` returned `false`. That made a production permission, RLS, grant, constraint, or schema failure look like a successful paid-lesson creation.

The form now:

- Keeps `subscription_required` as the default access policy for new lessons.
- Stops and shows a localized failure message when the database create operation fails.
- Closes the form and shows success only after the create operation succeeds.
- Keeps the existing authoritative access-level selector for `public_free`, `authenticated_free`, and `subscription_required`.
- Calculates the next lesson number for the selected course and month instead of always submitting lesson number `1`, reducing avoidable uniqueness conflicts when adding multiple lessons.

Added the `lessonAddFailed` message in all supported locales in `lib/core/localization/app_localizations.dart`.

## Evidence and limitation

This corrects misleading client feedback; it does not grant lesson INSERT permission or bypass production RLS. If the failure message appears in the cloud-connected app, the exact production cause must be checked from the authenticated admin session and current `lessons` policy/table grants. No production change was made.

## Validation

- Focused Dart analysis: no analyzer errors in the changed admin form/localization files.
- Complete local Flutter suite after the correction: **151 tests passed**.
- Focused course, lesson, and media regression tests after lesson-number correction: **32 tests passed**.
- Evidence classification: **LOCAL SOURCE VERIFIED ONLY**.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-lesson-form-20261117-224815.md`

Additional backup created before the lesson-number documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-lesson-number-20261117-225502.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. No production database, RLS, grant, RPC, Storage, Auth, migration, or data operation was performed.

# LOCAL IMPLEMENTATION PROGRESS — ACADEMIC-YEAR COURSE AND LESSON TARGETING

## Problem addressed

Student course loading previously filtered by academic level only. Because a lesson belongs to a course, that allowed courses and their published lessons from another academic year to appear in the student learning area. The administrator course form also used a hard-coded year label, so a newly created course was not explicitly tied to the selected academic-year record when that table was available.

## Implemented local correction

- `lib/core/models/course_model.dart` now carries the nullable stable `academicYearId` while preserving the legacy `academicYear` label for older rows and compatibility.
- `lib/features/auth` already loads the student's registered `academicYearId` and joined year name. `lib/features/courses/presentation/courses_list_screen.dart` now passes both values into course loading.
- `lib/features/courses/services/academic_service.dart` filters student courses by the stable academic-year UUID when the course row has one, and falls back to an exact year-label match for legacy courses that have no UUID. The same filter is applied to explicit local fixtures. Administrators continue to see all courses for management.
- `lib/features/courses/providers/courses_provider.dart` carries the selected student academic year through the course-loading boundary.
- `lib/features/courses/presentation/admin_content_management_screen.dart` loads active academic years and requires a selected year when those records are available. The selected ID and name are saved with the course; if an older environment does not expose active `academic_years`, the administrator can enter the year label explicitly instead of being forced to a hard-coded year.
- Lesson records continue to inherit their academic-year targeting from their parent course. No lesson is listed to a student unless its parent course passes the student's academic-level and academic-year filters.
- A student profile with no registered academic year now fails closed and receives no course list until the profile is corrected; it is never treated as belonging to every year. The admin course and lesson lists also display the target academic-year label.

This is a local Flutter/model/UI correction. It does not replace the required server-side authorization: the production metadata policy/RPC must still enforce academic-year eligibility, and production schema support for `courses.academic_year_id` remains subject to WP-11 evidence. No SQL, migration, RLS, grant, RPC, Storage, Auth, or production-data change was made.

## Validation evidence

- Focused academic/course test: **14 tests passed**, including a current-year match, a different-year rejection, and fail-closed behavior when a student's academic year is missing.
- Complete Flutter test suite: **153 tests passed**.
- Targeted Dart analysis: **no analyzer errors**; only existing informational diagnostics (deprecated Flutter APIs, a final-field hint, and an unnecessary-import hint) remain.
- Evidence classification: **LOCAL SOURCE AND LOCAL TEST VERIFIED ONLY**. Production course columns, production metadata filtering, and server-side cross-year lesson denial remain unverified while WP-11 is open.

## Required device retest

1. Rebuild with the real Supabase URL and public key through `--dart-define`; do not enable the demo flag.
2. Register or sign in as a student whose profile has academic year A.
3. Confirm the student sees only courses/lessons assigned to academic year A.
4. Confirm a course created by an administrator for academic year B does not appear for that student.
5. Repeat with a student in year B and verify the course appears only for that student group.
6. If a wrong-year lesson is still visible or directly openable, collect only the lesson/course IDs and perform read-only production verification of the course schema, RLS, metadata view/RPC, and secure lesson RPC; do not apply a migration from the device.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-academic-year-filter-20261118-113700.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. No production database, RLS, grant, RPC, Storage, Auth, migration, or data operation was performed.

# LOCAL IMPLEMENTATION PROGRESS — ADMIN LESSON FORM MOBILE LAYOUT

## Implemented local correction

The Android screenshot showed two local layout defects in the Add New Lesson modal: the bottom `Save Lesson` button was obscured by the system navigation area, and the month/content-type row overflowed by approximately 1.6 pixels. The form in `lib/features/courses/presentation/admin_content_management_screen.dart` now:

- Uses the modal safe area and reserves keyboard/system-inset space.
- Constrains the modal to a scrollable maximum height so the save action remains reachable on short phone screens.
- Makes both dropdowns expand within their available row width.
- Ellipsizes content-type labels instead of allowing them to overflow.
- Applies the same safe scroll treatment to the course-creation modal.

This is a local UI correction only. It does not grant lesson INSERT permission, change RLS, or alter the production database. If the button now submits but the app reports that the lesson could not be added, that is a separate production authorization/schema result that must be inspected read-only; it must not be hidden by the client.

## Validation evidence

- Focused course/lesson/media tests: **32 passed**.
- Complete Flutter test suite: **151 passed**.
- Dart analysis of `admin_content_management_screen.dart`: no analyzer errors; only existing deprecation informational messages for `DropdownButtonFormField.value`.
- Android debug APK build: **succeeded** at `build/app/outputs/flutter-apk/app-debug.apk`.
- Evidence classification: **LOCAL SOURCE VERIFIED ONLY**.

## Safety record

No SQL, migration, database, RLS policy, grant, RPC, Storage policy, Auth setting, production record, or deployment was changed. A backup was created before this documentation update at:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-admin-layout-20261117-232256.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. No production operation or remote migration is authorized by this progress entry.

# LOCAL IMPLEMENTATION PROGRESS — ADMIN LESSON RE-ADD AFTER ARCHIVE

## Root cause identified

The admin lesson list was loaded with `publication_status = 'published'` only, even when the caller requested administrator data. The admin visibility button archives a lesson rather than deleting its database row. Therefore, after an administrator archived a Month 1 lesson, that row remained subject to the unique `(course_id, month_number, lesson_number)` constraint but was hidden from the list used to calculate the next lesson number. Re-adding a lesson could submit the same lesson number and be rejected by the database.

## Implemented local correction

In `lib/features/courses/services/academic_service.dart`, administrator course loading now includes published, draft, and archived lesson rows. Student loading remains published-only. This allows the existing admin-form next-number calculation to account for hidden archived/draft rows and prevents avoidable lesson-number collisions when adding another text lesson in the same course and month.

This does not delete or alter existing production rows and does not bypass the database unique constraint. It is a client-side correction; the production schema, RLS, grants, and data still require separate verification.

## Validation evidence

- Focused academic/admin tests: **17 passed**.
- Complete Flutter test suite: **151 passed**.
- Dart analysis: no analyzer errors; only existing informational diagnostics.
- Evidence classification: **LOCAL SOURCE VERIFIED ONLY**.

## User retest sequence

1. Rebuild/reinstall the latest app.
2. Open Admin → Learning Content → Lessons.
3. Archive the old lesson if it is still published.
4. Add the replacement text lesson under the same course and Month 1.
5. The replacement should receive the next available lesson number and remain visible to the administrator.

If the save still fails, the remaining cause is production-side authorization/schema evidence and the exact `Error creating lesson:` log is required; no remote policy or migration change is authorized by this local slice.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-lesson-readd-20261118-001539.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. No production database, RLS, grant, RPC, Storage, Auth, migration, or data operation was performed.

# LOCAL IMPLEMENTATION PROGRESS — REAL UPLOADED PDF, AUDIO, AND VIDEO MEDIA

## Problem addressed

The student media screens previously displayed demo/static content or simulated playback instead of consuming the file uploaded for the selected lesson. The admin upload path also needed to use the database-generated lesson UUID so that the uploaded object could be linked to the exact newly inserted lesson.

## Implemented local correction

- `lib/features/courses/services/academic_service.dart:658` now resolves protected media only after the lesson is marked authorized by the secure lesson flow. Production accepts only a path under `lessons/<lesson UUID>/` in the private `lesson-media` bucket and requests a one-hour signed URL. Absolute URLs are rejected in production; fixture URLs remain limited to explicit demo/test mode.
- `lib/features/courses/services/academic_service.dart:777` sanitizes the selected filename and uploads to `lessons/<lesson UUID>/<filename>`, then writes that exact storage path to the lesson row.
- `lib/features/courses/providers/courses_provider.dart:311` returns the inserted database lesson ID. `lib/features/courses/presentation/admin_content_management_screen.dart:424` inserts first, then uploads against that returned ID and reports a media-upload failure separately from lesson-creation failure.
- `lib/features/courses/presentation/pdf_reader_screen.dart:192` uses `SfPdfViewer.network` for the authorized signed URL. The former demo PDF is not rendered in a configured production backend; missing or invalid media fails closed.
- `lib/features/courses/providers/audio_player_provider.dart:33` uses `just_audio` for configured production media. `lib/features/courses/presentation/audio_player_screen.dart:61` resolves the authorized signed URL before playback.
- `lib/features/courses/presentation/video_player_screen.dart:71` uses `video_player` with the authorized signed URL, real duration, buffering, seeking, pause/resume, and fullscreen controls. It fails closed when no authorized media URL exists.
- `pubspec.yaml:21-23` adds the local playback/viewer packages. `android/app/build.gradle.kts:11` and `android/build.gradle.kts:30,45` align Android application/library compile SDK handling to API 36 for the new media dependencies. `android/app/src/main/AndroidManifest.xml:2` declares Internet access for release builds as well as debug/profile builds.

Explicit fixture previews remain available only when the app is run with the existing local demo/test flag. They are not a production fallback and do not authorize protected content.

## Validation evidence

- Focused offline/media regression suite: **7 tests passed**.
- Complete Flutter test suite: **151 tests passed**.
- Changed media/upload files: no analyzer errors. Existing informational diagnostics remain (deprecated Flutter APIs and unrelated pre-existing warnings).
- Android debug APK: **built successfully** at `build/app/outputs/flutter-apk/app-debug.apk` after the library compile SDK alignment.
- Evidence classification: **LOCAL SOURCE AND LOCAL BUILD VERIFIED ONLY**. Real production signed-URL access, private Storage policy behavior, and the production RPC response remain unverified under the open WP-11 boundary.

## Required device retest

1. Rebuild the app with the real project URL and public key supplied through `--dart-define`; do not enable the demo flag.
2. As an administrator, create one lesson for each uploaded type and wait for the success message after the upload completes.
3. As an authorized student, open that exact lesson: the uploaded PDF must render, the uploaded audio must play, and the uploaded video must play/seek.
4. If a media item fails, record only the user-visible error and the lesson ID; do not paste keys or tokens. The next safe diagnostic is read-only production evidence for the lesson row's `storage_path`, the RPC result, and the Storage policies.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-media-playback-20261118-020749.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. No production database, RLS, grant, RPC, Storage, Auth, migration, or data operation was performed.

# LOCAL IMPLEMENTATION PROGRESS — GUEST ACCESS AND PUBLIC-FREE CONTENT

## Product decision implemented locally

Visitors can enter the app without registration or login. A visitor receives only published `public_free` lesson metadata/content. `authenticated_free` and `subscription_required` content remains unavailable until the user authenticates; subscription-required content also needs the server-authorized subscription path.

The guest button is localized as:
- Oromo: `Seensa Keessummaa – Barnoota Bilisaa Ilaali`
- Amharic: `እንግዳ ግባ – ነፃ ትምህርቶችን ይመልከቱ`
- Arabic: `الدخول كزائر – استكشف الدروس المجانية`
- English: `Continue as Guest – Explore Free Lessons`

## Local implementation

- `lib/features/auth/presentation/welcome_gateway_screen.dart` adds a gold guest-access button that continues as the existing visitor role and opens `MainNavigationScreen`.
- `lib/features/courses/providers/courses_provider.dart` starts in public-only mode before authentication is restored. Authenticated student/admin screens reload with their authorized scope; admin content management explicitly reloads all admin data.
- `lib/features/courses/services/academic_service.dart` supports `publicOnly`; visitor course loading requests only published `public_free` lessons and omits courses without one. Explicit demo data marks one lesson public-free only for local fixture testing.
- `lib/features/courses/presentation/courses_list_screen.dart` passes visitor scope, and `monthly_curriculum_screen.dart` locks any non-public-free lesson for visitors.
- `test/academic_and_learning_materials_test.dart` adds the guest public-free filtering test.

This is a local application/listing correction. It is not a replacement for production RLS or secure RPC authorization. Production behavior for `public_free`, `authenticated_free`, and `subscription_required` must still be read-only verified under WP-11 before any remote correction.

## Validation evidence

- Guest/course and gateway focused tests: **20 passed**.
- Complete Flutter test suite: **154 passed**.
- Targeted Dart analysis: no analyzer errors; only an existing unnecessary-import info remains.
- Evidence classification: **LOCAL SOURCE AND LOCAL TEST VERIFIED ONLY**. No Supabase, database, migration, RLS, grant, RPC, Storage, Auth, production data, or deployment was changed.

## Device retest

Run without the demo flag:
```text
flutter pub get
flutter run -d RRCY607KZXM --dart-define=SUPABASE_URL=https://homfmlpcdakupdolncpm.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_KEY
```

Then:
1. At the gateway, tap `Seensa Keessummaa – Barnoota Bilisaa Ilaali` (or the current locale equivalent).
2. Open Courses; confirm only courses with published `public_free` lessons are listed.
3. Open the public-free lesson and confirm it opens.
4. Confirm authenticated-free/subscription-required lessons are not exposed as guest content.
5. Log in/register and confirm the student receives only their academic-year/level content.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-guest-public-free-20261118-033606.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. No production operation was performed.

# LOCAL IMPLEMENTATION PROGRESS — GUEST STUDENT-ONLY ROUTE

## Problem addressed

The guest button opened the shared navigation shell without an explicit guest scope. That allowed the home screen to be evaluated against a restored administrator role and could show administrator shortcuts beside the student experience. A guest must receive a student-facing learning shell only; administrator management pages are not part of guest access.

## Implemented local correction

- `lib/features/auth/presentation/welcome_gateway_screen.dart` now opens `MainNavigationScreen(guestOnly: true)` after entering visitor mode.
- `lib/features/home/presentation/main_navigation_screen.dart` carries the guest-only scope into Home, Courses, Monthly Curriculum, and Announcements. The scope remains active even if an old authenticated session is restored while the route is opening.
- `lib/features/home/presentation/home_dashboard_screen.dart` and `lib/features/home/presentation/beeksisa_screen.dart` suppress administrator shortcut cards and administrator announcement controls in the guest scope.
- `lib/features/courses/presentation/courses_list_screen.dart` forces public-only course loading, disables administrator loading, and treats guest content as unsubscribed. `lib/features/courses/presentation/monthly_curriculum_screen.dart` applies the same guest lock boundary when a course is opened.
- Normal authenticated student and administrator navigation remains unchanged; this change is limited to the guest route.

The guest route still provides student-facing learning navigation and public-free content. It does not provide the unified administrator dashboard, content management, payment approval, or administrator announcement controls.

## Validation evidence

- `dart format` completed for all changed Dart files.
- `git diff --check` reported no whitespace errors; only the repository's existing Windows line-ending notices were shown.
- The first device build exposed a local compile error at `courses_list_screen.dart:669`: the guest-scope value was used inside `_buildCourseCard` without being passed into that helper. The helper now receives `isGuestView`, so the compile error is corrected locally.
- Direct Dart analysis of the changed route files reports no compile errors; the remaining output is existing warnings/informational diagnostics such as deprecated opacity APIs and unused legacy dashboard items. The targeted widget-test process and a subsequent `flutter run --no-pub` attempt did not return output in the current local tool session and were stopped safely; the targeted test result remains **PENDING**.
- The earlier guest/public-free implementation remains covered by the previously recorded 20 focused tests and 154 full tests; those counts predate this guest-only route test.
- No Supabase, database, migration, RLS, grant, RPC, Storage, Auth, production-data, or deployment operation was performed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-guest-student-only-20261118-040732.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**. Production authorization for guest `public_free` access still requires read-only verification before any remote correction.

# LOCAL IMPLEMENTATION PROGRESS — AUTHENTICATION GATE FOR ACCOUNT-OWNED ACTIONS

## Product behavior implemented locally

Guests may continue browsing and opening authorized `public_free` learning content. When an account-owned action is selected, the app now explains that an account is required and offers three choices: cancel, login, or student registration. The app does not silently create an account.

The gate is used for:

- marking a lesson complete;
- saving private lesson notes;
- asking a lesson question;
- downloading lesson resources;
- opening a locked lesson from the curriculum.

After authentication, the existing login or registration flow remains the source of truth for the session and role. Database RLS and secure RPC authorization remain the final security boundary; this dialog is only the client navigation layer.

## Local implementation

- `lib/core/widgets/auth_required_dialog.dart` provides the reusable localized dialog and routes to the existing login and student-registration screens.
- `lib/core/localization/app_localizations.dart` adds the account-required title and message in Oromo, Amharic, Arabic, and English.
- `lib/features/courses/presentation/monthly_curriculum_screen.dart` shows the account gate for guest locked-content taps instead of incorrectly opening the subscription payment screen.
- `lib/features/courses/presentation/lesson_details_screen.dart` gates completion, private notes, Q&A, and downloads, and avoids loading authenticated progress/notes for visitors.

## Validation evidence

- Direct Dart analysis of the changed files found **no compile errors**. Existing warnings/informational diagnostics remain, including deprecated opacity APIs and async-context guidance.
- `dart format` completed for the new and changed files.
- Focused learning, guest-only, and academic filtering tests: **38 passed**.
- Complete Flutter suite: **153 tests executed; 151 passed**. The two remaining failures are existing `just_audio` platform-channel behavior and the existing PDF fixture expectation in `test/offline_media_player_test.dart`; no authentication-gate test failed.
- No Supabase, database, migration, RLS, grant, RPC, Storage, Auth, production-data, or deployment operation was performed.
- Production verification is still required to confirm that `public_free` secure RPC access works for anonymous visitors and that account-owned writes remain denied until authentication.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-auth-gate-20261118-050513.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**.

# LOCAL IMPLEMENTATION PROGRESS — GUEST ACCOUNT-OWNED ROUTE GATES

## Scope

This local correction closes the remaining guest entry points that belong to a registered account. Guests can still browse the student-facing course route and open only lessons already classified and authorized as `public_free`. The client gate is a UX boundary only; Supabase RLS and authorized RPCs remain the final security boundary.

## Implemented local correction

- `lib/core/widgets/auth_required_dialog.dart` now also provides `AuthRequiredPage`, a full-page boundary for direct navigation to account-owned routes.
- `lib/features/profile/presentation/profile_screen.dart` blocks production visitors from the profile page and avoids loading a visitor profile. Explicit local fixture mode remains available to tests only.
- `lib/features/subscriptions/presentation/student_subscription_screen.dart` and `lib/features/subscriptions/presentation/student_payment_history_screen.dart` block direct guest access and do not load student subscription data for visitors.
- `lib/features/qa/presentation/qa_list_screen.dart` and `lib/features/qa/presentation/ask_question_screen.dart` block the Q&A list and question-entry routes for visitors. Visitor draft saving and Q&A loading are also skipped.
- `lib/features/home/presentation/home_dashboard_screen.dart` hides the annual-subscription card from guests and gates Q&A, exams, offline books/downloads, and online-payment service actions.
- `lib/features/home/presentation/main_navigation_screen.dart` does not initialize account notifications or profiles for the guest-only route, while preserving explicit local fixture behavior for tests.
- `lib/features/courses/presentation/courses_list_screen.dart` no longer presents the subscription-payment banner to guests; protected lesson taps continue through the existing account-required gate in `monthly_curriculum_screen.dart`.
- Existing reader-level gates remain active for mark-complete, download, bookmark, private note, and lesson-question actions in the lesson, text, PDF, audio, and video screens.
- `lib/core/localization/app_localizations.dart` contains the account-required title and message in Oromo, Amharic, Arabic, and English.

## Validation evidence

- Direct Dart analysis of all changed route, localization, widget, and test files reported **no compile errors**. The remaining output consists of existing warnings/informational diagnostics, including deprecated opacity APIs, unused legacy dashboard items, and duplicate localization keys.
- `dart format` completed for the changed files.
- `test/qa_module_test.dart`: **3 tests passed**, including the visitor Q&A boundary and no-fabricated-data assertion.
- Focused learning, profile, academic, and Q&A regression run: **43 tests passed**.
- Local Android debug build completed successfully: `build\\app\\outputs\\flutter-apk\\app-debug.apk`. The only build output beyond normal Gradle messages was the existing `device_info_plus` Kotlin Gradle Plugin compatibility warning.
- The combined Q&A/home regression run reached the new Q&A assertions successfully. Three existing home-test expectations remain red because the repository already contains different Oromo labels (`Barnoota`/`Baga Nagaan dhuftan!`) and the pre-existing home-layout expectation for `Koorsoota`; these are not Supabase or guest-route errors.
- No Supabase, database, migration, RLS, grant, RPC, Storage, Auth, production-data, or deployment operation was performed.
- WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE** until its mandatory production evidence is available.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-guest-account-route-gates-20261122-235402.md`

Production verification is still required for anonymous `public_free` lesson access, protected lesson/media authorization, and account-owned write denial. This local change must not be interpreted as a production RLS or RPC correction.

# LOCAL IMPLEMENTATION PROGRESS — MONTHLY ARCHIVE GUEST PAYMENT GATE

## Correction

`lib/features/courses/presentation/monthly_archive_screen.dart` now distinguishes visitors from authenticated unpaid students.

- A visitor who presses the archive's unlock button receives the shared login/register account-required dialog; the visitor is not sent to subscription plans or payment-method screens.
- A visitor cannot open `authenticated_free` or `subscription_required` lessons directly from the archive. Only `public_free` lessons continue to open.
- An authenticated unpaid student may still be directed to the subscription-plan flow for protected lessons.
- The existing secure lesson authorization in `LessonPlayerScreen` remains in place as a second boundary.

## Validation

- Dart analysis reported no compile errors; only the existing `withOpacity` deprecation information remains in this file.
- Android debug APK build completed successfully at `build\\app\\outputs\\flutter-apk\\app-debug.apk`.
- No database, migration, Supabase, RLS, grant, RPC, Storage, Auth, production-data, or deployment operation was performed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-monthly-archive-guest-gate-20261123-001416.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**.

# LOCAL IMPLEMENTATION PROGRESS — READER-LEVEL ACCOUNT ACTION GATES

## Scope

The guest route may open an authorized `public_free` lesson and use its reader/player to view, hear, or watch the lesson. Account-owned learning actions must not be silently performed with the synthetic `guest` identity. The same localized account-required dialog is now applied at the reader/player layer as a defense-in-depth UX boundary.

## Implemented local correction

- `lib/features/courses/presentation/text_reader_screen.dart`: bookmark and text-download actions require authentication; visitor bookmark loading is skipped outside explicit local fixture mode.
- `lib/features/courses/presentation/pdf_reader_screen.dart`: PDF download requires authentication; PDF viewing remains available only when the lesson has already been authorized by the existing lesson boundary.
- `lib/features/courses/presentation/audio_player_screen.dart`: bookmark, audio download, and quick private notes require authentication; visitor bookmark loading is skipped outside explicit local fixture mode. Audio playback itself remains available when the lesson is authorized, so public-free content remains usable to guests.
- `lib/features/courses/presentation/video_player_screen.dart`: video download and private notes require authentication; visitor note/progress/completion writes are skipped outside explicit local fixture mode. Video playback itself remains available when the lesson is authorized.
- `lib/core/widgets/auth_required_dialog.dart` remains the shared localized login/register/cancel flow. It is only a client UX gate; RLS and server-side lesson/media authorization remain authoritative.

This correction does not grant access to protected lessons, does not create an account, and does not change the existing subscription or lesson-access rules. It also does not change the offline entitlement policy; offline access remains subject to the previously documented server-authorized download boundary and later production verification.

## Validation evidence

- Direct Dart analysis of the five changed reader/auth files found **no compile errors**. Existing informational diagnostics remain, including async-context guidance and deprecated opacity APIs.
- `dart format` completed for the changed reader files.
- Focused learning, guest-only, and academic filtering tests: **38 passed** after this correction.
- Complete Flutter suite: **153 executed; 151 passed; 2 failed**. The failures remain confined to `test/offline_media_player_test.dart`: the existing `just_audio` platform-channel/timeout test and the existing PDF fixture expectation (`Fuula 1 / 5`). No guest-authentication gate test failed.
- No Supabase, database, migration, RLS, grant, RPC, Storage, Auth, production-data, or deployment operation was performed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-reader-auth-gates-20261118-053016.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**.

# LOCAL IMPLEMENTATION PROGRESS — REGISTRATION ADMINISTRATION AND STUDENT DIRECTORY

## Scope

The registration administration page now covers academic-level management and richer student administration, including filtering by the owner-selected gender values (male/female), academic level, academic year, kebele, village, and account status. This is local implementation evidence only; it does not establish that the corresponding production schema, privileges, or policies are present.

## Implemented locally

- `lib/features/admin/presentation/registration_administration_screen.dart`: added an Academic Levels tab with create/edit, ordering, and active/inactive controls; added active/inactive controls to Kebele, Village, and Academic Year rows; expanded the student directory with search and filters for gender, academic level, year, kebele, village, and account status; added student detail display and editing for gender and academic/location assignments; active assignments are selectable, while an existing inactive assignment is shown only so it can be retained; multi-select account-status actions require a recorded reason, and the selection is cleared when search, filters, or data reloads change the visible set.
- `lib/features/admin/services/registration_admin_service.dart`: added academic-level fetch/save and a scoped student academic-profile update operation. Existing writes remain subject to Supabase RLS and grants and will report failures if production does not authorize them.
- `lib/core/models/student_profile_model.dart`: added nullable `gender` parsing and serialization while preserving existing profiles without a gender value.
- `lib/features/auth/presentation/student_register_screen.dart`, `lib/features/auth/providers/auth_provider.dart`, and `lib/features/auth/services/supabase_auth_service.dart`: added required Male/Female selection to new student registration and passes the value through signup metadata.
- `supabase/migrations/20261127090000_student_gender_and_admin_registration.sql`: prepared a local migration to add a nullable gender column constrained to `male`/`female`, store it through the locally expected `handle_new_student_profile()` trigger function, grant reference-table INSERT/UPDATE and profile UPDATE privileges, and use active-admin checks for management policies. A `BEFORE UPDATE` trigger prevents non-active-admin changes to gender, role, account status/audit fields, and academic/location assignments without recursive profile reads in the profile RLS policy. Existing rows remain nullable and are not changed.

## Validation and boundaries

- `dart format` completed for the changed Dart files.
- Direct Dart analysis completed with **no errors**. It reported only informational lint notices, including pre-existing-style deprecated `DropdownButtonFormField.value` notices.
- `flutter test test/student_gender_model_test.dart test/admin_route_guard_test.dart --reporter expanded`: **7 tests passed**, covering gender parsing/serialization, legacy profiles without gender, and unauthenticated access denial for the registration administration page and other admin routes.
- `flutter build apk --debug` completed successfully and produced `build/app/outputs/flutter-apk/app-debug.apk`. Gradle emitted the existing restricted-Java-method and `device_info_plus` Kotlin Gradle Plugin warnings; neither prevented the build.
- The new gender migration is local only and has not been applied to any database. The current production migration history, active trigger definition, gender column, grants, and RLS behavior remain **NOT VERIFIED**. Do not apply this migration until the outstanding WP-11 production-evidence and migration-reconciliation gates are satisfied and deployment is separately approved.
- No Supabase settings, remote schema, policies, grants, functions, Storage, Auth settings, production data, or deployment were changed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-admin-registration-student-directory-20261128-0004EAT.md`

WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE**.

# LOCAL IMPLEMENTATION PROGRESS — ADMIN ANNOUNCEMENT RECIPIENT TARGETING

## Owner decision applied

The project owner selected **“Choose recipients for each announcement.”** The composer now requires an explicit set of recipient account statuses for each new announcement. This is a per-announcement delivery choice; it does not establish a general rule about every suspended or deactivated user's ability to read unrelated records.

## Implemented locally

- `lib/features/notifications/presentation/admin_announcements_screen.dart`: admins can target students by any combination of gender (Male/Female), academic level, academic year, kebele, and village. Selected filters are combined with AND semantics. The admin explicitly selects one or more recipient statuses (active, pending, suspended, deactivated). Empty status selection is rejected. New announcements are first saved as drafts; the screen reports a draft if database creation or server publication fails. Scheduling is clearly unavailable and unchecked publication saves a draft.
- `lib/features/notifications/services/announcements_service.dart` and `lib/core/models/announcement_model.dart`: targeting fields and recipient statuses are serialized. Live student announcement listing no longer makes a client-side audience authorization decision; it relies on database RLS. Demo filtering remains limited to demo fixtures. Legacy rows without the new field retain the historical all-status default in the model.
- `lib/features/home/presentation/beeksisa_screen.dart`: removed profile-based client filtering from live announcement reads so the database remains authoritative.
- `lib/features/auth/services/location_service.dart`: added active-village lookup for administrative audience selection.
- `lib/features/admin/presentation/unified_admin_dashboard_screen.dart`: the dashboard's announcement entry opens the guarded announcement-management screen rather than the former shortcut that used a synthetic admin ID.
- `lib/features/admin/presentation/registration_administration_screen.dart`: the student directory shows summary counts for the currently loaded/filtered students, gender categories, and account statuses to help admins understand the selected group before taking action.
- `supabase/migrations/20261127214500_announcement_recipient_targeting.sql`: prepared a **local-only** migration. It adds audience criteria and per-announcement status columns, keeps existing rows' historical all-status recipient behavior, defaults new direct inserts to active recipients, restricts publishing to the active-admin RPC path, broadcasts idempotently using the authenticated administrator and profile data, and makes newly broadcast rows visible only to their server-recorded recipients. Legacy published rows that have not gone through the new broadcast path keep their prior audience-read behavior. Course-based announcements are explicitly rejected because course targeting is not implemented. The migration depends on the local `20261127090000_student_gender_and_admin_registration.sql` and must not be applied remotely until WP-11 reconciliation and separate deployment approval are complete.
- `lib/core/localization/app_localizations.dart`: added recipient-targeting, status, and draft-flow text in Afaan Oromoo, Amharic, Arabic, and English.
- `test/announcement_targeting_model_test.dart`: covers targeting serialization, legacy-row compatibility, rejection of an empty recipient-status choice, and rejection of scheduling while no scheduler exists.

## Validation and boundaries

- Dart analyzer: **no errors** in the inspected implementation files. Remaining diagnostics are informational notices and existing duplicate `targetAudienceLabel` map-key warnings in the localization file.
- Focused Flutter tests for announcement targeting, notifications, and student gender: **15 passed**.
- Android debug APK: **built successfully** at `build/app/outputs/flutter-apk/app-debug.apk`. Existing restricted-Java-method and `device_info_plus` Kotlin Gradle Plugin warnings remain.
- SQL was not executed or applied. Production schema, migration history, grants, RLS policies, RPC definitions, Auth state, and Storage were not inspected or changed by this work. The migration is a proposed local definition only; its production compatibility remains **NOT VERIFIED**.
- Scheduling, course targeting, and broader read/retention behavior for suspended users remain outside this implementation. WP-11 remains **OPEN**; WP-12 remains **NOT SAFE TO EXECUTE**.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-announcement-recipient-targeting-20261128-0045EAT.md`

# LOCAL IMPLEMENTATION PROGRESS — ADMIN PAYMENT DASHBOARD

## Scope and evidence status

Local Flutter work on the administrator payment dashboard is complete for this package. This is local implementation and test evidence only. It does not prove that the production database has the required columns, grants, RLS policies, RPC definitions, or active-administrator checks. WP-11 remains **OPEN** and WP-12 remains **NOT SAFE TO EXECUTE**.

## Implemented locally

- `lib/features/subscriptions/presentation/admin_payment_dashboard_screen.dart`: annual-fee setup no longer substitutes a sample 500 ETB when the setting is missing; it validates a positive fee and positive duration, prevents duplicate submission while saving, records the current administrator ID and update time, and reports success only when the provider confirms the write. Failed writes remain visible in the dialog. Payment-method editing validates required name/code values, stays open on failure, and shows an in-progress state. Payment approval and rejection require a real current administrator ID; the synthetic `admin_001` fallback was removed. Approval passes the configured subscription duration. Rejection requires a reason and keeps database failures visible. The dashboard now shows load errors with retry instead of presenting a failed query as an empty payment list. A receipt storage path is no longer described as “Storage Verified”; the screen states that the path is not a verified image preview.
- `lib/features/subscriptions/providers/subscription_provider.dart`: fee-setting and payment-method writes now use `try/catch/finally`, expose failure messages, and reliably clear loading state. A successful method write is kept distinct from a subsequent list-refresh failure to prevent unsafe retries that could create duplicates.
- `lib/features/subscriptions/services/subscription_service.dart`: admin payment and payment-method read failures and write failures are rethrown for the provider to display; settings updates now include `updated_by`; payment-method update versus insert is determined by whether the database ID is empty rather than by a UUID-format guess.
- `test/admin_payment_dashboard_test.dart`: added a widget test proving invalid fee input is rejected without closing the dialog and a valid fee is saved.

## Validation

- Dart analyzer on the three changed implementation files and new widget test: **no errors**. Three existing informational notices remain in the dashboard (`withOpacity` deprecations and an unnecessary underscore warning).
- `test/admin_payment_dashboard_test.dart` and `test/payment_and_subscription_management_test.dart`: **12 tests passed**.
- Android debug APK build: **passed**, output at `build/app/outputs/flutter-apk/app-debug.apk`. Existing Gradle restricted-Java-method and `device_info_plus` Kotlin Gradle Plugin warnings remain.

## Remaining blockers and boundaries

- Actual production authorization is still determined by database RLS/grants and the payment approval/rejection RPCs. The app model only exposes the user's role here; it does not independently establish active account status. Production RPCs must enforce an active administrator, authenticated identity, pending-payment transition rules, and atomic subscription updates. Current production definitions and privileges are **NOT VERIFIED**; local migration files are not proof of production behavior.
- Receipt selection/upload remains a demo placeholder in the student payment screen. No receipt bucket, upload policy, or working preview path was verified. The dashboard therefore does not claim that a stored path proves an uploaded receipt. Real receipt upload and review must wait for verified Storage design and production evidence.
- Production `payment_methods` and `subscription_settings` schema/grants/RLS, including permission to write `updated_by`, remain subject to WP-11 evidence and migration reconciliation.

No SQL or migration file was edited or run. No Supabase configuration, database object, RLS policy, grant, function, trigger, Storage bucket/policy, Auth setting, production data, or deployment was changed. No remote connection was made.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-admin-payment-dashboard-20261128-0112EAT.md`

# LOCAL IMPLEMENTATION PROGRESS — STUDENT PAYMENT SUBMISSION GUARDS

## Scope and evidence status

The student-side payment submission flow now fails closed in the local Flutter client when the user is not a student or the annual fee is not configured. This is local app behavior only. It is not proof of server-side authorization, production payment settings, or production Storage configuration. WP-11 remains **OPEN**; WP-12 remains **NOT SAFE TO EXECUTE**.

## Implemented locally

- `lib/features/subscriptions/presentation/payment_submission_screen.dart`: removed the fake receipt-selection interaction and its fabricated storage path; receipt image upload is stated as unavailable until a real private receipt bucket and authorization policy are verified. A student must have a real student account to submit. The amount is read-only and comes from the configured annual fee; the 500 ETB fallback and `temp_student` identity were removed. Missing fee configuration blocks submission with an explanation. Failed payment submission errors are shown to the student.
- `lib/features/subscriptions/presentation/student_subscription_screen.dart`: the payment-method flow is disabled unless the account is a student, a positive annual fee is configured, and an active payment method is available. A missing payment-method setup is explained.
- `lib/core/localization/app_localizations.dart`: added receipt-upload-unavailable and student/payment-method requirement text in Afaan Oromoo, Amharic, Arabic, and English.
- `lib/features/subscriptions/providers/subscription_provider.dart` and `lib/features/subscriptions/services/subscription_service.dart`: payment submission now reliably clears loading state and reports database errors rather than leaving the form stuck or silently failing.
- `test/payment_submission_guard_test.dart`: verifies a guest is sent to the account-required page and an unconfigured fee leaves the amount empty/read-only and disables submission.

## Validation

- Dart analyzer: **no errors** in the changed implementation and test files. It reports four duplicate localization-map-key warnings and two deprecated-opacity informational notices.
- `test/payment_submission_guard_test.dart`, `test/admin_payment_dashboard_test.dart`, and `test/payment_and_subscription_management_test.dart`: **14 tests passed**.
- Android debug APK rebuilt successfully at `build/app/outputs/flutter-apk/app-debug.apk`. Gradle continues to show its restricted-Java-method and `device_info_plus` Kotlin Gradle Plugin warnings.

## Remaining blockers and boundaries

- Receipt image upload and preview still require a confirmed private Storage bucket, object-path design, and policies. None were created or verified. Students submit the real transaction reference and payment details without a receipt image for now.
- Read-only amount display is a client-side correctness guard, not a security boundary. Production authorization/RPC must be reviewed to determine whether the submitted amount is checked against the configured fee before approval. Production RPC definitions, policies, grants, and migration state remain unverified.
- Production `payments`, `payment_methods`, and `subscription_settings` definitions and privileges remain subject to WP-11 evidence collection and migration reconciliation.

No SQL or migration was edited or executed. No Supabase configuration, remote database, RLS, grant, RPC, Storage, Auth, production data, deployment, or phone installation was changed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-student-payment-guard-20261128-0125EAT.md`

# LOCAL IMPLEMENTATION PROGRESS — STUDENT LESSON ACADEMIC-YEAR AUTHORIZATION

## Scope and evidence status

This local-only package closes a server authorization gap in the current local migration definition: Flutter filters the course list by a student's registered academic year, but the lesson-content RPC did not enforce the same condition. The inspected local migrations do not establish current production behavior. WP-11 remains **OPEN**; WP-12 remains **NOT SAFE TO EXECUTE**.

## Implemented locally

- `supabase/migrations/20261127223000_student_lesson_academic_year_authorization.sql`: replaces the local `get_lesson_secure_content(uuid)` definition to require an active account for authenticated protected lesson access and to require a student's registered academic year to match the course before returning lesson content. It prefers `academic_year_id`; for legacy courses without an ID, it permits a normalized name match against `academic_years.name`, consistent with the existing Flutter listing fallback. It also preserves publication/course-active checks, academic-level checks, subscription checks for subscription-required lessons, and active teacher-assignment checks. `public_free` remains available to guests. The function returns protected fields only after its authorization branches pass. This migration is **not applied** to a local or remote database.
- `test/lesson_authorization_migration_contract_test.dart`: added a static migration-contract test for the year, account-status, academic-level, subscription, teacher-assignment, publication, and protected-field clauses. This is not a PostgreSQL runtime authorization test.
- Existing local Flutter year filtering remains in `lib/features/courses/services/academic_service.dart`; existing UI-level year filtering coverage is in `test/academic_and_learning_materials_test.dart`.

## Validation

- Migration-contract assertions executed against the local migration file: **passed**.
- `git diff --check`: **passed**; Git printed line-ending conversion notices for existing modified files.
- Dart formatter on the new test: **passed**.
- Flutter test execution was attempted for the new contract test and the existing academic-year test, but the Flutter test runner produced no output and did not complete; the runs were interrupted. Therefore those Flutter tests are **not verified as passing in this package**. PostgreSQL behavior has not been exercised in a disposable local database.

## Remaining blockers and boundaries

- This migration is local preparation only. Production schema, migration history, RPC definition, grants, RLS, and deployment readiness remain **NOT VERIFIED** under WP-11. Do not apply it remotely without the required evidence and separate deployment approval.
- The inspected local subscription schema does not associate a subscription with an academic year. This package checks the student's current course-year eligibility, but it does not enforce the approved no-automatic-carryover subscription rule. Historical subscription year cannot be inferred from the local schema; a separate design must address this without inventing backfill data.
- The inspected local migrations contain no server-recorded previous-open lesson entitlement. The approved post-expiry same-lesson rule therefore remains unimplemented. Product decisions about entitlement revocation after an academic-level change or lesson archival remain pending; this package makes no decision on either behavior.
- `public_free` intentionally remains public to guests, so it is not restricted by a student's academic year. This preserves the approved guest access rule.

No remote database, Supabase setting, Auth, Storage policy, production data, or deployment was changed. No migration was executed.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-lesson-year-authorization-20261128-0136EAT.md`

## Validation update — user-run Flutter test

The earlier note that the new Flutter test had not completed is superseded for the migration-contract test only. The project owner ran `flutter test --no-pub test/lesson_authorization_migration_contract_test.dart` from the Flutter project root and reported **1 test passed**. The broader `test/academic_and_learning_materials_test.dart` run did not complete in the agent's execution session and remains unverified here. PostgreSQL runtime behavior and production behavior remain unverified.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-lesson-year-test-result-20261128-0150EAT.md`

# LOCAL IMPLEMENTATION PROGRESS — OFFLINE DOWNLOAD FAIL-CLOSED GUARD

## Scope and evidence status

Inspection found that the local `DownloadService.startDownload()` simulated progress, returned a synthetic Android path, and persisted a `downloaded` status without transferring or saving a file. Flutter screens also displayed a “download started” message without checking whether an actual download succeeded. This local code behavior is confirmed; production behavior is not relevant to this client-side defect.

## Implemented locally

- `lib/features/courses/services/download_service.dart`: removed the simulated progress and synthetic local path. Offline downloads now return unavailable until a trusted offline-entitlement and real-file lifecycle exist. The service clears legacy persisted records created by the simulated implementation so they cannot continue to appear as real downloads.
- `lib/features/courses/presentation/lesson_details_screen.dart`, `pdf_reader_screen.dart`, `audio_player_screen.dart`, `video_player_screen.dart`, and `text_reader_screen.dart`: download actions no longer claim a download has started or completed; they report that offline downloads are unavailable.
- `lib/core/localization/app_localizations.dart`: added that message in Afaan Oromoo, Amharic, Arabic, and English.
- `test/offline_media_player_test.dart` and `test/student_learning_module_test.dart`: updated expectations so the client cannot mark content downloaded without a real, authorized offline implementation.

## Validation

- Dart analyzer on changed Dart files: **no errors**. Existing infos remain (BuildContext-across-async-gap and deprecated opacity notices); the localization file also retains four pre-existing duplicate-key warnings.
- Flutter test execution was attempted for `test/offline_media_player_test.dart` but stalled without output and was interrupted. Test results are therefore **not verified as passing** in this environment. The project owner should run the targeted tests from the project root.
- Formatter completed successfully.

## Remaining blockers and boundaries

- Actual offline downloads remain unavailable. Implementing them requires a server-trusted entitlement, expiry and suspension enforcement, real file storage, user/account binding, and lifecycle/cleanup behavior. This preserves the approved rule that paid offline access stops at subscription expiry.
- The separate server-side entitlement design, production Storage/RPC evidence, and WP-11 remain outstanding. No remote migration or deployment is authorized by this local change.
- Existing simulated download entries will be cleared when the updated app starts. The inspected implementation did not create actual files, so those entries represented placeholders.

No database, migration, Supabase configuration, production data, Storage policy, or deployment was changed for this package.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-offline-download-fail-closed-20261128-0205EAT.md`

# LOCAL IMPLEMENTATION PROGRESS — ADMIN LESSON MEDIA UPLOAD FLOW

## Scope and evidence status

Inspection of this local checkout found that PDF/audio/video/image lessons could be inserted directly as published before any selected file was validated or uploaded. Upload failures left published lessons with no media. The admin UI also sent wildcard MIME types such as `video/*` and `audio/*`, and the client treated a Storage upload as success even if the subsequent lesson-row update affected no row. These are confirmed local-code findings only; current production Storage policies and table permissions remain unverified under WP-11.

## Implemented locally

- `lib/features/courses/services/lesson_media_upload_rules.dart`: centralizes the accepted file extensions and concrete MIME types for PDF, audio, video, and image lessons, including case-insensitive matching.
- `lib/features/courses/presentation/admin_content_management_screen.dart`: requires a non-empty file whose extension matches the selected media type. Media lessons are inserted as drafts, use a saving state to prevent repeated submissions, upload first, and publish only after the upload and publication update both succeed. A failed upload or publication leaves the lesson as a draft and reports that state. Changing the content type clears an earlier file selection.
- `lib/features/courses/services/academic_service.dart`: creates a unique object path under `lessons/<lesson-id>/`, infers a concrete MIME type from the file extension, rejects unknown types, and verifies that the lesson row was updated. If the row update returns no row, it attempts to remove the newly uploaded object and reports failure.
- `lib/features/courses/providers/courses_provider.dart`: reloads admin course/lesson data after a successful media upload so the uploaded storage path is reflected in current metadata.
- `lib/core/localization/app_localizations.dart`: added localized validation, upload-failure, and publish-failure messages for Afaan Oromoo, Amharic, Arabic, and English.
- `test/offline_media_player_test.dart`: added focused extension/MIME mapping and mismatch assertions.

## Validation

- Dart analysis on the changed media-upload source and test files: **no errors**. Eight existing infos remain (deprecated dropdown `value` uses, one `prefer_final_fields`, and an existing unnecessary import).
- Formatter completed successfully.
- `flutter test --no-pub test/offline_media_player_test.dart` was attempted from this checkout but the runner produced no output and was interrupted. The new test is **not verified as passing** here. The owner’s earlier successful test run was from a different, incorrect folder and does not validate this checkout.
- No release or debug APK was built for this media-upload change.

## Remaining blockers and boundaries

- Actual signed-URL access and playback of a real uploaded file still depend on verified production Storage policies, RPC behavior, and object metadata. WP-11 remains **OPEN**; no production behavior is claimed as fixed.
- Offline downloads remain unavailable until the trusted entitlement and file-lifecycle design is implemented.
- No migration, SQL, remote database, Supabase configuration, Storage policy, production data, or deployment was changed by this package.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-admin-media-upload-20261128-0230EAT.md`

# LOCAL IMPLEMENTATION PROGRESS — AUDIO AND PDF TEST VERIFICATION

## Scope and evidence status

This update records local verification in the Downloads checkout only. It does not change the prior production-evidence classifications or close WP-11.

## Implemented locally

- `lib/features/courses/providers/audio_player_provider.dart`: changed native `just_audio` player creation to lazy initialization. Fixture playback and tests no longer construct a platform player; real server-backed playback still initializes and uses `just_audio` when required.
- `test/offline_media_player_test.dart`: explicitly enables demo fixtures only for the audio/PDF tests that exercise fixture UI, then resets the override. This keeps the PDF widget test independent from unavailable Supabase access while preserving its separate unauthorized-content test.

## Validation

- `dart format` completed for the changed provider and test file.
- Dart analyzer on the provider, test, and PDF reader: **no errors**. One existing informational style notice remains at `pdf_reader_screen.dart:40` (`prefer_final_fields`).
- `flutter test --no-pub test/offline_media_player_test.dart`, run from `C:\Users\Bone\Downloads\maaddaa_harashii_app`: **8 passed**.
- `flutter test --no-pub test/student_learning_module_test.dart`, run from `C:\Users\Bone\Downloads\maaddaa_harashii_app`: **13 passed**.
- These results supersede earlier entries in this plan that marked these two targeted suites as stalled or unverified. No full-suite result is claimed.

## Boundaries and remaining status

- This is local code and test evidence only. No build, migration, SQL, remote database, Supabase configuration, Auth, RLS, grant, Storage policy, production data, or deployment was changed.
- WP-11 remains **OPEN**. WP-12 remains **NOT SAFE TO EXECUTE** until WP-11 mandatory production evidence and acceptance criteria are satisfied.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-audio-pdf-tests-20261128-0405EAT.md`
## Full Flutter suite validation update — 2026-11-28

The first full-suite run exposed five outdated expectations for three Afaan Oromoo labels. The app labels had changed without an approved copy decision, so the established values were restored in `lib/core/localization/app_localizations.dart`: `welcomeGreeting` is `Nagaan dhuftan!`, `courses` is `Koorsoota`, and `projectDevSupportTitle` is `Deeggarsa Misooma Pirojektii Sooftiweerii`.

Validation from `C:\Users\Bone\Downloads\maaddaa_harashii_app`:

- `flutter test --no-pub`: **166 passed, 0 failed**.
- This includes the offline media, PDF, audio player, student learning, dashboard localization, and project-support tests.
- No full APK build or on-device smoke test was performed in this validation step.

This remains local-only evidence. No database, migration, Supabase configuration, Auth, RLS, grant, Storage policy, production data, or deployment was changed. WP-11 remains **OPEN**; WP-12 remains **NOT SAFE TO EXECUTE** pending the required production evidence.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-full-suite-20261128-0422EAT.md`
## Android debug build validation update — 2026-11-28

- `flutter build apk --debug --no-pub` completed successfully from `C:\Users\Bone\Downloads\maaddaa_harashii_app` in approximately 93 seconds.
- Generated local artifact: `build\app\outputs\flutter-apk\app-debug.apk` (204,923,900 bytes).
- Gradle emitted a future-compatibility warning because `device_info_plus` currently applies Kotlin Gradle Plugin. The build succeeded; this warning is not a test failure.
- The APK was not installed or launched on a phone. This build does not validate live Supabase behavior.
- No production changes were made. WP-11 remains **OPEN**; no remote migration or deployment is authorized.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-debug-apk-20261128-0425EAT.md`

## Local implementation progress — Admin Notifications & Alerts — 2026-11-30

This entry records a local Flutter implementation and test update based on the existing announcement and notification mechanisms. It does not close WP-11, establish current production behavior, or authorize production changes.

### Implemented locally

- `lib/features/admin/presentation/unified_admin_dashboard_screen.dart`: added one clearly named Notifications & Alerts entry in the administrator dashboard and routed it to the existing announcement manager. Removed the duplicate announcement panel and its client-only read/unread figures, which were not backed by authoritative delivery/read analytics. The administrator's personal notification bell remains a separate inbox entry.
- `lib/features/notifications/presentation/admin_announcements_screen.dart`: organized the existing manager into Overview, Published, Scheduled, Drafts, and Archived views; added a student-style preview; added confirmation before immediate publication; prevents repeat submissions while a write is in progress; distinguishes saved drafts, successful publication, and errors; and exposes explicit unavailable states for unsupported capabilities.
- The overview reports only counts of saved announcement records by their stored status. These are not recipient totals, delivery counts, open rates, or read/acknowledgment metrics. No recipient count is estimated in the client before publication.
- Course-target publication is blocked in the local UI because the available local broadcast contract does not support course targeting. Existing course-target drafts are described as unsupported rather than silently sent to a broader audience.
- `lib/features/notifications/services/announcements_service.dart`: added a strict management-listing path that surfaces backend read errors to the screen instead of converting them into an empty result. Demo fixtures are identified as preview data and are not reported as sent announcements.
- `lib/features/home/presentation/beeksisa_screen.dart`: removed the administrator shortcut from the student announcements feed so that feed remains student-facing.
- `lib/core/models/announcement_model.dart`, `lib/core/localization/app_localizations.dart`, and `test/notifications_and_announcements_test.dart`: added truthful status-count aggregation, localized Notifications & Alerts labels/status messaging, and coverage that counts are based on stored records rather than invented engagement metrics. `test/unified_admin_management_test.dart` now expects the renamed Oromo and Arabic dashboard-tab labels.

### Local mechanism and limitations

- The Flutter manager continues to use the existing announcement publication mechanism, including the `broadcast_announcement` RPC for broadcast publication. The local definition in `supabase/migrations/20261127214500_announcement_recipient_targeting.sql` is local-only implementation evidence; it is not evidence that the live production RPC, columns, grants, or policies match it.
- The existing student notification inbox and announcement feed remain the presentation paths. This update did not create a second notification-delivery system or alter the database notification lifecycle.
- Automatic scheduling is unavailable because this local implementation has no verified scheduler/worker path. A Scheduled view may show stored records, but the UI does not claim those records will be sent automatically.
- Per-recipient delivery/read analytics, push notification delivery, SMS delivery, attachments, priority, action buttons, and deep-link fields are unavailable in the inspected local data contract. The UI identifies these limitations instead of displaying fabricated metrics or implying support.
- Direct event-notification creation paths elsewhere in the app, suspended-user read/retention behavior, and production authorization remain separate unresolved work and evidence requirements. This entry does not establish that all notification writes are server-authorized.

### Validation evidence

Run from `C:\Users\Bone\Downloads\maaddaa_harashii_app`:

- `flutter test --no-pub --reporter compact`: **180 passed, 0 failed** after updating two stale dashboard-tab label assertions.
- `flutter test --no-pub test/notifications_and_announcements_test.dart`: **12 passed**.
- `flutter test --no-pub test/unified_admin_management_test.dart`: **8 passed**, including six-tab rendering and Arabic RTL labels.
- Direct Dart analysis of the seven changed production/test Dart files exited **0** with **7 info-level lints** and no errors.
- Flutter SDK full-project analysis previously reported existing project-wide info/warning findings; this local targeted analysis does not claim the whole repository is lint-free.

### Safety and status

- The authoritative master file was backed up before this append to: `C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-notifications-alerts-20261130-1752EAT.md`.
- Only local Flutter source, local tests, and this documentation file were changed for this package. No SQL/migration, Supabase configuration, production database, Auth, RLS, grants, Storage policy, production data, real broadcast, SMS, or deployment operation was performed.
- WP-11 remains **OPEN**. Production schema, policies, RPC definitions/privileges, notification behavior, and scheduler availability remain **NOT VERIFIED** by this implementation. No finding ID or work-package ID is closed or renumbered by this entry.

## Local payment-receipt storage reduction — 2026-11-30

### Implemented locally

- Added `image` 4.13.1, the pure-Dart image codec, to resize and encode selected receipt images before upload.
- Added `lib/features/subscriptions/services/receipt_image_optimizer.dart`. It applies image orientation, limits the longest edge to 1600 pixels, encodes JPEG at quality 82, and progressively reduces oversized output toward 450 KiB while preserving aspect ratio. Re-encoding also avoids retaining source image metadata such as GPS coordinates.
- `lib/features/subscriptions/presentation/payment_submission_screen.dart` now performs image optimization off the UI isolate, stores/uploads the JPEG result, and shows progress while optimization runs.
- `lib/features/subscriptions/services/subscription_service.dart` uploads receipt objects with explicit `image/jpeg` content type and `upsert: false`.
- Added `test/receipt_image_optimizer_test.dart` for JPEG output/dimension bounds and invalid-image rejection.

### Validation

- `flutter test --no-pub test/receipt_image_optimizer_test.dart test/payment_submission_guard_test.dart test/payment_and_subscription_management_test.dart`: **15 passed**.
- Dart formatter completed for the changed files. The tests compile the changed receipt service and screen paths.
- No release APK build or phone upload was performed in this slice.

### Retention and deletion boundary

- Existing stored receipts were not deleted or modified.
- Automatic cleanup remains **NOT IMPLEMENTED**. Subscription expiry alone is not a safe deletion condition for financial evidence. The organization must set the retention period and identify handling for pending, rejected/appealed, and approved payments before any cleanup can be enabled.
- No scheduled backend job has been verified. Cleanup must run server-side, preserve payment rows and an auditable deletion marker, and exclude pending or disputed cases. It must not rely on the student/admin Flutter client to delete objects.
- No SQL, migration, Supabase setting, Storage policy, database record, or production object was changed. WP-11 remains **OPEN**; production storage configuration and cleanup scheduler remain unverified.

Backup created before this documentation update:

`C:\Users\Bone\Downloads\maaddaa_harashii_app\docs\Pasted%20markdown%286%29.backup-receipt-storage-retention-20261130.md`
