-- Run only against a disposable PostgreSQL database.
-- Creates minimal synthetic tables, applies the guard migration and rolls back.
\set ON_ERROR_STOP on
BEGIN;

DO $roles$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN CREATE ROLE anon NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN CREATE ROLE service_role NOLOGIN; END IF;
END
$roles$;

CREATE SCHEMA IF NOT EXISTS private;
CREATE TABLE public.requests (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, description text);
CREATE TABLE public.reports (id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, reason text);

\ir ../supabase/migrations/20261020120000_reject_sensitive_text.sql

DO $tests$
DECLARE
  v_text text;
  v_table text;
  v_count integer := 0;
BEGIN
  INSERT INTO public.requests(description) VALUES
    ('Preciso de ajuda para transporte até o trabalho.'),
    ('Meta de R$ 1.200,00 para transporte'),
    ('Preciso até 20/10/2026'),
    ('Protocolo interno 202610201200'),
    ('Referência local 912345678');
  INSERT INTO public.reports(reason) VALUES
    ('Relato de teste sem dados pessoais.'),
    ('O valor era R$ 1.200,00 em 20/10/2026');

  FOREACH v_table IN ARRAY ARRAY['requests', 'reports'] LOOP
    FOREACH v_text IN ARRAY ARRAY[
      'Contato teste@example.invalid',
      'Documento 123.456.789-00',
      'CEP 12345-678',
      'Telefone (11) 91234-5678',
      'Telefone +55 11 91234-5678',
      'Preciso até 20/10/2026; telefone (11) 91234-5678'
    ] LOOP
      BEGIN
        IF v_table = 'requests' THEN
          INSERT INTO public.requests(description) VALUES (v_text);
        ELSE
          INSERT INTO public.reports(reason) VALUES (v_text);
        END IF;
        RAISE EXCEPTION 'FAIL: accepted synthetic identifier in %', v_table;
      EXCEPTION WHEN check_violation THEN
        IF SQLERRM LIKE 'FAIL:%' OR SQLERRM <> 'sensitive_text_not_allowed' THEN RAISE; END IF;
      END;
      v_count := v_count + 1;
    END LOOP;
  END LOOP;

  BEGIN
    UPDATE public.requests SET description = 'Contato teste@example.invalid' WHERE id = 1;
    RAISE EXCEPTION 'FAIL: update bypassed requests trigger';
  EXCEPTION WHEN check_violation THEN
    IF SQLERRM <> 'sensitive_text_not_allowed' THEN RAISE; END IF;
  END;

  BEGIN
    UPDATE public.reports SET reason = 'CEP 12345-678' WHERE id = 1;
    RAISE EXCEPTION 'FAIL: update bypassed reports trigger';
  EXCEPTION WHEN check_violation THEN
    IF SQLERRM <> 'sensitive_text_not_allowed' THEN RAISE; END IF;
  END;

  RAISE NOTICE 'PASS: % synthetic identifier cases, accepted prose and update guards', v_count;
END
$tests$;

ROLLBACK;
