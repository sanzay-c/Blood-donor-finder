interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
  token_uri?: string;
}

export interface FcmDevice {
  token: string;
}

export interface FcmSender {
  send(device: FcmDevice, data: Record<string, string>): Promise<void>;
}

function base64Url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) {
    binary += String.fromCharCode(byte);
  }
  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/g, "");
}

function textBase64Url(value: string): string {
  return base64Url(new TextEncoder().encode(value));
}

function privateKeyBytes(pem: string): Uint8Array {
  const normalized = pem.replace(/\\n/g, "\n");
  const match =
    /-----BEGIN PRIVATE KEY-----([\s\S]+?)-----END PRIVATE KEY-----/.exec(
      normalized,
    );
  const body = (match ? match[1] : normalized).replace(/\s+/g, "");
  const binary = atob(body);
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index++) {
    bytes[index] = binary.charCodeAt(index);
  }
  return bytes;
}

function parseServiceAccount(raw: string | null): ServiceAccount | null {
  if (!raw) {
    return null;
  }
  try {
    const parsed = JSON.parse(raw) as Partial<ServiceAccount>;
    if (
      typeof parsed.project_id !== "string" ||
      typeof parsed.client_email !== "string" ||
      typeof parsed.private_key !== "string"
    ) {
      return null;
    }
    return {
      project_id: parsed.project_id,
      client_email: parsed.client_email,
      private_key: parsed.private_key,
      token_uri: typeof parsed.token_uri === "string"
        ? parsed.token_uri
        : undefined,
    };
  } catch {
    return null;
  }
}

export function createFcmSender(
  rawServiceAccount: string | null,
  fetchImpl: typeof fetch = fetch,
): FcmSender {
  const account = parseServiceAccount(rawServiceAccount);
  let cachedToken: { value: string; expiresAt: number } | null = null;

  async function getAccessToken(serviceAccount: ServiceAccount): Promise<string> {
    if (cachedToken && cachedToken.expiresAt > Date.now() + 60_000) {
      return cachedToken.value;
    }
    const tokenUri = serviceAccount.token_uri ??
      "https://oauth2.googleapis.com/token";
    const now = Math.floor(Date.now() / 1000);
    const header = textBase64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
    const claim = textBase64Url(JSON.stringify({
      iss: serviceAccount.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: tokenUri,
      iat: now,
      exp: now + 3600,
    }));
    const signingInput = `${header}.${claim}`;
    const key = await crypto.subtle.importKey(
      "pkcs8",
      privateKeyBytes(serviceAccount.private_key),
      { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
      false,
      ["sign"],
    );
    const signature = await crypto.subtle.sign(
      "RSASSA-PKCS1-v1_5",
      key,
      new TextEncoder().encode(signingInput),
    );
    const assertion = `${signingInput}.${
      base64Url(new Uint8Array(signature))
    }`;

    const response = await fetchImpl(tokenUri, {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion,
      }).toString(),
    });
    if (!response.ok) {
      throw new Error("fcm_auth_failed");
    }
    const json = await response.json() as {
      access_token?: string;
      expires_in?: number;
    };
    if (!json.access_token) {
      throw new Error("fcm_auth_failed");
    }
    cachedToken = {
      value: json.access_token,
      expiresAt: Date.now() + (json.expires_in ?? 3600) * 1000,
    };
    return json.access_token;
  }

  return {
    async send(device: FcmDevice, data: Record<string, string>): Promise<void> {
      if (!account) {
        throw new Error("fcm_not_configured");
      }
      const accessToken = await getAccessToken(account);
      const response = await fetchImpl(
        `https://fcm.googleapis.com/v1/projects/${
          encodeURIComponent(account.project_id)
        }/messages:send`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            message: {
              token: device.token,
              data,
              android: { priority: "high" },
            },
          }),
        },
      );
      if (!response.ok) {
        throw new Error("fcm_send_failed");
      }
    },
  };
}
