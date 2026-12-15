# Enterprise Database Operations & Reliability Engineering

Arquitectura relacional y dimensional, gobernanza de datos y automatización transaccional en **PostgreSQL**, orientadas a roles de **DBA Junior**, **Backend** y **Data Engineering**.

Este repositorio reúne modelos de datos normalizados y analíticos, reglas de integridad en `PL/pgSQL` y pipelines de saneamiento y conciliación diseñados para proteger la consistencia de la información antes y durante su operación.

---

## Módulos del Repositorio

| Módulo | Enfoque | Stack Tecnológico | Capacidades Implementadas |
| :--- | :--- | :--- | :--- |
| **[`gobernanza_facturacion/`](./gobernanza_facturacion)** | Gobernanza y Calidad de Datos | `PostgreSQL` `PL/pgSQL` `Python` `Pandas` | Carga en *staging*, aislamiento de errores (*quarantine* + `JSONB`), deduplicación con funciones de ventana (`ROW_NUMBER`) e idempotencia. |
| **[`retail_core/`](./retail_core)** | Operación Transaccional (`OLTP`) | `PostgreSQL` `PL/pgSQL` `Triggers` `Views` | Control de inventario con bloqueo de fila (`FOR UPDATE`), validación de stock, ajuste ante cambios de detalle y recálculo de totales. |
| **[`aeropuerto/`](./aeropuerto)** | Operación Transaccional (`OLTP`) | `PostgreSQL` `PL/pgSQL` `Triggers` | Gestión de flota, vuelos, pasajeros y reservas; prevención de cruces de fechas en hangares, vuelos en mantenimiento y asientos duplicados. |
| **[`colegio/`](./colegio)** | Operación Transaccional (`OLTP`) | `PostgreSQL` `PL/pgSQL` `Triggers` | Modelado académico con evaluaciones ponderadas por porcentaje, validación de coherencia curso-asignatura y cálculo de notas definitivas. |
| **[`saberpro/`](./saberpro)** | Analítica Dimensional (`OLAP`) | `PostgreSQL` `SQL` `PL/pgSQL` | Esquema en estrella (`fact_saberpro` y dimensiones `dim_*`), tablas de trazabilidad de carga y cálculo de promedios ponderados. |

---

## Estándares de Ingeniería Implementados

- **Integridad de Datos y Reglas de Negocio:** Uso de `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK` y funciones/triggers en `PL/pgSQL` para proteger reglas críticas directamente en el motor.
- **Trazabilidad y Aislamiento de Anomalías:** Registro de rechazos y duplicados en tablas de auditoría sin abortar el procesamiento de registros válidos.
- **Separación por Capas y Ramas:** Organización modular por dominio y separación de objetos SQL (`tablas/`, `funciones/`, `triggers/`, `vistas/`) con flujo de ramas (`main`, `feat/db-schema-creation`, y etapas posteriores de pruebas, consultas y optimización).

---

## Arquitectura General del Entorno

```text
├── aeropuerto/                  # Gestión operativa aeroportuaria (OLTP)
├── colegio/                     # Sistema académico y notas ponderadas (OLTP)
├── retail_core/                 # Inventario, ventas y control de stock (OLTP)
├── saberpro/                    # Esquema en estrella y métricas analíticas (OLAP)
├── gobernanza_facturacion/      # Pipeline ETL, conciliación y cuarentena de datos
└── README.md
