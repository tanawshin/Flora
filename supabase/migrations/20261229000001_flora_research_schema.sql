-- Flora v3.0 — Consent-Based Reproductive Health Research Schema & RLS
-- Fundamental Rule: NO EXPLICIT, VERIFIED CONSENT = NO RESEARCH DATA STORAGE.

create extension if not exists "pgcrypto";

-- 1. Pseudonymized research participants (no email, phone, or real name)
create table if not exists public.research_participants (
  id uuid primary key default gen_random_uuid(),
  participant_code text not null unique,
  account_status text not null default 'active'
    check (account_status in ('active', 'withdrawn', 'deleted')),
  created_at timestamptz not null default now()
);

-- 2. Restricted auth-to-participant mapping (never exposed publicly)
create table if not exists public.research_participant_identities (
  auth_user_id uuid primary key references auth.users(id) on delete cascade,
  participant_id uuid not null unique references public.research_participants(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- 3. Independent category-level consent states (default OFF)
create table if not exists public.research_consents (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.research_participants(id) on delete cascade,
  consent_category text not null check (consent_category in ('PERIOD', 'PMOS', 'PREGNANCY')),
  is_granted boolean not null default false,
  consent_version text not null,
  include_historical boolean not null default false,
  authorized_scope jsonb not null default '{}'::jsonb,
  granted_at timestamptz,
  withdrawn_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (participant_id, consent_category)
);

create index if not exists idx_research_consents_participant
  on public.research_consents (participant_id, consent_category);

-- 4. Append-only consent audit log
create table if not exists public.research_consent_audit (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.research_participants(id) on delete cascade,
  consent_category text not null check (consent_category in ('PERIOD', 'PMOS', 'PREGNANCY')),
  previous_status boolean not null,
  new_status boolean not null,
  consent_version text not null,
  include_historical boolean not null default false,
  changed_at timestamptz not null default now()
);

create index if not exists idx_research_consent_audit_participant
  on public.research_consent_audit (participant_id, changed_at desc);

-- Prevent modification or deletion of append-only audit rows
create or replace function public.prevent_consent_audit_mutation()
returns trigger
language plpgsql
as $$
begin
  raise exception 'research_consent_audit is append-only and cannot be modified or deleted';
end;
$$;

drop trigger if exists trg_prevent_consent_audit_update on public.research_consent_audit;
create trigger trg_prevent_consent_audit_update
  before update or delete on public.research_consent_audit
  for each row execute function public.prevent_consent_audit_mutation();

-- 5. Category-isolated research tables
create table if not exists public.research_period_records (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.research_participants(id) on delete cascade,
  idempotency_key text not null,
  record_date date not null,
  is_historical boolean not null default false,
  consent_version text not null,
  payload jsonb not null,
  submitted_at timestamptz not null default now(),
  unique (participant_id, idempotency_key)
);

create index if not exists idx_research_period_participant
  on public.research_period_records (participant_id, record_date desc);

create table if not exists public.research_pmos_records (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.research_participants(id) on delete cascade,
  idempotency_key text not null,
  is_historical boolean not null default false,
  consent_version text not null,
  payload jsonb not null,
  submitted_at timestamptz not null default now(),
  unique (participant_id, idempotency_key)
);

create index if not exists idx_research_pmos_participant
  on public.research_pmos_records (participant_id, submitted_at desc);

create table if not exists public.research_pregnancy_records (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.research_participants(id) on delete cascade,
  idempotency_key text not null,
  is_historical boolean not null default false,
  consent_version text not null,
  payload jsonb not null,
  submitted_at timestamptz not null default now(),
  unique (participant_id, idempotency_key)
);

create index if not exists idx_research_pregnancy_participant
  on public.research_pregnancy_records (participant_id, submitted_at desc);

-- 6. Sync metadata log (NEVER stores sensitive health payloads)
create table if not exists public.research_sync_log (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.research_participants(id) on delete cascade,
  category text not null check (category in ('PERIOD', 'PMOS', 'PREGNANCY')),
  submission_status text not null check (submission_status in ('accepted', 'rejected', 'deleted', 'withdrawn')),
  submitted_at timestamptz not null default now(),
  error_code text,
  record_reference text
);

create index if not exists idx_research_sync_log_participant
  on public.research_sync_log (participant_id, submitted_at desc);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- All writes MUST go through authenticated Edge Functions using service_role.
-- Direct client-side inserts/updates/deletes are strictly blocked.
-- ============================================================================

alter table public.research_participants enable row level security;
alter table public.research_participant_identities enable row level security;
alter table public.research_consents enable row level security;
alter table public.research_consent_audit enable row level security;
alter table public.research_period_records enable row level security;
alter table public.research_pmos_records enable row level security;
alter table public.research_pregnancy_records enable row level security;
alter table public.research_sync_log enable row level security;

-- Authenticated users may ONLY read their own consent state & sync metadata.
drop policy if exists "Users read own consents" on public.research_consents;
create policy "Users read own consents"
  on public.research_consents
  for select
  to authenticated
  using (
    participant_id in (
      select participant_id
      from public.research_participant_identities
      where auth_user_id = auth.uid()
    )
  );

drop policy if exists "Users read own sync log" on public.research_sync_log;
create policy "Users read own sync log"
  on public.research_sync_log
  for select
  to authenticated
  using (
    participant_id in (
      select participant_id
      from public.research_participant_identities
      where auth_user_id = auth.uid()
    )
  );

-- Explicitly revoke direct client-side write privileges from anon & authenticated.
revoke insert, update, delete on public.research_participants from anon, authenticated;
revoke insert, update, delete on public.research_participant_identities from anon, authenticated;
revoke insert, update, delete on public.research_consents from anon, authenticated;
revoke insert, update, delete on public.research_consent_audit from anon, authenticated;
revoke insert, update, delete on public.research_period_records from anon, authenticated;
revoke insert, update, delete on public.research_pmos_records from anon, authenticated;
revoke insert, update, delete on public.research_pregnancy_records from anon, authenticated;
revoke insert, update, delete on public.research_sync_log from anon, authenticated;
