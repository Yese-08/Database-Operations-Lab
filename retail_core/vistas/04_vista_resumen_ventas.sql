CREATE OR REPLACE VIEW vw_resumen_ventas AS
SELECT
  v.id AS venta_id,
  v.fecha,
  c.nombre AS cliente,
  c.correo,
  COUNT(dv.id) AS total_items,
  COALESCE(SUM(dv.cantidad), 0) AS total_unidades,
  v.total AS total_venta
FROM ventas v
JOIN clientes c ON c.id = v.cliente_id
LEFT JOIN detalle_venta dv ON dv.venta_id = v.id
GROUP BY v.id, v.fecha, c.nombre, c.correo, v.total
ORDER BY v.fecha DESC, v.id DESC;
