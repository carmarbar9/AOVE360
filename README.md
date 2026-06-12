# AOVE360

Aplicación móvil desarrollada en Flutter para la empresa **Martín de Prado AOVE** como proyecto TFG. AOVE360 centraliza la experiencia digital de una almazara: contenido corporativo, tienda, reservas de experiencias, academia oleícola, perfil de cliente, panel de administración y asistente conversacional.

![Flutter](https://img.shields.io/badge/Flutter-3.x-54C5F8?logo=flutter&logoColor=02569B)
![Dart](https://img.shields.io/badge/Dart-3.9-40C4FF?logo=dart&logoColor=0D47A1)
![Supabase](https://img.shields.io/badge/Supabase-Backend-3FCF8E?logo=supabase&logoColor=1F2937)
![Stripe](https://img.shields.io/badge/Stripe-Pagos-7A5CFF?logo=stripe&logoColor=white)
![Resend](https://img.shields.io/badge/Resend-Emails-F5F5F5?logo=resend&logoColor=111111)
![OpenAI](https://img.shields.io/badge/OpenAI-IA-10A37F?logo=openai&logoColor=white)
![DeepL](https://img.shields.io/badge/DeepL-Traduccion-0F2B46?logo=deepl&logoColor=00B4D8)

## Visión

AOVE360 nace para acompañar al usuario antes, durante y después de su relación con la marca. Desde la app puede descubrir la historia de la empresa, comprar AOVE, reservar experiencias, consultar recetas, aprender sobre el proceso de elaboración y revisar su historial de actividad.

El proyecto combina una app móvil Flutter con Supabase como backend operativo, Edge Functions para integraciones externas y una capa de datos organizada en DAO, repositorios, modelos y providers.

## Funcionalidades principales

| Área | Cliente | Administrador |
| --- | --- | --- |
| Inicio | Historia, galería y premios de la marca | Gestión de contenido visible en portada |
| Tienda | Catálogo de productos, configuración de variedades, carrito y checkout | Alta, edición, disponibilidad y eliminación de productos |
| Experiencias | Reserva de visitas/actividades con plazas y fechas | Gestión de experiencias, imágenes, aforo y calendario |
| Academia | Recetas y mapa del proceso de elaboración | Gestión de recetas y contenido formativo |
| Chatbot | Asistente de consulta con respuestas activas y fallback IA | Respuestas administrables desde backend |
| Perfil | Puntos, bonos, compras y reservas realizadas | - |
| Dashboard | - | Pedidos y reservas en tiempo real, y marcado de envíos |

## Stack técnico

- **Flutter + Dart** para la aplicación móvil Android/iOS.
- **Provider** como gestor de estado principal.
- **Supabase Auth** para registro, login, Google OAuth, verificación de email y recuperación de contraseña.
- **Supabase Database + Storage** para catálogo, contenido, pedidos, perfiles, imágenes y datos operativos.
- **Supabase Realtime** en el dashboard de administración.
- **Supabase Edge Functions** para checkout, webhooks, traducción dinámica, limpieza de pedidos y fallback del chatbot.
- **Stripe** para pagos de productos y reservas.
- **Resend** para el envío de emails transaccionales desde funciones backend.
- **OpenAI** para el fallback inteligente del asistente conversacional.
- **DeepL** para la traducción automática de contenido dinámico.
- **Shared Preferences** para preferencias locales, tema, idioma y estados de sesión.
- **Internacionalización ES/EN** mediante `flutter_localizations` y archivos ARB.

## Arquitectura

El código está organizado por capas para separar responsabilidades:

```text
lib/
  config/              Configuración de entorno y constantes de arranque
  data/
    dao/               Acceso directo a Supabase y operaciones remotas
    models/            Entidades y agregados de dominio
    network/           Resultado común BaseResult
    repositories/      Fachada de datos para providers y UI
    services/          Auth, deep links, errores globales y traducción
    shared_preferences/ Persistencia local ligera
  l10n/                Localizaciones generadas y textos ES/EN
  providers/           Estado global de sesión, tema, preferencias y bootstrap
  routes/              Navegación, guardas y rutas de la app
  ui/                  Pantallas, providers de feature y widgets reutilizables
  utils/               Tema, responsive, validadores y utilidades de fecha
```

El flujo general de una pantalla sigue esta cadena:

```text
UI -> Provider -> Repository -> DAO/Service -> Supabase/Edge Function
```

Esta separación facilita probar providers y reglas de negocio con fakes locales sin depender de datos reales de Supabase.

## Estructura del repositorio

```text
.
  android/                 Proyecto Android nativo y firma release
  ios/                     Proyecto iOS nativo
  assets/                  Iconos, fuentes y recursos de academia
  download-site/           Página estática y APK de entrega
  lib/                     Código fuente principal Flutter
  supabase/
    functions/             Edge Functions desplegables
    schema_snapshots/      Capturas documentadas del backend
  test/                    Tests unitarios, providers, widgets e integración aislada
  .env.example             Plantilla de variables públicas para la app
  pubspec.yaml             Dependencias, versión y assets
```

## Requisitos

- Flutter SDK compatible con Dart `^3.9.0`.
- Android Studio o toolchain Android configurado.
- Proyecto Supabase disponible.
- Credenciales públicas de Supabase para la app.
- Deno para validar Edge Functions.

## Configuración local

1. Clonar el repositorio.
2. Instalar dependencias:

```sh
flutter pub get
```

3. Crear el archivo `.env` a partir de `.env.example`:

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
```

> La app solo debe contener claves públicas. Secrets como Stripe, Resend, OpenAI o service role keys pertenecen a Supabase Edge Functions y no deben añadirse al cliente Flutter.

4. Generar localizaciones si fuera necesario:

```sh
flutter gen-l10n
```

5. Ejecutar la app:

```sh
flutter run
```

## Comandos útiles

```sh
# Análisis estático
flutter analyze

# Formato
dart format lib test

# Tests Flutter
flutter test

# Tests por bloque
flutter test test/unit
flutter test test/providers
flutter test test/widgets
flutter test test/integration

# Validación estática de Edge Functions
deno check supabase/functions/*/index.ts

# Build Android release
flutter build apk --release
```

Para compilar en release se necesita `android/key.properties`, creado desde `android/key.properties.example` con los datos del keystore. El archivo real de firma no debe versionarse.

## Backend Supabase

El proyecto incluye Edge Functions para operaciones que no deben vivir en el cliente:

| Función | Responsabilidad |
| --- | --- |
| `create-stripe-product-checkout-session` | Crear sesiones de pago para productos |
| `create-stripe-experience-checkout-session` | Crear sesiones de pago para reservas |
| `stripe-webhook` | Confirmar pagos y sincronizar pedidos/reservas |
| `cleanup-pending-orders` | Limpiar operaciones pendientes |
| `admin-dashboard-orders` | Consultas operativas para administración |
| `chatbot-ai-fallback` | Respuesta IA cuando no hay coincidencia directa |
| `translate-dynamic-content` | Traducción dinámica de contenido |

La carpeta `supabase/schema_snapshots/` contiene una referencia versionada del backend remoto. No son migraciones automáticas: sirven como evidencia de entrega, auditoría técnica y recuperación.

## Internacionalización y preferencias

AOVE360 soporta español e inglés. La aplicación decide idioma y tema según las preferencias del usuario autenticado; para usuarios no autenticados aplica una configuración pública por defecto.

Los textos traducibles viven en:

```text
lib/l10n/app_es.arb
lib/l10n/app_en.arb
```

## Testing

La suite de tests está diseñada para ejecutarse sin credenciales reales ni datos remotos. Los fakes y fixtures locales viven en `test/helpers`.

Cobertura actual por enfoque:

- Modelos y utilidades de dominio.
- Providers de sesión, preferencias, contenido, perfil, tienda y chatbot.
- Widgets de navegación y comportamiento responsive.
- Flujos críticos de integración aislada.

La verificación de pagos reales, correos, Realtime y políticas RLS queda planteada como smoke testing manual o futura suite E2E contra un entorno Supabase de pruebas.

## Entrega Android

El repositorio incluye una página estática de descarga en `download-site/` y un APK de entrega:

```text
download-site/index.html
download-site/AOVE360-v1.0.3.apk
```

La versión definida en `pubspec.yaml` es:

```text
1.0.3+4
```

## Decisiones destacables

- Arquitectura por capas para aislar UI, estado y acceso a datos.
- Uso de `BaseResult` para homogeneizar éxitos y errores sin propagar excepciones a la interfaz.
- Shell autenticado con navegación distinta para cliente y administrador.
- Dashboard con Realtime y debounce para refrescos operativos.
- Deep links para callbacks de autenticación y retorno de pagos.
- Preferencias persistentes para idioma, tema y estados intermedios de autenticación.
- Tests desacoplados del backend real para que la entrega sea reproducible.

## Estado del proyecto

AOVE360 se entrega como una app móvil funcional, conectada a Supabase, con roles diferenciados, pagos integrados, contenido administrable, testing local y documentación del backend operativo.
