import Stripe from "https://esm.sh/stripe@14?target=denonext";

const stripe = new Stripe(Deno.env.get("STRIPE_SECRET_KEY") ?? "", {
  apiVersion: "2024-11-20",
});
const cryptoProvider = Stripe.createSubtleCryptoProvider();

type Order = {
  id: string;
  created_at?: string;
  user_id: string;
  status: string;
  stripe_session_id?: string | null;
  email?: string;
  full_name?: string;
  address?: string;
  city?: string;
  postal_code?: string;
  province?: string;
  country?: string;
  phone_number?: string;
  subtotal?: number;
  shipping_cost?: number;
  discount_amount?: number;
  final_price?: number;
  points_given?: number;
  discount_bonus_id?: string | null;
  order_items?: OrderItem[];
};

type DiscountBonus = {
  id: string;
  status?: string;
  used_order_id?: string | null;
  used_reservation_id?: string | null;
};

type OrderItem = {
  product_name?: string | null;
  product_image_url?: string | null;
  product_type?: string | null;
  quantity?: number;
  price?: number;
  products?: { name?: string } | null;
  order_item_options?: { variety_name?: string; quantity?: number }[];
};

type ExperienceReservation = {
  id: string;
  created_at?: string;
  user_id: string;
  experience_date_id?: string | null;
  reserved_date_time?: string | null;
  experience_name?: string | null;
  experience_location?: string | null;
  experience_image_url?: string | null;
  experience_price?: number | null;
  status: string;
  people_count?: number;
  price_per_person?: number;
  subtotal?: number;
  discount_amount?: number;
  final_price?: number;
  points_given?: number;
  discount_bonus_id?: string | null;
  full_name?: string;
  email?: string;
  phone_number?: string;
  notes?: string | null;
  stripe_session_id?: string | null;
  experience_dates?: {
    date_time?: string;
    experiences?: {
      name?: string;
      location?: string;
    } | null;
  } | null;
};

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return new Response("Method not allowed", { status: 405 });
  }

  const env = readEnv();
  const signature = req.headers.get("Stripe-Signature");
  if (!signature) {
    return new Response("Missing Stripe signature", { status: 400 });
  }

  let event: Stripe.Event;
  try {
    const body = await req.text();
    event = await stripe.webhooks.constructEventAsync(
      body,
      signature,
      env.stripeWebhookSigningSecret,
      undefined,
      cryptoProvider,
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : "Invalid webhook";
    return new Response(message, { status: 400 });
  }

  try {
    if (
      event.type === "checkout.session.completed" ||
      event.type === "checkout.session.async_payment_succeeded"
    ) {
      const session = event.data.object as Stripe.Checkout.Session;
      if (session.payment_status === "paid") {
        await completePaidOrder(env, session);
      }
    }

    return jsonResponse({ received: true });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unexpected error";
    return jsonResponse({ error: message }, 500);
  }
});

function readEnv() {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const stripeWebhookSigningSecret = Deno.env.get(
    "STRIPE_WEBHOOK_SIGNING_SECRET",
  );
  const resendApiKey = Deno.env.get("RESEND_API_KEY");
  const emailFrom = Deno.env.get("ORDER_EMAIL_FROM");
  const adminEmail = Deno.env.get("ADMIN_ORDER_EMAIL");

  if (!supabaseUrl) throw new Error("SUPABASE_URL is not configured");
  if (!supabaseServiceRoleKey) {
    throw new Error("SUPABASE_SERVICE_ROLE_KEY is not configured");
  }
  if (!Deno.env.get("STRIPE_SECRET_KEY")) {
    throw new Error("STRIPE_SECRET_KEY is not configured");
  }
  if (!stripeWebhookSigningSecret) {
    throw new Error("STRIPE_WEBHOOK_SIGNING_SECRET is not configured");
  }
  if (!resendApiKey) throw new Error("RESEND_API_KEY is not configured");
  if (!emailFrom) throw new Error("ORDER_EMAIL_FROM is not configured");
  if (!adminEmail) throw new Error("ADMIN_ORDER_EMAIL is not configured");

  return {
    supabaseUrl,
    supabaseServiceRoleKey,
    stripeWebhookSigningSecret,
    resendApiKey,
    emailFrom,
    adminEmail,
  };
}

async function completePaidOrder(
  env: ReturnType<typeof readEnv>,
  session: Stripe.Checkout.Session,
) {
  if (session.metadata?.checkout_type === "experience") {
    await completePaidExperienceReservations(env, session);
    return;
  }

  const orderId = sanitizeText(
    session.metadata?.order_id ?? session.client_reference_id,
    80,
  );
  if (!orderId) throw new Error("Missing order_id metadata");

  const order = await loadOrder(env, orderId);
  if (!order) throw new Error("Order not found");
  if (order.status === "completed" || order.status === "shipped") {
    await recoverCompletedOrderEffects(env, order);
    return;
  }
  if (order.status !== "pending_payment") {
    throw new Error("Order is not pending payment");
  }

  if (order.discount_bonus_id) {
    await ensureDiscountBonusUsed(
      env,
      order.discount_bonus_id,
      order.user_id,
      order.id,
    );
  }
  await addUserPointsAndGenerateBonuses(
    env,
    order.user_id,
    Number(order.points_given ?? 0),
  );
  await updateOrderStatus(env, order.id, session.id);
  await clearCart(env, order.user_id);
  await sendOrderConfirmationEmails(env, order.id);
}

async function recoverCompletedOrderEffects(
  env: ReturnType<typeof readEnv>,
  order: Order,
) {
  if (order.discount_bonus_id) {
    await ensureDiscountBonusUsed(
      env,
      order.discount_bonus_id,
      order.user_id,
      order.id,
    );
  }

  await clearCart(env, order.user_id);
  await sendOrderConfirmationEmails(env, order.id);
}

async function completePaidExperienceReservations(
  env: ReturnType<typeof readEnv>,
  session: Stripe.Checkout.Session,
) {
  const reservations = await loadExperienceReservationsBySession(
    env,
    session.id,
  );
  if (reservations.length === 0) {
    throw new Error("Experience reservation not found");
  }

  const pendingReservations = reservations.filter((item) =>
    item.status === "pending_payment"
  );
  const completedReservations = reservations.filter((item) =>
    item.status === "completed"
  );

  const userId = reservations[0].user_id;
  const discountReservation =
    reservations.find((item) => item.discount_bonus_id) ?? null;
  const pointsGiven = reservations.reduce(
    (sum, item) => sum + numberValue(item.points_given),
    0,
  );

  if (pendingReservations.length > 0) {
    if (discountReservation?.discount_bonus_id) {
      await ensureDiscountBonusUsedForReservation(
        env,
        discountReservation.discount_bonus_id,
        userId,
        discountReservation.id,
      );
    }
    await addUserPointsAndGenerateBonuses(env, userId, pointsGiven);
    await updateExperienceReservationsCompleted(
      env,
      pendingReservations.map((item) => item.id),
    );
  } else if (completedReservations.length === 0) {
    throw new Error("Reservation is not pending payment");
  }

  await clearExperienceCart(env, userId);
  await sendExperienceReservationEmails(env, session.id);
}

async function loadExperienceReservationsBySession(
  env: ReturnType<typeof readEnv>,
  stripeSessionId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("stripe_session_id", `eq.${stripeSessionId}`);
  url.searchParams.set(
    "select",
    `
      id,
      created_at,
      user_id,
      experience_date_id,
      reserved_date_time,
      experience_name,
      experience_location,
      experience_image_url,
      experience_price,
      status,
      people_count,
      price_per_person,
      subtotal,
      discount_amount,
      final_price,
      points_given,
      discount_bonus_id,
      full_name,
      email,
      phone_number,
      notes,
      stripe_session_id,
      experience_dates(date_time,experiences(name,location))
    `.replace(/\s+/g, ""),
  );

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("Could not load reservation");

  const data = await response.json();
  return Array.isArray(data) ? data as ExperienceReservation[] : [];
}

async function updateExperienceReservationsCompleted(
  env: ReturnType<typeof readEnv>,
  reservationIds: string[],
) {
  if (reservationIds.length === 0) return;
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("id", inFilter(reservationIds));
  url.searchParams.set("status", "eq.pending_payment");

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      status: "completed",
      completed_at: new Date().toISOString(),
    }),
  });

  if (!response.ok) throw new Error("Could not complete reservation");
}

async function loadOrder(env: ReturnType<typeof readEnv>, orderId: string) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", `eq.${orderId}`);
  url.searchParams.set(
    "select",
    "id,user_id,status,stripe_session_id,points_given,discount_bonus_id",
  );

  const response = await serviceFetch(env, url, {
    headers: { Accept: "application/vnd.pgrst.object+json" },
  });

  if (response.status === 406 || response.status === 404) return null;
  if (!response.ok) throw new Error("Could not load order");

  return await response.json() as Order;
}

async function updateOrderStatus(
  env: ReturnType<typeof readEnv>,
  orderId: string,
  stripeSessionId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", `eq.${orderId}`);

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      status: "completed",
      completed_at: new Date().toISOString(),
      stripe_session_id: stripeSessionId,
    }),
  });

  if (!response.ok) throw new Error("Could not complete order");
}

async function ensureDiscountBonusUsed(
  env: ReturnType<typeof readEnv>,
  bonusId: string,
  userId: string,
  orderId: string,
) {
  const bonus = await loadDiscountBonus(env, bonusId, userId);
  if (!bonus) throw new Error("Discount bonus not found");
  if (bonus.status === "used" && bonus.used_order_id === orderId) return;
  if (bonus.status !== "available") {
    throw new Error("Discount bonus is not available");
  }

  const url = new URL(`${env.supabaseUrl}/rest/v1/user_discount_bonuses`);
  url.searchParams.set("id", `eq.${bonusId}`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set("status", "eq.available");

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      status: "used",
      used_at: new Date().toISOString(),
      used_order_id: orderId,
    }),
  });

  if (!response.ok) throw new Error("Could not consume discount bonus");
}

async function ensureDiscountBonusUsedForReservation(
  env: ReturnType<typeof readEnv>,
  bonusId: string,
  userId: string,
  reservationId: string,
) {
  const bonus = await loadDiscountBonus(env, bonusId, userId);
  if (!bonus) throw new Error("Discount bonus not found");
  if (bonus.status === "used") {
    if (bonus.used_reservation_id === reservationId) return;
    if (!bonus.used_order_id && !bonus.used_reservation_id) {
      await attachDiscountBonusToReservation(
        env,
        bonusId,
        userId,
        reservationId,
      );
      return;
    }
  }
  if (bonus.status !== "available") {
    throw new Error("Discount bonus is not available");
  }

  const url = new URL(`${env.supabaseUrl}/rest/v1/user_discount_bonuses`);
  url.searchParams.set("id", `eq.${bonusId}`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set("status", "eq.available");

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      status: "used",
      used_at: new Date().toISOString(),
      used_reservation_id: reservationId,
    }),
  });

  if (!response.ok) throw new Error("Could not consume discount bonus");
}

async function attachDiscountBonusToReservation(
  env: ReturnType<typeof readEnv>,
  bonusId: string,
  userId: string,
  reservationId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/user_discount_bonuses`);
  url.searchParams.set("id", `eq.${bonusId}`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set("status", "eq.used");
  url.searchParams.set("used_order_id", "is.null");
  url.searchParams.set("used_reservation_id", "is.null");

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      used_reservation_id: reservationId,
    }),
  });

  if (!response.ok) throw new Error("Could not link discount bonus");
}

async function loadDiscountBonus(
  env: ReturnType<typeof readEnv>,
  bonusId: string,
  userId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/user_discount_bonuses`);
  url.searchParams.set("id", `eq.${bonusId}`);
  url.searchParams.set("user_id", `eq.${userId}`);
  url.searchParams.set("select", "id,status,used_order_id,used_reservation_id");

  const response = await serviceFetch(env, url, {
    headers: { Accept: "application/vnd.pgrst.object+json" },
  });

  if (response.status === 406 || response.status === 404) return null;
  if (!response.ok) throw new Error("Could not load discount bonus");

  return await response.json() as DiscountBonus;
}

async function addUserPointsAndGenerateBonuses(
  env: ReturnType<typeof readEnv>,
  userId: string,
  pointsGiven: number,
) {
  if (pointsGiven <= 0) return;

  const response = await serviceFetch(
    env,
    `${env.supabaseUrl}/rest/v1/rpc/add_user_points_and_generate_bonuses`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Prefer: "return=minimal",
      },
      body: JSON.stringify({
        target_user_id: userId,
        points_to_add: pointsGiven,
      }),
    },
  );

  if (!response.ok) {
    const errorText = await response.text();
    throw new Error(`Could not apply user points: ${errorText}`);
  }
}

async function clearCart(env: ReturnType<typeof readEnv>, userId: string) {
  const productCartUrl = new URL(
    `${env.supabaseUrl}/rest/v1/product_cart_items`,
  );
  productCartUrl.searchParams.set("user_id", `eq.${userId}`);

  const productCartResponse = await serviceFetch(env, productCartUrl, {
    method: "DELETE",
  });
  if (!productCartResponse.ok) throw new Error("Could not clear cart");
}

async function clearExperienceCart(
  env: ReturnType<typeof readEnv>,
  userId: string,
) {
  const experienceCartUrl = new URL(
    `${env.supabaseUrl}/rest/v1/experience_cart_items`,
  );
  experienceCartUrl.searchParams.set("user_id", `eq.${userId}`);

  const response = await serviceFetch(env, experienceCartUrl, {
    method: "DELETE",
  });
  if (!response.ok) throw new Error("Could not clear experience cart");
}

async function sendExperienceReservationEmails(
  env: ReturnType<typeof readEnv>,
  stripeSessionId: string,
) {
  const reservations = await loadExperienceReservationsBySession(
    env,
    stripeSessionId,
  );
  if (reservations.length === 0) {
    throw new Error("Reservation detail not found");
  }
  const email = reservations[0].email;
  if (!email) throw new Error("Reservation email is missing");
  const shortId = shortOrderId(reservations[0].id);

  await Promise.all([
    sendResendEmail(env, {
      to: email,
      subject: `AOVE360 | Reserva confirmada ${shortId}`,
      html: experienceReservationEmailHtml(reservations, "customer"),
      text: experienceReservationEmailText(reservations, "customer"),
      idempotencyKey: `experience-reservation/customer/${stripeSessionId}`,
    }),
    sendResendEmail(env, {
      to: env.adminEmail,
      subject: `AOVE360 | Nueva reserva ${shortId}`,
      html: experienceReservationEmailHtml(reservations, "admin"),
      text: experienceReservationEmailText(reservations, "admin"),
      idempotencyKey: `experience-reservation/admin/${stripeSessionId}`,
    }),
  ]);
}

async function sendOrderConfirmationEmails(
  env: ReturnType<typeof readEnv>,
  orderId: string,
) {
  const order = await loadOrderDetail(env, orderId);
  if (!order) throw new Error("Order detail not found");
  if (!order.email) throw new Error("Order email is missing");

  await Promise.all([
    sendResendEmail(env, {
      to: order.email,
      subject: `AOVE360 | Pedido confirmado ${shortOrderId(order.id)}`,
      html: professionalOrderEmailHtml(order, "customer"),
      text: orderEmailText(order, "customer"),
      idempotencyKey: `order-confirmation/customer/${order.id}`,
    }),
    sendResendEmail(env, {
      to: env.adminEmail,
      subject: `AOVE360 | Nuevo pedido ${shortOrderId(order.id)}`,
      html: professionalOrderEmailHtml(order, "admin"),
      text: orderEmailText(order, "admin"),
      idempotencyKey: `order-confirmation/admin/${order.id}`,
    }),
  ]);
}

async function loadOrderDetail(
  env: ReturnType<typeof readEnv>,
  orderId: string,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", `eq.${orderId}`);
  url.searchParams.set(
    "select",
    `
      id,
      created_at,
      user_id,
      status,
      email,
      full_name,
      address,
      city,
      postal_code,
      province,
      country,
      phone_number,
      subtotal,
      shipping_cost,
      discount_amount,
      final_price,
      points_given,
      discount_bonus_id,
      order_items(
        product_name,
        product_image_url,
        product_type,
        quantity,
        price,
        products(name),
        order_item_options(variety_name,quantity)
      )
    `.replace(/\s+/g, ""),
  );

  const response = await serviceFetch(env, url, {
    headers: { Accept: "application/vnd.pgrst.object+json" },
  });

  if (response.status === 406 || response.status === 404) return null;
  if (!response.ok) throw new Error("Could not load order detail");

  return await response.json() as Order;
}

async function sendResendEmail(
  env: ReturnType<typeof readEnv>,
  params: {
    to: string;
    subject: string;
    html: string;
    text: string;
    idempotencyKey: string;
  },
) {
  const response = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${env.resendApiKey}`,
      "Content-Type": "application/json",
      "Idempotency-Key": params.idempotencyKey,
    },
    body: JSON.stringify({
      from: env.emailFrom,
      to: [params.to],
      subject: params.subject,
      html: params.html,
      text: params.text,
    }),
  });

  if (!response.ok) {
    const errorText = await response.text();
    throw new Error(
      `Could not send order email (${response.status}): ${errorText}`,
    );
  }
}

function experienceReservationEmailHtml(
  reservations: ExperienceReservation[],
  variant: "customer" | "admin",
) {
  const first = reservations[0];
  const isAdmin = variant === "admin";
  const title = isAdmin
    ? "Nueva reserva recibida"
    : `Reserva confirmada, ${firstName(first.full_name) || "gracias"}`;
  const intro = isAdmin
    ? "Estos son los datos de la reserva de experiencia."
    : "Hemos recibido tu reserva correctamente. Te esperamos en la fecha indicada.";
  const rows = reservations.map((reservation) => {
    const name = reservation.experience_name ??
      reservation.experience_dates?.experiences?.name ??
      "Experiencia";
    const dateTime = reservation.reserved_date_time ??
      reservation.experience_dates?.date_time;
    const date = dateTime ? formatDateTime(dateTime) : "";
    const people = numberValue(reservation.people_count).toFixed(0);
    const total = formatCurrency(numberValue(reservation.final_price));

    return `<tr>
      <td style="padding:15px 0;border-bottom:1px solid #ebe4d7;">
        <div style="font-size:15px;font-weight:800;color:#262219;">${
      escapeHtml(name)
    }</div>
        <div style="margin-top:5px;color:#746b5b;font-size:13px;">${
      escapeHtml(date)
    }</div>
      </td>
      <td style="padding:15px 8px;border-bottom:1px solid #ebe4d7;text-align:center;color:#675f52;">${people}</td>
      <td style="padding:15px 0;border-bottom:1px solid #ebe4d7;text-align:right;font-weight:800;color:#82714a;">${total}</td>
    </tr>`;
  }).join("");
  const subtotal = reservations.reduce(
    (sum, item) => sum + numberValue(item.subtotal),
    0,
  );
  const discount = reservations.reduce(
    (sum, item) => sum + numberValue(item.discount_amount),
    0,
  );
  const total = reservations.reduce(
    (sum, item) => sum + numberValue(item.final_price),
    0,
  );
  const points = reservations.reduce(
    (sum, item) => sum + numberValue(item.points_given),
    0,
  );

  return `
  <!doctype html>
  <html>
  <body style="margin:0;padding:0;background:#f5f1e8;font-family:Arial,Helvetica,sans-serif;color:#2f2b24;">
    <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background:#f5f1e8;margin:0;padding:0;">
      <tr>
        <td align="center" style="padding:30px 14px;">
          <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;max-width:680px;border-collapse:collapse;">
            <tr>
              <td style="padding:0 4px 16px;">
                <div style="font-size:25px;line-height:1;font-weight:900;color:#82714a;">AOVE360</div>
                <div style="margin-top:5px;font-size:12px;color:#7d735f;">Aceites Martin de Prado</div>
              </td>
            </tr>
            <tr>
              <td style="background:#ffffff;border:1px solid #ded5c5;border-radius:18px;overflow:hidden;box-shadow:0 18px 45px rgba(47,43,36,0.12);">
                <div style="background:#82714a;padding:26px 28px 24px;color:#ffffff;">
                  <div style="display:inline-block;padding:7px 12px;border-radius:999px;background:rgba(255,255,255,0.15);font-size:11px;font-weight:800;text-transform:uppercase;">${
    isAdmin ? "Nueva reserva" : "Reserva confirmada"
  }</div>
                  <h1 style="margin:14px 0 9px;font-size:29px;line-height:1.08;color:#ffffff;">${
    escapeHtml(title)
  }</h1>
                  <p style="margin:0;color:rgba(255,255,255,0.88);font-size:15px;line-height:1.5;">${
    escapeHtml(intro)
  }</p>
                </div>
                <div style="padding:24px 28px 28px;">
                  <div style="margin:0 0 18px;padding:15px 17px;border-left:4px solid #82714a;background:#fbf8f0;border-radius:10px;color:#514a40;font-size:14px;line-height:1.5;">
                    <strong style="display:block;color:#2f2b24;margin-bottom:7px;">Datos de contacto</strong>
                    ${escapeHtml(first.full_name ?? "")}<br>
                    ${escapeHtml(first.phone_number ?? "")} - ${
    escapeHtml(first.email ?? "")
  }
                    ${
    first.notes
      ? `<br><br><strong>Notas:</strong> ${escapeHtml(first.notes)}`
      : ""
  }
                  </div>
                  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;border-collapse:collapse;margin-top:20px;font-size:14px;">
                    <thead>
                      <tr>
                        <th align="left" style="padding:0 0 10px;color:#7d735f;font-size:11px;text-transform:uppercase;">Experiencia</th>
                        <th align="center" style="padding:0 8px 10px;color:#7d735f;font-size:11px;text-transform:uppercase;">Personas</th>
                        <th align="right" style="padding:0 0 10px;color:#7d735f;font-size:11px;text-transform:uppercase;">Total</th>
                      </tr>
                    </thead>
                    <tbody>${rows}</tbody>
                  </table>
                  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;margin-top:22px;padding:16px;border-radius:12px;background:#f3efe5;border:1px solid #e4dccd;">
                    ${
    professionalEmailSummaryRow("Subtotal", formatCurrency(subtotal))
  }
                    ${
    discount > 0
      ? professionalEmailSummaryRow("Bono 10%", `-${formatCurrency(discount)}`)
      : ""
  }
                    ${
    professionalEmailSummaryRow("Puntos", `${points.toFixed(0)} pts`)
  }
                    <tr>
                      <td style="padding-top:13px;border-top:1px solid #d8d0c0;color:#2f2b24;font-size:18px;font-weight:800;">Total</td>
                      <td align="right" style="padding-top:13px;border-top:1px solid #d8d0c0;color:#82714a;font-size:20px;font-weight:900;">${
    formatCurrency(total)
  }</td>
                    </tr>
                  </table>
                  ${professionalEmailFooterHtml()}
                </div>
              </td>
            </tr>
          </table>
        </td>
      </tr>
    </table>
  </body>
  </html>`;
}

function experienceReservationEmailText(
  reservations: ExperienceReservation[],
  variant: "customer" | "admin",
) {
  const first = reservations[0];
  const total = reservations.reduce(
    (sum, item) => sum + numberValue(item.final_price),
    0,
  );

  return [
    variant === "admin" ? "Nueva reserva recibida" : "Reserva confirmada",
    `Cliente: ${first.full_name ?? ""} <${first.email ?? ""}>`,
    `Teléfono: ${first.phone_number ?? ""}`,
    "",
    ...reservations.map((reservation) => {
      const name = reservation.experience_name ??
        reservation.experience_dates?.experiences?.name ?? "Experiencia";
      const dateTime = reservation.reserved_date_time ??
        reservation.experience_dates?.date_time;
      const date = dateTime ? formatDateTime(dateTime) : "";
      return `- ${name} | ${date} | ${
        numberValue(reservation.people_count).toFixed(0)
      } personas`;
    }),
    "",
    `Total: ${formatCurrency(total)}`,
  ].join("\n");
}

function professionalOrderEmailHtml(
  order: Order,
  variant: "customer" | "admin",
) {
  const isAdmin = variant === "admin";
  const badge = isAdmin ? "Nuevo pedido" : "Pedido confirmado";
  const title = isAdmin
    ? "Nuevo pedido recibido"
    : `Gracias, ${firstName(order.full_name) || "por tu compra"}`;
  const intro = isAdmin
    ? "Estos son los datos del cliente, envío y artículos para preparar el pedido."
    : "Hemos recibido tu pedido correctamente. Te avisaremos cuando esté en preparación y salida.";

  return `
  <!doctype html>
  <html>
  <body style="margin:0;padding:0;background:#f5f1e8;font-family:Arial,Helvetica,sans-serif;color:#2f2b24;">
    <div style="display:none;max-height:0;overflow:hidden;color:transparent;line-height:1px;opacity:0;">
      ${escapeHtml(intro)} Pedido ${escapeHtml(shortOrderId(order.id))}.
    </div>
    <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background:#f5f1e8;margin:0;padding:0;">
      <tr>
        <td align="center" style="padding:30px 14px;">
          <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;max-width:680px;border-collapse:collapse;">
            <tr>
              <td style="padding:0 4px 16px;">
                <div style="font-size:25px;line-height:1;font-weight:900;color:#82714a;letter-spacing:0;">AOVE360</div>
                <div style="margin-top:5px;font-size:12px;line-height:1.3;color:#7d735f;">Aceites Martin de Prado</div>
              </td>
            </tr>
            <tr>
              <td style="background:#ffffff;border:1px solid #ded5c5;border-radius:18px;overflow:hidden;box-shadow:0 18px 45px rgba(47,43,36,0.12);">
                <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="border-collapse:collapse;">
                  <tr>
                    <td style="background:#82714a;padding:26px 28px 24px;color:#ffffff;">
                      <div style="display:inline-block;padding:7px 12px;border-radius:999px;background:rgba(255,255,255,0.15);border:1px solid rgba(255,255,255,0.22);font-size:11px;font-weight:800;text-transform:uppercase;letter-spacing:0.08em;">
                        ${escapeHtml(badge)}
                      </div>
                      <h1 style="margin:14px 0 9px;font-size:29px;line-height:1.08;font-weight:900;color:#ffffff;">${
    escapeHtml(title)
  }</h1>
                      <p style="margin:0;color:rgba(255,255,255,0.88);font-size:15px;line-height:1.5;">${
    escapeHtml(intro)
  }</p>
                    </td>
                  </tr>
                  <tr>
                    <td style="padding:24px 28px 28px;">
                      ${professionalEmailMetricsHtml(order)}
                      ${
    isAdmin
      ? professionalEmailAdminContactHtml(order)
      : professionalEmailCustomerNoteHtml(order)
  }
                      ${professionalEmailRowsHtml(order)}
                      ${professionalEmailSummaryHtml(order)}
                      ${
    isAdmin
      ? professionalEmailAdminActionHtml()
      : professionalEmailShippingHtml(order)
  }
                      ${professionalEmailFooterHtml()}
                    </td>
                  </tr>
                </table>
              </td>
            </tr>
          </table>
        </td>
      </tr>
    </table>
  </body>
  </html>`;
}

function professionalEmailRowsHtml(order: Order) {
  const rows = orderRows(order)
    .map((row) =>
      `<tr>
        <td style="padding:16px 0;border-bottom:1px solid #ebe4d7;">
          <div style="font-size:15px;line-height:1.35;font-weight:700;color:#262219;">${
        escapeHtml(row.name)
      }</div>
          ${
        row.options
          ? `<div style="margin-top:5px;color:#746b5b;font-size:13px;line-height:1.35;">${
            escapeHtml(row.options)
          }</div>`
          : ""
      }
        </td>
        <td style="padding:16px 8px;border-bottom:1px solid #ebe4d7;text-align:center;color:#675f52;font-size:14px;white-space:nowrap;">x${row.quantity}</td>
        <td style="padding:16px 0;border-bottom:1px solid #ebe4d7;text-align:right;font-weight:800;color:#82714a;font-size:14px;white-space:nowrap;">${
        formatCurrency(row.total)
      }</td>
      </tr>`
    )
    .join("");

  return `
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;border-collapse:collapse;margin-top:20px;font-size:14px;">
    <thead>
      <tr>
        <th align="left" style="padding:0 0 10px;color:#7d735f;font-size:11px;text-transform:uppercase;letter-spacing:0.08em;font-weight:800;">Artículo</th>
        <th align="center" style="padding:0 8px 10px;color:#7d735f;font-size:11px;text-transform:uppercase;letter-spacing:0.08em;font-weight:800;">Cant.</th>
        <th align="right" style="padding:0 0 10px;color:#7d735f;font-size:11px;text-transform:uppercase;letter-spacing:0.08em;font-weight:800;">Total</th>
      </tr>
    </thead>
    <tbody>${rows}</tbody>
  </table>`;
}

function professionalEmailMetricsHtml(order: Order) {
  return `
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;border-collapse:separate;border-spacing:0;margin-bottom:16px;">
    <tr>
      ${professionalEmailMetricCell("Pedido", shortOrderId(order.id))}
      <td style="width:8px;"></td>
      ${
    professionalEmailMetricCell("Fecha", formatDate(order.created_at ?? ""))
  }
      <td style="width:8px;"></td>
      ${
    professionalEmailMetricCell(
      "Total",
      formatCurrency(numberValue(order.final_price)),
      true,
    )
  }
    </tr>
  </table>`;
}

function professionalEmailMetricCell(
  label: string,
  value: string,
  accent = false,
) {
  return `<td style="width:33.33%;padding:13px 12px;background:#f3efe5;border:1px solid #e7dfd0;border-radius:12px;">
    <div style="font-size:10px;color:#7d735f;text-transform:uppercase;letter-spacing:0.08em;font-weight:800;">${
    escapeHtml(label)
  }</div>
    <div style="font-size:16px;font-weight:900;color:${
    accent ? "#82714a" : "#2f2b24"
  };margin-top:5px;">${escapeHtml(value)}</div>
  </td>`;
}

function professionalEmailCustomerNoteHtml(order: Order) {
  return `
  <div style="margin:0 0 18px;padding:15px 17px;border-left:4px solid #82714a;background:#fbf8f0;border-radius:10px;color:#514a40;font-size:14px;line-height:1.5;">
    Tu pedido queda registrado correctamente. Con esta compra sumas <strong style="color:#2f2b24;">${
    numberValue(order.points_given).toFixed(0)
  } puntos</strong> en AOVE360.
  </div>`;
}

function professionalEmailAdminContactHtml(order: Order) {
  return `
  <div style="margin:0 0 18px;padding:15px 17px;border-left:4px solid #82714a;background:#fbf8f0;border-radius:10px;color:#514a40;font-size:14px;line-height:1.5;">
    <strong style="display:block;color:#2f2b24;margin-bottom:7px;">Cliente y envío</strong>
    ${escapeHtml(order.full_name ?? "")}<br>
    ${escapeHtml(order.phone_number ?? "")} - ${
    escapeHtml(order.email ?? "")
  }<br>
    ${escapeHtml(order.address ?? "")}<br>
    ${escapeHtml(order.postal_code ?? "")} ${escapeHtml(order.city ?? "")}, ${
    escapeHtml(order.province ?? "")
  }<br>
    ${escapeHtml(order.country ?? "")}
  </div>`;
}

function professionalEmailSummaryHtml(order: Order) {
  return `
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;margin-top:22px;padding:16px;border-radius:12px;background:#f3efe5;border:1px solid #e4dccd;">
    ${
    professionalEmailSummaryRow(
      "Subtotal",
      formatCurrency(numberValue(order.subtotal)),
    )
  }
    ${
    professionalEmailSummaryRow(
      "Envío",
      numberValue(order.shipping_cost) > 0
        ? formatCurrency(numberValue(order.shipping_cost))
        : "Gratis",
    )
  }
    ${
    numberValue(order.discount_amount) > 0
      ? professionalEmailSummaryRow(
        "Bono 10%",
        `-${formatCurrency(numberValue(order.discount_amount))}`,
      )
      : ""
  }
    ${
    professionalEmailSummaryRow(
      "Puntos",
      `${numberValue(order.points_given).toFixed(0)} pts`,
    )
  }
    <tr>
      <td style="padding-top:13px;border-top:1px solid #d8d0c0;color:#2f2b24;font-size:18px;font-weight:800;">Total</td>
      <td align="right" style="padding-top:13px;border-top:1px solid #d8d0c0;color:#82714a;font-size:20px;font-weight:900;">${
    formatCurrency(numberValue(order.final_price))
  }</td>
    </tr>
  </table>`;
}

function professionalEmailSummaryRow(label: string, value: string) {
  return `<tr>
    <td style="padding:0 0 8px;color:#514a40;font-size:14px;">${
    escapeHtml(label)
  }</td>
    <td align="right" style="padding:0 0 8px;color:#2f2b24;font-size:14px;font-weight:800;">${
    escapeHtml(value)
  }</td>
  </tr>`;
}

function professionalEmailShippingHtml(order: Order) {
  return `
  <div style="margin-top:20px;padding:15px 17px;border-radius:10px;background:#fbf8f0;color:#514a40;font-size:14px;line-height:1.5;">
    <strong style="display:block;color:#2f2b24;margin-bottom:6px;">Datos de envío</strong>
    ${escapeHtml(order.full_name ?? "")}<br>
    ${escapeHtml(order.address ?? "")}<br>
    ${escapeHtml(order.postal_code ?? "")} ${escapeHtml(order.city ?? "")}, ${
    escapeHtml(order.province ?? "")
  }<br>
    ${escapeHtml(order.country ?? "")}<br>
    ${escapeHtml(order.phone_number ?? "")} - ${escapeHtml(order.email ?? "")}
  </div>`;
}

function professionalEmailAdminActionHtml() {
  return `
  <div style="margin-top:20px;padding:15px 17px;border-radius:10px;background:#fbf8f0;color:#514a40;font-size:14px;line-height:1.5;">
    <strong style="display:block;color:#2f2b24;margin-bottom:6px;">Siguiente paso</strong>
    Revisar artículos, preparar el pedido y contactar con el cliente si algún dato de envío necesita confirmación.
  </div>`;
}

function professionalEmailFooterHtml() {
  return `
  <div style="margin-top:24px;padding-top:16px;border-top:1px solid #e7e1d6;color:#8a806f;font-size:12px;line-height:1.45;text-align:center;">
    AOVE360 - Este correo se ha generado automáticamente.
  </div>`;
}

function orderEmailText(order: Order, variant: "customer" | "admin") {
  return [
    variant === "admin" ? "Nuevo pedido recibido" : "Pedido confirmado",
    `Pedido: ${shortOrderId(order.id)}`,
    `Cliente: ${order.full_name ?? ""} <${order.email ?? ""}>`,
    `Dirección: ${order.address ?? ""}, ${order.postal_code ?? ""} ${
      order.city ?? ""
    }, ${order.province ?? ""}, ${order.country ?? ""}`,
    "",
    ...orderRows(order).map((row) =>
      `- ${row.name} x${row.quantity}: ${formatCurrency(row.total)}${
        row.options ? ` (${row.options})` : ""
      }`
    ),
    "",
    `Total: ${formatCurrency(numberValue(order.final_price))}`,
  ].join("\n");
}

function orderRows(order: Order) {
  return (order.order_items ?? []).map((item) => {
    const quantity = numberValue(item.quantity);
    const options = (item.order_item_options ?? [])
      .map((option) => {
        const varietyName = sanitizeText(option.variety_name, 80);
        return varietyName
          ? `${numberValue(option.quantity).toFixed(0)}x ${varietyName}`
          : "";
      })
      .filter(Boolean)
      .join(", ");

    return {
      name: item.product_name ?? item.products?.name ?? "Artículo",
      quantity: quantity.toFixed(0),
      total: numberValue(item.price) * quantity,
      options,
    };
  });
}

function firstName(value: unknown) {
  if (typeof value !== "string") return "";
  return value.trim().split(/\s+/).filter(Boolean).at(0) ?? "";
}

function numberValue(value: unknown) {
  if (typeof value === "number" && Number.isFinite(value)) return value;
  if (typeof value === "string") {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : 0;
  }
  return 0;
}

function shortOrderId(id: string) {
  return id.slice(0, 8).toUpperCase();
}

function formatDate(value: string) {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return value;
  return new Intl.DateTimeFormat("es-ES", {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
  }).format(date);
}

function formatDateTime(value: string) {
  const parts = businessDateTimeParts(value);
  if (!parts) return value;

  return `${parts.day}/${parts.month}/${parts.year}, ${parts.hour}:${parts.minute}`;
}

function businessDateTimeParts(value: string) {
  const match = value.trim().match(
    /^(\d{4})-(\d{2})-(\d{2})[T\s](\d{2}):(\d{2})/,
  );
  if (!match) return null;

  return {
    year: match[1],
    month: match[2],
    day: match[3],
    hour: match[4],
    minute: match[5],
  };
}

function formatCurrency(value: number) {
  return new Intl.NumberFormat("es-ES", {
    style: "currency",
    currency: "EUR",
  }).format(value);
}

function escapeHtml(value: string) {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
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

function sanitizeText(value: unknown, maxLength: number) {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, maxLength);
}

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
