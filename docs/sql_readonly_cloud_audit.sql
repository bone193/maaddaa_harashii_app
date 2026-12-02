-- READ-ONLY CLOUD SCHEMA & SECURITY AUDIT (Single-Statement JSON Output)
-- Safe to run in Supabase SQL Editor: zero writes, zero schema changes.

SELECT jsonb_pretty(
  jsonb_build_object(
    'postgres_version', version(),
    'tables', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'table', c.relname,
        'rls_enabled', c.relrowsecurity,
        'rls_forced', c.relforcerowsecurity
      ) ORDER BY c.relname), '[]'::jsonb)
      FROM pg_class c
      JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relkind = 'r'
    ),
    'row_counts', jsonb_build_object(
      'academic_levels', (SELECT jsonb_build_object('total', count(*), 'active', count(*) FILTER (WHERE is_active)) FROM public.academic_levels),
      'academic_years', (SELECT jsonb_build_object('total', count(*), 'active', count(*) FILTER (WHERE is_active)) FROM public.academic_years),
      'kebeles', (SELECT jsonb_build_object('total', count(*), 'active', count(*) FILTER (WHERE is_active)) FROM public.kebeles),
      'villages', (SELECT jsonb_build_object('total', count(*), 'active', count(*) FILTER (WHERE is_active)) FROM public.villages),
      'profiles', (SELECT count(*) FROM public.profiles)
    ),
    'functions', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'name', p.proname,
        'security_definer', p.prosecdef,
        'config', p.proconfig,
        'definition', pg_get_functiondef(p.oid)
      ) ORDER BY p.proname), '[]'::jsonb)
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
      WHERE n.nspname = 'public'
        AND p.prokind = 'f'
    ),
    'triggers', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'schema', event_object_schema,
        'table', event_object_table,
        'trigger', trigger_name,
        'timing', action_timing,
        'event', event_manipulation
      ) ORDER BY event_object_schema, event_object_table, trigger_name), '[]'::jsonb)
      FROM information_schema.triggers
      WHERE event_object_schema IN ('public', 'auth')
    ),
    'policies', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'schema', schemaname,
        'table', tablename,
        'policy', policyname,
        'roles', roles,
        'cmd', cmd
      ) ORDER BY schemaname, tablename, policyname), '[]'::jsonb)
      FROM pg_policies
      WHERE schemaname IN ('public', 'storage')
    ),
    'storage_buckets', (
      SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'id', id,
        'name', name,
        'public', public
      ) ORDER BY id), '[]'::jsonb)
      FROM storage.buckets
    )
  )
) AS cloud_audit_report;
