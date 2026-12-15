# Módulo Saber Pro (Esquema Dimensional / Estrella)

Modelo analítico en PostgreSQL estructurado como esquema en estrella para consultar métricas y promedios de pruebas Saber Pro, acompañado de tablas de apoyo/carga para trazabilidad ETL.

---

## Estructura de Archivos

- `tablas/01_tablas_saberpro_completo.sql`: Tablas dimensionales (`dim_*`), tabla de hechos (`fact_saberpro`), tablas auxiliares/origen (`ies`, `programas_ies`, `saberpro_2012_2014`) e índices.
- `funciones/02_funciones_saberpro.sql`: Función `fn_promedio_institucion_periodo` para calcular el promedio general ponderado por cantidad de estudiantes.
- `triggers/03_triggers_saberpro.sql`: Validación en `fact_saberpro` para que los conteos por módulo no superen `numero_estu` cuando ambos están presentes.

---

## Enfoque de Modelado

- **OLAP / Estrella:** Separa las métricas cuantitativas (`numero_estu*`, `media_*`) en `fact_saberpro` de los contextos descriptivos (`dim_estudiantes`, `dim_instituciones`, `dim_programas`, `dim_lugares`, `dim_pruebas`, `dim_tiempo`).
- **Trazabilidad de origen:** Conserva las tablas base de carga para auditar o reprocesar datos crudos sin contaminar el modelo dimensional.

---

## Orden de Ejecución

1. `tablas/01_tablas_saberpro_completo.sql`
2. `funciones/02_funciones_saberpro.sql`
3. `triggers/03_triggers_saberpro.sql`
