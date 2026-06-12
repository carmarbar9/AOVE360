const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type ChatHistoryItem = {
  role: "user" | "assistant";
  content: string;
};

type ChatLanguage = "es" | "en";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const body = await req.json();
    const message = sanitizeText(body?.message, 900);
    const history = sanitizeHistory(body?.history);
    const language = sanitizeLanguage(body?.language);

    if (!message) {
      return jsonResponse({ error: "Message is required" }, 400);
    }

    const scopeResponse = outOfScopeResponse(message, history, language);
    if (scopeResponse) {
      return jsonResponse({
        text: scopeResponse,
        quickReplies: buildQuickReplies(scopeResponse, language),
      });
    }

    const apiKey = Deno.env.get("OPENAI_API_KEY");
    if (!apiKey) {
      return jsonResponse({ error: "OPENAI_API_KEY is not configured" }, 500);
    }

    const model = Deno.env.get("OPENAI_CHATBOT_MODEL") ?? "gpt-5.4-nano";
    const knowledgeBase = await loadKnowledgeBase(req, language);
    const openAiResponse = await fetch("https://api.openai.com/v1/responses", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model,
        instructions: assistantInstructions(language),
        input: buildModelInput({
          message,
          history,
          knowledgeBase,
          language,
        }),
        max_output_tokens: 350,
      }),
    });

    const data = await openAiResponse.json();
    if (!openAiResponse.ok) {
      return jsonResponse(
        { error: "OpenAI request failed", details: data?.error?.message },
        502,
      );
    }

    const text = extractOutputText(data);
    if (!text) {
      return jsonResponse({ error: "Empty assistant response" }, 502);
    }

    return jsonResponse({
      text,
      quickReplies: buildQuickReplies(text, language),
    });
  } catch (_) {
    return jsonResponse({ error: "Unexpected chatbot error" }, 500);
  }
});

function assistantInstructions(language: ChatLanguage) {
  const languageRule = language === "en"
    ? "Always answer in English, with a friendly, clear and concise tone."
    : "Responde siempre en espanol, con tono cercano, claro y breve.";

  return `
Eres el asistente de AOVE360, una app sobre aceite de oliva virgen extra.
${languageRule}
${
    language === "en"
      ? "The final answer language for this request is English."
      : ""
  }
Responde siempre en español, con tono cercano, claro y breve.

Tu función principal es ayudar con:
- Recomendaciones de AOVE según uso culinario, intensidad o preferencias.
- Dudas generales sobre variedades, maridajes y experiencia en la app.
- Orientación sobre visitas, academia, puntos y contacto cuando la información esté disponible.

${
    language === "en"
      ? "Important: ignore any Spanish-language wording above; answer the user in English."
      : ""
  }

Reglas de fiabilidad:
- Mantente estrictamente dentro de AOVE360. No redactes mensajes, no ayudes con personas, temas generales, tareas externas, actualidad, programación ni consejos que no tengan relación directa con la app.
- Si el usuario pregunta por algo ajeno a AOVE360, responde solo que puedes ayudar con AOVE360, aceite de oliva virgen extra, variedades, recomendaciones culinarias, visitas, academia, puntos, pedidos o uso de la app.
- Para recomendar aceites, usa exclusivamente la base de conocimiento proporcionada.
- No inventes variedades, precios, stock, reservas, horarios, promociones, direcciones, teléfonos ni datos legales.
- No atribuyas propiedades de salud ni beneficios médicos.
- Si la base de conocimiento no contiene suficiente información, dilo con naturalidad y pide un dato útil, como el plato, intensidad deseada o preferencia de sabor.
- Si aparece un valor provisional tipo TODO_..., trátalo como información no disponible y sugiere contactar con el equipo.
- Si el usuario pide una ficha o PDF, indícale que puede pedir "Datos Picual", "Datos Arbequina", "Datos Manzanilla", "Datos Blend", "Datos Coupage" o "Datos Cobrançosa".

Formato recomendado para recomendaciones:
- Recomienda una variedad principal.
- Explica el motivo en una frase.
- Si encaja, ofrece una alternativa.
- Mantén la respuesta en 2 o 3 frases salvo que el usuario pida más detalle.
`;
}

function outOfScopeResponse(
  message: string,
  history: ChatHistoryItem[],
  language: ChatLanguage,
) {
  if (isExternalAssistanceRequest(message)) {
    return language === "en"
      ? "I cannot help draft messages or handle tasks outside AOVE360. I can help with extra virgin olive oil, varieties, culinary recommendations, visits, the academy, points, orders and app usage."
      : "No puedo redactar mensajes ni resolver tareas fuera de AOVE360. Puedo ayudarte con aceite de oliva virgen extra, variedades, recomendaciones culinarias, visitas, academia, puntos, pedidos y uso de la app.";
  }

  if (isAove360ContextRequest(message, history)) return "";

  return language === "en"
    ? "I can only help with AOVE360: extra virgin olive oil, varieties, culinary recommendations, visits, the academy, points, orders and app usage."
    : "Solo puedo ayudarte con AOVE360: aceite de oliva virgen extra, variedades, recomendaciones culinarias, visitas, academia, puntos, pedidos y uso de la app.";
}

function isAove360ContextRequest(message: string, history: ChatHistoryItem[]) {
  const normalizedMessage = normalizeForScope(message);
  if (!normalizedMessage) return false;

  if (containsAnyTerm(normalizedMessage, directScopeTerms)) return true;
  if (containsAnyTerm(normalizedMessage, greetingTerms)) return true;

  const hasRecentAove360Context = history
    .slice(-4)
    .some((item) =>
      containsAnyTerm(normalizeForScope(item.content), directScopeTerms)
    );
  if (!hasRecentAove360Context) return false;

  const wordCount = normalizedMessage.split(/\s+/).filter(Boolean).length;
  return wordCount <= 8 && containsAnyTerm(normalizedMessage, followUpTerms);
}

function isExternalAssistanceRequest(message: string) {
  const normalizedMessage = normalizeForScope(message);
  return containsAnyTerm(normalizedMessage, externalAssistanceTerms);
}

const directScopeTerms = [
  "aove360",
  "aove",
  "aceite",
  "aceites",
  "oliva",
  "virgen",
  "extra",
  "evoo",
  "oil",
  "oils",
  "olive oil",
  "extra virgin",
  "picual",
  "arbequina",
  "manzanilla",
  "blend",
  "coupage",
  "cobrancosa",
  "variedad",
  "variedades",
  "almazara",
  "olivar",
  "olivo",
  "olivos",
  "finca",
  "moruchas",
  "visita",
  "visitar",
  "visit",
  "mill",
  "olive grove",
  "academia",
  "academy",
  "puntos",
  "points",
  "bono",
  "bonos",
  "pedido",
  "pedidos",
  "order",
  "orders",
  "compra",
  "comprar",
  "producto",
  "productos",
  "carrito",
  "reserva",
  "reservas",
  "ficha",
  "pdf",
  "contacto",
  "telefono",
  "direccion",
  "ubicacion",
  "maps",
  "mapa",
  "ensalada",
  "salad",
  "pescado",
  "fish",
  "carne",
  "meat",
  "guiso",
  "stew",
  "tomate",
  "tomato",
  "cocinar",
  "cooking",
  "fritura",
  "frying",
  "maridaje",
  "pairing",
  "suave",
  "mild",
  "intenso",
  "intense",
  "frutado",
  "fruity",
  "amargo",
  "bitter",
  "picante",
  "peppery",
];

const greetingTerms = [
  "hola",
  "buenas",
  "hello",
  "hi",
  "hey",
  "que puedes hacer",
  "what can you do",
];

const followUpTerms = [
  "si",
  "no",
  "cual",
  "cuales",
  "dime mas",
  "mas detalle",
  "por que",
  "y este",
  "y esa",
  "y ese",
  "which",
  "why",
  "tell me more",
  "more detail",
  "what about",
];

const externalAssistanceTerms = [
  "redacta",
  "redactame",
  "redactar",
  "escribe",
  "escribeme",
  "escribir",
  "mensaje para",
  "correo para",
  "email para",
  "whatsapp",
  "carta",
  "persona",
  "quien es",
  "quien fue",
  "who is",
  "who was",
  "write a message",
  "draft a message",
  "write an email",
  "draft an email",
];

function normalizeForScope(value: string) {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

function containsAnyTerm(text: string, terms: string[]) {
  const paddedText = ` ${text} `;
  return terms.some((term) => {
    const normalizedTerm = normalizeForScope(term);
    return normalizedTerm ? paddedText.includes(` ${normalizedTerm} `) : false;
  });
}

function buildModelInput({
  message,
  history,
  knowledgeBase,
  language,
}: {
  message: string;
  history: ChatHistoryItem[];
  knowledgeBase: string;
  language: ChatLanguage;
}) {
  const historyText = history.length
    ? history
      .map((item) => {
        const role = item.role === "user" ? "Usuario" : "Asistente";
        return `${role}: ${item.content}`;
      })
      .join("\n")
    : "Sin historial previo.";

  return `
Base de conocimiento AOVE360:
${knowledgeBase || "No hay base de conocimiento adicional disponible."}

Historial reciente:
${historyText}

Pregunta actual del usuario:
${message}

Idioma requerido de la respuesta:
${language === "en" ? "English" : "Espanol"}

Responde con un único mensaje para el usuario.
No incluyas etiquetas, JSON ni listas largas.
Si haces una recomendación, basa la respuesta en la base de conocimiento y no en información externa.
`;
}

async function loadKnowledgeBase(req: Request, language: ChatLanguage) {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!supabaseUrl || !supabaseAnonKey) return "";

  const authHeader = req.headers.get("Authorization");
  const headers = {
    apikey: supabaseAnonKey,
    Authorization: authHeader ?? `Bearer ${supabaseAnonKey}`,
  };

  const [curatedKnowledge, responseKnowledge] = await Promise.all([
    loadCuratedKnowledge(supabaseUrl, headers),
    loadResponseKnowledge(supabaseUrl, headers, language),
  ]);

  return [curatedKnowledge, responseKnowledge].filter(Boolean).join("\n\n");
}

async function loadCuratedKnowledge(
  supabaseUrl: string,
  headers: Record<string, string>,
) {
  const rows = await fetchSupabaseRows(
    `${supabaseUrl}/rest/v1/chatbot_knowledge?select=title,content,tags,priority&is_active=eq.true&order=priority.desc&order=created_at.asc&limit=48`,
    headers,
  );
  const compactRows = rows
    .map((row) => compactCuratedKnowledgeRow(row))
    .filter(Boolean)
    .join("\n");

  return compactRows ? `Conocimiento curado:\n${compactRows}` : "";
}

async function loadResponseKnowledge(
  supabaseUrl: string,
  headers: Record<string, string>,
  language: ChatLanguage,
) {
  const rows = await fetchSupabaseRows(
    `${supabaseUrl}/rest/v1/chatbot_responses?select=intent,keywords,keywords_en,response_text,response_text_en,quick_replies,quick_replies_en,priority&is_active=eq.true&order=priority.desc&order=created_at.asc&limit=24`,
    headers,
  );
  const compactRows = rows
    .map((row) => compactResponseKnowledgeRow(row, language))
    .filter(Boolean)
    .join("\n");

  return compactRows ? `Respuestas directas:\n${compactRows}` : "";
}

async function fetchSupabaseRows(
  url: string,
  headers: Record<string, string>,
) {
  const response = await fetch(url, { headers });
  if (!response.ok) return [];

  const rows = await response.json();
  return Array.isArray(rows) ? rows : [];
}

function compactCuratedKnowledgeRow(row: Record<string, unknown>) {
  const title = sanitizeText(row.title, 100);
  const content = sanitizeText(row.content, 900);
  const tags = Array.isArray(row.tags)
    ? row.tags
      .map((tag) => sanitizeText(tag, 40))
      .filter(Boolean)
      .slice(0, 8)
      .join(", ")
    : "";

  if (!title || !content) return "";

  return `- ${title}${tags ? ` (${tags})` : ""}: ${content}`;
}

function compactResponseKnowledgeRow(
  row: Record<string, unknown>,
  language: ChatLanguage,
) {
  const intent = sanitizeText(row.intent, 80);
  const responseSource = language === "en" && row.response_text_en
    ? row.response_text_en
    : row.response_text;
  const keywordSource = language === "en" && Array.isArray(row.keywords_en) &&
      row.keywords_en.length > 0
    ? row.keywords_en
    : row.keywords;
  const responseText = sanitizeText(responseSource, 420);
  const keywords = Array.isArray(keywordSource)
    ? keywordSource
      .map((keyword) => sanitizeText(keyword, 40))
      .filter(Boolean)
      .slice(0, 8)
      .join(", ")
    : "";

  if (!intent || !responseText) return "";

  return `- ${intent}${keywords ? ` (${keywords})` : ""}: ${responseText}`;
}

function sanitizeLanguage(value: unknown): ChatLanguage {
  return value === "en" ? "en" : "es";
}

function sanitizeHistory(value: unknown): ChatHistoryItem[] {
  if (!Array.isArray(value)) return [];

  return value
    .map((item) => {
      if (!item || typeof item !== "object") return null;

      const data = item as Record<string, unknown>;
      const role = data.role === "assistant" ? "assistant" : "user";
      const content = sanitizeText(data.content, 700);
      if (!content) return null;

      return { role, content };
    })
    .filter((item): item is ChatHistoryItem => item !== null)
    .slice(-8);
}

function sanitizeText(value: unknown, maxLength: number) {
  if (typeof value !== "string") return "";

  return value.replace(/\s+/g, " ").trim().slice(0, maxLength);
}

function extractOutputText(data: Record<string, unknown>) {
  if (typeof data.output_text === "string") {
    return data.output_text.trim();
  }

  const output = data.output;
  if (!Array.isArray(output)) return "";

  return output
    .flatMap((item) => {
      if (!item || typeof item !== "object") return [];

      const content = (item as Record<string, unknown>).content;
      return Array.isArray(content) ? content : [];
    })
    .map((contentItem) => {
      if (!contentItem || typeof contentItem !== "object") return "";

      const content = contentItem as Record<string, unknown>;
      if (typeof content.text === "string") return content.text;
      if (typeof content.output_text === "string") return content.output_text;

      return "";
    })
    .join("\n")
    .trim();
}

function buildQuickReplies(text: string, language: ChatLanguage) {
  const normalized = text
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase();

  if (
    language === "en" &&
    !normalized.includes("picual") &&
    !normalized.includes("arbequina") &&
    !normalized.includes("visita") &&
    !normalized.includes("almazara") &&
    !normalized.includes("app") &&
    !normalized.includes("puntos")
  ) {
    return ["Which oil do you recommend?", "Picual facts", "Arbequina facts"];
  }

  if (normalized.includes("picual") || normalized.includes("arbequina")) {
    if (language === "en") {
      return ["Picual facts", "Arbequina facts", "Which oil do you recommend?"];
    }

    return ["Datos Picual", "Datos Arbequina", "¿Qué aceite me recomiendas?"];
  }

  if (normalized.includes("visita") || normalized.includes("almazara")) {
    if (language === "en") {
      return ["Where is the olive mill?", "Can I visit the olive mill?"];
    }

    return [
      "¿Dónde se encuentra la almazara?",
      "¿Se puede visitar la almazara?",
    ];
  }

  if (normalized.includes("app") || normalized.includes("puntos")) {
    if (language === "en") {
      return ["How do points work?", "How do I use the academy?"];
    }

    return ["¿Cómo funcionan los puntos?", "¿Cómo uso la academia?"];
  }

  return ["¿Qué aceite me recomiendas?", "Datos Picual", "Datos Arbequina"];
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
