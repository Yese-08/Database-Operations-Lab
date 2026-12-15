CREATE TRIGGER trg_validar_y_descontar_stock
BEFORE INSERT ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_validar_y_descontar_stock();

CREATE TRIGGER trg_ajustar_stock_cambio_detalle
AFTER UPDATE OF producto_id, cantidad OR DELETE ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_ajustar_stock_cambio_detalle();

CREATE TRIGGER trg_recalcular_total_venta
AFTER INSERT OR UPDATE OF cantidad, precio_unitario, venta_id OR DELETE ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_recalcular_total_venta();
