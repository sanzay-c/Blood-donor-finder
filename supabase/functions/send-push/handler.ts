export interface PushPreferences {
  pushRequests: boolean;
  pushUpdates: boolean;
}

export interface DeviceToken {
  token: string;
  platform: string;
}

export interface NotificationRecord {
  id?: string;
  user_id: string;
  type: string;
  payload?: Record<string, unknown>;
}

export interface SendPushDeps {
  getPreferences(userId: string): Promise<PushPreferences | null>;
  getTokens(userId: string): Promise<DeviceToken[]>;
  send(device: DeviceToken, notification: NotificationRecord): Promise<void>;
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

export function shouldSendPush(
  type: string,
  preferences: PushPreferences,
): boolean {
  return type === "blood_request"
    ? preferences.pushRequests
    : preferences.pushUpdates;
}

export function buildPushData(
  notification: NotificationRecord,
): Record<string, string> {
  const data: Record<string, string> = {
    notification_type: notification.type,
  };
  if (notification.id) {
    data.notification_id = notification.id;
  }
  for (const [key, value] of Object.entries(notification.payload ?? {})) {
    if (!key || value === null || value === undefined) {
      continue;
    }
    data[`payload_${key}`] = typeof value === "string"
      ? value
      : JSON.stringify(value);
  }
  return data;
}

function parseNotification(body: unknown): NotificationRecord | null {
  if (!body || typeof body !== "object" || Array.isArray(body)) {
    return null;
  }
  const root = body as Record<string, unknown>;
  if (typeof root.table === "string" && root.table !== "notifications") {
    return null;
  }
  const raw = root.record;
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) {
    return null;
  }
  const record = raw as Record<string, unknown>;
  if (
    typeof record.user_id !== "string" ||
    record.user_id.trim().length === 0 ||
    typeof record.type !== "string" ||
    record.type.trim().length === 0
  ) {
    return null;
  }
  const payload = record.payload && typeof record.payload === "object" &&
      !Array.isArray(record.payload)
    ? record.payload as Record<string, unknown>
    : {};
  return {
    id: typeof record.id === "string" ? record.id : undefined,
    user_id: record.user_id,
    type: record.type,
    payload,
  };
}

export function createSendPushHandler(deps: SendPushDeps) {
  return async (request: Request): Promise<Response> => {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    if (request.method !== "POST") {
      return json({ ok: false, error: "method_not_allowed" }, 405);
    }

    let body: unknown;
    try {
      body = await request.json();
    } catch {
      return json({ ok: false, error: "invalid_payload" }, 400);
    }
    const notification = parseNotification(body);
    if (!notification) {
      return json({ ok: false, error: "invalid_payload" }, 400);
    }

    let preferences: PushPreferences | null;
    try {
      preferences = await deps.getPreferences(notification.user_id);
    } catch {
      console.error("send_push_preferences_failed");
      return json({ ok: false, error: "send_push_failed" }, 500);
    }
    if (!preferences || !shouldSendPush(notification.type, preferences)) {
      return json({ ok: true, sent: 0, failed: 0 }, 200);
    }

    let devices: DeviceToken[];
    try {
      devices = await deps.getTokens(notification.user_id);
    } catch {
      console.error("send_push_tokens_failed");
      return json({ ok: false, error: "send_push_failed" }, 500);
    }

    const seen = new Set<string>();
    let sent = 0;
    let failed = 0;
    for (const device of devices) {
      const token = device.token.trim();
      if (!token || seen.has(token)) {
        continue;
      }
      seen.add(token);
      try {
        await deps.send({ ...device, token }, notification);
        sent++;
      } catch {
        failed++;
        console.error("send_push_delivery_failed");
      }
    }

    console.log(`send_push_processed sent=${sent} failed=${failed}`);
    return json({ ok: true, sent, failed }, 200);
  };
}
