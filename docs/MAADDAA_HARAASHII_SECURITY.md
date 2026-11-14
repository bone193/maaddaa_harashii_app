# MAADDAA HARAASHII Security Baseline

## Status

This is a living security record. Local source and migrations are verified repository evidence. Production Supabase state is not independently queried and must be marked unknown until an authorized read-only inventory is available.

## Confirmed hosted findings

Authorized read-only inspection confirmed that the hosted project currently has only the registration foundation tables (`academic_levels`, `kebeles`, `villages`, and `profiles`). The hosted profile UPDATE policy allows self-updates based only on `id = auth.uid()`, while the observed role-protection trigger covers role but not academic-level or location assignments. The hosted project has no CLI migration-history relation. These are production findings; no production correction has been applied.

The registration correction is now deployed and verified: `academic_years` has active-read/admin-manage policies, the profile UPDATE `WITH CHECK` preserves role and registration authority fields, and the registration-link trigger runs on profile INSERT and UPDATE.

## Implemented local safeguards

- Payment approval returns failure when Supabase is unavailable; it never creates local approved state.
- Subscription status returns `null` when it cannot be verified.
- An approved subscription requires a non-null future expiry date in the client model.
- Local Auth subscription mutation and locally generated approval expiry were removed.
- Secure lesson content fails closed without a configured backend.
- The client no longer decides the Supabase authorization result from subscription/admin booleans before calling the database function.
- The Flutter lesson model now carries the database-defined three-level access classification; lesson-number position is no longer treated as a policy.
- Lesson details now request the secure lesson payload before rendering text/PDF/audio/video resource cards; downloads reject requests without a backend-authorized lesson result.
- Registration now treats academic years, academic levels, Kebeles, and Villages as backend records and revalidates their relationships before signup.
- The prepared registration migration forces Auth-created profiles to student role and prevents students from changing role or registration authority fields through the protected update policy.
- The prepared registration trigger functions use an explicit safe `search_path` and revoke `PUBLIC`, `anon`, and `authenticated` execution privileges.

## Remaining release blockers

- The live lesson schema and `get_lesson_secure_content()` definition are not verified.
- Local `lessons` has no authoritative `public_free`, `authenticated_free`, or `subscription_required` field.
- The local secure function still has a broad teacher/admin bypass and needs assignment-aware authorization.
- Private Storage buckets and `storage.objects` policies are not verified.
- Live RLS, SECURITY DEFINER search paths, and execute grants are not verified.
- Demo course/payment data remains in non-authorization service paths and must be impossible to use as production protected content.
- Direct media-reader construction and previously persisted offline files still require platform-level/private-storage review; the client gate is defense in depth, not a replacement for the secure RPC and Storage policies.
- The local access-level migration is prepared but not SQL-validated or deployed because no local PostgreSQL/Supabase execution environment is available.
- The local registration/academic-year migration is prepared but not SQL-validated or deployed for the same reason.

## Required security boundary

Only database authorization may decide whether a lesson payload or protected media is returned. UI locks, client booleans, lesson numbers, local subscription objects, and hidden URLs are not security controls.

## Production rule

Any migration or Supabase setting change requires live inspection, backup/recovery planning, a reviewed change set, explicit owner authorization, and a tested rollback strategy. This document does not authorize production execution.
