-- ============================================================================
-- DB Detective — Supabase RLS policies for the `waitlist` table
--
-- Apply in: Supabase Dashboard → SQL Editor
--   https://supabase.com/dashboard/project/<YOUR_PROJECT_REF>/sql
--
-- Context: index.html embeds the Supabase anon key client-side and calls
--   POST /rest/v1/waitlist  (signup)
--   GET  /rest/v1/waitlist?select=id  (public count for progress bars)
-- The anon key is intentionally public; security must come from RLS, not key
-- secrecy. These policies allow anonymous signups and anonymous count reads
-- while keeping the table otherwise locked down.
-- ============================================================================

-- 1. Turn on Row Level Security (off by default in Supabase)
alter table if exists waitlist enable row level security;

-- 2. Allow anonymous INSERT — the waitlist signup form in index.html
create policy if not exists "Waitlist: anonymous signup"
  on waitlist for insert
  to anon
  with check (true);

-- 3. Allow anonymous SELECT — the public waitlist count rendered by index.html
--    (used for progress bars / live strip). RLS is row-level; this exposes
--    every row to anyone with the anon key. If you want to prevent email
--    harvesting, replace this with a server-side Edge Function for counts.
create policy if not exists "Waitlist: anonymous count read"
  on waitlist for select
  to anon
  using (true);

-- ============================================================================
-- Hardening recommendations (apply as needed)
-- ============================================================================

-- A. Rate-limit anonymous signups to prevent spam / email enumeration:
--    Supabase applies a default rate limit to the anon key, but you can add
--    stricter limits via an Edge Function or a database trigger instead of
--    exposing the table directly.

-- B. If you only need the count and never the email list, revoke SELECT on
--    the email column (Supabase supports column-level policies on newer plans)
--    or move the count into a secure Postgres function / Edge Function that
--    returns only the integer, then call that from index.html.

-- C. To restrict by email domain or validate format at the DB level:
--    create policy "Waitlist: validated signup"
--      on waitlist for insert to anon
--      with check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$');
-- ============================================================================
