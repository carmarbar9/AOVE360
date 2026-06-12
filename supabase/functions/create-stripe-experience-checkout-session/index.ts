const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type ExperienceCartItem = {
  id: string;
  user_id: string;
  experience_date_id: string;
  people_count?: number;
  experience_dates?: {
    id: string;
    date_time?: string;
    experiences?: Experience | null;
  } | null;
};

type Experience = {
  id: string;
  name?: string;
  image_url?: string;
  location?: string;
  price?: number;
  min_people?: number;
  max_people?: number;
};

type ReservationInsert = {
  user_id: string;
  experience_date_id: string;
  experience_id_snapshot: string;
  status: "pending_payment";
  people_count: number;
  reserved_date_time: string;
  experience_name: string;
  experience_location: string | null;
  experience_image_url: string | null;
  experience_price: number;
  price_per_person: number;
  subtotal: number;
  discount_amount: number;
  final_price: number;
  points_given: number;
  discount_bonus_id: string | null;
  full_name: string;
  email: string;
  phone_number: string;
  notes: string | null;
};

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
    if (!userId) return jsonResponse({ error: "Unauthorized" }, 401);

    const body = await req.json();
    const fullName = sanitizeText(body?.fullName, 120);
    const email = sanitizeEmail(body?.email);
    const phoneNumber = sanitizeText(body?.phoneNumber, 40);
    const notes = sanitizeText(body?.notes, 800);
    const useDiscountBonus = body?.useDiscountBonus === true;

    if (!fullName || !email || !phoneNumber) {
      return jsonResponse(
        { error: "Reservation contact data is required" },
        400,
      );
    }

    const cartItems = await loadExperienceCart(env, userId);
    if (cartItems.length === 0) {
      return jsonResponse({ error: "Experience cart is empty" }, 409);
    }

    const pricing = await validateAndPriceCart(env, cartItems);
    const bonusId = useDiscountBonus
      ? await availableDiscountBonusId(env, userId)
      : "";
    if (useDiscountBonus && !bonusId) {
      return jsonResponse({ error: "Discount bonus is not available" }, 409);
    }

    const discountCents = bonusId
      ? Math.round(pricing.subtotalCents * DISCOUNT_BONUS_RATE)
      : 0;
    const finalCents = pricing.subtotalCents - discountCents;
    if (finalCents <= 0) return jsonResponse({ error: "Invalid amount" }, 409);

    const reservations = await createPendingReservations(env, {
      userId,
      cartItems,
      fullName,
      email,
      phoneNumber,
      notes,
      subtotalCents: pricing.subtotalCents,
      discountCents,
      finalCents,
      pointsGiven: Math.floor(finalCents / 100),
      bonusId: bonusId || null,
    });

    try {
      const session = await createStripeCheckoutSession(env, {
        userId,
        email,
        amountInCents: finalCents,
        reservationId: reservations[0],
      });
      await attachStripeSession(env, reservations, session.id);

      return jsonResponse({
        reservationId: reservations[0],
        checkoutUrl: session.url,
      });
    } catch (error) {
      await deletePendingReservations(env, reservations);
      throw error;
    }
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
    headers: { apikey: env.supabaseAnonKey, Authorization: authHeader },
  });
  if (!response.ok) return "";

  const user = await response.json();
  return typeof user?.id === "string" ? user.id : "";
}

async function loadExperienceCart(
  env: ReturnType<typeof readEnv>,
  userId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_cart_items`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set(
    "select",
    `
      id,
      user_id,
      experience_date_id,
      people_count,
      experience_dates(
        id,
        date_time,
        experiences(id,name,image_url,location,price,min_people,max_people)
      )
    `.replace(/\s+/g, ""),
  );

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("Could not load experience cart");

  const data = await response.json();
  return Array.isArray(data) ? data as ExperienceCartItem[] : [];
}

async function validateAndPriceCart(
  env: ReturnType<typeof readEnv>,
  cartItems: ExperienceCartItem[],
) {
  let subtotalCents = 0;

  for (const item of cartItems) {
    const experience = item.experience_dates?.experiences;
    if (!experience) throw new Error("Experience is missing");
    if (!isReservableBusinessDate(item.experience_dates?.date_time)) {
      throw new Error("Experience date is no longer available");
    }

    const peopleCount = integerValue(item.people_count);
    const minPeople = integerValue(experience.min_people);
    const maxPeople = integerValue(experience.max_people);
    if (peopleCount < minPeople || peopleCount > maxPeople) {
      throw new Error("Invalid people count");
    }

    const reservedPeople = await reservedPeopleForDate(
      env,
      item.experience_date_id,
    );
    if (reservedPeople + peopleCount > maxPeople) {
      throw new Error("Not enough places available");
    }

    const priceCents = centsValue(experience.price);
    if (priceCents <= 0) throw new Error("Invalid experience price");
    subtotalCents += priceCents * peopleCount;
  }

  return { subtotalCents };
}

async function reservedPeopleForDate(
  env: ReturnType<typeof readEnv>,
  experienceDateId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("experience_date_id", `eq.${experienceDateId}`);
  url.searchParams.set("status", "in.(pending_payment,completed)");
  url.searchParams.set("select", "people_count");

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("Could not validate availability");

  const data = await response.json();
  if (!Array.isArray(data)) return 0;

  return data.reduce(
    (sum, row) => sum + integerValue(row?.people_count),
    0,
  );
}

async function availableDiscountBonusId(
  env: ReturnType<typeof readEnv>,
  userId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/user_discount_bonuses`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set("status", "eq.available");
  url.searchParams.set("select", "id");
  url.searchParams.set("order", "created_at.asc");
  url.searchParams.set("limit", "1");

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("Could not validate discount bonus");
  const data = await response.json();
  return Array.isArray(data) && typeof data[0]?.id === "string"
    ? data[0].id as string
    : "";
}

async function createPendingReservations(
  env: ReturnType<typeof readEnv>,
  params: {
    userId: string;
    cartItems: ExperienceCartItem[];
    fullName: string;
    email: string;
    phoneNumber: string;
    notes: string;
    subtotalCents: number;
    discountCents: number;
    finalCents: number;
    pointsGiven: number;
    bonusId: string | null;
  },
) {
  const itemSubtotalCents = params.cartItems.map((item) => {
    const experience = item.experience_dates?.experiences;
    if (!experience) throw new Error("Experience is missing");

    return centsValue(experience.price) * integerValue(item.people_count);
  });
  let assignedDiscountCents = 0;

  const rows: ReservationInsert[] = params.cartItems.map((item, index) => {
    const experience = item.experience_dates?.experiences;
    if (!experience) throw new Error("Experience is missing");
    const reservedDateTime = item.experience_dates?.date_time;
    if (!reservedDateTime) throw new Error("Experience date is missing");

    const peopleCount = integerValue(item.people_count);
    const priceCents = centsValue(experience.price);
    const subtotalCents = itemSubtotalCents[index];
    const itemDiscountCents = index === params.cartItems.length - 1
      ? params.discountCents - assignedDiscountCents
      : Math.round(subtotalCents * params.discountCents / params.subtotalCents);
    assignedDiscountCents += itemDiscountCents;
    const itemFinalCents = subtotalCents - itemDiscountCents;

    return {
      user_id: params.userId,
      experience_date_id: item.experience_date_id,
      experience_id_snapshot: experience.id,
      status: "pending_payment",
      people_count: peopleCount,
      reserved_date_time: reservedDateTime,
      experience_name: sanitizeText(experience.name, 160) || "Experiencia",
      experience_location: sanitizeText(experience.location, 500) || null,
      experience_image_url: sanitizeText(experience.image_url, 1000) || null,
      experience_price: moneyValue(priceCents),
      price_per_person: moneyValue(priceCents),
      subtotal: moneyValue(subtotalCents),
      discount_amount: moneyValue(itemDiscountCents),
      final_price: moneyValue(itemFinalCents),
      points_given: index === 0 ? params.pointsGiven : 0,
      discount_bonus_id: index === 0 ? params.bonusId : null,
      full_name: params.fullName,
      email: params.email,
      phone_number: params.phoneNumber,
      notes: params.notes || null,
    };
  });

  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  const response = await serviceFetch(env, url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Prefer: "return=representation",
    },
    body: JSON.stringify(rows),
  });
  if (!response.ok) {
    const detail = await response.text();
    throw new Error(
      `Could not create reservation${detail ? `: ${detail}` : ""}`,
    );
  }

  const data = await response.json();
  if (!Array.isArray(data)) throw new Error("Reservation response is invalid");

  return data
    .map((item) => item?.id)
    .filter((id): id is string => typeof id === "string");
}

async function createStripeCheckoutSession(
  env: ReturnType<typeof readEnv>,
  params: {
    userId: string;
    email: string;
    amountInCents: number;
    reservationId: string;
  },
) {
  const body = new URLSearchParams();
  body.set("mode", "payment");
  body.set("success_url", env.stripeSuccessUrl);
  body.set("cancel_url", env.stripeCancelUrl);
  body.set("client_reference_id", params.reservationId);
  body.set("customer_email", params.email);
  body.set(
    "expires_at",
    checkoutExpirationTimestamp(env.stripeCheckoutExpiresInMinutes).toString(),
  );
  body.set("metadata[checkout_type]", "experience");
  body.set("metadata[reservation_id]", params.reservationId);
  body.set("metadata[user_id]", params.userId);
  body.set("line_items[0][quantity]", "1");
  body.set("line_items[0][price_data][currency]", "eur");
  body.set(
    "line_items[0][price_data][product_data][name]",
    `Reserva experiencia AOVE360 ${params.reservationId.slice(0, 8)}`,
  );
  body.set(
    "line_items[0][price_data][unit_amount]",
    params.amountInCents.toString(),
  );

  const response = await fetch("https://api.stripe.com/v1/checkout/sessions", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${env.stripeSecretKey}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body,
  });

  const payload = await response.json();
  if (!response.ok) {
    const message = typeof payload?.error?.message === "string"
      ? payload.error.message
      : "Could not create Stripe Checkout session";
    throw new Error(message);
  }
  if (typeof payload?.id !== "string" || typeof payload?.url !== "string") {
    throw new Error("Stripe did not return a checkout URL");
  }

  return payload as { id: string; url: string };
}

async function attachStripeSession(
  env: ReturnType<typeof readEnv>,
  reservationIds: string[],
  stripeSessionId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("id", inFilter(reservationIds));

  await checkedServiceFetch(env, url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ stripe_session_id: stripeSessionId }),
  }, "Could not attach Stripe session");
}

async function deletePendingReservations(
  env: ReturnType<typeof readEnv>,
  reservationIds: string[],
) {
  if (reservationIds.length === 0) return;
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("id", inFilter(reservationIds));
  url.searchParams.set("status", "eq.pending_payment");
  await serviceFetch(env, url, { method: "DELETE" });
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
  return value.replace(/\s+/g, " ").trim().slice(0, maxLength);
}

function sanitizeEmail(value: unknown) {
  if (typeof value !== "string") return "";
  const email = value.trim().slice(0, 160);
  return email.includes("@") ? email : "";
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

function isReservableBusinessDate(value: unknown) {
  const parts = businessDateParts(value);
  if (!parts) return false;
  return compareBusinessDateParts(parts, currentBusinessDateParts()) > 0;
}

function businessDateParts(value: unknown) {
  if (typeof value !== "string") return null;

  const match = value.trim().match(/^(\d{4})-(\d{2})-(\d{2})[T\s]/);
  if (!match) return null;

  return {
    year: Number(match[1]),
    month: Number(match[2]),
    day: Number(match[3]),
  };
}

function currentBusinessDateParts() {
  const parts = new Intl.DateTimeFormat("en-GB", {
    timeZone: "Europe/Madrid",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(new Date());
  const value = (type: string) =>
    Number(parts.find((part) => part.type === type)?.value ?? 0);

  return {
    year: value("year"),
    month: value("month"),
    day: value("day"),
  };
}

function compareBusinessDateParts(
  a: { year: number; month: number; day: number },
  b: { year: number; month: number; day: number },
) {
  return a.year - b.year || a.month - b.month || a.day - b.day;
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
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
