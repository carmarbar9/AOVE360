const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-cleanup-secret",
};

type PendingOrder = {
  id: string;
};

type PendingReservation = {
  id: string;
};

type OrderItem = {
  id: string;
};

const DEFAULT_CHECKOUT_EXPIRES_IN_MINUTES = 60;
const DEFAULT_PENDING_ORDER_TTL_HOURS = 2;
const CLEANUP_SAFETY_MARGIN_MINUTES = 30;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const env = readEnv();
    const cleanupSecret = req.headers.get("x-cleanup-secret") ?? "";
    if (cleanupSecret !== env.pendingOrderCleanupSecret) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    const cutoff = new Date(
      Date.now() - env.pendingOrderTtlHours * 60 * 60 * 1000,
    ).toISOString();
    const pendingOrders = await loadStalePendingOrders(env, cutoff);
    const pendingReservations = await loadStalePendingReservations(env, cutoff);
    const orderIds = pendingOrders.map((order) => order.id);
    const reservationIds = pendingReservations.map((reservation) =>
      reservation.id
    );

    if (orderIds.length === 0 && reservationIds.length === 0) {
      return jsonResponse({
        deletedOrders: 0,
        deletedOrderItems: 0,
        deletedReservations: 0,
        pendingOrderTtlHours: env.pendingOrderTtlHours,
        cutoff,
      });
    }

    const orderItems = await loadOrderItems(env, orderIds);
    const orderItemIds = orderItems.map((item) => item.id);

    await deleteOrderItemOptions(env, orderItemIds);
    await deleteOrderItems(env, orderIds);
    await deleteOrders(env, orderIds);
    await deleteExperienceReservations(env, reservationIds);

    return jsonResponse({
      deletedOrders: orderIds.length,
      deletedOrderItems: orderItemIds.length,
      deletedReservations: reservationIds.length,
      pendingOrderTtlHours: env.pendingOrderTtlHours,
      cutoff,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unexpected error";
    return jsonResponse({ error: message }, 500);
  }
});

function readEnv() {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const pendingOrderCleanupSecret = Deno.env.get(
    "PENDING_ORDER_CLEANUP_SECRET",
  );
  const pendingOrderTtlHours = parseIntegerEnv(
    "PENDING_ORDER_TTL_HOURS",
    DEFAULT_PENDING_ORDER_TTL_HOURS,
  );
  const stripeCheckoutExpiresInMinutes = parseIntegerEnv(
    "STRIPE_CHECKOUT_EXPIRES_IN_MINUTES",
    DEFAULT_CHECKOUT_EXPIRES_IN_MINUTES,
  );

  if (!supabaseUrl) throw new Error("SUPABASE_URL is not configured");
  if (!supabaseServiceRoleKey) {
    throw new Error("SUPABASE_SERVICE_ROLE_KEY is not configured");
  }
  if (!pendingOrderCleanupSecret) {
    throw new Error("PENDING_ORDER_CLEANUP_SECRET is not configured");
  }

  return {
    supabaseUrl,
    supabaseServiceRoleKey,
    pendingOrderCleanupSecret,
    pendingOrderTtlHours: safePendingOrderTtlHours(
      pendingOrderTtlHours,
      stripeCheckoutExpiresInMinutes,
    ),
  };
}

function safePendingOrderTtlHours(
  configuredTtlHours: number,
  checkoutExpiresInMinutes: number,
) {
  const normalizedCheckoutMinutes = normalizeCheckoutExpiresInMinutes(
    checkoutExpiresInMinutes,
  );
  const minimumSafeTtlHours = Math.ceil(
    (normalizedCheckoutMinutes + CLEANUP_SAFETY_MARGIN_MINUTES) / 60,
  );

  return Math.max(configuredTtlHours, minimumSafeTtlHours);
}

function normalizeCheckoutExpiresInMinutes(value: number) {
  return Math.min(Math.max(value, 31), 1440);
}

async function loadStalePendingOrders(
  env: ReturnType<typeof readEnv>,
  cutoff: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("select", "id");
  url.searchParams.set("status", "eq.pending_payment");
  url.searchParams.set("created_at", `lt.${cutoff}`);
  url.searchParams.set("order", "created_at.asc");
  url.searchParams.set("limit", "100");

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("Could not load stale pending orders");

  return await response.json() as PendingOrder[];
}

async function loadOrderItems(
  env: ReturnType<typeof readEnv>,
  orderIds: string[],
) {
  if (orderIds.length === 0) return [];

  const url = new URL(`${env.supabaseUrl}/rest/v1/order_items`);
  url.searchParams.set("select", "id");
  url.searchParams.set("order_id", inFilter(orderIds));

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("Could not load stale order items");

  return await response.json() as OrderItem[];
}

async function loadStalePendingReservations(
  env: ReturnType<typeof readEnv>,
  cutoff: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("select", "id");
  url.searchParams.set("status", "eq.pending_payment");
  url.searchParams.set("created_at", `lt.${cutoff}`);
  url.searchParams.set("order", "created_at.asc");
  url.searchParams.set("limit", "100");

  const response = await serviceFetch(env, url);
  if (!response.ok) {
    throw new Error("Could not load stale pending reservations");
  }

  return await response.json() as PendingReservation[];
}

async function deleteOrderItemOptions(
  env: ReturnType<typeof readEnv>,
  orderItemIds: string[],
) {
  if (orderItemIds.length === 0) return;

  const url = new URL(`${env.supabaseUrl}/rest/v1/order_item_options`);
  url.searchParams.set("order_item_id", inFilter(orderItemIds));

  const response = await serviceFetch(env, url, { method: "DELETE" });
  if (!response.ok) throw new Error("Could not delete stale item options");
}

async function deleteOrderItems(
  env: ReturnType<typeof readEnv>,
  orderIds: string[],
) {
  if (orderIds.length === 0) return;

  const url = new URL(`${env.supabaseUrl}/rest/v1/order_items`);
  url.searchParams.set("order_id", inFilter(orderIds));

  const response = await serviceFetch(env, url, { method: "DELETE" });
  if (!response.ok) throw new Error("Could not delete stale order items");
}

async function deleteOrders(
  env: ReturnType<typeof readEnv>,
  orderIds: string[],
) {
  if (orderIds.length === 0) return;

  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", inFilter(orderIds));
  url.searchParams.set("status", "eq.pending_payment");

  const response = await serviceFetch(env, url, { method: "DELETE" });
  if (!response.ok) throw new Error("Could not delete stale pending orders");
}

async function deleteExperienceReservations(
  env: ReturnType<typeof readEnv>,
  reservationIds: string[],
) {
  if (reservationIds.length === 0) return;

  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("id", inFilter(reservationIds));
  url.searchParams.set("status", "eq.pending_payment");

  const response = await serviceFetch(env, url, { method: "DELETE" });
  if (!response.ok) {
    throw new Error("Could not delete stale pending reservations");
  }
}

async function serviceFetch(
  env: ReturnType<typeof readEnv>,
  input: string | URL,
  init: RequestInit = {},
) {
  return await fetch(input, {
    ...init,
    headers: {
      apikey: env.supabaseServiceRoleKey,
      Authorization: `Bearer ${env.supabaseServiceRoleKey}`,
      ...(init.headers ?? {}),
    },
  });
}

function inFilter(values: string[]) {
  return `in.(${values.join(",")})`;
}

function parseIntegerEnv(name: string, fallback: number) {
  const value = Number.parseInt(Deno.env.get(name) ?? "", 10);
  return Number.isFinite(value) ? value : fallback;
}

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}
