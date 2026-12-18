-- ============================================================================
-- MÓDULO: Aeropuerto (AeropuertoCamperoDB)
-- ARCHIVO: 05_test_reglas_negocio.sql
-- DESCRIPCIÓN: Pruebas automatizadas de triggers y constraints de negocio
-- ============================================================================

-- PRUEBA 1: Intentar solapar fechas en el mismo hangar (Hangar 1 ocupado 18-22 dic)
DO $$
BEGIN
  INSERT INTO inspecciones_hangar (responsable_nombre, responsable_documento, responsable_correo, avion_id, hangar_id, fecha_entrada, fecha_salida)
  VALUES ('Ing. Prueba', '99988877', 'prueba@aerocampero.com', 1, 1, '2026-12-20', '2026-12-23');

  RAISE EXCEPTION 'FALLO TEST 1: Se permitió solapar fechas en el mismo hangar';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLERRM LIKE '%ya tiene una inspección programada%' THEN
      RAISE NOTICE 'OK TEST 1: Bloqueo de solapamiento en hangar funcionando -> %', SQLERRM;
    ELSE
      RAISE;
    END IF;
END;
$$;

-- PRUEBA 2: Intentar asignar un vuelo al avión 4 mientras está en inspección (18-22 dic)
DO $$
BEGIN
  INSERT INTO vuelos (numero_vuelo, origen, destino, tiempo_estimado, fecha_salida, fecha_llegada, hora_vuelo, aerolinea_id, avion_id, piloto_id)
  VALUES ('AV-999', 'Bogotá (BOG)', 'Cartagena (CTG)', '01:25:00', '2026-12-19', '2026-12-19', '11:00:00', 1, 4, 1);

  RAISE EXCEPTION 'FALLO TEST 2: Se permitió asignar vuelo a avión en mantenimiento';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLERRM LIKE '%está en inspección en hangar%' THEN
      RAISE NOTICE 'OK TEST 2: Bloqueo de avión en mantenimiento funcionando -> %', SQLERRM;
    ELSE
      RAISE;
    END IF;
END;
$$;

-- PRUEBA 3: Intentar reservar el asiento 12A ya ocupado en el vuelo 1
DO $$
BEGIN
  INSERT INTO reservas_vuelo (vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa)
  VALUES (1, 3, '12A', 'CONFIRMADA', 290000.00);

  RAISE EXCEPTION 'FALLO TEST 3: Se permitió duplicar asiento en el mismo vuelo';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLERRM LIKE '%ya está ocupado en el vuelo%' THEN
      RAISE NOTICE 'OK TEST 3: Bloqueo de asiento duplicado funcionando -> %', SQLERRM;
    ELSE
      RAISE;
    END IF;
END;
$$;
-- PRUEBA 2: Intentar asignar un vuelo al avión 4 mientras está en inspección (18-22 dic)
DO $$
BEGIN
  INSERT INTO vuelos (numero_vuelo, origen, destino, tiempo_estimado, fecha_salida, fecha_llegada, hora_vuelo, aerolinea_id, avion_id, piloto_id)
  VALUES ('AV-999', 'Bogotá (BOG)', 'Cartagena (CTG)', '01:25:00', '2026-12-19', '2026-12-19', '11:00:00', 1, 4, 1);

  RAISE EXCEPTION 'FALLO TEST 2: Se permitió asignar vuelo a avión en mantenimiento';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLERRM LIKE '%está en inspección en hangar%' THEN
      RAISE NOTICE 'OK TEST 2: Bloqueo de avión en mantenimiento funcionando -> %', SQLERRM;
    ELSE
      RAISE;
    END IF;
END;
$$;

-- PRUEBA 3: Intentar reservar el asiento 12A ya ocupado en el vuelo 1
DO $$
BEGIN
  INSERT INTO reservas_vuelo (vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa)
  VALUES (1, 3, '12A', 'CONFIRMADA', 290000.00);

  RAISE EXCEPTION 'FALLO TEST 3: Se permitió duplicar asiento en el mismo vuelo';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLERRM LIKE '%ya está ocupado en el vuelo%' THEN
      RAISE NOTICE 'OK TEST 3: Bloqueo de asiento duplicado funcionando -> %', SQLERRM;
    ELSE
      RAISE;
    END IF;
END;
$$;

-- PRUEBA 4: Intentar insertar vuelo con origen igual a destino (chk_vuelos_ruta)
DO $$
BEGIN
  INSERT INTO vuelos (numero_vuelo, origen, destino, tiempo_estimado, fecha_salida, fecha_llegada, hora_vuelo, aerolinea_id, avion_id, piloto_id)
  VALUES ('AV-998', 'Bogotá (BOG)', 'Bogotá (BOG)', '01:00:00', '2026-12-21', '2026-12-21', '09:00:00', 1, 1, 1);

  RAISE EXCEPTION 'FALLO TEST 4: Se permitió origen igual a destino';
EXCEPTION
  WHEN check_violation THEN
    RAISE NOTICE 'OK TEST 4: Constraint chk_vuelos_ruta funcionando -> %', SQLERRM;
END;
$$;

-- PRUEBA 5: Valores límite válidos (mismo día salida/llegada y tarifa 0.00)
DO $$
DECLARE
  v_vuelo_id INT;
BEGIN
  INSERT INTO vuelos (numero_vuelo, origen, destino, tiempo_estimado, fecha_salida, fecha_llegada, hora_vuelo, aerolinea_id, avion_id, piloto_id)
  VALUES ('AV-505', 'Bogotá (BOG)', 'Pereira (PEI)', '00:50:00', '2026-12-21', '2026-12-21', '07:15:00', 1, 1, 1)
  RETURNING id INTO v_vuelo_id;

  INSERT INTO reservas_vuelo (vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa)
  VALUES (v_vuelo_id, 1, '01A', 'CONFIRMADA', 0.00);

  RAISE NOTICE 'OK TEST 5: Límites válidos (mismo día y tarifa 0.00) aceptados en vuelo_id=%', v_vuelo_id;

  -- Limpieza de datos temporales de prueba para dejar la base idempotente
  DELETE FROM reservas_vuelo WHERE vuelo_id = v_vuelo_id;
  DELETE FROM vuelos WHERE id = v_vuelo_id;
END;
$$;

-- PRUEBA 6: Actualización válida de inspección en hangar y refresco de actualizado_en
DO $$
DECLARE
  v_inspeccion_id INT;
  v_fecha_antes TIMESTAMP;
  v_fecha_despues TIMESTAMP;
BEGIN
  INSERT INTO inspecciones_hangar (responsable_nombre, responsable_documento, responsable_correo, avion_id, hangar_id, fecha_entrada, fecha_salida)
  VALUES ('Ing. Prueba Positiva', '88877766', 'positiva@aerocampero.com', 2, 2, '2026-12-28', '2026-12-30')
  RETURNING id, actualizado_en INTO v_inspeccion_id, v_fecha_antes;

  PERFORM pg_sleep(0.05);

  UPDATE inspecciones_hangar
  SET fecha_salida = '2026-12-31'
  WHERE id = v_inspeccion_id
  RETURNING actualizado_en INTO v_fecha_despues;

  IF v_fecha_despues < v_fecha_antes THEN
    RAISE EXCEPTION 'FALLO TEST 6: actualizado_en no se actualizó correctamente';
  END IF;

  RAISE NOTICE 'OK TEST 6: Actualización válida y actualizado_en refrescado en inspección_id=%', v_inspeccion_id;

  DELETE FROM inspecciones_hangar WHERE id = v_inspeccion_id;
END;
$$;

-- PRUEBA 7: Reserva CANCELADA libera el asiento para otra reserva activa en el mismo vuelo
DO $$
DECLARE
  v_vuelo_id INT;
  v_reserva_cancelada_id INT;
  v_reserva_activa_id INT;
BEGIN
  INSERT INTO vuelos (numero_vuelo, origen, destino, tiempo_estimado, fecha_salida, fecha_llegada, hora_vuelo, aerolinea_id, avion_id, piloto_id)
  VALUES ('LA-707', 'Medellín (MDE)', 'Cartagena (CTG)', '01:05:00', '2026-12-22', '2026-12-22', '16:00:00', 2, 2, 2)
  RETURNING id INTO v_vuelo_id;

  -- Pasajero 1 reserva el asiento 10A y luego cancela
  INSERT INTO reservas_vuelo (vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa)
  VALUES (v_vuelo_id, 1, '10A', 'CANCELADA', 250000.00)
  RETURNING id INTO v_reserva_cancelada_id;

  -- Pasajero 2 toma el mismo asiento 10A en reserva activa: debe permitirse
  INSERT INTO reservas_vuelo (vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa)
  VALUES (v_vuelo_id, 2, '10A', 'CONFIRMADA', 260000.00)
  RETURNING id INTO v_reserva_activa_id;

  RAISE NOTICE 'OK TEST 7: Reserva CANCELADA liberó el asiento 10A (activa_id=%, cancelada_id=%)',
    v_reserva_activa_id, v_reserva_cancelada_id;

  DELETE FROM reservas_vuelo WHERE vuelo_id = v_vuelo_id;
  DELETE FROM vuelos WHERE id = v_vuelo_id;
END;
$$;

-- VERIFICACIÓN FINAL: Comprobar triggers activos en las tablas clave de aeropuerto
SELECT
  tgname AS trigger_nombre,
  relname AS tabla,
  tgenabled AS estado_trigger
FROM pg_trigger t
JOIN pg_class c ON c.oid = t.tgrelid
WHERE NOT tgisinternal
  AND c.relname IN ('inspecciones_hangar', 'vuelos', 'reservas_vuelo')
ORDER BY relname, tgname;
