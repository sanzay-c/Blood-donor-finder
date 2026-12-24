import { createClient } from "npm:@supabase/supabase-js@2";
import { createFcmSender } from "./fcm.ts";
import {
  buildPushData,
  createSendPushHandler,
  type DeviceToken,
  type PushPreferences,
  type SendPushDeps,
} from "./handler.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

if (!supabaseUrl || !serviceRoleKey) {
  throw new Error("missing_supabase_config");
}

const admin = createClient(supabaseUrl, serviceRoleKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});
const sender = createFcmSender(Deno.env.get("FCM_SERVICE_ACCOUNT") ?? null);

const deps: SendPushDeps = {
  async getPreferences(userId: string): Promise<PushPreferences | null> {
    const { data, error } = await admin
      .from("profiles")
      .select("push_requests, push_updates")
      .eq("id", userId)
      .maybeSingle();
    if (error) {
      throw error;
    }
    if (!data) {
      return null;
    }
    return {
      pushRequests: data.push_requests !== false,
      pushUpdates: data.push_updates !== false,
    };
  },

  async getTokens(userId: string): Promise<DeviceToken[]> {
    const { data, error } = await admin
      .from("device_tokens")
      .select("token, platform")
      .eq("user_id", userId);
    if (error) {
      throw error;
    }
    return (data ?? []).map((row) => ({
      token: String(row.token ?? "").trim(),
      platform: String(row.platform ?? ""),
    }));
  },

  async send(device, notification): Promise<void> {
    await sender.send(device, buildPushData(notification));
  },
};

Deno.serve(createSendPushHandler(deps));
