import {
  authenticateParticipant,
  jsonResponse,
  logSyncEvent,
  ResearchCategory,
} from "../_shared/research_guard.ts";

const TABLE_BY_CATEGORY: Record<ResearchCategory, string> = {
  PERIOD: "research_period_records",
  PMOS: "research_pmos_records",
  PREGNANCY: "research_pregnancy_records",
};

Deno.serve(async (req) => {
  if (req.method !== "POST") return jsonResponse({ error: "METHOD_NOT_ALLOWED" }, 405);

  const auth = await authenticateParticipant(req);
  if (auth instanceof Response) return auth;

  const body = await req.json().catch(() => null);
  const category = body?.consent_category as ResearchCategory | undefined;
  if (!category || !(category in TABLE_BY_CATEGORY)) {
    return jsonResponse({ error: "INVALID_CATEGORY" }, 400);
  }

  const now = new Date().toISOString();

  // 1. Immediately disable consent for this category
  await auth.adminClient.from("research_consents").upsert(
    {
      participant_id: auth.participantId,
      consent_category: category,
      is_granted: false,
      consent_version: "deletion-request",
      include_historical: false,
      authorized_scope: {},
      withdrawn_at: now,
      updated_at: now,
    },
    { onConflict: "participant_id,consent_category" },
  );

  // 2. Delete contributed research records for this participant & category
  const targetTable = TABLE_BY_CATEGORY[category];
  const { error: deleteErr } = await auth.adminClient
    .from(targetTable)
    .delete()
    .eq("participant_id", auth.participantId);

  if (deleteErr) {
    return jsonResponse({ error: "DELETION_FAILED" }, 500);
  }

  await logSyncEvent(auth.adminClient, auth.participantId, category, "deleted");

  return jsonResponse({
    status: "deleted",
    category,
    deleted_at: now,
  });
});
