# Módulo Aeropuerto (`AeropuertoCamperoDB`)

Modelo transaccional en PostgreSQL para la gestión operativa de un aeropuerto: usuarios, aerolíneas, flota, tripulación, hangares e inspecciones, vuelos, pasajeros y reservas.

---

## Estructura de Archivos

- `tablas/01_tablas_aeropuerto_completo.sql`: Tablas principales, llaves primarias/foráneas, restricciones `CHECK` y `UNIQUE`, e índices de consulta.
- `funciones/02_funciones_aeropuerto.sql`: Funciones `PL/pgSQL` para validar disponibilidad de hangares, evitar vuelos en aviones con inspección activa y controlar asientos por vuelo.
- `triggers/03_triggers_aeropuerto.sql`: Disparadores (`BEFORE INSERT OR UPDATE`) asociados a las funciones de validación.

---

## Reglas de Negocio Clave

- **Disponibilidad de hangares:** Evita programar dos inspecciones con fechas solapadas en el mismo hangar y actualiza `actualizado_en`.
- **Flota vs. mantenimiento:** Bloquea la asignación de un vuelo a un avión que tenga una inspección en hangar en el rango de fechas del vuelo.
- **Asientos únicos por vuelo:** Impide asignar el mismo `codigo_asiento` a dos reservas activas (`estado_reserva <> 'CANCELADA'`) en el mismo `vuelo_id`.
- **Rutas y fechas válidas:** Garantiza `origen <> destino` y `fecha_llegada >= fecha_salida`.

---

## Orden de Ejecución

1. `tablas/01_tablas_aeropuerto_completo.sql`
2. `funciones/02_funciones_aeropuerto.sql`
3. `triggers/03_triggers_aeropuerto.sql`
