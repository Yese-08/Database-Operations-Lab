# Módulo Retail Core (`postgresql-retail-core-db`)

Modelo transaccional de inventario y ventas en PostgreSQL con control automático de stock, recálculo del total de venta y vista de resumen operativo.

---

## Estructura de Archivos

- `tablas/01_tablas_retail_core.sql`: Tablas `clientes`, `proveedores`, `productos`, `ventas` y `detalle_venta`, restricciones de integridad e índices.
- `funciones/02_funciones_retail_core.sql`: Funciones `PL/pgSQL` para validar/descontar stock, ajustar existencias ante cambios en el detalle y recalcular `ventas.total`.
- `triggers/03_triggers_retail_core.sql`: Triggers asociados a inserciones, actualizaciones y eliminaciones en `detalle_venta`.
- `vistas/04_vista_resumen_ventas.sql`: Vista `vw_resumen_ventas` con métricas consolidadas por venta y cliente.

---

## Reglas de Negocio Clave

- **Control de inventario con bloqueo de fila:** Bloquea el registro del producto (`FOR UPDATE`), verifica que haya stock suficiente antes de vender y evita dejar existencias negativas.
- **Sincronización del total:** Cada alta, edición o borrado en `detalle_venta` recalcula `ventas.total` a partir de `cantidad * precio_unitario`.
- **Integridad referencial:** Protege catálogos maestros (`clientes`, `proveedores`, `productos`) frente a eliminaciones indebidas y elimina en cascada los detalles al borrar una venta.

---

## Orden de Ejecución

1. `tablas/01_tablas_retail_core.sql`
2. `funciones/02_funciones_retail_core.sql`
3. `triggers/03_triggers_retail_core.sql`
4. `vistas/04_vista_resumen_ventas.sql`
