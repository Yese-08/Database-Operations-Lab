-- 1. Valida stock disponible y descuenta unidades al insertar una línea de venta
CREATE OR REPLACE FUNCTION fn_validar_y_descontar_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  stock_actual INT;
BEGIN
  SELECT stock INTO stock_actual
  FROM productos
  WHERE id = NEW.producto_id
  FOR UPDATE;

  IF stock_actual IS NULL THEN
    RAISE EXCEPTION 'El producto % no existe', NEW.producto_id;
  END IF;

  IF stock_actual < NEW.cantidad THEN
    RAISE EXCEPTION 'Stock insuficiente para el producto %: disponible %, solicitado %',
      NEW.producto_id, stock_actual, NEW.cantidad;
  END IF;

  UPDATE productos
  SET stock = stock - NEW.cantidad
  WHERE id = NEW.producto_id;

  RETURN NEW;
END;
$$;

-- 2. Ajusta el stock en productos si se actualiza o elimina un detalle de venta
CREATE OR REPLACE FUNCTION fn_ajustar_stock_cambio_detalle()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  diferencia_cant INT;
  stock_actual INT;
BEGIN
  IF TG_OP = 'DELETE' THEN
    UPDATE productos
    SET stock = stock + OLD.cantidad
    WHERE id = OLD.producto_id;
    RETURN OLD;
  ELSIF TG_OP = 'UPDATE' THEN
    IF NEW.producto_id = OLD.producto_id THEN
      diferencia_cant := NEW.cantidad - OLD.cantidad;
      IF diferencia_cant > 0 THEN
        SELECT stock INTO stock_actual
        FROM productos
        WHERE id = NEW.producto_id
        FOR UPDATE;

        IF stock_actual < diferencia_cant THEN
          RAISE EXCEPTION 'Stock insuficiente para ampliar cantidad en producto %: extra requerido %, disponible %',
            NEW.producto_id, diferencia_cant, stock_actual;
        END IF;

        UPDATE productos
        SET stock = stock - diferencia_cant
        WHERE id = NEW.producto_id;
      ELSIF diferencia_cant < 0 THEN
        UPDATE productos
        SET stock = stock + ABS(diferencia_cant)
        WHERE id = NEW.producto_id;
      END IF;
    ELSE
      -- Si cambió el producto, devuelve stock al anterior y descuenta del nuevo
      UPDATE productos
      SET stock = stock + OLD.cantidad
      WHERE id = OLD.producto_id;

      SELECT stock INTO stock_actual
      FROM productos
      WHERE id = NEW.producto_id
      FOR UPDATE;

      IF stock_actual < NEW.cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente para el nuevo producto %: disponible %, solicitado %',
          NEW.producto_id, stock_actual, NEW.cantidad;
      END IF;

      UPDATE productos
      SET stock = stock - NEW.cantidad
      WHERE id = NEW.producto_id;
    END IF;
    RETURN NEW;
  END IF;

  RETURN NULL;
END;
$$;

-- 3. Recalcula el total de la cabecera en ventas a partir de detalle_venta
CREATE OR REPLACE FUNCTION fn_recalcular_total_venta()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_venta_id INT;
  nuevo_total NUMERIC(12,2);
BEGIN
  v_venta_id := COALESCE(NEW.venta_id, OLD.venta_id);

  SELECT COALESCE(SUM(cantidad * precio_unitario), 0)::NUMERIC(12,2)
  INTO nuevo_total
  FROM detalle_venta
  WHERE venta_id = v_venta_id;

  UPDATE ventas
  SET total = nuevo_total
  WHERE id = v_venta_id;

  RETURN COALESCE(NEW, OLD);
END;
$$;
