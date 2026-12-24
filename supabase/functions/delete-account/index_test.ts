import { createDeleteAccountHandler } from "./handler.ts";

function assertEquals(actual: unknown, expected: unknown): void {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(
      `Expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`,
    );
  }
}

function assert(condition: unknown, message: string): void {
  if (!condition) {
    throw new Error(message);
  }
}

function makeRequest(token?: string, method = "POST"): Request {
  const headers = new Headers();
  if (token) {
    headers.set("Authorization", `Bearer ${token}`);
  }
  return new Request("http://localhost/delete-account", {
    method,
    headers,
  });
}

Deno.test("missing auth header returns 401 and never prepares or deletes", async () => {
  const calls: string[] = [];
  const handler = createDeleteAccountHandler({
    authenticate: async () => {
      calls.push("authenticate");
      return "user-1";
    },
    prepare: async () => {
      calls.push("prepare");
    },
    deleteUser: async () => {
      calls.push("delete");
    },
  });

  const response = await handler(makeRequest());

  assertEquals(response.status, 401);
  assertEquals(calls, []);
});

Deno.test("invalid JWT returns 401 and never prepares or deletes", async () => {
  const calls: string[] = [];
  const handler = createDeleteAccountHandler({
    authenticate: async (token) => {
      calls.push(`authenticate:${token}`);
      return null;
    },
    prepare: async () => {
      calls.push("prepare");
    },
    deleteUser: async () => {
      calls.push("delete");
    },
  });

  const response = await handler(makeRequest("bad-token"));

  assertEquals(response.status, 401);
  assertEquals(calls, ["authenticate:bad-token"]);
});

Deno.test("prepare account deletion runs before auth user deletion", async () => {
  const calls: string[] = [];
  const handler = createDeleteAccountHandler({
    authenticate: async () => "user-1",
    prepare: async (userId) => {
      calls.push(`prepare:${userId}`);
    },
    deleteUser: async (userId) => {
      calls.push(`delete:${userId}`);
    },
  });

  const response = await handler(makeRequest("valid-token"));

  assertEquals(response.status, 200);
  assertEquals(await response.json(), { ok: true });
  assertEquals(calls, ["prepare:user-1", "delete:user-1"]);
});

Deno.test("prepare failure prevents auth user deletion", async () => {
  const calls: string[] = [];
  const handler = createDeleteAccountHandler({
    authenticate: async () => "user-1",
    prepare: async () => {
      calls.push("prepare");
      throw new Error("prepare failed");
    },
    deleteUser: async () => {
      calls.push("delete");
    },
  });

  const response = await handler(makeRequest("valid-token"));

  assertEquals(response.status, 500);
  assertEquals(await response.json(), { ok: false, error: "delete_failed" });
  assertEquals(calls, ["prepare"]);
});

Deno.test("repeated calls complete safely without leaking internals", async () => {
  let deleted = false;
  const calls: string[] = [];
  const handler = createDeleteAccountHandler({
    authenticate: async () => "user-1",
    prepare: async () => {
      calls.push("prepare");
    },
    deleteUser: async () => {
      calls.push("delete");
      deleted = true;
    },
  });

  const first = await handler(makeRequest("valid-token"));
  const second = await handler(makeRequest("valid-token"));

  assertEquals(first.status, 200);
  assertEquals(second.status, 200);
  assertEquals(await second.json(), { ok: true });
  assertEquals(deleted, true);
  assertEquals(calls, ["prepare", "delete", "prepare", "delete"]);
  assert(first.status !== 500, "first call should succeed");
});

Deno.test("non-POST is rejected and OPTIONS is allowed", async () => {
  const handler = createDeleteAccountHandler({
    authenticate: async () => "user-1",
    prepare: async () => {},
    deleteUser: async () => {},
  });

  const getResponse = await handler(makeRequest("valid-token", "GET"));
  const optionsResponse = await handler(makeRequest(undefined, "OPTIONS"));

  assertEquals(getResponse.status, 405);
  assertEquals(optionsResponse.status, 204);
});
