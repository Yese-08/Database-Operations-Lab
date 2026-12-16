WITH metricas_vuelo AS (
  SELECT
    v.id AS vuelo_id,
    v.numero_vuelo ,
    v.origen,
    v.destino,
    v.fecha_salida,
    v.hora_vuelo,
    al.nombre AS aerolinea,
    av.codigo_avion,
	av.id AS avion_id,
    COALESCE(p.nombre, 'Sin piloto asignado') AS piloto,
    COUNT(rv.id) AS total_reservas,
    COUNT(rv.id) FILTER (WHERE rv.estado_reserva = 'CANCELADA') AS reservas_canceladas,
    COUNT(rv.id) FILTER (WHERE rv.estado_reserva IN ('CONFIRMADA', 'CHECK_IN')) AS reservas_activas_o_check_in,
    COALESCE(
      SUM(rv.tarifa) FILTER (WHERE rv.estado_reserva <> 'CANCELADA'),
      0.00
    ) AS ingreso_efectivo,
    COALESCE(
      SUM(rv.tarifa) FILTER (WHERE rv.estado_reserva = 'CANCELADA'),
      0.00
    ) AS ingreso_perdido_cancelacion,
    COUNT(pas.medio_pago) AS pasajeros_con_medio_pago
  FROM vuelos v
  JOIN aerolineas al
    ON al.id = v.aerolinea_id
  JOIN aviones av
    ON av.id = v.avion_id
  LEFT JOIN pilotos p
    ON p.id = v.piloto_id
  LEFT JOIN reservas_vuelo rv
    ON rv.vuelo_id = v.id
  LEFT JOIN pasajeros pas
    ON pas.id = rv.pasajero_id
  GROUP BY
    v.id,
    v.numero_vuelo,
    v.origen,
    v.destino,
    v.fecha_salida,
    v.hora_vuelo,
    al.nombre,
    av.codigo_avion,
	av.id,
    p.nombre
),
estado_hangar_avion AS (
  SELECT
    ih.avion_id,
    COUNT(ih.id) AS total_inspecciones,
    MAX(ih.fecha_salida) AS ultima_inspeccion,
    STRING_AGG(DISTINCT h.codigo_hangar, ', ' ORDER BY h.codigo_hangar) AS hangares_asociados
  FROM inspecciones_hangar ih
  LEFT JOIN hangares h
    ON h.id = ih.hangar_id
  GROUP BY ih.avion_id
)
SELECT
  mv.numero_vuelo,
  mv.aerolinea,
  mv.origen || ' -> ' || mv.destino AS ruta,
  mv.fecha_salida,
  mv.piloto,
  mv.total_reservas,
  mv.reservas_canceladas,
  ROUND(
    (mv.reservas_canceladas::NUMERIC / NULLIF(mv.total_reservas, 0)) * 100,
    2
  ) AS pct_cancelacion,
  mv.ingreso_efectivo,
  mv.ingreso_perdido_cancelacion,
  SUM(mv.ingreso_efectivo) OVER (
    PARTITION BY mv.aerolinea
    ORDER BY mv.fecha_salida, mv.numero_vuelo
  ) AS acumulado_ingreso_aerolinea,
  RANK() OVER (
    PARTITION BY mv.aerolinea
    ORDER BY mv.ingreso_efectivo DESC
  ) AS ranking_ingreso_en_aerolinea,
  COALESCE(eha.total_inspecciones, 0) AS total_inspecciones_avion,
  eha.ultima_inspeccion,
  COALESCE(eha.hangares_asociados, 'Sin registro en hangar') AS hangares_asociados
FROM metricas_vuelo mv
LEFT JOIN estado_hangar_avion eha
  ON eha.avion_id = mv.avion_id
ORDER BY
  mv.aerolinea,
  ranking_ingreso_en_aerolinea;
