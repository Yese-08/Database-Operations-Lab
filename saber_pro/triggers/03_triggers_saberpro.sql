-- Valida que al registrar un conteo de estudiantes en fact_saberpro no supere el total general si ambos existen
CREATE OR REPLACE FUNCTION fn_validar_conteos_fact_saberpro()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.numero_estu IS NOT NULL THEN
    IF COALESCE(NEW.numero_estu_lectura_critica, 0) > NEW.numero_estu
       OR COALESCE(NEW.numero_estu_comunica_escrita, 0) > NEW.numero_estu
       OR COALESCE(NEW.numero_estu_razona_cuantitativo, 0) > NEW.numero_estu
       OR COALESCE(NEW.numero_estu_ingles, 0) > NEW.numero_estu
       OR COALESCE(NEW.numero_estu_comp_ciudadanas, 0) > NEW.numero_estu THEN
      RAISE EXCEPTION 'Algún conteo por módulo supera numero_estu (%) en fact_saberpro',
        NEW.numero_estu;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validar_conteos_fact_saberpro
BEFORE INSERT OR UPDATE ON fact_saberpro
FOR EACH ROW
EXECUTE FUNCTION fn_validar_conteos_fact_saberpro();
