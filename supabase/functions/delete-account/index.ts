import { createClient } from "npm:@supabase/supabase-js@2";
import {
  createDeleteAccountHandler,
  type DeleteAccountDeps,
} from "./handler.ts";

const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

if (!supabaseUrl || !anonKey || !serviceRoleKey) {
  throw new Error("missing_supabase_config");
}

let adminClient: ReturnType<typeof createClient> | null = null;

function getAdminClient(): ReturnType<typeof createClient> {
  if (!adminClient) {
    adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
  }
  return adminClient;
}

function isUserNotFound(error: unknown): boolean {
  if (!error || typeof error !== "object") {
    return false;
  }
  const value = error as { status?: number; code?: string; message?: string };
  return (
    value.status === 404 ||
    value.code === "user_not_found" ||
    (value.message ?? "").toLowerCase().includes("user not found")
  );
}

const deps: DeleteAccountDeps = {
  async authenticate(accessToken: string): Promise<string | null> {
    const userClient = createClient(supabaseUrl, anonKey, {
      auth: { persistSession: false, autoRefreshToken: false },
      global: { headers: { Authorization: `Bearer ${accessToken}` } },
    });
    const { data, error } = await userClient.auth.getUser(accessToken);
    if (error || !data.user) {
      return null;
    }
    return data.user.id;
  },

  async prepare(userId: string): Promise<void> {
    const { error } = await getAdminClient().rpc(
      "prepare_account_deletion",
      { p_user: userId },
    );
    if (error) {
      throw error;
    }
  },

  async deleteUser(userId: string): Promise<void> {
    const { error } = await getAdminClient().auth.admin.deleteUser(userId);
    if (error && !isUserNotFound(error)) {
      throw error;
    }
  },
};

Deno.serve(createDeleteAccountHandler(deps));
