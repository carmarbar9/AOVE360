const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

type Env = {
  supabaseUrl: string;
  supabaseAnonKey: string;
  supabaseServiceRoleKey: string;
  deeplApiKey: string;
  deeplApiUrl: string;
  adminSecret: string;
};

type FieldConfig = {
  source: string;
  target: string;
  kind?: "text" | "array";
};

type TableConfig = {
  table: string;
  select: string;
  fields: FieldConfig[];
};

type TranslateTask = {
  field: FieldConfig;
  value: string;
  index?: number;
};

const tableConfigs: Record<string, TableConfig> = {
  products: {
    table: "products",
    select: "id,description,description_en,type,type_en",
    fields: [
      { source: "description", target: "description_en" },
      { source: "type", target: "type_en" },
    ],
  },
  product_varieties: {
    table: "product_varieties",
    select: "id",
    fields: [],
  },
  experiences: {
    table: "experiences",
    select: "id,description,description_en",
    fields: [{ source: "description", target: "description_en" }],
  },
  awards: {
    table: "awards",
    select: "id,description,description_en",
    fields: [{ source: "description", target: "description_en" }],
  },
  recipes: {
    table: "recipes",
    select:
      "id,title,title_en,description,description_en,ingredients,ingredients_en,preparation,preparation_en",
    fields: [
      { source: "title", target: "title_en" },
      { source: "description", target: "description_en" },
      { source: "ingredients", target: "ingredients_en" },
      { source: "preparation", target: "preparation_en" },
    ],
  },
  story: {
    table: "story",
    select: "id,content,content_en",
    fields: [{ source: "content", target: "content_en" }],
  },
  chatbot_knowledge: {
    table: "chatbot_knowledge",
    select: "id,title,title_en,content,content_en,tags,tags_en",
    fields: [
      { source: "title", target: "title_en" },
      { source: "content", target: "content_en" },
      { source: "tags", target: "tags_en", kind: "array" },
    ],
  },
  chatbot_responses: {
    table: "chatbot_responses",
    select:
      "id,keywords,keywords_en,response_text,response_text_en,attachment_title,attachment_title_en,quick_replies,quick_replies_en",
    fields: [
      { source: "keywords", target: "keywords_en", kind: "array" },
      { source: "response_text", target: "response_text_en" },
      { source: "attachment_title", target: "attachment_title_en" },
      { source: "quick_replies", target: "quick_replies_en", kind: "array" },
    ],
  },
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
    const body = await req.json().catch(() => ({}));
    await requireAuthorized(req, env, body);

    const mode = body?.mode === "all" ? "all" : "record";
    const force = body?.force === true;
    const table = sanitizeIdentifier(body?.table);
    const id = sanitizeText(body?.id, 80);

    if (mode === "record") {
      if (!table || !id) {
        return jsonResponse({ error: "table and id are required" }, 400);
      }

      const translated = await translateRecordWithRelated(env, table, id, {
        force,
      });
      return jsonResponse({ translated });
    }

    const translated = await translateAll(env, {
      force,
      table,
      limit: integerValue(body?.limit, 500),
    });
    return jsonResponse({ translated });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unexpected error";
    return jsonResponse({ error: message }, 500);
  }
});

function readEnv(): Env {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const deeplApiKey = Deno.env.get("DEEPL_API_KEY");

  if (!supabaseUrl) throw new Error("SUPABASE_URL is not configured");
  if (!supabaseAnonKey) throw new Error("SUPABASE_ANON_KEY is not configured");
  if (!supabaseServiceRoleKey) {
    throw new Error("SUPABASE_SERVICE_ROLE_KEY is not configured");
  }
  if (!deeplApiKey) throw new Error("DEEPL_API_KEY is not configured");

  return {
    supabaseUrl,
    supabaseAnonKey,
    supabaseServiceRoleKey,
    deeplApiKey,
    deeplApiUrl: Deno.env.get("DEEPL_API_URL") ??
      "https://api-free.deepl.com/v2/translate",
    adminSecret: Deno.env.get("TRANSLATE_CONTENT_SECRET") ?? "",
  };
}

async function requireAuthorized(req: Request, env: Env, body: unknown) {
  if (hasValidAdminSecret(env, body)) return;

  const authHeader = req.headers.get("Authorization");
  if (!authHeader?.startsWith("Bearer ")) {
    throw new Error("Unauthorized");
  }

  const userResponse = await fetch(`${env.supabaseUrl}/auth/v1/user`, {
    headers: {
      apikey: env.supabaseAnonKey,
      Authorization: authHeader,
    },
  });
  if (!userResponse.ok) throw new Error("Unauthorized");

  const user = await userResponse.json();
  const userId = typeof user?.id === "string" ? user.id : "";
  if (!userId) throw new Error("Unauthorized");

  const profileUrl = new URL(`${env.supabaseUrl}/rest/v1/profiles`);
  profileUrl.searchParams.set("id", `eq.${userId}`);
  profileUrl.searchParams.set("select", "role");
  profileUrl.searchParams.set("limit", "1");

  const profileResponse = await serviceFetch(env, profileUrl);
  if (!profileResponse.ok) throw new Error("Could not validate admin");

  const profiles = await profileResponse.json();
  const role = Array.isArray(profiles) ? profiles[0]?.role : "";
  if (String(role).toLowerCase() !== "admin") throw new Error("Forbidden");
}

function hasValidAdminSecret(env: Env, body: unknown) {
  if (!env.adminSecret) return false;
  if (!body || typeof body !== "object") return false;
  const value = (body as Record<string, unknown>).adminSecret;
  return typeof value === "string" && value === env.adminSecret;
}

async function translateRecordWithRelated(
  env: Env,
  table: string,
  id: string,
  options: { force: boolean },
) {
  let translated = await translateRecord(env, table, id, options);

  if (table === "products") {
    return translated;
  }

  return translated;
}

async function translateAll(
  env: Env,
  options: { force: boolean; table?: string; limit: number },
) {
  const tables = options.table ? [options.table] : Object.keys(tableConfigs);
  let translated = 0;

  for (const table of tables) {
    const config = tableConfigs[table];
    if (!config) throw new Error(`Unsupported table: ${table}`);

    const url = new URL(`${env.supabaseUrl}/rest/v1/${config.table}`);
    url.searchParams.set("select", "id");
    url.searchParams.set("limit", String(options.limit));

    const response = await serviceFetch(env, url);
    if (!response.ok) throw new Error(`Could not load ${table}`);

    const rows = await response.json();
    if (!Array.isArray(rows)) continue;

    for (const row of rows) {
      if (typeof row?.id === "string") {
        translated += await translateRecord(env, table, row.id, options);
      }
    }
  }

  return translated;
}

async function translateRecord(
  env: Env,
  table: string,
  id: string,
  options: { force: boolean },
) {
  const config = tableConfigs[table];
  if (!config) throw new Error(`Unsupported table: ${table}`);

  const row = await loadRow(env, config, id);
  if (!row) return 0;

  const tasks = buildTasks(row, config.fields, options.force);
  if (tasks.length === 0) return 0;

  const translated = await translateTexts(
    env,
    tasks.map((task) => task.value),
  );
  const patch = buildPatch(tasks, translated);

  if (Object.keys(patch).length === 0) return 0;
  await patchRow(env, config, id, patch);

  return tasks.length;
}

async function loadRow(env: Env, config: TableConfig, id: string) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/${config.table}`);
  url.searchParams.set("id", `eq.${id}`);
  url.searchParams.set("select", config.select);
  url.searchParams.set("limit", "1");

  const response = await serviceFetch(env, url);
  if (!response.ok) throw new Error(`Could not load ${config.table}`);

  const rows = await response.json();
  return Array.isArray(rows) ? rows[0] as Record<string, unknown> : null;
}

function buildTasks(
  row: Record<string, unknown>,
  fields: FieldConfig[],
  force: boolean,
) {
  const tasks: TranslateTask[] = [];

  for (const field of fields) {
    if (!force && hasExistingTranslation(row[field.target], field.kind)) {
      continue;
    }

    if (field.kind === "array") {
      const values = stringArray(row[field.source]);
      values.forEach((value, index) => {
        if (value.trim().length > 0) tasks.push({ field, value, index });
      });
      continue;
    }

    const value = sanitizeText(row[field.source], 12000);
    if (value) tasks.push({ field, value });
  }

  return tasks;
}

function hasExistingTranslation(value: unknown, kind?: "text" | "array") {
  if (kind === "array") return stringArray(value).length > 0;
  return typeof value === "string" && value.trim().length > 0;
}

function buildPatch(tasks: TranslateTask[], translated: string[]) {
  const patch: Record<string, unknown> = {};

  tasks.forEach((task, index) => {
    const value = translated[index]?.trim();
    if (!value) return;

    if (task.field.kind === "array") {
      const current = Array.isArray(patch[task.field.target])
        ? patch[task.field.target] as string[]
        : [];
      if (typeof task.index === "number") current[task.index] = value;
      patch[task.field.target] = current.filter(Boolean);
      return;
    }

    patch[task.field.target] = value;
  });

  return patch;
}

async function translateTexts(env: Env, texts: string[]) {
  const translated: string[] = [];

  for (const chunk of chunkTexts(texts)) {
    const params = new URLSearchParams();
    params.set("target_lang", "EN-US");
    params.set("source_lang", "ES");
    params.set("preserve_formatting", "1");
    for (const text of chunk) params.append("text", text);

    const response = await fetch(env.deeplApiUrl, {
      method: "POST",
      headers: {
        Authorization: `DeepL-Auth-Key ${env.deeplApiKey}`,
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: params,
    });

    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      throw new Error(data?.message ?? "DeepL request failed");
    }

    const translations = Array.isArray(data?.translations)
      ? data.translations
      : [];
    for (const item of translations) {
      translated.push(typeof item?.text === "string" ? item.text : "");
    }
  }

  return translated;
}

function chunkTexts(texts: string[]) {
  const chunks: string[][] = [];
  let current: string[] = [];
  let currentBytes = 0;
  const maxTexts = 40;
  const maxBytes = 96 * 1024;

  for (const text of texts) {
    const bytes = new TextEncoder().encode(text).length;
    if (
      current.length > 0 &&
      (current.length >= maxTexts || currentBytes + bytes > maxBytes)
    ) {
      chunks.push(current);
      current = [];
      currentBytes = 0;
    }

    current.push(text);
    currentBytes += bytes;
  }

  if (current.length > 0) chunks.push(current);
  return chunks;
}

async function patchRow(
  env: Env,
  config: TableConfig,
  id: string,
  patch: Record<string, unknown>,
) {
  const url = new URL(`${env.supabaseUrl}/rest/v1/${config.table}`);
  url.searchParams.set("id", `eq.${id}`);

  const response = await serviceFetch(env, url, {
    method: "PATCH",
    headers: {
      "Content-Type": "application/json",
      Prefer: "return=minimal",
    },
    body: JSON.stringify(patch),
  });

  if (!response.ok) throw new Error(`Could not update ${config.table}`);
}

function serviceFetch(env: Env, url: URL, init: RequestInit = {}) {
  const headers = new Headers(init.headers);
  headers.set("apikey", env.supabaseServiceRoleKey);
  headers.set("Authorization", `Bearer ${env.supabaseServiceRoleKey}`);

  return fetch(url, { ...init, headers });
}

function stringArray(value: unknown) {
  return Array.isArray(value)
    ? value.filter((item): item is string => typeof item === "string")
    : [];
}

function sanitizeIdentifier(value: unknown) {
  if (typeof value !== "string") return "";
  return /^[a-z_]+$/.test(value) ? value : "";
}

function sanitizeText(value: unknown, maxLength: number) {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, maxLength);
}

function integerValue(value: unknown, fallback: number) {
  if (typeof value === "number" && Number.isFinite(value)) {
    return Math.max(1, Math.min(1000, Math.trunc(value)));
  }
  if (typeof value === "string") {
    const parsed = Number.parseInt(value, 10);
    if (Number.isFinite(parsed)) {
      return Math.max(1, Math.min(1000, parsed));
    }
  }
  return fallback;
}

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
