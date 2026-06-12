# Supabase schema snapshots

Esta carpeta guarda capturas de referencia del estado remoto de Supabase.

No son migraciones para aplicar automaticamente contra produccion. Su objetivo es
tener una foto versionada del backend Supabase para auditoria, entrega y
recuperacion.

## Snapshots disponibles

- `20260517_public_storage_schema.sql`: schema de `public` y `storage` sin datos
  de negocio.
- `20260518_operational_snapshot.md`: buckets reales, Realtime, cron, Edge
  Functions, trigger de `auth.users`, RPCs, extensiones y nombres de secrets sin
  valores.

Para la entrega final, la referencia queda dividida en esos dos archivos:
schema SQL reproducible y snapshot operativo documentado.
