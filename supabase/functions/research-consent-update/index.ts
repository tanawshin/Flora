import {
  authenticateParticipant,
  jsonResponse,
  ResearchCategory,
} from "../_shared/research_guard.ts";

const VALID_CATEGORIES = new Set<ResearchCategory>(["PERIOD", "PMOS", "PREGNANCY"]);

Deno.serve(async (req) => {
  if (req.method !== "POST") return jsonResponse({ error: "METHOD_NOT_ALLOWED" }, 405);

  const auth = await authenticateParticipant(req);
  if (auth instanceof Response) return auth;

  const body = await req.json().catch(() => null);
  const category = body?.consent_category as ResearchCategory | undefined;
  const isGranted = body?.is_granted === true;
  const consentVersion = String(body?.consent_version ?? "").trim();
  const includeHistorical = body?.include_historical === true;
  const authorizedScope = (body?.authorized_scope ?? {}) as Record<string, unknown>;

  if (!category || !VALID_CATEGORIES.has(category) || !consentVersion) {
    return jsonResponse({ error: "INVALID_CONSENT_PAYLOAD" }, 400);
  }

  const { data: existing } = await auth.adminClient
    .from("research_consents")
    .select("is_granted")
    .eq("participant_id", auth.participantId)
    .eq("consent_category", category)
    .maybeSingle();

  const previousStatus = existing?.is_granted === true;
  const now = new Date().toISOString();

  const { error: upsertErr } = await auth.adminClient
    .from("research_consents")
    .upsert(
      {
        participant_id: auth.participantId,
        consent_category: category,
        is_granted: isGranted,
        consent_version: consentVersion,
        include_historical: isGranted ? includeHistorical : false,
        authorized_scope: isGranted ? authorizedScope : {},
        granted_at: isGranted ? now : null,
        withdrawn_at: isGranted ? null : now,
        updated_at: now,
      },
      { onConflict: "participant_id,consent_category" },
    );

  if (upsertErr) return jsonResponse({ error: "CONSENT_UPDATE_FAILED" }, 500);

  await auth.adminClient.from("research_consent_audit").insert({
    participant_id: auth.participantId,
    consent_category: category,
    previous_status: previousStatus,
    new_status: isGranted,
    consent_version: consentVersion,
    include_historical: isGranted ? includeHistorical : false,
    changed_at: now,
  });

  return jsonResponse({
    status: "updated",
    consent_category: category,
    is_granted: isGranted,
    include_historical: isGranted ? includeHistorical : false,
    updated_at: now,
  });
});
