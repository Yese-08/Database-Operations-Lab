WITH detalle_reservas AS (
  SELECT
    al.nombre AS aerolinea,
    v.origen || ' -> ' || v.destino AS ruta,
    v.id AS vuelo_id,
    v.avion_id,
    rv.id AS reserva_id,
    rv.estado_reserva,
    rv.tarifa,
    p.id AS pasajero_id,
    p.pais,
    p.medio_pago,
    p.correo,
    p.telefono
  FROM vuelos v
  JOIN aerolineas al
    ON al.id = v.aerolinea_id
  LEFT JOIN reservas_vuelo rv
    ON rv.vuelo_id = v.id
  LEFT JOIN pasajeros p
    ON p.id = rv.pasajero_id
),
resumen_ruta AS (
  SELECT
    aerolinea,
    ruta,
    COUNT(DISTINCT vuelo_id) AS vuelos_operados,
    COUNT(reserva_id) AS total_reservas,
    COUNT(reserva_id) FILTER (WHERE estado_reserva = 'CANCELADA') AS total_canceladas,
    COALESCE(
      SUM(tarifa) FILTER (WHERE estado_reserva <> 'CANCELADA'),
      0.00
    ) AS ingreso_neto_ruta,
    COALESCE(
      AVG(tarifa) FILTER (WHERE estado_reserva <> 'CANCELADA'),
      0.00
    ) AS tarifa_promedio_efectiva,
    COUNT(DISTINCT pasajero_id) FILTER (WHERE estado_reserva <> 'CANCELADA') AS pasajeros_unicos_activos,
    COUNT(reserva_id) FILTER (
      WHERE estado_reserva <> 'CANCELADA' AND medio_pago IS NULL
    ) AS activas_sin_medio_pago,
    COUNT(reserva_id) FILTER (
      WHERE estado_reserva <> 'CANCELADA' AND (correo IS NULL OR telefono IS NULL)
    ) AS activas_con_contacto_incompleto,
    ARRAY_AGG(DISTINCT avion_id) FILTER (WHERE avion_id IS NOT NULL) AS aviones_ids
  FROM detalle_reservas
  GROUP BY
    aerolinea,
    ruta
),
mantenimiento_flota AS (
  SELECT
    ih.avion_id,
    MAX(ih.fecha_inspeccion) AS ultima_inspeccion,
    COUNT(ih.id) AS num_inspecciones,
    STRING_AGG(DISTINCT h.nombre || ' (' || h.codigo_hangar || ')', '; ' ORDER BY h.nombre || ' (' || h.codigo_hangar || ')') AS detalle_hangares
  FROM inspecciones_hangar ih
  JOIN hangares h
    ON h.id = ih.hangar_id
  GROUP BY ih.avion_id
)
SELECT
  rr.aerolinea,
  rr.ruta,
  rr.vuelos_operados,
  rr.total_reservas,
  rr.total_canceladas,
  ROUND(
    (rr.total_canceladas::NUMERIC / NULLIF(rr.total_reservas, 0)) * 100,
    2
  ) AS tasa_cancelacion_pct,
  rr.ingreso_neto_ruta,
  ROUND(rr.tarifa_promedio_efectiva, 2) AS tarifa_promedio_efectiva,
  rr.pasajeros_unicos_activos,
  rr.activas_sin_medio_pago,
  rr.activas_con_contacto_incompleto,
  ROUND(
    (
      (rr.activas_sin_medio_pago + rr.activas_con_contacto_incompleto)::NUMERIC
      / NULLIF(COUNT(rv_act.id), 0)
    ) * 100,
    2
  ) AS pct_activas_con_brecha_dato,
  MAX(mf.ultima_inspeccion) AS inspeccion_mas_reciente_flota_ruta,
  COALESCE(SUM(mf.num_inspecciones), 0) AS inspecciones_acumuladas_aviones,
  COALESCE(
    STRING_AGG(DISTINCT mf.detalle_hangares, ' | '),
    'Sin inspecciones registradas'
  ) AS hangares_de_la_ruta
FROM resumen_ruta rr
LEFT JOIN vuelos v2
  ON v2.origen || ' -> ' || v2.destino = rr.ruta
LEFT JOIN reservas_vuelo rv_act
  ON rv_act.vuelo_id = v2.id
 AND rv_act.estado_reserva <> 'CANCELADA'
LEFT JOIN mantenimiento_flota mf
  ON mf.avion_id = v2.avion_id
GROUP BY
  rr.aerolinea,
  rr.ruta,
  rr.vuelos_operados,
  rr.total_reservas,
  rr.total_canceladas,
  rr.ingreso_neto_ruta,
  rr.tarifa_promedio_efectiva,
  rr.pasajeros_unicos_activos,
  rr.activas_sin_medio_pago,
  rr.activas_con_contacto_incompleto
ORDER BY
  rr.ingreso_neto_ruta DESC,
  tasa_cancelacion_pct DESC NULLS LAST;
