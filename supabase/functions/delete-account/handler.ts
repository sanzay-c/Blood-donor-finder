export interface DeleteAccountDeps {
  authenticate(accessToken: string): Promise<string | null>;
  prepare(userId: string): Promise<void>;
  deleteUser(userId: string): Promise<void>;
}

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...CORS_HEADERS,
      "Content-Type": "application/json",
    },
  });
}

function readBearerToken(header: string | null): string | null {
  if (!header) {
    return null;
  }
  const match = /^Bearer\s+(.+)$/i.exec(header.trim());
  const token = match?.[1]?.trim();
  return token ? token : null;
}

export function createDeleteAccountHandler(deps: DeleteAccountDeps) {
  return async (request: Request): Promise<Response> => {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    if (request.method !== "POST") {
      return json({ ok: false, error: "method_not_allowed" }, 405);
    }

    const accessToken = readBearerToken(request.headers.get("Authorization"));
    if (!accessToken) {
      return json({ ok: false, error: "not_authenticated" }, 401);
    }

    let userId: string | null = null;
    try {
      userId = await deps.authenticate(accessToken);
    } catch {
      userId = null;
    }
    if (!userId) {
      return json({ ok: false, error: "not_authenticated" }, 401);
    }

    try {
      await deps.prepare(userId);
    } catch {
      console.error("delete_account_prepare_failed");
      return json({ ok: false, error: "delete_failed" }, 500);
    }

    try {
      await deps.deleteUser(userId);
    } catch {
      console.error("delete_account_delete_failed");
      return json({ ok: false, error: "delete_failed" }, 500);
    }

    console.log("delete_account_succeeded");
    return json({ ok: true }, 200);
  };
}
