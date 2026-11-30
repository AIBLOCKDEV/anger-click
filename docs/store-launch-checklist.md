# Anger Click v2.0 — Guía de Lanzamiento en Google Play, App Store y Dataset IA (Supabase)

Este documento reúne los pasos exactos para desplegar el backend gratuito en **Supabase**, exportar el dataset anónimo para entrenamiento de IA, compilar los binarios firmados de **Android (`.aab`)** e **iOS (`.ipa`)**, y responder los formularios de privacidad de **Apple App Store** y **Google Play**.

---

## 1. Configurar Supabase (Capa Gratuita — \$0/mes)

1. Crea un proyecto gratuito en [supabase.com](https://supabase.com).
2. En **SQL Editor → New Query**, pega y ejecuta completo el archivo:
   - `supabase/migrations/20261130000000_init_anonymous_telemetry.sql`
3. Verifica en **Database → Tables / Functions / Views** que existan:
   - Tabla `public.anonymous_events` con **RLS activado** (sin lectura pública).
   - Funciones RPC `public.ingest_anonymous_events(jsonb)` y `public.delete_cohort_events(uuid)`.
   - Vista `public.v_ml_training_episodes` (visible solo con `service_role` / SQL Editor).
4. Copia desde **Project Settings → API**:
   - `Project URL` → `SUPABASE_URL`
   - `anon public` key → `SUPABASE_ANON_KEY`
   - *(Nunca uses `service_role` en la app móvil.)*

### Exportar Dataset Limpio para Entrenamiento de IA (CSV / Python / PyTorch)
Desde el **SQL Editor** de Supabase o con `psql` usando la cadena de conexión privada:

```sql
SELECT * FROM public.v_ml_training_episodes;
```

O por línea de comandos:
```bash
psql "$SUPABASE_DB_URL" -c "\copy (SELECT * FROM public.v_ml_training_episodes) TO 'anger_click_ml_dataset.csv' WITH CSV HEADER"
```

Columnas clave disponibles para modelado:
- `cohort_id`, `client_seq` (orden cronológico relativo por cohorte sin exponer fechas exactas)
- `occurred_local_hour` (`0..23`), `day_of_week` (`1..7`), `utc_offset_minutes`
- `minutes_since_prev_event`, `minutes_since_prev_episode`
- `intensity` (`1..10`), `trigger_codes` (`work`, `family`, `traffic`, `money`, `health`, `sleep`, `social`, `other`, `custom`), `has_note`
- `rolling_avg_intensity_6`, `followed_by_zen_session`, `next_zen_pattern`, `minutes_until_next_event`

---

## 2. Compilar para Producción (Android e iOS)

Pasa las credenciales públicas de Supabase exclusivamente en tiempo de compilación:

### Android (Google Play App Bundle — `dev.aiblock.angerclick`)
1. Acepta las licencias pendientes del Android SDK una vez:
   ```bash
   flutter doctor --android-licenses
   ```
2. Crea tu keystore de subida (guárdalo fuera del repositorio, nunca en Git):
   ```bash
   keytool -genkey -v -keystore ~/anger-click-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. Copia `android/key.properties.example` a `android/key.properties` (ignorado por `.gitignore`):
   ```properties
   storePassword=TU_PASSWORD
   keyPassword=TU_PASSWORD
   keyAlias=upload
   storeFile=/Users/tu_usuario/anger-click-upload.jks
   ```
4. Compila el `.aab` de producción:
   ```bash
   flutter build appbundle --release \
     --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
   ```

### iOS / iPhone (App Store Connect)
1. Configura tu equipo de firma (*Signing & Capabilities*) en `ios/Runner.xcworkspace` con Xcode.
2. Verifica que `ios/Runner/PrivacyInfo.xcprivacy` siga incluido en **Build Phases → Copy Bundle Resources**.
3. Compila el `.ipa` de distribución:
   ```bash
   flutter build ipa --release \
     --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
   ```
4. Sube el `.ipa` usando **Transporter** o Xcode Organizer a App Store Connect.

---

## 3. Respuestas para App Store (App Privacy) y Google Play (Data Safety)

### Apple App Store — App Privacy
- **¿Recopila datos esta app?** Sí (opcional, solo con *opt-in* explícito).
- **Tipo de dato:** *Usage Data → Product Interaction* (`NSPrivacyCollectedDataTypeProductInteraction`).
- **¿Vinculado a la identidad del usuario?** **No** (no existen cuentas, nombres, correos, IDFA ni notas privadas en la nube; usa un UUID aleatorio rotable por el usuario).
- **¿Se usa para rastreo (*Tracking*)?** **No** (`NSPrivacyTracking = false`).
- **Finalidad:** *Analytics* y *App Functionality*.
- **Eliminación de datos (Guideline 5.1.1):** Disponible dentro de la app en **Ajustes → Eliminar datos anónimos en la nube** y desde **Borrar todos los datos**.

### Google Play — Data Safety
- **¿Recopila o comparte datos?** Recopila datos opcionales de *App interactions* (solo con consentimiento *opt-in*); no comparte datos con terceros ni anunciantes.
- **Cifrado en tránsito:** Sí (HTTPS/TLS hacia Supabase).
- **Solicitud de eliminación:** Disponible directamente dentro de la app mediante la función `delete_cohort_events`.

---

## 4. Plantilla Bilingüe de Política de Privacidad (para publicar en tu web)

### Español
> **Política de Privacidad — Anger Click**  
> Anger Click funciona sin cuentas de usuario. Tus notas privadas, texto de disparadores personalizados y entradas del diario de gratitud se almacenan **exclusivamente en tu dispositivo** y nunca se envían a ningún servidor.  
> De forma **100% opcional (opt-in)**, puedes autorizar el envío de estadísticas estrictamente anónimas (intensidad del 1 al 10, hora del día, día de la semana, categorías genéricas de disparadores, uso de ejercicios Zen e intervalos en minutos) asociadas a un identificador aleatorio anónimo para análisis agregado y entrenamiento futuro de modelos de bienestar emocional.  
> En cualquier momento puedes desactivar esta opción, rotar tu identificador aleatorio o solicitar el borrado inmediato de tus eventos anónimos en la nube desde **Ajustes → Privacidad**.

### English
> **Privacy Policy — Anger Click**  
> Anger Click requires no user account. Your private notes, custom trigger labels, and gratitude journal entries stay **exclusively on your device** and are never transmitted to any server.  
> On a **strictly optional (opt-in)** basis, you may choose to contribute anonymous statistical events (1–10 intensity, hour of day, day of week, generic trigger categories, Zen breathing metrics, and minute intervals) tied only to a random, rotatable cohort ID for aggregate analytics and future emotional-control AI research.  
> You can opt out, rotate your random ID, or delete all cloud events associated with your ID at any time under **Settings → Privacy**.
