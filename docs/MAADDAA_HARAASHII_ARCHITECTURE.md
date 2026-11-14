# MAADDAA HARAASHII Architecture

## Current implementation

The Flutter application uses feature-first organization under `lib/features/`, shared models/widgets/theme/configuration under `lib/core/`, and Provider for state management. Supabase Auth and PostgreSQL are accessed through feature services. Several services include development/demo fallbacks.

## Target architecture

Screens depend on Providers, Providers depend on repositories/services, and repositories use Supabase Auth, database RPCs, RLS-protected queries, and private Storage delivery. Authorization results must be returned by the backend and consumed consistently by lesson details, text/PDF readers, audio/video players, archives, and downloads.

## Environment separation

- Development: isolated demo/test data and explicitly enabled demo UI.
- QA/staging: production-shaped schema with synthetic accounts and private media.
- Production: real Supabase project, no demo authorization fallback, no service-role key in Flutter.

The current production project identity is owner-supplied but live schema/deployment state remains unverified.

## Quality attributes

Feature boundaries support maintainability and testing. Database-side authorization supports security and auditability. Private media delivery supports privacy. Provider/repository separation supports reuse and future backend evolution. Localization and RTL must be applied at the presentation boundary without duplicating authorization logic.
