const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type Order = {
  id: string;
  user_id: string;
  status: string;
  email?: string;
  discount_bonus_id?: string | null;
  order_items?: OrderItem[];
};

type OrderItem = {
  id: string;
  product_id?: string;
  product_name?: string | null;
  product_image_url?: string | null;
  product_type?: string | null;
  quantity?: number;
  products?: Product | null;
  order_item_options?: OrderItemOption[];
};

type Product = {
  id: string;
  name?: string;
  image_url?: string;
  type?: string;
  price?: number;
  available?: boolean;
  is_configurable?: boolean;
  configuration_slots?: number | null;
};

type OrderItemOption = {
  variety_id?: string | null;
  quantity?: number;
  product_varieties?: ProductVariety | null;
};

type ProductVariety = {
  id: string;
  product_id?: string;
  available?: boolean;
};

type PricedOrder = {
  id: string;
  user_id: string;
  email?: string;
  amountInCents: number;
};

const FREE_SHIPPING_THRESHOLD_CENTS = 18000;
const SHIPPING_COST_CENTS = 1200;
const DISCOUNT_BONUS_RATE = 0.10;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const env = readEnv();
    const userId = await currentUserId(req, env);
    if (!userId) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    const body = await req.json();
    const orderId = sanitizeText(body?.orderId, 80);
    if (!orderId) {
      return jsonResponse({ error: "orderId is required" }, 400);
    }

    const order = await loadPendingOrder(env, orderId, userId);
    if (!order) {
      return jsonResponse({ error: "Order not found" }, 404);
    }

    let checkoutSession: { id: string; url: string };
    try {
      const pricedOrder = await recalculateAndPersistOrder(env, order);
      checkoutSession = await createStripeCheckoutSession(env, pricedOrder);
      await attachStripeSession(env, order.id, checkoutSession.id);
    } catch (error) {
      await deletePendingOrderCascade(env, order.id);
      throw error;
    }

    return jsonResponse({
      orderId: order.id,
      checkoutUrl: checkoutSession.url,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unexpected error";
    return jsonResponse({ error: message }, 500);
  }
});

function readEnv() {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const stripeSecretKey = Deno.env.get("STRIPE_SECRET_KEY");
  const stripeSuccessUrl = Deno.env.get("STRIPE_SUCCESS_URL");
  const stripeCancelUrl = Deno.env.get("STRIPE_CANCEL_URL");
  const stripeCheckoutExpiresInMinutes = parseIntegerEnv(
    "STRIPE_CHECKOUT_EXPIRES_IN_MINUTES",
    60,
  );

  if (!supabaseUrl) throw new Error("SUPABASE_URL is not configured");
  if (!supabaseAnonKey) throw new Error("SUPABASE_ANON_KEY is not configured");
  if (!supabaseServiceRoleKey) {
    throw new Error("SUPABASE_SERVICE_ROLE_KEY is not configured");
  }
  if (!stripeSecretKey) throw new Error("STRIPE_SECRET_KEY is not configured");
  if (!stripeSuccessUrl) {
    throw new Error("STRIPE_SUCCESS_URL is not configured");
  }
  if (!stripeCancelUrl) throw new Error("STRIPE_CANCEL_URL is not configured");

  return {
    supabaseUrl,
    supabaseAnonKey,
    supabaseServiceRoleKey,
    stripeSecretKey,
    stripeSuccessUrl,
    stripeCancelUrl,
    stripeCheckoutExpiresInMinutes,
  };
}

async function currentUserId(req: Request, env: ReturnType<typeof readEnv>) {
  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) return "";

  const response = await fetch(`${env.supabaseUrl}/auth/v1/user`, {
    headers: {
      apikey: env.supabaseAnonKey,
      Authorization: authHeader,
    },
  });

  if (!response.ok) return "";

  const user = await response.json();
  return typeof user?.id === "string" ? user.id : "";
}

async function loadPendingOrder(
  env: ReturnType<typeof readEnv>,
  orderId: string,
  userId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", `eq.${orderId}`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set("status", "eq.pending_payment");
  url.searchParams.set(
    "select",
    `
      id,
      user_id,
      status,
      email,
      discount_bonus_id,
      order_items(
        id,
        product_id,
        product_name,
        product_image_url,
        product_type,
        quantity,
        products(
          id,
          name,
          image_url,
          type,
          price,
          available,
          is_configurable,
          configuration_slots
        ),
        order_item_options(
          id,
          variety_id,
          quantity,
          product_varieties(
            id,
            product_id,
            available
          )
        )
      )
    `.replace(/\s+/g, ""),
  );

  const response = await fetch(url, {
    headers: {
      apikey: env.supabaseServiceRoleKey,
      Authorization: `Bearer ${env.supabaseServiceRoleKey}`,
      Accept: "application/vnd.pgrst.object+json",
    },
  });

  if (response.status === 406 || response.status === 404) return null;
  if (!response.ok) throw new Error("Could not load order");

  return await response.json() as Order;
}

async function recalculateAndPersistOrder(
  env: ReturnType<typeof readEnv>,
  order: Order,
) {
  const orderItems = order.order_items ?? [];
  if (orderItems.length === 0) throw new Error("Order has no items");

  let subtotalCents = 0;
  const itemSnapshots = new Map<
    string,
    {
      priceCents: number;
      productName: string;
      productImageUrl: string;
      productType: string;
    }
  >();

  for (const item of orderItems) {
    const product = item.products;
    const quantity = integerValue(item.quantity);
    if (!product) throw new Error("Order product is missing");
    if (!product.available) throw new Error("Product is not available");
    if (quantity <= 0) throw new Error("Invalid product quantity");

    validateProductConfiguration(product, item.order_item_options ?? []);

    const productPriceCents = centsValue(product.price);
    if (productPriceCents <= 0) throw new Error("Invalid product price");

    itemSnapshots.set(item.id, {
      priceCents: productPriceCents,
      productName: sanitizeText(item.product_name, 180) ||
        sanitizeText(product.name, 180) || "Artículo",
      productImageUrl: sanitizeText(item.product_image_url, 1000) ||
        sanitizeText(product.image_url, 1000),
      productType: sanitizeText(item.product_type, 80) ||
        sanitizeText(product.type, 80),
    });
    subtotalCents += productPriceCents * quantity;
  }

  const shippingCents = subtotalCents < FREE_SHIPPING_THRESHOLD_CENTS
    ? SHIPPING_COST_CENTS
    : 0;
  const discountCents = order.discount_bonus_id
    ? await discountAmountCents(env, order, subtotalCents)
    : 0;
  const finalCents = subtotalCents - discountCents + shippingCents;
  if (finalCents <= 0) throw new Error("Invalid order amount");

  await persistRecalculatedOrder(env, order, {
    subtotalCents,
    shippingCents,
    discountCents,
    finalCents,
    pointsGiven: Math.floor(finalCents / 100),
    itemSnapshots,
  });

  return {
    id: order.id,
    user_id: order.user_id,
    email: order.email,
    amountInCents: finalCents,
  };
}

function validateProductConfiguration(
  product: Product,
  options: OrderItemOption[],
) {
  if (!product.is_configurable) {
    if (options.length > 0) {
      throw new Error("Product does not accept configuration");
    }
    return;
  }

  const slots = integerValue(product.configuration_slots);
  if (slots <= 0) throw new Error("Product configuration is invalid");

  const selectedVarietyIds = new Set<string>();
  let selectedSlots = 0;
  for (const option of options) {
    const quantity = integerValue(option.quantity);
    const variety = option.product_varieties;
    if (quantity <= 0) throw new Error("Invalid variety quantity");
    if (!variety || !option.variety_id) {
      throw new Error("Order variety is missing");
    }
    if (selectedVarietyIds.has(option.variety_id)) {
      throw new Error("Duplicated variety selection");
    }
    if (variety.product_id !== product.id || !variety.available) {
      throw new Error("Selected variety is not available");
    }

    selectedVarietyIds.add(option.variety_id);
    selectedSlots += quantity;
  }

  if (selectedSlots !== slots) {
    throw new Error("Product configuration does not match required slots");
  }
}

async function discountAmountCents(
  env: ReturnType<typeof readEnv>,
  order: Order,
  subtotalCents: number,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/user_discount_bonuses`);
  url.searchParams.set("id", `eq.${order.discount_bonus_id}`);
  url.searchParams.set("user_id", `eq.${order.user_id}`);
  url.searchParams.set("status", "eq.available");
  url.searchParams.set("select", "id");

  const response = await serviceFetch(env, url, {
    headers: { Accept: "application/vnd.pgrst.object+json" },
  });

  if (response.status === 406 || response.status === 404) {
    throw new Error("Discount bonus is not available");
  }
  if (!response.ok) throw new Error("Could not validate discount bonus");

  return Math.round(subtotalCents * DISCOUNT_BONUS_RATE);
}

async function persistRecalculatedOrder(
  env: ReturnType<typeof readEnv>,
  order: Order,
  totals: {
    subtotalCents: number;
    shippingCents: number;
    discountCents: number;
    finalCents: number;
    pointsGiven: number;
    itemSnapshots: Map<
      string,
      {
        priceCents: number;
        productName: string;
        productImageUrl: string;
        productType: string;
      }
    >;
  },
) {
  for (const [itemId, snapshot] of totals.itemSnapshots.entries()) {
    const itemUrl = new URL(`${env.supabaseUrl}/rest/v1/order_items`);
    itemUrl.searchParams.set("id", `eq.${itemId}`);
    await checkedServiceFetch(env, itemUrl, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        price: moneyValue(snapshot.priceCents),
        product_name: snapshot.productName,
        product_image_url: snapshot.productImageUrl || null,
        product_type: snapshot.productType || null,
      }),
    }, "Could not update order item price");
  }

  const orderUrl = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  orderUrl.searchParams.set("id", `eq.${order.id}`);
  orderUrl.searchParams.set("status", "eq.pending_payment");

  await checkedServiceFetch(env, orderUrl, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      subtotal: moneyValue(totals.subtotalCents),
      shipping_cost: moneyValue(totals.shippingCents),
      discount_amount: moneyValue(totals.discountCents),
      final_price: moneyValue(totals.finalCents),
      points_given: totals.pointsGiven,
    }),
  }, "Could not update order totals");
}

async function createStripeCheckoutSession(
  env: ReturnType<typeof readEnv>,
  order: PricedOrder,
) {
  const amountInCents = order.amountInCents;
  if (amountInCents <= 0) throw new Error("Invalid order amount");

  const params = new URLSearchParams();
  params.set("mode", "payment");
  params.set("success_url", env.stripeSuccessUrl);
  params.set("cancel_url", env.stripeCancelUrl);
  params.set("client_reference_id", order.id);
  params.set("customer_email", order.email ?? "");
  params.set(
    "expires_at",
    checkoutExpirationTimestamp(env.stripeCheckoutExpiresInMinutes).toString(),
  );
  params.set("metadata[order_id]", order.id);
  params.set("metadata[user_id]", order.user_id);
  params.set("metadata[checkout_type]", "product");
  params.set("line_items[0][quantity]", "1");
  params.set("line_items[0][price_data][currency]", "eur");
  params.set(
    "line_items[0][price_data][product_data][name]",
    `Pedido AOVE360 ${order.id.slice(0, 8)}`,
  );
  params.set(
    "line_items[0][price_data][unit_amount]",
    amountInCents.toString(),
  );

  const response = await fetch("https://api.stripe.com/v1/checkout/sessions", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${env.stripeSecretKey}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: params,
  });

  const payload = await response.json();
  if (!response.ok) {
    const message = typeof payload?.error?.message === "string"
      ? payload.error.message
      : "Could not create Stripe Checkout session";
    throw new Error(message);
  }
  if (typeof payload?.url !== "string") {
    throw new Error("Stripe did not return a checkout URL");
  }

  return payload as { id: string; url: string };
}

async function attachStripeSession(
  env: ReturnType<typeof readEnv>,
  orderId: string,
  stripeSessionId: string,
) {
  const orderUrl = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  orderUrl.searchParams.set("id", `eq.${orderId}`);
  orderUrl.searchParams.set("status", "eq.pending_payment");

  await checkedServiceFetch(env, orderUrl, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ stripe_session_id: stripeSessionId }),
  }, "Could not attach Stripe session");
}

async function deletePendingOrderCascade(
  env: ReturnType<typeof readEnv>,
  orderId: string,
) {
  const orderItemIds = await loadOrderItemIds(env, orderId);

  if (orderItemIds.length > 0) {
    const itemOptionsUrl = new URL(
      `${env.supabaseUrl}/rest/v1/order_item_options`,
    );
    itemOptionsUrl.searchParams.set("order_item_id", inFilter(orderItemIds));
    await serviceFetch(env, itemOptionsUrl, { method: "DELETE" });
  }

  const orderItemsUrl = new URL(`${env.supabaseUrl}/rest/v1/order_items`);
  orderItemsUrl.searchParams.set("order_id", `eq.${orderId}`);
  await serviceFetch(env, orderItemsUrl, { method: "DELETE" });

  const orderUrl = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  orderUrl.searchParams.set("id", `eq.${orderId}`);
  orderUrl.searchParams.set("status", "eq.pending_payment");
  await serviceFetch(env, orderUrl, { method: "DELETE" });
}

async function loadOrderItemIds(
  env: ReturnType<typeof readEnv>,
  orderId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/order_items`);
  url.searchParams.set("select", "id");
  url.searchParams.set("order_id", `eq.${orderId}`);

  const response = await serviceFetch(env, url);
  if (!response.ok) return [];

  const data = await response.json();
  if (!Array.isArray(data)) return [];

  return data
    .map((item) => item?.id)
    .filter((id): id is string => typeof id === "string");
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

async function checkedServiceFetch(
  env: ReturnType<typeof readEnv>,
  input: string | URL,
  init: RequestInit,
  errorMessage: string,
) {
  const response = await serviceFetch(env, input, init);
  if (!response.ok) throw new Error(errorMessage);
  return response;
}

function inFilter(values: string[]) {
  return `in.(${values.join(",")})`;
}

function sanitizeText(value: unknown, maxLength: number) {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, maxLength);
}

function integerValue(value: unknown) {
  if (typeof value === "number" && Number.isFinite(value)) {
    return Math.trunc(value);
  }
  if (typeof value === "string") {
    const parsed = Number.parseInt(value, 10);
    return Number.isFinite(parsed) ? parsed : 0;
  }
  return 0;
}

function centsValue(value: unknown) {
  if (typeof value === "number" && Number.isFinite(value)) {
    return Math.round(value * 100);
  }
  if (typeof value === "string") {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? Math.round(parsed * 100) : 0;
  }
  return 0;
}

function moneyValue(cents: number) {
  return Math.round(cents) / 100;
}

function checkoutExpirationTimestamp(expiresInMinutes: number) {
  const normalizedMinutes = Math.min(Math.max(expiresInMinutes, 31), 1440);
  return Math.floor(Date.now() / 1000) + normalizedMinutes * 60;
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
