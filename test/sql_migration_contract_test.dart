import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Supabase SQL migration defines write-only RLS, ingest RPC, delete RPC, and ML view', () {
    final file = File('supabase/migrations/20261130000000_init_anonymous_telemetry.sql');
    expect(file.existsSync(), isTrue);

    final sql = file.readAsStringSync();
    expect(sql, contains('CREATE TABLE IF NOT EXISTS public.anonymous_events'));
    expect(sql, contains('ENABLE ROW LEVEL SECURITY'));
    expect(sql, contains('REVOKE ALL ON TABLE public.anonymous_events FROM PUBLIC, anon, authenticated'));
    expect(sql, contains('CREATE OR REPLACE FUNCTION public.ingest_anonymous_events(p_events jsonb)'));
    expect(sql, contains('SECURITY DEFINER'));
    expect(sql, contains('ON CONFLICT (client_event_id) DO NOTHING'));
    expect(sql, contains('CREATE OR REPLACE FUNCTION public.delete_cohort_events(p_cohort_id uuid)'));
    expect(sql, contains('CREATE OR REPLACE VIEW public.v_ml_training_episodes'));
    expect(sql, contains('ORDER BY cohort_id, client_seq'));
  });
}
