-- 1. Valida que el hangar no tenga inspecciones solapadas y registra fecha de actualización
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

-- 2. Valida que un avión no tenga vuelos programados mientras está en inspección en hangar
CREATE OR REPLACE FUNCTION fn_validar_vuelo_avion_hangar()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  inspecciones_cruzadas INT;
BEGIN
  SELECT COUNT(*) INTO inspecciones_cruzadas
  FROM inspecciones_hangar
  WHERE avion_id = NEW.avion_id
    AND fecha_entrada <= NEW.fecha_llegada
    AND fecha_salida >= NEW.fecha_salida;

  IF inspecciones_cruzadas > 0 THEN
    RAISE EXCEPTION 'El avión % está en inspección en hangar entre % y %',
      NEW.avion_id, NEW.fecha_salida, NEW.fecha_llegada;
  END IF;

  RETURN NEW;
END;
$$;

-- 3. Valida que no se asigne un asiento ya ocupado en el mismo vuelo
CREATE OR REPLACE FUNCTION fn_validar_asiento_vuelo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  asiento_ocupado INT;
BEGIN
  IF NEW.codigo_asiento IS NOT NULL AND NEW.estado_reserva <> 'CANCELADA' THEN
    SELECT COUNT(*) INTO asiento_ocupado
    FROM reservas_vuelo
    WHERE vuelo_id = NEW.vuelo_id
      AND codigo_asiento = NEW.codigo_asiento
      AND estado_reserva <> 'CANCELADA'
      AND id <> COALESCE(NEW.id, -1);

    IF asiento_ocupado > 0 THEN
      RAISE EXCEPTION 'El asiento % ya está ocupado en el vuelo %',
        NEW.codigo_asiento, NEW.vuelo_id;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;
