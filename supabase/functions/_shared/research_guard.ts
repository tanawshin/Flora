import { createClient, SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

export type ResearchCategory = "PERIOD" | "PMOS" | "PREGNANCY";

export interface AuthenticatedParticipant {
  authUserId: string;
  participantId: string;
  adminClient: SupabaseClient;
}

export function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export async function authenticateParticipant(
  req: Request,
): Promise<AuthenticatedParticipant | Response> {
  const authHeader = req.headers.get("Authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return jsonResponse({ error: "AUTH_REQUIRED" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    return jsonResponse({ error: "SERVER_MISCONFIGURED" }, 500);
  }

  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: userData, error: userErr } = await userClient.auth.getUser();
  if (userErr || !userData?.user) {
    return jsonResponse({ error: "INVALID_TOKEN" }, 401);
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const authUserId = userData.user.id;

  const { data: existingMap } = await adminClient
    .from("research_participant_identities")
    .select("participant_id")
    .eq("auth_user_id", authUserId)
    .maybeSingle();

  let participantId = existingMap?.participant_id as string | undefined;
  if (!participantId) {
    const code = `FLR-${crypto.randomUUID().replace(/-/g, "").slice(0, 12).toUpperCase()}`;
    const { data: participant, error: pErr } = await adminClient
      .from("research_participants")
      .insert({ participant_code: code })
      .select("id")
      .single();
    if (pErr || !participant) {
      return jsonResponse({ error: "PARTICIPANT_CREATE_FAILED" }, 500);
    }
    participantId = participant.id as string;
    const { error: mapErr } = await adminClient
      .from("research_participant_identities")
      .insert({ auth_user_id: authUserId, participant_id: participantId });
    if (mapErr) {
      return jsonResponse({ error: "PARTICIPANT_LINK_FAILED" }, 500);
    }
  }

  return { authUserId, participantId, adminClient };
}

export async function verifyActiveConsent(
  adminClient: SupabaseClient,
  participantId: string,
  category: ResearchCategory,
  isHistorical: boolean,
): Promise<Record<string, unknown> | Response> {
  const { data: consent, error } = await adminClient
    .from("research_consents")
    .select("*")
    .eq("participant_id", participantId)
    .eq("consent_category", category)
    .maybeSingle();

  if (error || !consent || consent.is_granted !== true) {
    await logSyncEvent(adminClient, participantId, category, "rejected", "CONSENT_NOT_GRANTED");
    return jsonResponse({ error: "CONSENT_NOT_GRANTED", category }, 403);
  }

  if (isHistorical && consent.include_historical !== true) {
    await logSyncEvent(adminClient, participantId, category, "rejected", "HISTORICAL_NOT_AUTHORIZED");
    return jsonResponse({ error: "HISTORICAL_NOT_AUTHORIZED", category }, 403);
  }

  return consent as Record<string, unknown>;
}

export function validateAllowedKeys(
  payload: Record<string, unknown>,
  allowedKeys: Set<string>,
): string[] {
  return Object.keys(payload).filter((k) => !allowedKeys.has(k));
}

export async function logSyncEvent(
  adminClient: SupabaseClient,
  participantId: string,
  category: ResearchCategory,
  status: "accepted" | "rejected" | "deleted" | "withdrawn",
  errorCode?: string,
  recordReference?: string,
): Promise<void> {
  await adminClient.from("research_sync_log").insert({
    participant_id: participantId,
    category,
    submission_status: status,
    error_code: errorCode ?? null,
    record_reference: recordReference ?? null,
  });
}
