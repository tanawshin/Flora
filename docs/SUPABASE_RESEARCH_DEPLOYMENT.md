# Flora v3.0 — Supabase Research Data Collection Deployment Guide

## 1. Architecture Summary

- **Local-First Personal Storage:** All personal menstrual, symptom, mood, note, PMOS, and pregnancy records stay in Flora's on-device SQLite database.
- **Google Drive Backup:** Remains completely separate (encrypted personal backup in `appDataFolder`).
- **Supabase Research Database:** Optional, consent-controlled centralized PostgreSQL database accessed exclusively through authenticated Supabase Edge Functions.
- **Zero Service-Role Exposure:** The Flutter app uses ONLY `FLORA_SUPABASE_URL` and `FLORA_SUPABASE_ANON_KEY` (passed via `--dart-define`). The `SUPABASE_SERVICE_ROLE_KEY` lives strictly inside Supabase Edge Function secrets.

## 2. Database Migration

Apply the migration to your Supabase project:

```bash
supabase link --project-ref <YOUR_PROJECT_REF>
supabase db push
```

Migration file: `supabase/migrations/20261229000001_flora_research_schema.sql`

Creates 8 RLS-protected tables:
- `research_participants`
- `research_participant_identities`
- `research_consents` (`PERIOD`, `PMOS`, `PREGNANCY` — all default `false`)
- `research_consent_audit` (append-only, protected by trigger)
- `research_period_records`
- `research_pmos_records`
- `research_pregnancy_records`
- `research_sync_log` (metadata only — never stores health payloads)

## 3. Required Edge Function Secrets

Set these in Supabase Dashboard (`Project Settings -> Edge Functions -> Secrets`) or via CLI:

```bash
supabase secrets set SUPABASE_URL=https://<YOUR_PROJECT_REF>.supabase.co
supabase secrets set SUPABASE_ANON_KEY=<YOUR_ANON_KEY>
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=<YOUR_SERVICE_ROLE_KEY>
```

## 4. Deploy Edge Functions

```bash
supabase functions deploy research-consent-update
supabase functions deploy research-consent-withdraw
supabase functions deploy research-submit-period
supabase functions deploy research-submit-pmos
supabase functions deploy research-submit-pregnancy
supabase functions deploy research-delete-data
```

## 5. Flutter Build Configuration

Build Flora with your Supabase project URL and anon key:

```bash
flutter build apk --release \
  --dart-define=FLORA_SUPABASE_URL=https://<YOUR_PROJECT_REF>.supabase.co \
  --dart-define=FLORA_SUPABASE_ANON_KEY=<YOUR_ANON_KEY>
```

If these defines are omitted, Flora operates 100% offline and fails closed on all research network calls.

## 6. Retention & Deletion Policy

- Users may withdraw consent for any category (`PERIOD`, `PMOS`, `PREGNANCY`) at any time in **Settings & Privacy**.
- Withdrawal immediately blocks local queueing/submission and updates `research_consents` + `research_consent_audit`.
- Users may request deletion of previously contributed records per category via `research-delete-data`, which deletes rows from the corresponding `research_*_records` table and logs the deletion event.
- Point-in-time database backups expire according to your Supabase plan retention window; irreversibly aggregated/published analyses cannot be retroactively altered.

## 7. Manual Actions Required Before Production Collection

1. Link your Supabase project and run `supabase db push`.
2. Configure Edge Function secrets and deploy all 6 Edge Functions.
3. Verify RLS policies by attempting direct `anon` and `authenticated` inserts (must be rejected with HTTP 401/403).
4. Obtain appropriate institutional ethics approval where required prior to collecting participant research data.
