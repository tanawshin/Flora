import {
  authenticateParticipant,
  jsonResponse,
  logSyncEvent,
  ResearchCategory,
} from "../_shared/research_guard.ts";

const VALID_CATEGORIES = new Set<ResearchCategory>(["PERIOD", "PMOS", "PREGNANCY"]);

Deno.serve(async (req) => {
  if (req.method !== "POST") return jsonResponse({ error: "METHOD_NOT_ALLOWED" }, 405);

  const auth = await authenticateParticipant(req);
  if (auth instanceof Response) return auth;

  const body = await req.json().catch(() => null);
  const category = body?.consent_category as ResearchCategory | undefined;
  const consentVersion = String(body?.consent_version ?? "v3.0").trim();
  if (!category || !VALID_CATEGORIES.has(category)) {
    return jsonResponse({ error: "INVALID_CATEGORY" }, 400);
  }

  const { data: existing } = await auth.adminClient
    .from("research_consents")
    .select("is_granted")
    .eq("participant_id", auth.participantId)
    .eq("consent_category", category)
    .maybeSingle();

  const previousStatus = existing?.is_granted === true;
  const now = new Date().toISOString();

  await auth.adminClient.from("research_consents").upsert(
    {
      participant_id: auth.participantId,
      consent_category: category,
      is_granted: false,
      consent_version: consentVersion,
      include_historical: false,
      authorized_scope: {},
      withdrawn_at: now,
      updated_at: now,
    },
    { onConflict: "participant_id,consent_category" },
  );

  await auth.adminClient.from("research_consent_audit").insert({
    participant_id: auth.participantId,
    consent_category: category,
    previous_status: previousStatus,
    new_status: false,
    consent_version: consentVersion,
    include_historical: false,
    changed_at: now,
  });

  await logSyncEvent(auth.adminClient, auth.participantId, category, "withdrawn");

  return jsonResponse({
    status: "withdrawn",
    consent_category: category,
    withdrawn_at: now,
  });
});
