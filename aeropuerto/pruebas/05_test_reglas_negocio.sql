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
