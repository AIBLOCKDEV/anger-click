# Anger Click — Documento de Diseño de Producción (Android, iOS y Telemetría Anónima para IA)

**Fecha:** 2026-11-30  
**Estado:** Pendiente de aprobación  
**Alcance:** Proyecto completo (4 hitos secuenciales e independientemente verificables)

---

## 1. Intención y Propósito (`Intent & Why`)

Llevar **Anger Click** desde un prototipo Flutter con errores estructurales y almacenamiento plano en `SharedPreferences` hasta una aplicación móvil de nivel profesional lista para publicar en **Google Play (Android)** y **App Store (iPhone / iOS)**, operando con **costo de infraestructura \$0/mes**.

El sistema persigue un doble objetivo inseparable:
1. **Para la persona usuaria:** ofrecer una herramienta empática, rápida, bilingüe (ES/EN), funcional 100% *offline* y estrictamente privada para registrar episodios de ira, practicar respiración guiada, llevar un diario de gratitud y entender sus detonantes con un coach local inteligente.
2. **Para analítica e IA futura:** construir en **Supabase (PostgreSQL)** un dataset tabular limpio, deduplicado y **estrictamente anónimo** —sin nombres, cuentas, texto libre ni identificadores de dispositivo— que permita análisis exploratorio y entrenamiento futuro de modelos propios de predicción/recomendación sin comprometer jamás la privacidad ni el cumplimiento de las tiendas.

---

## 2. Tamaño y Estructura de Entrega (`Sizing & Milestones`)

Por tamaño, este trabajo es un **proyecto completo** dividido en **4 hitos secuenciales**, cada uno con entregables verificables mediante pruebas automatizadas y análisis estático:

- **Hito 1 — Limpieza del repositorio, plataformas nativas (`android/` + `ios/`) y motor SQLite local:**
  - Limpieza de archivos locales y cachés versionados (`android/.gradle/`, `android/local.properties`, guías temporales de Windows), actualización de `.gitignore` y corrección de `README.md`.
  - Generación y configuración nativa de `ios/` (`com.angerclick.app`, iOS mínimo `13.0`, `ios/Runner/PrivacyInfo.xcprivacy`, iconos) y endurecimiento de `android/` (`com.angerclick.app`, eliminación de firma debug en release o separación clara de keystore, retiro de permisos innecesarios fuera de `INTERNET` justificado por opt-in).
  - Esquema SQLite (`anger_click.db`, v1) con `sqflite`, pruebas unitarias reales en memoria con `sqflite_common_ffi` y migración automática, transaccional e idempotente desde `SharedPreferences('rageData')`.
- **Hito 2 — Telemetría anónima *opt-in*, Outbox *offline* y backend SQL en Supabase:**
  - Servicio de consentimiento explícito (*opt-in* por defecto en `false`), sanitizador estricto anti-PII, cola transaccional *offline* (`telemetry_outbox`) y cliente HTTP ligero hacia RPC de Supabase.
  - Migración SQL PostgreSQL (`supabase/migrations/20261130000000_init_anonymous_telemetry.sql`) con tabla `public.anonymous_events`, RLS de aislamiento total, funciones `SECURITY DEFINER` (`ingest_anonymous_events` *write-only* y `delete_cohort_events` para cumplimiento de borrado) y vista lista para ML (`public.v_ml_training_episodes`).
- **Hito 3 — Estado reactivo, corrección de bugs de raíz, Coach local (\$0) y funcionalidades completas:**
  - Controlador reactivo (`ChangeNotifier`) con inyección de dependencias para pruebas.
  - Eliminación de raíz de todos los bugs detectados: dobles `Navigator.pop`, fugas de `Timer`/`AnimationController`, métricas semanales/mensuales acumulativas infinitas, rachas/XP que penalizaban días de `0` episodios, `GratitudeCard` congelado tras reset y el pseudo-bloqueo `SYSTEM LOCKED!`.
  - Implementación de `LocalPatternCoachService` (\$0) detrás de interfaz `CoachService`, tarjeta de Insights cada 7 episodios, *Zen Mode* clínico (3 patrones + vibración háptica), Ajustes personalizables (meta diaria, triggers personalizados, privacidad/telemetría), Historial completo con filtros, edición y borrado individual, Historial de gratitud y Exportación/Importación local (CSV RFC 4180 + Backup JSON).
- **Hito 4 — Pulido UX, Internacionalización ES/EN, Temas y CI para tiendas:**
  - Localización completa ES/EN (`flutter_localizations` + ARB) respetando idioma del sistema o selector manual, formato unificado de fechas, `SafeArea` y soporte de Tema Claro / Oscuro / Sistema.
  - Checklist de lanzamiento y plantilla de Política de Privacidad para App Store / Google Play (`docs/store-launch-checklist.md`).
  - Workflow de CI en GitHub Actions (`.github/workflows/ci.yml`) ejecutando `flutter analyze` (0 issues) y `flutter test` en cada *push* y *pull request*.

---

## 3. Objetivos, No-Objetivos y Anti-Objetivos (`Goals, Non-Goals, Anti-Goals`)

### Objetivos (`Goals`)
- **Estabilidad total:** 0 crashes por navegación o ciclo de vida, 0 fugas de `Timer` o `AnimationController`, `0` issues (errores, warnings o infos) en `flutter analyze`.
- **Calidad verificable (TDD):** suite de pruebas unitarias y de widgets en verde usando SQLite real en memoria (`sqflite_common_ffi`), sin mocks frágiles que oculten errores SQL o de serialización.
- **Resiliencia 100% *offline*:** todas las funciones de usuario y la cola de telemetría funcionan sin internet; si falla el envío o no existen credenciales de Supabase en tiempo de compilación, la app nunca muestra errores intrusivos ni pierde datos.
- **Migración sin pérdida:** usuarios existentes con datos previos en `SharedPreferences('rageData')` conservan historial, gratitud, metas, rachas, XP y estado de onboarding al actualizar.
- **Dataset SQL limpio para IA:** eventos normalizados, validados en servidor, deduplicados por UUID y listos para exportar a CSV/Python/PyTorch.

### No-Objetivos (`Non-Goals`, fuera de v1.0)
- Cuentas de usuario, registro, login, recuperación de contraseña o perfiles en la nube.
- Sincronización en la nube de notas privadas o diario de gratitud entre múltiples dispositivos (cubierto localmente mediante Backup/Restauración JSON).
- Llamadas a APIs externas de LLM de pago o servidores propios de inferencia.
- Notificaciones *push* remotas, suscripciones/compras *in-app* (IAP), bloqueo biométrico o panel web de administración propio (se usa el panel de Supabase / SQL).

### Anti-Objetivos (`Anti-Goals` — lo que nunca debe ocurrir)
- **Cero fuga de PII o texto libre:** jamás enviar a la nube nombres, correos, notas de episodios (`notes`), textos del diario de gratitud (`gratitude`), texto libre de *triggers* personalizados (cualquier trigger definido por el usuario se mapea estrictamente al código `'custom'`), direcciones IP almacenadas en tablas de eventos ni identificadores publicitarios (IDFA/GAID).
- **Cero telemetría silenciosa:** jamás encolar ni transmitir eventos si `telemetry_opt_in != true`.
- **Cero dependencia bloqueante de red:** jamás bloquear el registro de un episodio ni degradar la UI por ausencia de conectividad o configuración de Supabase.

---

## 4. Restricciones (`Constraints`)

- **SDK:** Flutter `>=3.0.0 <4.0.0` (verificado en entorno actual: Flutter `3.47.7`, Dart `3.13.5`).
- **Costo operativo:** **\$0/mes** en v1.0 (Supabase Free Tier para ingesta anónima + cómputo local en el teléfono para coaching).
- **Identificador unificado:** `com.angerclick.app` en Android (`applicationId` y `namespace`) e iOS (`PRODUCT_BUNDLE_IDENTIFIER`); iOS mínimo `13.0`, Android `minSdk` compatible con Flutter (`>=21`), `compileSdk` / `targetSdk` actualizados conforme al toolchain Flutter.
- **Cumplimiento Apple App Store y Google Play:**
  - Archivo `ios/Runner/PrivacyInfo.xcprivacy` declarando `NSPrivacyTracking = false` y razones de uso de APIs requeridas (`UserDefaults` por `shared_preferences` heredado / preferencias de plataforma y `FileTimestamp` por SQLite/archivos locales).
  - Consentimiento explícito (*opt-in*) en onboarding (o diálogo único no bloqueante para usuarios actualizados desde versión previa) y revocable/eliminable en Ajustes (Apple Guidelines 5.1.1(i)/(v) y 5.1.2(i) y Data Safety de Google Play).
- **Credenciales de Supabase:** inyectadas exclusivamente mediante `--dart-define=SUPABASE_URL=...` y `--dart-define=SUPABASE_ANON_KEY=...` (nunca secretos de `service_role` en el cliente). Si cualquiera está vacía, el cliente de sincronización queda en modo *no-op* seguro (la app funciona localmente sin errores).

---

## 5. Enfoques Considerados (`Approaches`)

| Enfoque | Descripción | Trade-offs | Decisión |
|---|---|---|---|
| **Opción 1: SQLite local + Outbox offline + Supabase (PostgreSQL)** | Base relacional SQLite en el teléfono como fuente única de verdad, cola *outbox* con reintentos hacia RPC *write-only* en Supabase y coaching local en Dart. | Requiere escribir esquema SQL y migración inicial, pero ofrece costo \$0, consultas temporales exactas, integridad transaccional, resiliencia *offline* y dataset tabular listo para IA. | **Elegida** |
| **Opción 2: Almacenamiento local simple + Firebase Cloud Firestore** | Documentos JSON locales y sincronización hacia colección NoSQL en Firestore. | Rápido de iniciar, pero inadecuado para ciencia de datos e IA: extraer datasets tabulares exige exportaciones complejas o activar BigQuery (requiere tarjeta). | Descartada |
| **Opción 3: App Flutter + Backend Serverless propio (Cloudflare Workers + D1)** | API HTTP intermedia en Workers que valida eventos e inserta en D1 SQLite. | Permite lógica de servidor temprana para IA, pero obliga a mantener y desplegar dos repositorios/entornos desde el día uno. | Descartada |

---

## 6. Decisiones del Usuario vs. Decisiones de Ingeniería

### Decisiones del Usuario
- Lanzar la aplicación en **Android** y **iOS (iPhone)**.
- Recopilar una base de datos en la nube con **datos estrictamente anónimos** útiles para análisis de datos y futuro entrenamiento de IA, protegiendo la privacidad de nombres y registros personales.
- Iniciar la capacidad de IA con **costo \$0** en el dispositivo.
- Adoptar la **Opción 1** (SQLite local + cola *offline* + Supabase PostgreSQL).

### Decisiones de Arquitectura (`[Criterio de ingeniería]`)

#### 6.1 Esquema SQLite Local (`anger_click.db`, `version: 1`)
La base local es la única fuente de verdad de la aplicación. No existe tabla ni campo de nombre de usuario, email o teléfono.

```sql
CREATE TABLE episodes (
  id TEXT PRIMARY KEY,
  occurred_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL,          -- YYYY-MM-DD en hora local del evento
  local_hour INTEGER NOT NULL CHECK(local_hour BETWEEN 0 AND 23),
  day_of_week INTEGER NOT NULL CHECK(day_of_week BETWEEN 1 AND 7), -- ISO 1=Lun..7=Dom
  utc_offset_minutes INTEGER NOT NULL,
  intensity INTEGER NOT NULL CHECK(intensity BETWEEN 1 AND 10),
  notes TEXT,
  tags_json TEXT NOT NULL            -- JSON array de tags locales (códigos estándar o texto custom)
);
CREATE INDEX idx_episodes_local_date ON episodes(local_date);
CREATE INDEX idx_episodes_occurred_at ON episodes(occurred_at_utc DESC);

CREATE TABLE gratitude_entries (
  id TEXT PRIMARY KEY,
  local_date TEXT NOT NULL UNIQUE,   -- YYYY-MM-DD
  text TEXT NOT NULL,
  updated_at_utc TEXT NOT NULL
);

CREATE TABLE zen_sessions (
  id TEXT PRIMARY KEY,
  started_at_utc TEXT NOT NULL,
  local_date TEXT NOT NULL,          -- YYYY-MM-DD
  pattern_code TEXT NOT NULL,        -- 'box_4444' | 'calm_446' | 'deep_478'
  duration_seconds INTEGER NOT NULL CHECK(duration_seconds >= 0),
  completed_cycles INTEGER NOT NULL CHECK(completed_cycles >= 0),
  linked_episode_id TEXT
);
CREATE INDEX idx_zen_local_date ON zen_sessions(local_date);

CREATE TABLE telemetry_outbox (
  client_event_id TEXT PRIMARY KEY,  -- UUID v4 para idempotencia en servidor
  event_type TEXT NOT NULL,          -- 'episode' | 'zen_session' | 'delete_cohort'
  payload_json TEXT NOT NULL,
  created_at_utc TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  last_error TEXT
);

CREATE TABLE daily_evaluations (
  local_date TEXT PRIMARY KEY,       -- YYYY-MM-DD (días cerrados ya evaluados)
  goal_used INTEGER NOT NULL CHECK(goal_used >= 1),
  episode_count INTEGER NOT NULL CHECK(episode_count >= 0),
  xp_awarded INTEGER NOT NULL CHECK(xp_awarded >= 0),
  met_goal INTEGER NOT NULL CHECK(met_goal IN (0, 1))
);

CREATE TABLE app_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

**Claves en `app_settings`:**
- `daily_goal`: entero como string, por defecto `'3'` (rango editable en Ajustes: `1..20`).
- `onboarding_complete`: `'true' | 'false'` (default `'false'`).
- `telemetry_opt_in`: `'true' | 'false'` (default `'false'` hasta aceptación explícita).
- `telemetry_prompted`: `'true' | 'false'` (default `'false'`; pasa a `'true'` tras responder el paso de privacidad en onboarding o el diálogo único post-actualización).
- `anonymous_cohort_id`: UUID v4 aleatorio generado al dar *opt-in* (rotable manualmente por el usuario en Ajustes).
- `telemetry_seq`: entero monótono por cohorte (inicia en `0`, se incrementa en `+1` por cada evento encolado y se reinicia a `0` al rotar `anonymous_cohort_id`).
- `last_telemetry_event_utc`: timestamp ISO UTC local-only usado únicamente para calcular `minutes_since_prev_event` (jamás se envía al servidor).
- `xp`: entero (default `'0'`), `legacy_xp_baseline`: entero (default `'0'`), `level`: entero (default `'1'`).
- `current_streak`: entero (default `'0'`), `longest_streak`: entero (default `'0'`), `last_streak_eval_date`: `'YYYY-MM-DD'` o ausente.
- `last_insight_episode_count`: entero (default `'0'`).
- `locale_override`: `'system' | 'es' | 'en'` (default `'system'`).
- `theme_mode`: `'system' | 'light' | 'dark'` (default `'system'`).
- `custom_triggers_json`: JSON array de etiquetas personalizadas locales (default `'[]'`).
- `legacy_migrated`: `'true' | 'false'`.

#### 6.2 Migración Heredada desde `SharedPreferences('rageData')`
- Al inicializar `LocalDatabaseRepository`, si `legacy_migrated != 'true'` y existe la clave `'rageData'` en `SharedPreferences`:
  1. Se parsea de forma defensiva cada sección (`history`, `gratitude`, `goals.daily`, `streaks`, `profile`, `onboardingComplete`).
  2. Las fechas heredadas de `gratitude` (`DD/MM/YYYY`) se normalizan a ISO `YYYY-MM-DD`; los `timestamp` de `history` se convierten a `occurred_at_utc` + `local_date` / `local_hour` / `day_of_week`.
  3. Los tags heredados (`Work`, `Family`, `Traffic`, `Money`, `Other`) se normalizan a códigos canónicos en minúsculas (`work`, `family`, `traffic`, `money`, `other`).
  4. **Preservación de progreso y consentimiento al migrar:**
     - `xp` y `legacy_xp_baseline` se inicializan con el `xp` heredado; `level` se calcula como `max(migrated_level, levelForXp(xp))` para no degradar nunca a usuarios existentes.
     - `current_streak` y `longest_streak` heredados se conservan, y `last_streak_eval_date` se fija a `yesterday` (o `streaks.lastUpdate` normalizado a `YYYY-MM-DD` si no supera `yesterday`) para no duplicar XP por días ya contabilizados.
     - Usuarios con `onboardingComplete == true` conservan `onboarding_complete = 'true'`, `telemetry_opt_in = 'false'` y `telemetry_prompted = 'false'` para mostrarles **una sola vez** el diálogo no bloqueante de consentimiento anónimo al abrir la nueva versión.
  5. Todo se inserta dentro de una única transacción SQLite (`INSERT OR IGNORE`) y al final se escribe `legacy_migrated = 'true'`. La clave `'rageData'` se conserva intacta o se respalda por seguridad ante cierres inesperados.
  6. Si el JSON heredado está corrupto o vacío, la app no falla: marca `legacy_migrated = 'true'` e inicia limpia.

#### 6.3 Estadísticas, Rachas, XP y Enfriamiento Protector
- **Fuente única para métricas:**
  - `episodesToday`: `COUNT(*)` donde `local_date = today`.
  - `episodesThisWeek`: `COUNT(*)` donde `local_date` está entre el lunes de la semana ISO actual y `today` (y gráfica semanal con los 7 días de la semana ISO actual: Lun..Dom).
  - `episodesThisMonth`: `COUNT(*)` donde `local_date LIKE 'YYYY-MM-%'` (y gráfica mensual para los 12 meses del año calendario actual).
  - `episodesThisYear`: `COUNT(*)` donde `local_date LIKE 'YYYY-%'` (y gráfica anual agrupada por `substr(local_date, 1, 4)`).
  - De este modo nunca vuelven a acumularse infinitamente los contadores semanales ni mensuales al cambiar de semana o año, y editar o borrar un episodio en el historial actualiza automáticamente todas las tarjetas y gráficas.
- **Rachas y XP deterministas (con libro diario `daily_evaluations`):**
  - Al iniciar la app o detectar cambio de día local, se evalúan secuencialmente los días calendario cerrados desde `(last_streak_eval_date + 1 día)` hasta `ayer`:
    - Si es un usuario nuevo (`last_streak_eval_date` nulo y sin episodios previos), se inicializa `last_streak_eval_date = ayer` sin otorgar XP retroactivo fantasma.
    - Para cada día cerrado con conteo `c` y meta actual `daily_goal`, se inserta en `daily_evaluations` (`goal_used = daily_goal`):
      - Si `c == 0`: `met_goal = 1`, `xp_awarded = 15`.
      - Si `1 <= c <= goal_used`: `met_goal = 1`, `xp_awarded = 10`.
      - Si `c > goal_used`: `met_goal = 0`, `xp_awarded = 0`.
  - **Cambios de `daily_goal` y edición histórica:**
    - Cambiar `daily_goal` en Ajustes aplica únicamente a hoy y días futuros; las filas cerradas en `daily_evaluations` conservan su `goal_used` y `xp_awarded` originales (sin penalizaciones retroactivas).
    - Si el usuario edita o borra un episodio de un día ya cerrado en `daily_evaluations`, se recalcula únicamente esa fila contra su `goal_used` bloqueado (ajustando `xp` por la diferencia `new_xp - old_xp`), y `current_streak` / `longest_streak` se recalculan determinísticamente desde `daily_evaluations` ordenado por `local_date`.
  - `xp` total = `legacy_xp_baseline + SUM(xp_awarded)`. `level` = `max(existing_level_floor, levelForXp(xp))` con umbral acumulado para alcanzar nivel `L >= 2`: `100 * (L - 1) + 25 * (L - 1) * (L - 2)` (Nivel 2 = 100 XP, Nivel 3 = 250 XP, Nivel 4 = 450 XP, etc.).
- **Enfriamiento Protector (reemplaza el pseudo-bloqueo roto `SYSTEM LOCKED!`):**
  - Cuando `episodesToday >= daily_goal + 4`, la barra de progreso muestra estado de alerta máxima y al pulsar el botón principal se muestra un modal de enfriamiento empático con acceso directo de 1 toque a **Zen Mode** y una acción secundaria explícita (*"Registrar de todos modos"*) para no impedir el registro clínico legítimo ni dejar atrapado al usuario.
  - Cada modal o *bottom sheet* cierra únicamente su propia ruta y comprueba `mounted` antes de usar `BuildContext` tras un `await` o `Future.delayed`.

#### 6.4 Seguridad *Write-Only*, Sanitización Anti-PII y Esquema Supabase (`PostgreSQL`)
- **Principio de privacidad por diseño y cumplimiento de borrado en tiendas (Apple 5.1.1 / Google Play Data Safety):**
  - Solo se genera un evento en `telemetry_outbox` si `telemetry_opt_in == true`.
  - Al desactivar `telemetry_opt_in` en Ajustes se vacía cualquier evento pendiente en `telemetry_outbox` y se ofrece opción explícita **"Eliminar datos anónimos enviados"** (también ejecutada opcionalmente desde **"Reset All Data"**). Dicha acción encola un evento interno `delete_cohort` con el `anonymous_cohort_id` vigente, llama al RPC `delete_cohort_events(p_cohort_id)` (con reintento *offline* si no hay conexión) y rota/limpia el `anonymous_cohort_id` local.
  - En Ajustes el usuario también puede ejecutar **"Rotar ID anónimo"**, lo que reinicia `telemetry_seq = 0` y genera un nuevo UUID v4 para romper la correlación longitudinal entre eventos pasados y futuros.
  - Cualquier etiqueta personalizada creada por el usuario en su teléfono se traduce obligatoriamente a `'custom'` antes de entrar en `telemetry_outbox`; las notas y textos de gratitud **nunca** salen de las tablas locales `episodes` / `gratitude_entries`.
- **Payload exacto de `telemetry_outbox` (`episode` y `zen_session`):**
  - Campos comunes: `client_event_id` (UUID v4), `cohort_id` (`anonymous_cohort_id`), `client_seq` (entero `>= 1` monótono por cohorte, permite orden temporal exacto entre lotes *offline* sin enviar fechas/horas calendario), `event_type` (`'episode'` | `'zen_session'`), `schema_version` (`1`), `occurred_local_hour` (`0..23`), `day_of_week` (`1..7`), `utc_offset_minutes` (`-720..840`), `minutes_since_prev_event` (`int? >= 0`, minutos desde el evento previo del mismo cohorte —episodio o sesión Zen— calculado en el cliente sin exponer timestamps), `app_platform` (`'android' | 'ios' | 'macos'`), `app_version`, `locale_lang` (`'es' | 'en'`), `daily_goal_snapshot`, `streak_snapshot`.
  - Si `event_type == 'episode'`: `intensity` (`1..10`), `trigger_codes` (`List<String>` filtrada por whitelist `{'work','family','traffic','money','health','sleep','social','other','custom'}`), `has_note` (`bool` — nunca el texto), `minutes_since_prev_episode` (`int? >= 0`).
  - Si `event_type == 'zen_session'`: `zen_pattern` (`'box_4444' | 'calm_446' | 'deep_478'`), `zen_duration_seconds` (`int >= 0`), `zen_completed_cycles` (`int >= 0`).
- **Ingesta HTTP, Borrado y Migración PostgreSQL (`supabase/migrations/20261130000000_init_anonymous_telemetry.sql`):**
  - La app usa `package:http` directamente contra `POST ${SUPABASE_URL}/rest/v1/rpc/ingest_anonymous_events` (lotes de hasta 50 eventos ordenados por `client_seq ASC`) y `POST ${SUPABASE_URL}/rest/v1/rpc/delete_cohort_events` con cabeceras `apikey: ${SUPABASE_ANON_KEY}` y `Authorization: Bearer ${SUPABASE_ANON_KEY}`, con *backoff* ante fallo de red (máximo 10 intentos).
  - En PostgreSQL:
    - Tabla `public.anonymous_events` con `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` y `REVOKE ALL ON TABLE public.anonymous_events FROM PUBLIC, anon, authenticated;` — **ninguna política `SELECT/UPDATE/DELETE` para `anon` ni `authenticated`** (nadie desde clientes públicos puede leer ni modificar datos ajenos).
    - Función `public.ingest_anonymous_events(p_events jsonb) RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public` con `GRANT EXECUTE ON FUNCTION public.ingest_anonymous_events(jsonb) TO anon, authenticated;`. Valida tamaño (`1..50`), tipos, `client_seq >= 1`, rangos (`intensity BETWEEN 1 AND 10`, `occurred_local_hour BETWEEN 0 AND 23`, `day_of_week BETWEEN 1 AND 7`, `event_type IN ('episode','zen_session')`), filtra `trigger_codes` contra la whitelist permitida e inserta con `ON CONFLICT (client_event_id) DO NOTHING`.
    - Función `public.delete_cohort_events(p_cohort_id uuid) RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public` con `GRANT EXECUTE ON FUNCTION public.delete_cohort_events(uuid) TO anon, authenticated;`, que borra únicamente las filas con `cohort_id = p_cohort_id` (como `p_cohort_id` es un UUID v4 de 122 bits de entropía, ningún tercero puede adivinar cohortes ajenos) y devuelve el conteo eliminado.
    - **Vista analítica para entrenamiento de IA (`public.v_ml_training_episodes`):** acceso restringido exclusivamente a `service_role` / rol propietario del proyecto (visible desde el SQL Editor o scripts Python privados de análisis). Ordena por `(cohort_id, client_seq ASC)` mediante funciones ventana (`LEAD`, `LAG`) para calcular: tipo y minutos hasta el evento inmediatamente siguiente (`LEAD(event_type)`, `LEAD(minutes_since_prev_event)`), si hubo una sesión Zen antes del próximo episodio, e intensidad promedio móvil reciente.

#### 6.5 Motor de Coaching Local (`LocalPatternCoachService`, Costo \$0) y Flujo Post-Guardado
- Se define una interfaz abstracta `CoachService`:
  - `Future<CoachAdvice> adviseForEpisode(RageEpisode episode, CoachContext context)`
  - `Future<PatternInsight?> buildPeriodicInsight(CoachContext context)`
- En v1.0 se implementa `LocalPatternCoachService` (sin red, sin costo por token, determinista y testeable):
  - Analiza: nivel de intensidad (`1–3` leve, `4–6` moderado, `7–9` alto, `10` crisis), `trigger_codes` del episodio, franja horaria pico de los últimos 30 días, tendencia semanal (subida/bajada frente a los 7 días previos) y uso previo de *Zen Mode*.
  - Devuelve consejo concreto + acción inmediata sugerida (por ejemplo, abrir *Zen Mode* en patrón `deep_478` si la intensidad es `>= 7`, o sugerir pausa preventiva antes de la franja horaria crítica).
- **Puntos exactos de aparición en UI (eliminando el bug de modales duplicados):**
  - **En Historial (`HistorySection`):** cada episodio muestra el botón **`✨` Coach** (destacado cuando `intensity >= 7`) que abre `AiCoachModal` alimentado por `CoachService.adviseForEpisode(...)`.
  - **Tras guardar en `NoteModal`:** el bottom sheet cierra únicamente su propia ruta y devuelve el episodio guardado a `HomeScreen`:
    - Si `intensity == 10`: `HomeScreen` abre **una sola vez** `IntensityTenModal` (conservando la imagen/fallback del gato), añadiendo un botón directo *"Ver consejo del Coach"* (abre `AiCoachModal`) y otro *"Modo Zen"*.
    - Si `intensity >= 7` y `< 10`: `HomeScreen` muestra un `SnackBar` empático con acción rápida *"Ver consejo"* que abre `AiCoachModal` para ese episodio.
  - **Insights periódicos (`buildPeriodicInsight`):** cada 7 episodios nuevos (`totalEpisodes - last_insight_episode_count >= 7`) se muestra en `HomeScreen` una tarjeta descartable de **Insights** con el detonante principal, la hora pico de riesgo y la comparación semanal.

#### 6.6 Zen Mode, Historial, Ajustes y Portabilidad Local
- **Zen Mode:** 3 protocolos seleccionables (`Box Breathing 4-4-4-4`, `Calm 4-4-6`, `4-7-8`), temporizador de ciclo único con un `Ticker`/`Timer` limpio cancelable en `dispose()` (sin timers encadenados huérfanos), feedback háptico opcional (`HapticFeedback.lightImpact` / `mediumImpact` en transiciones) y registro automático en `zen_sessions` (y cola anónima si hay opt-in) al completar al menos 1 ciclo o cerrar tras >= 10s.
- **Historial y Gratitud completos:**
  - La pantalla principal mantiene el resumen reciente, con acceso a vista completa paginada/filtrable por intensidad y *trigger*, permitiendo **editar nota/intensidad/tags o eliminar** cualquier episodio individual con confirmación.
  - El diario de gratitud permite editar la entrada de hoy y consultar entradas de días anteriores.
- **Exportación e Importación local (reemplaza el TODO de descarga):**
  - **Exportar CSV (RFC 4180):** genera archivo `.csv` con `episodes` (escapando comillas, comas y saltos de línea) y lo comparte mediante `share_plus` / guarda con `file_selector`.
  - **Backup / Restaurar JSON completo:** exporta todas las tablas locales (`episodes`, `gratitude_entries`, `zen_sessions`, `daily_evaluations` y preferencias de usuario no vinculadas a telemetría) en un JSON versionado (`format_version: 1`).
  - **Semántica de restauración JSON (Reemplazo Transaccional Seguro):** valida estructura y tipos completamente en memoria antes de tocar SQLite; tras confirmación explícita del usuario (*"Reemplazar datos actuales"*), vacía y repuebla en una sola transacción atómica `episodes`, `gratitude_entries`, `zen_sessions`, `daily_evaluations` y preferencias restauradas. **Los registros importados jamás entran en `telemetry_outbox`**, y se preservan `telemetry_opt_in`, `telemetry_prompted` y `anonymous_cohort_id` propios del dispositivo.

#### 6.7 Dependencias, Internacionalización y CI
- **Dependencias nuevas acotadas en `pubspec.yaml`:**
  - Runtime: `sqflite`, `path`, `path_provider`, `share_plus`, `file_selector`, `flutter_localizations` (`sdk: flutter`). Se conserva `http` (ahora usado realmente por el sincronizador de Supabase), `fl_chart`, `intl`, `shared_preferences` (solo para leer y migrar datos heredados), `cupertino_icons`.
  - Dev: `sqflite_common_ffi` para tests unitarios reales de SQLite en Linux/macOS/CI.
  - Generador UUID v4 (`Random.secure()`) y serializador/parser CSV RFC 4180 escritos en Dart puro dentro de `lib/utils/` para evitar bloat de dependencias.
- **Localización y Temas:** `AppLocalizations` (ES/EN) vía `flutter gen-l10n` (`arb` en `lib/l10n/`), `SafeArea`, tema claro/oscuro accesible con contraste verificado y reemplazo de `.withOpacity()` por `.withValues(alpha: ...)`.
- **CI (`.github/workflows/ci.yml`):** en cada push/PR ejecuta `flutter pub get`, `flutter gen-l10n`, `flutter analyze --fatal-infos` y `flutter test`.

#### 6.8 Lo que Queda al Implementador (`Left to the Builder`)
- Desglose interno de sub-widgets de presentación, nombres de clases privadas de UI, espaciados y micro-animaciones dentro de la paleta base (`#F43F5E` / `#6366F1` y variantes Dark Mode).
- Redacción final empática de los textos localizados ES/EN y mensajes del `LocalPatternCoachService` manteniendo el contrato de datos y señales descritas arriba.
- Contenido exacto de la guía paso a paso en `docs/store-launch-checklist.md` (generación de keystore Android, firma Apple Developer y respuestas de formularios *App Privacy* / *Data Safety*).
