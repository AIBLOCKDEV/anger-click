# Anger Click

Aplicación Flutter multiplataforma (**Android**, **iOS** y **macOS**) para registrar episodios de ira, regular el sistema nervioso con respiración guiada y entender detonantes emocionales con un enfoque de **privacidad primero** y costo de servidor **\$0/mes**.

## Características principales

- **Registro rápido y privado (`NoteModal`):** Intensidad 1–10, notas personales (solo en el teléfono) y detonantes predefinidos o propios.
- **Base de datos local SQLite (`sqflite`):** Fuente única de verdad con migración automática e idempotente desde `SharedPreferences`, conteos exactos por semana ISO/mes/año y libro diario de XP y rachas que premia días con `0` episodios.
- **Telemetría anónima *opt-in* para analítica e IA (`Supabase PostgreSQL`):**
  - Desactivada por defecto; consentimiento explícito en onboarding o diálogo único de actualización.
  - Cola *offline* (`telemetry_outbox`) con secuencia relativa por cohorte (`client_seq`) sin exponer fechas calendario ni PII.
  - Cero texto libre: notas y gratitud jamás salen del dispositivo y todo detonante propio se envía como `'custom'`.
  - Base *write-only* con RLS y RPCs `ingest_anonymous_events` + `delete_cohort_events`, más vista SQL `public.v_ml_training_episodes` lista para exportar a CSV/Python.
- **Coach en el dispositivo (`LocalPatternCoachService`, \$0):** Analiza intensidad, franja horaria pico y detonantes recurrentes, además de generar un resumen cada 7 episodios nuevos.
- **Modo Zen guiado (`ZenModal`):** Protocolos `4-4-4-4`, `4-4-6` y `4-7-8` con feedback háptico.
- **Portabilidad y UX:** Exportación CSV (RFC 4180), respaldo/restauración JSON transaccional, historial completo filtrable y editable, diario de gratitud, modo oscuro e internacionalización **ES/EN**.

## Requisitos y ejecución local

```bash
flutter pub get
flutter gen-l10n
flutter analyze --fatal-infos
flutter test
flutter run
```

Para activar la sincronización anónima con tu proyecto Supabase:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
```

Consulta [docs/store-launch-checklist.md](docs/store-launch-checklist.md) para el despliegue en Google Play, App Store y exportación del dataset ML.
