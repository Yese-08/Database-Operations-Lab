CREATE OR REPLACE FUNCTION fn_validar_disponibilidad_hangar()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  conflictos INT;
BEGIN
  SELECT COUNT(*) INTO conflictos
  FROM inspecciones_hangar
  WHERE hangar_id = NEW.hangar_id
    AND id <> COALESCE(NEW.id, -1)
    AND fecha_entrada <= NEW.fecha_salida
    AND fecha_salida >= NEW.fecha_entrada;

  IF conflictos > 0 THEN
    RAISE EXCEPTION 'El hangar % ya tiene una inspección programada entre % y %',
      NEW.hangar_id, NEW.fecha_entrada, NEW.fecha_salida;
  END IF;

  NEW.actualizado_en := CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$;
