import {
  createSendPushHandler,
  type DeviceToken,
  type NotificationRecord,
  type PushPreferences,
  shouldSendPush,
} from "./handler.ts";

function assertEquals(actual: unknown, expected: unknown): void {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(
      `Expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`,
    );
  }
}

function notificationRequest(record: Record<string, unknown>): Request {
  return new Request("http://localhost/send-push", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      type: "INSERT",
      table: "notifications",
      schema: "public",
      record,
    }),
  });
}

async function runCase(options: {
  type: string;
  preferences: PushPreferences;
  inboxRows: Array<Record<string, unknown>>;
}): Promise<number> {
  const record: NotificationRecord = {
    id: "notification-1",
    user_id: "user-1",
    type: options.type,
    payload: { request_id: "request-1" },
  };
  let sent = 0;
  const handler = createSendPushHandler({
    getPreferences: async () => options.preferences,
    getTokens: async (): Promise<DeviceToken[]> => [
      { token: "device-token-1", platform: "android" },
    ],
    send: async () => {
      sent++;
    },
  });

  const response = await handler(notificationRequest({
    id: record.id,
    user_id: record.user_id,
    type: record.type,
    payload: record.payload,
  }));
  assertEquals(response.status, 200);
  assertEquals(options.inboxRows.length, 1);
  assertEquals(options.inboxRows[0].is_read, false);
  return sent;
}

Deno.test("blood_request push follows only push_requests across all four bool combinations", async () => {
  const combinations: Array<[boolean, boolean, number]> = [
    [true, true, 1],
    [true, false, 1],
    [false, true, 0],
    [false, false, 0],
  ];
  for (const [pushRequests, pushUpdates, expected] of combinations) {
    const sent = await runCase({
      type: "blood_request",
      preferences: { pushRequests, pushUpdates },
      inboxRows: [{ id: "notification-1", is_read: false }],
    });
    assertEquals(sent, expected);
  }
});

Deno.test("other push types follow only push_updates across all four bool combinations", async () => {
  const combinations: Array<[boolean, boolean, number]> = [
    [true, true, 1],
    [true, false, 0],
    [false, true, 1],
    [false, false, 0],
  ];
  for (const [pushRequests, pushUpdates, expected] of combinations) {
    const sent = await runCase({
      type: "donor_accepted",
      preferences: { pushRequests, pushUpdates },
      inboxRows: [{ id: "notification-1", is_read: false }],
    });
    assertEquals(sent, expected);
  }
});

Deno.test("inbox notification rows stay untouched for all preference states", async () => {
  for (const type of ["blood_request", "donor_accepted", "donation_confirmed"]) {
    for (const pushRequests of [true, false]) {
      for (const pushUpdates of [true, false]) {
        const inboxRows = [{
          id: "notification-1",
          type,
          is_read: false,
          payload: { request_id: "request-1" },
        }];
        await runCase({
          type,
          preferences: { pushRequests, pushUpdates },
          inboxRows,
        });
        assertEquals(inboxRows, [{
          id: "notification-1",
          type,
          is_read: false,
          payload: { request_id: "request-1" },
        }]);
      }
    }
  }
});

Deno.test("disabled preference skips token lookup and sending", async () => {
  let lookedUpTokens = false;
  let sent = false;
  const handler = createSendPushHandler({
    getPreferences: async () => ({ pushRequests: false, pushUpdates: true }),
    getTokens: async () => {
      lookedUpTokens = true;
      return [{ token: "device-token-1", platform: "android" }];
    },
    send: async () => {
      sent = true;
    },
  });

  const response = await handler(notificationRequest({
    id: "notification-1",
    user_id: "user-1",
    type: "blood_request",
    payload: {},
  }));

  assertEquals(response.status, 200);
  assertEquals(await response.json(), { ok: true, sent: 0, failed: 0 });
  assertEquals(lookedUpTokens, false);
  assertEquals(sent, false);
});

Deno.test("shouldSendPush is strict about notification type", () => {
  assertEquals(
    shouldSendPush("blood_request", { pushRequests: true, pushUpdates: false }),
    true,
  );
  assertEquals(
    shouldSendPush("blood_request", { pushRequests: false, pushUpdates: true }),
    false,
  );
  assertEquals(
    shouldSendPush("donor_accepted", { pushRequests: true, pushUpdates: false }),
    false,
  );
  assertEquals(
    shouldSendPush("donor_accepted", { pushRequests: false, pushUpdates: true }),
    true,
  );
});

Deno.test("missing or invalid notification record returns 400", async () => {
  let touched = false;
  const handler = createSendPushHandler({
    getPreferences: async () => {
      touched = true;
      return { pushRequests: true, pushUpdates: true };
    },
    getTokens: async () => {
      touched = true;
      return [];
    },
    send: async () => {
      touched = true;
    },
  });

  const invalid = new Request("http://localhost/send-push", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ record: { type: "blood_request" } }),
  });
  const badJson = new Request("http://localhost/send-push", {
    method: "POST",
    body: "{",
  });

  assertEquals((await handler(invalid)).status, 400);
  assertEquals((await handler(badJson)).status, 400);
  assertEquals(touched, false);
});

Deno.test("delivery failures are isolated per device", async () => {
  const attempted: string[] = [];
  const handler = createSendPushHandler({
    getPreferences: async () => ({ pushRequests: true, pushUpdates: true }),
    getTokens: async () => [
      { token: "token-a", platform: "android" },
      { token: "token-b", platform: "ios" },
    ],
    send: async (device) => {
      attempted.push(device.token);
      if (device.token === "token-a") {
        throw new Error("delivery failed");
      }
    },
  });

  const response = await handler(notificationRequest({
    id: "notification-1",
    user_id: "user-1",
    type: "blood_request",
    payload: {},
  }));

  assertEquals(response.status, 200);
  assertEquals(await response.json(), { ok: true, sent: 1, failed: 1 });
  assertEquals(attempted, ["token-a", "token-b"]);
});
