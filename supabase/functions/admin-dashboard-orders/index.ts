const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type Env = {
  supabaseUrl: string;
  supabaseAnonKey: string;
  supabaseServiceRoleKey: string;
  resendApiKey: string;
  emailFrom: string;
};

type Order = {
  id: string;
  created_at: string;
  user_id?: string;
  status?: string;
  subtotal?: number;
  shipping_cost?: number;
  discount_amount?: number;
  final_price?: number;
  points_given?: number;
  full_name?: string;
  email?: string;
  address?: string;
  city?: string;
  postal_code?: string;
  province?: string;
  country?: string;
  phone_number?: string;
  order_items?: OrderItem[];
};

type OrderItem = {
  id: string;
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
  experience_date_id?: string | null;
  reserved_date_time?: string | null;
  experience_name?: string | null;
  experience_location?: string | null;
  experience_image_url?: string | null;
  experience_price?: number | null;
  people_count?: number;
  price_per_person?: number;
  subtotal?: number;
  discount_amount?: number;
  final_price?: number;
  points_given?: number;
  full_name?: string;
  email?: string;
  phone_number?: string;
  notes?: string | null;
  experience_dates?: {
    id?: string;
    date_time?: string;
    experiences?: {
      id?: string;
      name?: string;
      image_url?: string;
    } | null;
  } | null;
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const env = readEnv();
    const adminUserId = await requireAdmin(req, env);
    if (!adminUserId) {
      return jsonResponse({ error: "No autorizado" }, 401);
    }

    const body = await req.json().catch(() => ({}));
    const action = sanitizeText(body?.action, 40) || "list";

    if (action === "list") {
      const orders = await listOrders(env);
      const experienceReservations = await listExperienceReservationGroups(env);
      return jsonResponse({ orders, experienceReservations });
    }

    if (action === "mark_shipped") {
      const orderId = sanitizeText(body?.orderId, 80);
      if (!orderId) {
        return jsonResponse({ error: "orderId es obligatorio" }, 400);
      }

      const result = await markOrderAsShipped(env, orderId);
      return jsonResponse(result);
    }

    if (action === "detail") {
      const orderId = sanitizeText(body?.orderId, 80);
      if (!orderId) {
        return jsonResponse({ error: "orderId es obligatorio" }, 400);
      }

      if (
        orderId.startsWith("experience:") ||
        orderId.startsWith("experience-reservation:")
      ) {
        const order = await loadExperienceReservationGroup(env, orderId);
        if (!order) {
          return jsonResponse({ error: "Reserva no encontrada" }, 404);
        }

        return jsonResponse({ order });
      }

      const order = await loadOrder(env, orderId);
      if (!order) return jsonResponse({ error: "Pedido no encontrado" }, 404);
      if (order.status !== "completed" && order.status !== "shipped") {
        return jsonResponse({ error: "Pedido no disponible" }, 409);
      }

      return jsonResponse({ order });
    }

    return jsonResponse({ error: "Acción no soportada" }, 400);
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unexpected error";
    return jsonResponse({ error: message }, 500);
  }
});

function readEnv(): Env {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const resendApiKey = Deno.env.get("RESEND_API_KEY");
  const emailFrom = Deno.env.get("ORDER_EMAIL_FROM");

  if (!supabaseUrl) throw new Error("SUPABASE_URL is not configured");
  if (!supabaseAnonKey) throw new Error("SUPABASE_ANON_KEY is not configured");
  if (!supabaseServiceRoleKey) {
    throw new Error("SUPABASE_SERVICE_ROLE_KEY is not configured");
  }
  if (!resendApiKey) throw new Error("RESEND_API_KEY is not configured");
  if (!emailFrom) throw new Error("ORDER_EMAIL_FROM is not configured");

  return {
    supabaseUrl,
    supabaseAnonKey,
    supabaseServiceRoleKey,
    resendApiKey,
    emailFrom,
  };
}

async function requireAdmin(req: Request, env: Env) {
  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) return "";

  const userResponse = await fetch(`${env.supabaseUrl}/auth/v1/user`, {
    headers: {
      apikey: env.supabaseAnonKey,
      Authorization: authHeader,
    },
  });
  if (!userResponse.ok) return "";

  const user = await userResponse.json();
  const userId = typeof user?.id === "string" ? user.id : "";
  if (!userId) return "";

  const url = new URL(`${env.supabaseUrl}/rest/v1/profiles`);
  url.searchParams.set("id", `eq.${userId}`);
  url.searchParams.set("select", "id,role");

  const profileResponse = await serviceFetch(env, url, {
    headers: { Accept: "application/vnd.pgrst.object+json" },
  });
  if (!profileResponse.ok) return "";

  const profile = await profileResponse.json();
  return profile?.role === "admin" ? userId : "";
}

async function listOrders(env: Env) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("status", "in.(completed,shipped)");
  url.searchParams.set("order", "created_at.desc");
  url.searchParams.set("select", orderSelect());

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("No se pudieron cargar los pedidos");

  return await response.json() as Order[];
}

async function listExperienceReservationGroups(env: Env) {
  const reservations = await loadCompletedExperienceReservations(env);
  const groups = new Map<string, {
    id: string;
    experience_date_id: string;
    experience_name: string;
    image_url: string;
    date_time: string;
    people_count: number;
    reservation_count: number;
    final_price: number;
  }>();

  for (const reservation of reservations) {
    const dateId = reservation.experience_date_id ??
      reservation.experience_dates?.id;
    const dateTime = reservation.reserved_date_time ??
      reservation.experience_dates?.date_time;
    if (!dateTime) continue;

    const experience = reservation.experience_dates?.experiences;
    const groupKey = dateId ?? reservation.id;
    const current = groups.get(groupKey) ?? {
      id: dateId
        ? `experience:${dateId}`
        : `experience-reservation:${reservation.id}`,
      experience_date_id: groupKey,
      experience_name: reservation.experience_name ?? experience?.name ??
        "Experiencia",
      image_url: reservation.experience_image_url ?? experience?.image_url ??
        "",
      date_time: dateTime,
      people_count: 0,
      reservation_count: 0,
      final_price: 0,
    };

    current.people_count += numberValue(reservation.people_count);
    current.reservation_count += 1;
    current.final_price += numberValue(reservation.final_price);
    groups.set(groupKey, current);
  }

  return [...groups.values()].sort((a, b) =>
    compareBusinessDateTimes(a.date_time, b.date_time)
  );
}

async function loadCompletedExperienceReservations(env: Env) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  url.searchParams.set("status", "eq.completed");
  url.searchParams.set("select", experienceReservationSelect());
  url.searchParams.set("order", "created_at.desc");

  const response = await serviceFetch(env, url);
  if (!response.ok) {
    throw new Error("No se pudieron cargar las reservas de experiencias");
  }

  return await response.json() as ExperienceReservation[];
}

async function loadExperienceReservationGroup(env: Env, groupId: string) {
  const reservationId = sanitizeText(
    groupId.replace(/^experience-reservation:/, ""),
    80,
  );
  const experienceDateId = sanitizeText(
    groupId.replace(/^experience:/, ""),
    80,
  );
  const isReservationGroup = groupId.startsWith("experience-reservation:");
  const groupFilterId = isReservationGroup ? reservationId : experienceDateId;
  if (!groupFilterId) return null;

  const url = new URL(`${env.supabaseUrl}/rest/v1/experience_reservations`);
  if (isReservationGroup) {
    url.searchParams.set("id", `eq.${groupFilterId}`);
  } else {
    url.searchParams.set("experience_date_id", `eq.${groupFilterId}`);
  }
  url.searchParams.set("status", "eq.completed");
  url.searchParams.set("select", experienceReservationSelect());
  url.searchParams.set("order", "created_at.asc");

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error("No se pudo cargar la reserva");

  const reservations = await response.json() as ExperienceReservation[];
  if (reservations.length === 0) return null;

  const first = reservations[0];
  const experience = first.experience_dates?.experiences;
  const dateTime = first.reserved_date_time ??
    first.experience_dates?.date_time ??
    first.created_at ?? "";
  const experienceName = first.experience_name ?? experience?.name ??
    "Experiencia";
  const experienceImageUrl = first.experience_image_url ??
    experience?.image_url ?? "";
  const peopleCount = reservations.reduce(
    (sum, item) => sum + numberValue(item.people_count),
    0,
  );
  const subtotal = reservations.reduce(
    (sum, item) => sum + numberValue(item.subtotal),
    0,
  );
  const discountAmount = reservations.reduce(
    (sum, item) => sum + numberValue(item.discount_amount),
    0,
  );
  const finalPrice = reservations.reduce(
    (sum, item) => sum + numberValue(item.final_price),
    0,
  );
  const pointsGiven = reservations.reduce(
    (sum, item) => sum + numberValue(item.points_given),
    0,
  );
  const unitPrice = peopleCount > 0 ? finalPrice / peopleCount : 0;

  return {
    id: groupId,
    created_at: dateTime,
    status: "completed",
    subtotal,
    shipping_cost: 0,
    discount_amount: discountAmount,
    final_price: finalPrice,
    points_given: pointsGiven,
    full_name: `${reservations.length} cliente${
      reservations.length === 1 ? "" : "s"
    }`,
    email: "",
    address: "",
    city: "",
    postal_code: "",
    province: "",
    country: "",
    phone_number: "",
    order_items: [
      {
        id: experienceDateId,
        quantity: peopleCount,
        price: unitPrice,
        item_type: "experience",
        reserved_date: dateTime,
        products: {
          id: experience?.id ?? "",
          name: experienceName,
          image_url: experienceImageUrl,
        },
        order_item_options: [],
      },
    ],
    reservation_customers: reservations.map((reservation) => ({
      full_name: reservation.full_name ?? "",
      email: reservation.email ?? "",
      phone_number: reservation.phone_number ?? "",
      people_count: numberValue(reservation.people_count),
      final_price: numberValue(reservation.final_price),
      notes: reservation.notes ?? "",
    })),
  };
}

async function markOrderAsShipped(env: Env, orderId: string) {
  const order = await loadOrder(env, orderId);
  if (!order) throw new Error("Pedido no encontrado");

  if (order.status === "shipped") {
    return { order, emailSent: false };
  }

  if (order.status !== "completed") {
    throw new Error("Solo se pueden enviar pedidos completados");
  }

  await updateOrderStatus(env, order.id, "shipped");
  const updatedOrder = await loadOrder(env, order.id);
  if (!updatedOrder) throw new Error("No se pudo recargar el pedido");

  await sendShippingEmail(env, updatedOrder);
  return { order: updatedOrder, emailSent: true };
}

async function loadOrder(env: Env, orderId: string) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", `eq.${orderId}`);
  url.searchParams.set("select", orderSelect());

  const response = await serviceFetch(env, url, {
    headers: { Accept: "application/vnd.pgrst.object+json" },
  });

  if (response.status === 406 || response.status === 404) return null;
  if (!response.ok) throw new Error("No se pudo cargar el pedido");

  return await response.json() as Order;
}

async function updateOrderStatus(env: Env, orderId: string, status: string) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/orders`);
  url.searchParams.set("id", `eq.${orderId}`);
  url.searchParams.set("status", "eq.completed");

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: {
      "Content-Type": "application/json",
      Prefer: "return=minimal",
    },
    body: JSON.stringify({ status }),
  });

  if (!response.ok) {
    const detail = await response.text();
    throw new Error(
      `No se pudo marcar el pedido como enviado. Revisa que orders.status acepte shipped. ${detail}`,
    );
  }
}

async function sendShippingEmail(env: Env, order: Order) {
  const to = sanitizeEmail(order.email);
  if (!to) throw new Error("El pedido no tiene email de cliente");

  const response = await fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${env.resendApiKey}`,
      "Content-Type": "application/json",
      "Idempotency-Key": `order-shipped/customer/${order.id}`,
    },
    body: JSON.stringify({
      from: env.emailFrom,
      to: [to],
      subject: `AOVE360 | Pedido enviado ${shortOrderId(order.id)}`,
      html: shippingEmailHtml(order),
      text: shippingEmailText(order),
    }),
  });

  if (!response.ok) {
    const detail = await response.text();
    throw new Error(`No se pudo enviar el correo de envío: ${detail}`);
  }
}

function orderSelect() {
  return `
    id,
    created_at,
    user_id,
    status,
    subtotal,
    shipping_cost,
    discount_amount,
    final_price,
    points_given,
    full_name,
    email,
    address,
    city,
    postal_code,
    province,
    country,
    phone_number,
    order_items(
      id,
      product_name,
      product_image_url,
      product_type,
      quantity,
      price,
      products(id,name,image_url),
      order_item_options(variety_name,quantity)
    )
  `.replace(/\s+/g, "");
}

function experienceReservationSelect() {
  return `
    id,
    created_at,
    experience_date_id,
    reserved_date_time,
    experience_name,
    experience_location,
    experience_image_url,
    experience_price,
    people_count,
    price_per_person,
    subtotal,
    discount_amount,
    final_price,
    points_given,
    full_name,
    email,
    phone_number,
    notes,
    experience_dates(
      id,
      date_time,
      experiences(id,name,image_url)
    )
  `.replace(/\s+/g, "");
}

function shippingEmailHtml(order: Order) {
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
                        Pedido enviado
                      </div>
                      <h1 style="margin:14px 0 9px;font-size:29px;line-height:1.08;font-weight:900;color:#ffffff;">Tu pedido va de camino</h1>
                      <p style="margin:0;color:rgba(255,255,255,0.88);font-size:15px;line-height:1.5;">
                        Hemos preparado tu pedido ${
    escapeHtml(shortOrderId(order.id))
  } y ya consta como enviado.
                      </p>
                    </td>
                  </tr>
                  <tr>
                    <td style="padding:24px 28px 28px;">
                      ${metricRowHtml(order)}
                      ${shippingAddressHtml(order)}
                      ${orderRowsHtml(order)}
                      ${footerHtml()}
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

function metricRowHtml(order: Order) {
  return `
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="width:100%;border-collapse:separate;border-spacing:0;margin-bottom:16px;">
    <tr>
      ${metricCell("Pedido", shortOrderId(order.id))}
      <td style="width:8px;"></td>
      ${metricCell("Fecha", formatDate(order.created_at))}
      <td style="width:8px;"></td>
      ${
    metricCell("Total", formatCurrency(numberValue(order.final_price)), true)
  }
    </tr>
  </table>`;
}

function metricCell(label: string, value: string, accent = false) {
  return `<td style="width:33.33%;padding:13px 12px;background:#f3efe5;border:1px solid #e7dfd0;border-radius:12px;">
    <div style="font-size:10px;color:#7d735f;text-transform:uppercase;letter-spacing:0.08em;font-weight:800;">${
    escapeHtml(label)
  }</div>
    <div style="font-size:16px;font-weight:900;color:${
    accent ? "#82714a" : "#2f2b24"
  };margin-top:5px;">${escapeHtml(value)}</div>
  </td>`;
}

function shippingAddressHtml(order: Order) {
  return `
  <div style="margin:0 0 18px;padding:15px 17px;border-left:4px solid #82714a;background:#fbf8f0;border-radius:10px;color:#514a40;font-size:14px;line-height:1.5;">
    <strong style="display:block;color:#2f2b24;margin-bottom:7px;">Datos de envío</strong>
    ${escapeHtml(order.full_name ?? "")}<br>
    ${escapeHtml(order.address ?? "")}<br>
    ${escapeHtml(order.postal_code ?? "")} ${escapeHtml(order.city ?? "")}, ${
    escapeHtml(order.province ?? "")
  }<br>
    ${escapeHtml(order.country ?? "")}<br>
    ${escapeHtml(order.phone_number ?? "")}
  </div>`;
}

function orderRowsHtml(order: Order) {
  const rows = orderRows(order).map((row) =>
    `<tr>
      <td style="padding:14px 0;border-bottom:1px solid #ebe4d7;">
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
      <td style="padding:14px 8px;border-bottom:1px solid #ebe4d7;text-align:center;color:#675f52;font-size:14px;white-space:nowrap;">x${row.quantity}</td>
      <td style="padding:14px 0;border-bottom:1px solid #ebe4d7;text-align:right;font-weight:800;color:#82714a;font-size:14px;white-space:nowrap;">${
      formatCurrency(row.total)
    }</td>
    </tr>`
  ).join("");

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

function footerHtml() {
  return `
  <div style="margin-top:24px;padding-top:16px;border-top:1px solid #e7e1d6;color:#8a806f;font-size:12px;line-height:1.45;text-align:center;">
    AOVE360 - Este correo se ha generado automáticamente.
  </div>`;
}

function shippingEmailText(order: Order) {
  return [
    "Pedido enviado",
    `Pedido: ${shortOrderId(order.id)}`,
    `Cliente: ${order.full_name ?? ""}`,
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

async function serviceFetch(
  env: Env,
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

function sanitizeText(value: unknown, maxLength: number) {
  if (typeof value !== "string") return "";
  return value.replace(/\s+/g, " ").trim().slice(0, maxLength);
}

function sanitizeEmail(value: unknown) {
  if (typeof value !== "string") return "";
  const email = value.trim();
  return email.includes("@") ? email : "";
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

function compareBusinessDateTimes(a: string, b: string) {
  return businessDateTimeSortKey(a).localeCompare(businessDateTimeSortKey(b));
}

function businessDateTimeSortKey(value: string) {
  const match = value.trim().match(
    /^(\d{4})-(\d{2})-(\d{2})[T\s](\d{2}):(\d{2})/,
  );
  if (!match) return value;

  return `${match[1]}${match[2]}${match[3]}${match[4]}${match[5]}`;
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

function jsonResponse(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}
