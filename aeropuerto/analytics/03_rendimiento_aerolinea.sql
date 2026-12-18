-- ============================================================================
-- Archivo: 03_rendimiento_aerolinea.sql
-- Base de datos: AeropuertoCamperoDB (PostgreSQL)
-- Propósito: Análisis ejecutivo por aerolínea (ingresos, ocupación/reservas,
--            cancelaciones, flota, tripulación y mantenimiento en hangar).
-- ============================================================================
WITH metricas_vuelo AS (
    SELECT
        v.id AS vuelo_id,
        v.aerolinea_id,
        v.avion_id,
        v.piloto_id,
        v.fecha_salida,
        v.fecha_llegada,
        COUNT(rv.id) FILTER (
            WHERE rv.estado_reserva <> 'CANCELADA'
        ) AS reservas_activas,
        COUNT(rv.id) FILTER (
            WHERE rv.estado_reserva = 'CANCELADA'
        ) AS reservas_canceladas,
        COUNT(DISTINCT rv.pasajero_id) FILTER (
            WHERE rv.estado_reserva <> 'CANCELADA'
        ) AS pasajeros_unicos,
        COALESCE(SUM(rv.tarifa) FILTER (
            WHERE rv.estado_reserva <> 'CANCELADA'
        ), 0) AS ingresos_vuelo
    FROM vuelos v
    LEFT JOIN reservas_vuelo rv
        ON rv.vuelo_id = v.id
    LEFT JOIN pasajeros p
        ON p.id = rv.pasajero_id
    GROUP BY
        v.id,
        v.aerolinea_id,
        v.avion_id,
        v.piloto_id,
        v.fecha_salida,
        v.fecha_llegada
),
metricas_avion_hangar AS (
    SELECT
        ih.avion_id,
        COUNT(*) AS total_inspecciones,
        COUNT(DISTINCT ih.hangar_id) AS hangares_usados,
        SUM((ih.fecha_salida - ih.fecha_entrada) + 1) AS dias_en_hangar,
        MAX(ih.fecha_salida) AS ultima_salida_hangar
    FROM inspecciones_hangar ih
    GROUP BY ih.avion_id
)
SELECT
    a.id AS aerolinea_id,
    a.codigo,
    a.nombre AS aerolinea,
    COUNT(DISTINCT mv.vuelo_id) AS total_vuelos,
    COUNT(DISTINCT av.id) AS aviones_operados,
    COUNT(DISTINCT pi.id) AS pilotos_asignados,
    COALESCE(SUM(mv.reservas_activas), 0) AS reservas_activas,
    COALESCE(SUM(mv.reservas_canceladas), 0) AS reservas_canceladas,
    COALESCE(SUM(mv.pasajeros_unicos), 0) AS pasajeros_unicos,
    ROUND(COALESCE(SUM(mv.ingresos_vuelo), 0)::numeric, 2) AS ingresos_totales,
    ROUND(
        COALESCE(SUM(mv.ingresos_vuelo), 0) / NULLIF(COUNT(DISTINCT mv.vuelo_id), 0),
        2
    ) AS ingreso_promedio_por_vuelo,
    ROUND(
        COALESCE(SUM(mv.reservas_canceladas), 0)::numeric
        / NULLIF(
            COALESCE(SUM(mv.reservas_activas), 0) + COALESCE(SUM(mv.reservas_canceladas), 0),
            0
        ) * 100,
        2
    ) AS tasa_cancelacion_pct,
    COALESCE(SUM(mah.total_inspecciones), 0) AS total_inspecciones,
    COALESCE(SUM(mah.dias_en_hangar), 0) AS dias_en_hangar,
    RANK() OVER (
        ORDER BY COALESCE(SUM(mv.ingresos_vuelo), 0) DESC
    ) AS ranking_ingresos
FROM aerolineas a
LEFT JOIN metricas_vuelo mv
    ON mv.aerolinea_id = a.id
LEFT JOIN aviones av
    ON av.id = mv.avion_id
LEFT JOIN pilotos pi
    ON pi.id = mv.piloto_id
LEFT JOIN metricas_avion_hangar mah
    ON mah.avion_id = av.id
GROUP BY
    a.id,
    a.codigo,
    a.nombre
ORDER BY
    ingresos_totales DESC,
    a.nombre ASC;
