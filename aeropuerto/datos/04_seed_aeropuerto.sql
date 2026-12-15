-- ============================================================================
-- MÓDULO: Aeropuerto (AeropuertoCamperoDB)
-- ARCHIVO: 04_seed_aeropuerto.sql
-- DESCRIPCIÓN: Carga inicial de datos maestros y operativos válidos (Seed)
-- ============================================================================

BEGIN;

-- 1. Usuarios del sistema
INSERT INTO usuarios (nombre, pais_residencia, tipo_documento, numero_documento, fecha_nacimiento, tipo_usuario, correo, contrasena_hash)
VALUES
  ('Carlos Mendoza', 'Colombia', 'CC', '1010202030', '1988-04-12', 'ADMIN_OPERACIONES', 'cmendoza@aerocampero.com', '$2b$12$hash_ejemplo_admin_01'),
  ('Laura Gómez', 'Colombia', 'CC', '1020304050', '1993-09-25', 'COORDINADOR_HANGAR', 'lgomez@aerocampero.com', '$2b$12$hash_ejemplo_hangar_02'),
  ('Andrés Rivas', 'Colombia', 'CC', '1030405060', '1995-01-18', 'AGENTE_RESERVAS', 'arivas@aerocampero.com', '$2b$12$hash_ejemplo_reservas_03');

-- 2. Aerolíneas
INSERT INTO aerolineas (codigo, nombre, descripcion, correo)
VALUES
  ('AVA', 'Avianca Cargo & Pax', 'Operador troncal nacional e internacional', 'operaciones@avianca-demo.com'),
  ('LAT', 'LATAM Regional', 'Rutas regionales y troncales de alta frecuencia', 'flota@latam-demo.com'),
  ('SAT', 'Satena Express', 'Conectividad regional en zonas apartadas', 'despacho@satena-demo.com');

-- 3. Aviones
INSERT INTO aviones (codigo_avion, modelo, capacidad_pasajeros, aerolinea_id)
VALUES
  ('HK-5001', 'Airbus A320neo', 180, 1),
  ('HK-5002', 'Boeing 737-800', 186, 2),
  ('HK-5003', 'ATR 72-600', 70, 3),
  ('HK-5004', 'Airbus A321', 220, 1);

-- 4. Hangares
INSERT INTO hangares (codigo_hangar, nombre, tamano)
VALUES
  ('HNG-N01', 'Hangar Norte Mantenimiento Mayor', 'GRANDE'),
  ('HNG-S02', 'Hangar Sur Inspección Rápida', 'MEDIANO');

-- 5. Pilotos
INSERT INTO pilotos (numero_documento, nombre, pais_residencia, tipo_documento, telefono, correo, aerolinea_id)
VALUES
  ('79111222', 'Cap. Javier Morales', 'Colombia', 'CC', '+573001112233', 'jmorales@avianca-demo.com', 1),
  ('80222333', 'Cap. Sofía Restrepo', 'Colombia', 'CC', '+573002223344', 'srestrepo@latam-demo.com', 2),
  ('81333444', 'Cap. Diego Navarro', 'Colombia', 'CC', '+573003334455', 'dnavarro@satena-demo.com', 3);

-- 6. Pasajeros
INSERT INTO pasajeros (nombre, pais, tipo_documento, numero_documento, fecha_nacimiento, sexo, correo, tipo_telefono, codigo_pais, telefono, medio_pago)
VALUES
  ('Valentina Torres', 'Colombia', 'CC', '1040506070', '1992-07-14', 'F', 'vtorres@correo.com', 'MOVIL', '+57', '3104445566', 'TARJETA_CREDITO'),
  ('Mateo Salazar', 'Colombia', 'CC', '1050607080', '1985-11-03', 'M', 'msalazar@correo.com', 'MOVIL', '+57', '3115556677', 'PSE'),
  ('Camila Duarte', 'Ecuador', 'PASAPORTE', 'EC99887766', '1998-02-28', 'F', 'cduarte@correo.com', 'MOVIL', '+593', '991234567', 'TARJETA_DEBITO'),
  ('Julián Pardo', 'Colombia', 'CC', '1060708090', '1990-06-19', 'M', 'jpardo@correo.com', 'MOVIL', '+57', '3126667788', 'EFECTIVO');

-- 7. Inspecciones en Hangar (sin solapamiento de fechas)
-- El avión HK-5004 (id=4) estará en mantenimiento del 2026-12-18 al 2026-12-22
INSERT INTO inspecciones_hangar (responsable_nombre, responsable_documento, responsable_correo, avion_id, hangar_id, fecha_entrada, fecha_salida)
VALUES
  ('Ing. Roberto Silva', '71555666', 'rsilva@aerocampero.com', 4, 1, '2026-12-18', '2026-12-22'),
  ('Ing. Diana Ortiz', '52777888', 'dortiz@aerocampero.com', 3, 2, '2026-12-24', '2026-12-26');

-- 8. Vuelos programados (usando aviones disponibles fuera de mantenimiento)
INSERT INTO vuelos (numero_vuelo, origen, destino, tiempo_estimado, fecha_salida, fecha_llegada, hora_vuelo, aerolinea_id, avion_id, piloto_id)
VALUES
  ('AV-101', 'Bogotá (BOG)', 'Medellín (MDE)', '00:55:00', '2026-12-19', '2026-12-19', '08:30:00', 1, 1, 1),
  ('LA-205', 'Bogotá (BOG)', 'Cali (CLO)', '01:05:00', '2026-12-20', '2026-12-20', '14:15:00', 2, 2, 2),
  ('ST-310', 'Bogotá (BOG)', 'Tumaco (TCO)', '01:35:00', '2026-12-20', '2026-12-20', '10:00:00', 3, 3, 3);

-- 9. Reservas de vuelo (asientos distintos por vuelo)
INSERT INTO reservas_vuelo (vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa)
VALUES
  (1, 1, '12A', 'CONFIRMADA', 285000.00),
  (1, 2, '12B', 'CHECK_IN', 285000.00),
  (2, 3, '04C', 'CONFIRMADA', 310000.00),
  (3, 4, '07A', 'RESERVADA', 420000.00);

COMMIT;
