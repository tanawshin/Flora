import {
  authenticateParticipant,
  jsonResponse,
  logSyncEvent,
  validateAllowedKeys,
  verifyActiveConsent,
} from "../_shared/research_guard.ts";

const ALLOWED_PMOS_KEYS = new Set([
  "menstrual_irregularity_summary",
  "reported_pmos_symptoms",
  "hyperandrogenic_symptoms",
  "metabolic_information",
  "family_history",
  "lifestyle_information",
  "hormonal_lab_records",
  "ultrasound_information",
  "amh_records",
  "clinical_evaluation_status",
  "previous_diagnosis_info",
  "assessment_observations",
  "diagnosis_not_established_in_flora",
]);

Deno.serve(async (req) => {
  if (req.method !== "POST") return jsonResponse({ error: "METHOD_NOT_ALLOWED" }, 405);

  const auth = await authenticateParticipant(req);
  if (auth instanceof Response) return auth;

  const body = await req.json().catch(() => null);
  const idempotencyKey = String(body?.idempotency_key ?? "").trim();
  const isHistorical = body?.is_historical === true;
  const payload = body?.payload as Record<string, unknown> | undefined;

  if (!idempotencyKey || !payload || typeof payload !== "object") {
    return jsonResponse({ error: "INVALID_PAYLOAD" }, 400);
  }

  const consent = await verifyActiveConsent(
    auth.adminClient,
    auth.participantId,
    "PMOS",
    isHistorical,
  );
  if (consent instanceof Response) return consent;

  const unauthorized = validateAllowedKeys(payload, ALLOWED_PMOS_KEYS);
  if (unauthorized.length > 0) {
    await logSyncEvent(auth.adminClient, auth.participantId, "PMOS", "rejected", "OUT_OF_SCOPE_FIELDS");
    return jsonResponse({ error: "OUT_OF_SCOPE_FIELDS", fields: unauthorized }, 400);
  }

  const scope = (consent.authorized_scope ?? {}) as Record<string, unknown>;
  if ("menstrual_irregularity_summary" in payload && scope.include_supporting_menstrual !== true) {
    await logSyncEvent(auth.adminClient, auth.participantId, "PMOS", "rejected", "SUPPORTING_MENSTRUAL_NOT_AUTHORIZED");
    return jsonResponse({ error: "SUPPORTING_MENSTRUAL_NOT_AUTHORIZED" }, 403);
  }

  const safePayload = {
    ...payload,
    diagnosis_not_established_in_flora: true,
  };

  const { data: inserted, error } = await auth.adminClient
    .from("research_pmos_records")
    .upsert(
      {
        participant_id: auth.participantId,
        idempotency_key: idempotencyKey,
        is_historical: isHistorical,
        consent_version: String(consent.consent_version),
        payload: safePayload,
      },
      { onConflict: "participant_id,idempotency_key", ignoreDuplicates: true },
    )
    .select("id")
    .maybeSingle();

  if (error) {
    await logSyncEvent(auth.adminClient, auth.participantId, "PMOS", "rejected", "DB_WRITE_FAILED");
    return jsonResponse({ error: "DB_WRITE_FAILED" }, 500);
  }

  await logSyncEvent(
    auth.adminClient,
    auth.participantId,
    "PMOS",
    "accepted",
    undefined,
    inserted?.id ?? idempotencyKey,
  );

  return jsonResponse({
    status: "accepted",
    category: "PMOS",
    record_reference: inserted?.id ?? idempotencyKey,
  });
});
