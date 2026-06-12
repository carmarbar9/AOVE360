# AOVE360 testing

Esta suite parte de cero y no usa datos reales de Supabase. Los tests unitarios,
de providers, widgets e integracion aislada usan fakes/fixtures locales bajo
`test/helpers`.

## Ejecutar todo

```sh
flutter test
```

## Ejecutar por modulo

```sh
flutter test test/unit
flutter test test/providers
flutter test test/widgets
flutter test test/integration
```

## Backend y Edge Functions

Los tests de Flutter no dependen de credenciales ni de datos remotos. Para la
verificacion estatica de Edge Functions, ejecutar aparte:

```sh
deno check supabase/functions/*/index.ts
```

Los flujos reales de Stripe, correos, Realtime y RLS deben mantenerse como smoke
tests manuales o como una futura suite E2E contra un proyecto Supabase de
pruebas, nunca contra datos de produccion.
