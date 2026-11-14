# MAADDAA HARAASHII Implementation Roadmap

## Completed in the current session

1. Read the autonomy requirements and existing project documentation.
2. Established local analyzer/test baseline.
3. Removed local subscription approval and expiry fabrication.
4. Made subscription verification and secure lesson access fail closed without Supabase.
5. Updated focused regression tests and corrected two UI test contracts.
6. Prepared the local lesson access authorization migration and Flutter access-level model.
7. Added academic-year-aware student registration with backend validation and production fail-closed configuration behavior.
8. Added local admin management UI/service for Kebeles, Villages, Academic Years, and Students.
9. Prepared the local registration integrity migration with server-side link validation and student role protection.
10. Prepared and deployed the cloud-core bundle `supabase/migrations/20261113180000_cloud_core_bundle.sql` with lesson access levels, payment/subscription foundations, secure lesson RPC, column-level lesson protection, and private lesson media Storage policies.
11. Verified the deployed cloud tables, security functions, RLS policies, private Storage bucket, and Storage policies through read-only Supabase queries.
12. Hardened `LessonPlayerScreen` so client subscription flags and roles cannot bypass the secure lesson RPC.
13. Added the administrator content-management selector for the database-backed lesson access policy.
14. Added admin payment-method editing for account details and payment instructions.
15. Added PDF/audio/video file selection and private `lesson-media` upload flow for lessons.
16. Added a cloud-backed admin overview with real student, teacher, course, lesson, subscription, payment, and revenue metrics.
17. Added admin announcements shortcut and removed misleading demo notification/announcement results after configured-cloud failures.
18. Added student search, detail view, and authenticated-admin account status controls; prepared `20261114160000_student_account_controls.sql`.
19. Added cloud-backed teacher verification, account status, and granular permission loading/actions; prepared `20261114170000_teacher_permissions.sql`.
20. Added verified-teacher course assignment from the administrator roles tab.
21. Added verified-teacher enforcement to Q&A selection and prepared the database authorization hardening migration.
22. Added direct administrator shortcuts for Q&A and exam management.
23. Hardened Q&A and exam services so configured-cloud failures do not silently use demo records.
24. Prepared Q&A database enforcement requiring active, approved teachers for answers.
25. Fixed Android build compatibility for the file upload dependency and verified a debug APK build.

## Next dependency-ordered work

1. Apply and verify the pending admin/payment/notification/account-control migrations in a controlled Supabase environment.
2. Reconcile migration history and establish a safe repeatable deployment process; do not use `db push` or `migration repair` until the hosted history is reconciled.
3. Create controlled test records through the admin workflow and execute database-level free/paid lesson and subscription access tests.
4. Execute database-level teacher verification/assignment, audit, and private-media tests.
5. Complete payment resubmission, subscription scope/duration, reminders, reports, localization, accessibility, and release testing.

## Production gate

No production database, Auth, RLS, Storage, payment setting, or data change may be executed without explicit owner authorization after the exact change and recovery plan are shown.
