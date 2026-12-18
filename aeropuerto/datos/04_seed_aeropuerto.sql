BEGIN;

-- 1. Usuarios (20 registros)
INSERT INTO usuarios (
    nombre, pais_residencia, tipo_documento, numero_documento,
    fecha_nacimiento, tipo_usuario, correo, contrasena_hash, activo
)
SELECT
    'Usuario ' || g,
    (ARRAY['Colombia', 'Mexico', 'Peru', 'Chile', 'Ecuador'])[1 + (g % 5)],
    'CC',
    'USR-' || LPAD(g::text, 6, '0'),
    DATE '1980-01-01' + ((g * 310) % 7000),
    CASE WHEN g % 5 = 0 THEN 'ADMIN' ELSE 'OPERADOR' END,
    'usuario' || g || '@aeropuertocampero.local',
    md5('pass_' || g),
    (g % 10 <> 0)
FROM generate_series(1, 20) AS g;

-- 2. Aerolineas (5 registros)
INSERT INTO aerolineas (codigo, nombre, descripcion, correo) VALUES
    ('ACP', 'AeroCampero', 'Operador principal regional', 'operaciones@aerocampero.com'),
    ('AND', 'AndesSur Airlines', 'Rutas cordilleranas y costa', 'contacto@andessur.com'),
    ('PAC', 'Pacifico Express', 'Conexiones del Pacifico', 'flota@pacificoexpress.com'),
    ('CAR', 'CaribeJet', 'Vuelos ejecutivos y turisticos', 'reservas@caribejet.com'),
    ('ALT', 'Altiplano Cargo & Pax', 'Operacion mixta de altura', 'soporte@altiplanoair.com');

-- 3. Hangares (5 registros)
INSERT INTO hangares (codigo_hangar, nombre, tamano) VALUES
    ('H-01', 'Hangar Norte Mayor', 'Grande'),
    ('H-02', 'Hangar Sur Avionica', 'Mediano'),
    ('H-03', 'Hangar Este Motores', 'Grande'),
    ('H-04', 'Hangar Oeste Rapido', 'Pequeno'),
    ('H-05', 'Hangar Central Pintura', 'Mediano');

-- 4. Pilotos (15 registros)
INSERT INTO pilotos (
    numero_documento, nombre, pais_residencia, tipo_documento,
    telefono, correo, aerolinea_id
)
SELECT
    'PIL-' || LPAD(g::text, 6, '0'),
    'Piloto ' || g,
    (ARRAY['Colombia', 'Argentina', 'Brasil', 'Chile', 'Panama'])[1 + (g % 5)],
    'PAS',
    '+57300' || LPAD((1000000 + g * 73)::text, 7, '0'),
    'piloto' || g || '@tripulacion.local',
    1 + ((g - 1) % 5)
FROM generate_series(1, 15) AS g;

-- 5. Aviones (15 registros)
INSERT INTO aviones (codigo_avion, modelo, capacidad_pasajeros, aerolinea_id)
SELECT
    'AV-' || LPAD(g::text, 4, '0'),
    (ARRAY['A320neo', 'B737-800', 'E190', 'ATR-72'])[1 + (g % 4)],
    (ARRAY[12, 16, 20, 24, 30])[1 + (g % 5)],
    1 + ((g - 1) % 5)
FROM generate_series(1, 15) AS g;

-- 6. Pasajeros (80 registros; ~12.5% con medio_pago NULL)
INSERT INTO pasajeros (
    nombre, pais, tipo_documento, numero_documento, fecha_nacimiento,
    sexo, correo, tipo_telefono, codigo_pais, telefono, medio_pago
)
SELECT
    'Pasajero ' || g,
    (ARRAY['Colombia', 'Mexico', 'Peru', 'Espana', 'Estados Unidos', 'Chile'])[1 + (g % 6)],
    'CC',
    'PAS-' || LPAD(g::text, 7, '0'),
    DATE '1965-01-01' + ((g * 197) % 14000),
    CASE WHEN g % 2 = 0 THEN 'F' ELSE 'M' END,
    'pasajero' || g || '@correo.test',
    'MOVIL',
    (ARRAY['+57', '+52', '+51', '+34', '+1', '+56'])[1 + (g % 6)],
    LPAD((3100000000::bigint + g * 1379)::text, 10, '0'),
    CASE
        WHEN g % 8 = 0 THEN NULL
        ELSE (ARRAY['TARJETA_CREDITO', 'TARJETA_DEBITO', 'PSE', 'EFECTIVO'])[1 + (g % 4)]
    END
FROM generate_series(1, 80) AS g;

-- 7. Vuelos (40 registros)
INSERT INTO vuelos (
    numero_vuelo, origen, destino, tiempo_estimado,
    fecha_salida, fecha_llegada, hora_vuelo,
    aerolinea_id, avion_id, piloto_id
)
SELECT
    'AC' || LPAD((100 + g)::text, 4, '0'),
    (ARRAY['BOG', 'MDE', 'CLO', 'CTG', 'LIM', 'UIO'])[1 + (g % 6)],
    (ARRAY['MDE', 'CLO', 'CTG', 'LIM', 'UIO', 'BOG'])[1 + (g % 6)],
    (ARRAY['01h 10m', '01h 35m', '02h 05m', '02h 40m'])[1 + (g % 4)],
    DATE '2026-01-10' + (g * 7),
    DATE '2026-01-10' + (g * 7) + CASE WHEN g % 11 = 0 THEN 1 ELSE 0 END,
    ('06:00:00'::time + ((g * 37) % 900) * interval '1 minute'),
    1 + ((g - 1) % 5),
    1 + ((g - 1) % 15),
    CASE WHEN g % 9 = 0 THEN NULL ELSE 1 + ((g - 1) % 15) END
FROM generate_series(1, 40) AS g;

-- 8. Inspecciones de hangar (25 registros; incluye solapamientos intencionales con vuelos)
INSERT INTO inspecciones_hangar (
    responsable_nombre, responsable_documento, responsable_correo,
    avion_id, hangar_id, fecha_entrada, fecha_salida
)
SELECT
    'Inspector ' || g,
    'INS-' || LPAD(g::text, 5, '0'),
    'inspector' || g || '@mantenimiento.local',
    av.id,
    1 + ((g - 1) % 5),
    CASE
        WHEN g <= 4 THEN v.fecha_salida - 1
        ELSE DATE '2026-01-05' + (g * 11)
    END,
    CASE
        WHEN g <= 4 THEN v.fecha_salida + 2
        ELSE DATE '2026-01-05' + (g * 11) + (1 + (g % 5))
    END
FROM generate_series(1, 25) AS g
LEFT JOIN LATERAL (
    SELECT id, fecha_salida
    FROM vuelos
    WHERE avion_id = 1 + ((g - 1) % 4)
    ORDER BY id
    OFFSET ((g - 1) / 4)
    LIMIT 1
) AS v ON g <= 4
CROSS JOIN LATERAL (
    SELECT COALESCE(v.id, 1 + ((g - 1) % 15)) AS id
) AS av;

-- 9. Reservas de vuelo (220 registros; los vuelos 36-40 quedan sin reservas)
INSERT INTO reservas_vuelo (
    vuelo_id, pasajero_id, codigo_asiento, estado_reserva, tarifa
)
SELECT
    vuelo_id,
    pasajero_id,
    (ARRAY['A', 'B', 'C', 'D', 'E', 'F'])[1 + (rn % 6)] || (1 + (rn % 30))::text,
    (ARRAY['CONFIRMADA', 'CONFIRMADA', 'CHECK_IN', 'RESERVADA', 'CANCELADA'])[1 + (rn % 5)],
    ROUND((180000 + ((rn * 37500) % 650000))::numeric, 2)
FROM (
    SELECT
        v.id AS vuelo_id,
        p.id AS pasajero_id,
        ROW_NUMBER() OVER (ORDER BY v.id, p.id) AS rn
    FROM vuelos v
    JOIN pasajeros p
        ON ((v.id * 13 + p.id * 7) % 100) < 16
    WHERE v.id <= 35
) AS pares
LIMIT 220;

COMMIT;
ROLLBACK;

