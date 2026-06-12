# Supabase operational snapshot - 2026-05-18

Este documento complementa `20260517_public_storage_schema.sql`.

El dump SQL contiene schema de `public` y `storage` sin datos de negocio. Este
snapshot operativo recoge las piezas gestionadas por Supabase que no quedan
representadas de forma completa o segura en un dump de schema: buckets creados,
Realtime, cron, Edge Functions, triggers sobre `auth.users` y nombres de
secrets necesarios. No debe contener passwords, service-role keys, Stripe keys,
tokens de cron ni datos personales.

## Estado base

- Proyecto Supabase: `szcnxlfwdlvsrnjglbrj`.
- Dump SQL asociado: `20260517_public_storage_schema.sql`.
- Datos de tablas de negocio: no incluidos.
- Objetos de Storage (`storage.objects`): no incluidos.
- Secrets: solo nombres, nunca valores.

## Buckets esperados

Resultado confirmado el 2026-05-18:

| id | public | file_size_limit | allowed_mime_types | created_at |
| --- | --- | --- | --- | --- |
| `award-media` | true | null | null | 2026-05-01 22:51:39.260734+00 |
| `chatbot-documents` | true | null | null | 2026-05-05 18:23:45.671361+00 |
| `experience-media` | true | null | `image/jpeg`, `image/png`, `image/webp` | 2026-05-14 16:32:53.517567+00 |
| `product-media` | true | null | null | 2026-05-10 17:17:29.416909+00 |
| `public-assets` | true | null | null | 2026-04-23 01:17:33.92647+00 |
| `recipe-media` | true | null | null | 2026-05-03 22:56:48.732608+00 |
| `story-media` | true | null | null | 2026-04-29 17:50:34.027371+00 |

Los buckets usados por la app estan presentes. Tambien existe `public-assets`,
que queda documentado como bucket operativo adicional aunque ahora mismo no
aparece como dependencia directa del codigo revisado.

Todos son publicos. Las policies de `storage.objects` quedan en el dump SQL y
se resumen mas abajo, pero las filas reales de `storage.buckets` se documentan
aqui porque son datos operativos.

## Edge Functions versionadas

Carpetas locales presentes en `supabase/functions`:

- `admin-dashboard-orders`
- `chatbot-ai-fallback`
- `cleanup-pending-orders`
- `create-stripe-experience-checkout-session`
- `create-stripe-product-checkout-session`
- `stripe-webhook`
- `translate-dynamic-content`

Funciones remotas confirmadas con Supabase CLI el 2026-05-18:

| function | status | version | updated_at UTC |
| --- | --- | --- | --- |
| `chatbot-ai-fallback` | ACTIVE | 27 | 2026-05-17 01:09:19 |
| `create-stripe-product-checkout-session` | ACTIVE | 25 | 2026-05-17 01:09:19 |
| `stripe-webhook` | ACTIVE | 36 | 2026-05-17 01:09:19 |
| `cleanup-pending-orders` | ACTIVE | 14 | 2026-05-17 01:09:19 |
| `admin-dashboard-orders` | ACTIVE | 12 | 2026-05-17 01:09:19 |
| `create-stripe-experience-checkout-session` | ACTIVE | 11 | 2026-05-17 01:58:32 |
| `translate-dynamic-content` | ACTIVE | 7 | 2026-05-17 01:09:19 |

Config local confirmada en `supabase/config.toml` con `verify_jwt = false`:

- `stripe-webhook`
- `cleanup-pending-orders`
- `admin-dashboard-orders`

El resto de funciones usan la configuracion por defecto salvo que el Dashboard
remoto indique lo contrario.

## Secrets confirmados por nombre

Confirmados con Supabase CLI el 2026-05-18. No guardar valores reales.

- `ADMIN_ORDER_EMAIL`
- `DEEPL_API_KEY`
- `DEEPL_API_URL`
- `OPENAI_API_KEY`
- `OPENAI_CHATBOT_MODEL`
- `ORDER_EMAIL_FROM`
- `ORDER_EMAIL_INTERNAL_SECRET`
- `PENDING_ORDER_CLEANUP_SECRET`
- `PENDING_ORDER_TTL_HOURS`
- `RESEND_API_KEY`
- `STRIPE_CANCEL_URL`
- `STRIPE_CHECKOUT_EXPIRES_IN_MINUTES`
- `STRIPE_SECRET_KEY`
- `STRIPE_SUCCESS_URL`
- `STRIPE_WEBHOOK_SIGNING_SECRET`
- `SUPABASE_ANON_KEY`
- `SUPABASE_DB_URL`
- `SUPABASE_JWKS`
- `SUPABASE_PUBLISHABLE_KEYS`
- `SUPABASE_SECRET_KEYS`
- `SUPABASE_SERVICE_ROLE_KEY`
- `SUPABASE_URL`
- `TRANSLATE_CONTENT_SECRET`

## Cron operativo

Cron confirmado el 2026-05-18:

- `jobid`: 1.
- `jobname`: `cleanup-pending-orders`.
- `schedule`: `*/30 * * * *`.
- `active`: true.
- Funcion llamada:
  `https://szcnxlfwdlvsrnjglbrj.supabase.co/functions/v1/cleanup-pending-orders`
- Validacion: header `x-cleanup-secret`, cuyo valor debe coincidir con
  `PENDING_ORDER_CLEANUP_SECRET`.
- El valor real del header no debe guardarse en este repo.

Comando confirmado con secreto redacted:

```sql
select
  net.http_post(
    url := 'https://szcnxlfwdlvsrnjglbrj.supabase.co/functions/v1/cleanup-pending-orders',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cleanup-secret', '<REDACTED>'
    ),
    body := '{}'::jsonb
  );
```

## Realtime esperado

Publication `supabase_realtime` confirmada el 2026-05-18:

- `awards`
- `chatbot_knowledge`
- `chatbot_responses`
- `experience_cart_items`
- `experience_date_availability`
- `experience_dates`
- `experience_media`
- `experience_reservations`
- `experiences`
- `order_item_options`
- `order_items`
- `orders`
- `product_cart_item_options`
- `product_cart_items`
- `product_varieties`
- `products`
- `profiles`
- `recipes`
- `story`
- `story_media`
- `user_discount_bonuses`
- `user_points`
- `user_settings`

Las tablas necesarias para los providers actuales estan incluidas. La
publication contiene ademas tablas de soporte (`profiles`, `user_points`,
`user_settings`, `chatbot_*`, `order_*`) que no bloquean la entrega.

## Policies confirmadas

Inventario confirmado el 2026-05-18 mediante `pg_policies`.

Resumen:

- `public.awards`: lectura publica; escritura/borrado admin mediante
  comprobacion de `profiles.role = 'admin'`.
- `public.chatbot_knowledge`: lectura anon/auth solo si `is_active = true`.
- `public.chatbot_responses`: lectura auth solo si `is_active = true`.
- `public.experience_cart_items`: gestion propia por `user_id = auth.uid()`.
- `public.experience_date_availability`: lectura publica.
- `public.experience_dates`: lectura autenticada; gestion admin.
- `public.experience_media`: lectura publica; gestion admin.
- `public.experience_reservations`: lectura propia por cliente; lectura/update
  admin. No hay policy de insercion directa para clientes; las reservas las
  crean funciones con service role.
- `public.experiences`: lectura autenticada; gestion admin.
- `public.order_item_options`: creacion/lectura ligada a pedidos propios o
  admin. La creacion exige que el pedido asociado siga en `pending_payment`.
- `public.order_items`: creacion ligada a pedidos propios en `pending_payment`;
  lectura usuario/admin.
- `public.orders`: insercion propia solo en `pending_payment`, sin
  `stripe_session_id` ni `completed_at`; lectura usuario/admin.
- `public.product_cart_item_options`: gestion propia via `product_cart_items`.
- `public.product_cart_items`: gestion propia por `user_id = auth.uid()`.
- `public.product_varieties`: lectura publica; gestion admin.
- `public.products`: lectura publica; escritura/borrado admin.
- `public.profiles`: insercion propia como `cliente`; lectura/update propio.
- `public.recipes`: lectura publica; escritura/borrado admin.
- `public.story`: lectura publica; escritura admin.
- `public.story_media`: lectura autenticada; escritura/borrado admin.
- `public.user_discount_bonuses`: lectura propia.
- `public.user_points`: lectura propia.
- `public.user_settings`: insercion/lectura/update propio.
- `storage.objects`: lectura publica para `award-media`, `chatbot-documents`,
  `experience-media`, `product-media`, `recipe-media` y `story-media`.
- `storage.objects`: subida/update/delete admin para media de productos,
  experiencias, recetas, premios e historia.
- Varias policies admin figuran con role `{public}`, pero la condicion interna
  exige `auth.uid()` con perfil `admin`.


## Trigger de Auth

Confirmado el 2026-05-18:

- `auth.users.on_auth_user_created`: `AFTER INSERT`, ejecuta
  `handle_confirmed_user_profile()`.
- `auth.users.on_auth_user_confirmed`: `AFTER UPDATE`, ejecuta
  `handle_confirmed_user_profile()`.

Esto confirma que la app puede apoyarse en la creacion automatica de
`public.profiles` para alta normal y confirmacion posterior.

Triggers adicionales confirmados:

- `public.chatbot_knowledge.set_chatbot_knowledge_updated_at`: `BEFORE UPDATE`,
  ejecuta `set_chatbot_knowledge_updated_at()`.
- `public.chatbot_responses.set_chatbot_responses_updated_at`: `BEFORE UPDATE`,
  ejecuta `set_updated_at()`.
- `public.experience_cart_items.set_experience_cart_items_updated_at`:
  `BEFORE UPDATE`, ejecuta `set_updated_at()`.
- `public.experience_reservations.experience_reservations_sync_availability`:
  `AFTER INSERT`, `AFTER UPDATE` y `AFTER DELETE`, ejecuta
  `sync_experience_date_availability()`.
- `public.product_cart_items.set_product_cart_items_updated_at`:
  `BEFORE UPDATE`, ejecuta `set_updated_at()`.
- `public.profiles.on_profile_created_create_points`: `AFTER INSERT`, ejecuta
  `handle_new_profile_points()`.
- `public.profiles.protect_role`: `BEFORE UPDATE`, ejecuta
  `prevent_role_update()`.
- `storage.buckets.enforce_bucket_name_length_trigger`: `BEFORE INSERT` y
  `BEFORE UPDATE`, ejecuta `storage.enforce_bucket_name_length()`.
- `storage.buckets.protect_buckets_delete`: `BEFORE DELETE`, ejecuta
  `storage.protect_delete()`.
- `storage.objects.protect_objects_delete`: `BEFORE DELETE`, ejecuta
  `storage.protect_delete()`.
- `storage.objects.update_objects_updated_at`: `BEFORE UPDATE`, ejecuta
  `storage.update_updated_at_column()`.

## SQL functions/RPC confirmadas

Inventario confirmado el 2026-05-18.

Funciones de negocio en `public`:

| schema | function | arguments | language | security_definer |
| --- | --- | --- | --- | --- |
| public | `add_user_points_and_generate_bonuses` | `target_user_id uuid, points_to_add integer` | plpgsql | true |
| public | `handle_confirmed_user_profile` | | plpgsql | true |
| public | `handle_new_profile_points` | | plpgsql | true |
| public | `prevent_role_update` | | plpgsql | false |
| public | `set_chatbot_knowledge_updated_at` | | plpgsql | false |
| public | `set_updated_at` | | plpgsql | false |
| public | `sync_experience_date_availability` | | plpgsql | true |

Funciones gestionadas por Storage en `storage`:

- `allow_any_operation(expected_operations text[])`
- `allow_only_operation(expected_operation text)`
- `can_insert_object(bucketid text, name text, owner uuid, metadata jsonb)`
- `enforce_bucket_name_length()`
- `extension(name text)`
- `filename(name text)`
- `foldername(name text)`
- `get_common_prefix(p_key text, p_prefix text, p_delimiter text)`
- `get_size_by_bucket()`
- `list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer, next_key_token text, next_upload_token text)`
- `list_objects_with_delimiter(_bucket_id text, prefix_param text, delimiter_param text, max_keys integer, start_after text, next_token text, sort_order text)`
- `operation()`
- `protect_delete()`
- `search(prefix text, bucketname text, limits integer, levels integer, offsets integer, search text, sortcolumn text, sortorder text)`
- `search_by_timestamp(p_prefix text, p_bucket_id text, p_limit integer, p_level integer, p_start_after text, p_sort_order text, p_sort_column text, p_sort_column_after text)`
- `search_v2(prefix text, bucket_name text, limits integer, levels integer, start_after text, sort_order text, sort_column text, sort_column_after text)`
- `update_updated_at_column()`

## Extensions confirmadas

Inventario confirmado el 2026-05-18:

| extension | version | schema |
| --- | --- | --- |
| `pg_cron` | 1.6.4 | `pg_catalog` |
| `pg_net` | 0.19.5 | `extensions` |
| `pg_stat_statements` | 1.11 | `extensions` |
| `pgcrypto` | 1.3 | `extensions` |
| `plpgsql` | 1.0 | `pg_catalog` |
| `supabase_vault` | 0.3.1 | `vault` |
| `uuid-ossp` | 1.1 | `extensions` |

## Conteo de objetos por bucket

Conteo confirmado el 2026-05-18. No incluye nombres ni rutas de archivos:

| bucket | object_count |
| --- | --- |
| `award-media` | 80 |
| `chatbot-documents` | 6 |
| `experience-media` | 6 |
| `product-media` | 42 |
| `public-assets` | 4 |
| `recipe-media` | 12 |
| `story-media` | 7 |

## Estado final

Snapshot operativo completo a fecha 2026-05-18.
