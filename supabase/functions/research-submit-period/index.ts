import {
  authenticateParticipant,
  jsonResponse,
  logSyncEvent,
  validateAllowedKeys,
  verifyActiveConsent,
} from "../_shared/research_guard.ts";

const ALLOWED_PERIOD_KEYS = new Set([
  "period_start_dates",
  "period_end_dates",
  "bleeding_duration_days",
  "bleeding_patterns",
  "flow_records",
  "cycle_lengths",
  "cycle_history",
  "symptoms",
  "mood_records",
  "daily_notes",
  "prediction_summary",
  "prediction_confidence",
  "prediction_uncertainty",
]);

Deno.serve(async (req) => {
  if (req.method !== "POST") return jsonResponse({ error: "METHOD_NOT_ALLOWED" }, 405);

  const auth = await authenticateParticipant(req);
  if (auth instanceof Response) return auth;

  const body = await req.json().catch(() => null);
  const idempotencyKey = String(body?.idempotency_key ?? "").trim();
  const recordDate = String(body?.record_date ?? "").trim();
  const isHistorical = body?.is_historical === true;
  const payload = body?.payload as Record<string, unknown> | undefined;

  if (!idempotencyKey || !recordDate || !payload || typeof payload !== "object") {
    return jsonResponse({ error: "INVALID_PAYLOAD" }, 400);
  }

  const consent = await verifyActiveConsent(
    auth.adminClient,
    auth.participantId,
    "PERIOD",
    isHistorical,
  );
  if (consent instanceof Response) return consent;

  const unauthorized = validateAllowedKeys(payload, ALLOWED_PERIOD_KEYS);
  if (unauthorized.length > 0) {
    await logSyncEvent(auth.adminClient, auth.participantId, "PERIOD", "rejected", "OUT_OF_SCOPE_FIELDS");
    return jsonResponse({ error: "OUT_OF_SCOPE_FIELDS", fields: unauthorized }, 400);
  }

  const scope = (consent.authorized_scope ?? {}) as Record<string, unknown>;
  if ("daily_notes" in payload && scope.include_notes !== true) {
    await logSyncEvent(auth.adminClient, auth.participantId, "PERIOD", "rejected", "NOTES_NOT_AUTHORIZED");
    return jsonResponse({ error: "NOTES_NOT_AUTHORIZED" }, 403);
  }

  const { data: inserted, error } = await auth.adminClient
    .from("research_period_records")
    .upsert(
      {
        participant_id: auth.participantId,
        idempotency_key: idempotencyKey,
        record_date: recordDate,
        is_historical: isHistorical,
        consent_version: String(consent.consent_version),
        payload,
      },
      { onConflict: "participant_id,idempotency_key", ignoreDuplicates: true },
    )
    .select("id")
    .maybeSingle();

  if (error) {
    await logSyncEvent(auth.adminClient, auth.participantId, "PERIOD", "rejected", "DB_WRITE_FAILED");
    return jsonResponse({ error: "DB_WRITE_FAILED" }, 500);
  }

  await logSyncEvent(
    auth.adminClient,
    auth.participantId,
    "PERIOD",
    "accepted",
    undefined,
    inserted?.id ?? idempotencyKey,
  );

  return jsonResponse({
    status: "accepted",
    category: "PERIOD",
    record_reference: inserted?.id ?? idempotencyKey,
  });
});
