-- ============================================================================
-- Archivo: 03_auditoria_calidad_datos.sql
-- Base de datos: AeropuertoCamperoDB (PostgreSQL)
-- Propósito: Auditoría de calidad de datos (nulos, registros huérfanos
--            funcionales, cancelaciones y conflictos operativos de fechas).
-- ============================================================================

-- 1. PERFILADO DE NULOS Y CAMPOS INCOMPLETOS EN PASAJEROS
SELECT
    COUNT(*) AS total_pasajeros,
    COUNT(*) FILTER (WHERE medio_pago IS NULL) AS sin_medio_pago,
    ROUND(
        COUNT(*) FILTER (WHERE medio_pago IS NULL)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100,
        2
    ) AS pct_sin_medio_pago,
    COUNT(*) FILTER (WHERE telefono IS NULL) AS sin_telefono,
    COUNT(*) FILTER (WHERE sexo IS NULL) AS sin_sexo
FROM pasajeros;

-- 2. VUELOS SIN PILOTO ASIGNADO ()
SELECT
    v.id AS vuelo_id,
    v.numero_vuelo,
    al.nombre AS aerolinea,
    v.origen || ' -> ' || v.destino AS ruta,
    v.fecha_salida,
    v.hora_vuelo
FROM vuelos v
JOIN aerolineas al
    ON al.id = v.aerolinea_id
WHERE v.piloto_id IS NULL
ORDER BY v.fecha_salida, v.numero_vuelo;

-- 3. VUELOS SIN NINGUNA RESERVA REGISTRADA
SELECT
    v.id AS vuelo_id,
    v.numero_vuelo,
    al.nombre AS aerolinea,
    av.codigo_avion,
    av.capacidad_pasajeros,
    v.fecha_salida
FROM vuelos v
JOIN aerolineas al
    ON al.id = v.aerolinea_id
JOIN aviones av
    ON av.id = v.avion_id
LEFT JOIN reservas_vuelo rv
    ON rv.vuelo_id = v.id
WHERE rv.id IS NULL
ORDER BY v.fecha_salida, v.numero_vuelo;

-- 4. CONCILIACIÓN DE ESTADOS EN RESERVAS_VUELO
SELECT
    estado_reserva,
    COUNT(*) AS cantidad_reservas,
    ROUND(
        COUNT(*)::NUMERIC / NULLIF(SUM(COUNT(*)) OVER (), 0) * 100,
        2
    ) AS porcentaje_total,
    ROUND(SUM(tarifa), 2) AS monto_total,
    COUNT(*) FILTER (WHERE codigo_asiento IS NULL) AS sin_asiento_asignado
FROM reservas_vuelo
GROUP BY estado_reserva
ORDER BY cantidad_reservas DESC;

-- 5. AUDITORÍA DE SOBREVENTA (reservas activas > capacidad del avión)
SELECT
    v.id AS vuelo_id,
    v.numero_vuelo,
    av.codigo_avion,
    av.capacidad_pasajeros,
    COUNT(rv.id) FILTER (WHERE rv.estado_reserva <> 'CANCELADA') AS reservas_activas,
    COUNT(rv.id) FILTER (WHERE rv.estado_reserva <> 'CANCELADA') - av.capacidad_pasajeros AS exceso_pasajeros
FROM vuelos v
JOIN aviones av
    ON av.id = v.avion_id
LEFT JOIN reservas_vuelo rv
    ON rv.vuelo_id = v.id
GROUP BY
    v.id,
    v.numero_vuelo,
    av.codigo_avion,
    av.capacidad_pasajeros
HAVING COUNT(rv.id) FILTER (WHERE rv.estado_reserva <> 'CANCELADA') > av.capacidad_pasajeros
ORDER BY exceso_pasajeros DESC;

-- 6. CONFLICTO OPERATIVO: VUELOS PROGRAMADOS MIENTRAS EL AVIÓN ESTÁ EN HANGAR
SELECT
    v.numero_vuelo,
    v.fecha_salida AS fecha_vuelo,
    av.codigo_avion,
    h.codigo_hangar,
    ih.fecha_entrada AS inicio_inspeccion,
    ih.fecha_salida AS fin_inspeccion,
    ih.responsable_nombre,
    ih.responsable_correo
FROM vuelos v
JOIN inspecciones_hangar ih
    ON ih.avion_id = v.avion_id
   AND v.fecha_salida BETWEEN ih.fecha_entrada AND ih.fecha_salida
JOIN aviones av
    ON av.id = v.avion_id
JOIN hangares h
    ON h.id = ih.hangar_id
ORDER BY v.fecha_salida, av.codigo_avion;
