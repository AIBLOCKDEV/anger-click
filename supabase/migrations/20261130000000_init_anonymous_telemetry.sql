-- Anger Click v2.0 — Anonymous AI & Analytics Telemetry Schema (Write-Only Ingestion)
-- Strictly zero PII: no names, emails, free-text notes, gratitude text, or custom trigger labels.

CREATE TABLE IF NOT EXISTS public.anonymous_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  client_event_id UUID NOT NULL UNIQUE,
  cohort_id UUID NOT NULL,
  client_seq INTEGER NOT NULL CHECK (client_seq >= 1),
  event_type TEXT NOT NULL CHECK (event_type IN ('episode', 'zen_session')),
  schema_version SMALLINT NOT NULL DEFAULT 1 CHECK (schema_version >= 1),
  occurred_local_hour SMALLINT NOT NULL CHECK (occurred_local_hour BETWEEN 0 AND 23),
  day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
  utc_offset_minutes SMALLINT NOT NULL CHECK (utc_offset_minutes BETWEEN -720 AND 840),
  minutes_since_prev_event INTEGER CHECK (minutes_since_prev_event IS NULL OR minutes_since_prev_event >= 0),
  minutes_since_prev_episode INTEGER CHECK (minutes_since_prev_episode IS NULL OR minutes_since_prev_episode >= 0),
  intensity SMALLINT CHECK (intensity IS NULL OR intensity BETWEEN 1 AND 10),
  trigger_codes TEXT[] NOT NULL DEFAULT '{}' CHECK (
    trigger_codes <@ ARRAY['work','family','traffic','money','health','sleep','social','other','custom']::TEXT[]
  ),
  has_note BOOLEAN,
  zen_pattern TEXT CHECK (zen_pattern IS NULL OR zen_pattern IN ('box_4444', 'calm_446', 'deep_478')),
  zen_duration_seconds INTEGER CHECK (zen_duration_seconds IS NULL OR zen_duration_seconds >= 0),
  zen_completed_cycles INTEGER CHECK (zen_completed_cycles IS NULL OR zen_completed_cycles >= 0),
  daily_goal_snapshot SMALLINT CHECK (daily_goal_snapshot IS NULL OR daily_goal_snapshot BETWEEN 1 AND 20),
  streak_snapshot INTEGER CHECK (streak_snapshot IS NULL OR streak_snapshot >= 0),
  app_platform TEXT NOT NULL CHECK (app_platform IN ('android', 'ios', 'macos', 'web', 'other')),
  app_version TEXT NOT NULL,
  locale_lang TEXT NOT NULL CHECK (locale_lang IN ('en', 'es', 'other')),
  received_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  CONSTRAINT uq_cohort_client_seq UNIQUE (cohort_id, client_seq)
);

CREATE INDEX IF NOT EXISTS idx_anonymous_events_cohort_seq
  ON public.anonymous_events (cohort_id, client_seq ASC);

CREATE INDEX IF NOT EXISTS idx_anonymous_events_type_hour
  ON public.anonymous_events (event_type, occurred_local_hour);

-- Strict Row-Level Security: NO public or authenticated direct reads/writes/deletes.
ALTER TABLE public.anonymous_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.anonymous_events FROM PUBLIC, anon, authenticated;

-- Write-only batch ingestion RPC (1..50 validated events per call, idempotent by client_event_id)
CREATE OR REPLACE FUNCTION public.ingest_anonymous_events(p_events jsonb)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_item jsonb;
  v_inserted INTEGER := 0;
  v_row_count INTEGER := 0;
  v_event_type TEXT;
  v_triggers TEXT[];
  v_intensity SMALLINT;
  v_zen_pattern TEXT;
  v_locale TEXT;
  v_platform TEXT;
BEGIN
  IF jsonb_typeof(p_events) <> 'array' THEN
    RAISE EXCEPTION 'p_events must be a JSON array';
  END IF;

  IF jsonb_array_length(p_events) < 1 OR jsonb_array_length(p_events) > 50 THEN
    RAISE EXCEPTION 'p_events batch size must be between 1 and 50';
  END IF;

  FOR v_item IN SELECT jsonb_array_elements(p_events)
  LOOP
    v_event_type := v_item->>'event_type';
    IF v_event_type NOT IN ('episode', 'zen_session') THEN
      RAISE EXCEPTION 'Invalid event_type: %', v_event_type;
    END IF;

    v_platform := COALESCE(v_item->>'app_platform', 'other');
    IF v_platform NOT IN ('android', 'ios', 'macos', 'web', 'other') THEN
      v_platform := 'other';
    END IF;

    v_locale := COALESCE(v_item->>'locale_lang', 'other');
    IF v_locale NOT IN ('en', 'es', 'other') THEN
      v_locale := 'other';
    END IF;

    -- Whitelist trigger codes strictly on server to prevent free-text leakage
    SELECT COALESCE(array_agg(t), '{}')
    INTO v_triggers
    FROM jsonb_array_elements_text(COALESCE(v_item->'trigger_codes', '[]'::jsonb)) AS t
    WHERE t IN ('work', 'family', 'traffic', 'money', 'health', 'sleep', 'social', 'other', 'custom');

    v_intensity := CASE
      WHEN v_event_type = 'episode' THEN (v_item->>'intensity')::SMALLINT
      ELSE NULL
    END;

    v_zen_pattern := CASE
      WHEN v_event_type = 'zen_session' THEN v_item->>'zen_pattern'
      ELSE NULL
    END;

    INSERT INTO public.anonymous_events (
      client_event_id,
      cohort_id,
      client_seq,
      event_type,
      schema_version,
      occurred_local_hour,
      day_of_week,
      utc_offset_minutes,
      minutes_since_prev_event,
      minutes_since_prev_episode,
      intensity,
      trigger_codes,
      has_note,
      zen_pattern,
      zen_duration_seconds,
      zen_completed_cycles,
      daily_goal_snapshot,
      streak_snapshot,
      app_platform,
      app_version,
      locale_lang
    )
    VALUES (
      (v_item->>'client_event_id')::UUID,
      (v_item->>'cohort_id')::UUID,
      (v_item->>'client_seq')::INTEGER,
      v_event_type,
      COALESCE((v_item->>'schema_version')::SMALLINT, 1),
      (v_item->>'occurred_local_hour')::SMALLINT,
      (v_item->>'day_of_week')::SMALLINT,
      (v_item->>'utc_offset_minutes')::SMALLINT,
      (v_item->>'minutes_since_prev_event')::INTEGER,
      (v_item->>'minutes_since_prev_episode')::INTEGER,
      v_intensity,
      v_triggers,
      (v_item->>'has_note')::BOOLEAN,
      v_zen_pattern,
      (v_item->>'zen_duration_seconds')::INTEGER,
      (v_item->>'zen_completed_cycles')::INTEGER,
      (v_item->>'daily_goal_snapshot')::SMALLINT,
      (v_item->>'streak_snapshot')::INTEGER,
      v_platform,
      LEFT(COALESCE(v_item->>'app_version', '2.0.0'), 32),
      v_locale
    )
    ON CONFLICT (client_event_id) DO NOTHING;

    GET DIAGNOSTICS v_row_count = ROW_COUNT;
    v_inserted := v_inserted + v_row_count;
  END LOOP;

  RETURN v_inserted;
END;
$$;

REVOKE ALL ON FUNCTION public.ingest_anonymous_events(jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.ingest_anonymous_events(jsonb) TO anon, authenticated, service_role;

-- Privacy deletion RPC: allows a device to delete only rows matching its own 122-bit random cohort UUID
CREATE OR REPLACE FUNCTION public.delete_cohort_events(p_cohort_id uuid)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_deleted INTEGER := 0;
BEGIN
  IF p_cohort_id IS NULL THEN
    RETURN 0;
  END IF;

  DELETE FROM public.anonymous_events
  WHERE cohort_id = p_cohort_id;

  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  RETURN v_deleted;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_cohort_events(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_cohort_events(uuid) TO anon, authenticated, service_role;

-- ML-ready feature view (restricted to service_role / project owner, never exposed to anon)
CREATE OR REPLACE VIEW public.v_ml_training_episodes AS
WITH ordered_events AS (
  SELECT
    id,
    cohort_id,
    client_seq,
    event_type,
    occurred_local_hour,
    day_of_week,
    utc_offset_minutes,
    minutes_since_prev_event,
    minutes_since_prev_episode,
    intensity,
    trigger_codes,
    has_note,
    zen_pattern,
    zen_duration_seconds,
    zen_completed_cycles,
    daily_goal_snapshot,
    streak_snapshot,
    app_platform,
    locale_lang,
    received_at,
    LEAD(event_type) OVER (PARTITION BY cohort_id ORDER BY client_seq ASC) AS next_event_type,
    LEAD(minutes_since_prev_event) OVER (PARTITION BY cohort_id ORDER BY client_seq ASC) AS minutes_until_next_event,
    LEAD(zen_pattern) OVER (PARTITION BY cohort_id ORDER BY client_seq ASC) AS next_zen_pattern,
    AVG(intensity) OVER (
      PARTITION BY cohort_id
      ORDER BY client_seq ASC
      ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
    ) AS rolling_avg_intensity_6
  FROM public.anonymous_events
)
SELECT
  cohort_id,
  client_seq,
  occurred_local_hour,
  day_of_week,
  utc_offset_minutes,
  minutes_since_prev_event,
  minutes_since_prev_episode,
  intensity,
  trigger_codes,
  COALESCE(has_note, FALSE) AS has_note,
  daily_goal_snapshot,
  streak_snapshot,
  app_platform,
  locale_lang,
  ROUND(rolling_avg_intensity_6, 2) AS rolling_avg_intensity_6,
  (next_event_type = 'zen_session') AS followed_by_zen_session,
  next_zen_pattern,
  minutes_until_next_event,
  received_at
FROM ordered_events
WHERE event_type = 'episode'
ORDER BY cohort_id, client_seq ASC;

REVOKE ALL ON TABLE public.v_ml_training_episodes FROM PUBLIC, anon, authenticated;
GRANT SELECT ON TABLE public.v_ml_training_episodes TO service_role;
