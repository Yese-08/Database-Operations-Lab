# Módulo de Gobernanza, Saneamiento y Conciliación de Datos (ETL)

Pipeline automatizado diseñado para interceptar, auditar y depurar lotes de facturación y transacciones financieras provenientes de fuentes externas antes de su inserción en las tablas maestras de producción.

---

## Problema de Negocio Resuelto

En operaciones con múltiples canales de venta o integración de sistemas externos, los archivos de entrada suelen presentar registros duplicados por reintentos de red, identificaciones fiscales mal formateadas, montos negativos no autorizados o fechas inconsistentes. Cargar esta información directamente corrompe los reportes financieros y descuadra la contabilidad.

## Arquitectura del Flujo de Datos

```text
[Archivo Crudo CSV/ERP] 
        │
        ▼
[03_data_quality_validator.py] ──► Validación de estructura y tipos de datos (Python/Pandas)
        │
        ▼
[stg_facturacion_cruda]        ──► Carga en área temporal sin restricciones (PostgreSQL)
        │
        ▼
[02_reconciliation_deduplication.sql] ──► Deduplicación (Window Functions) + Reglas de Negocio
        │
        ├──► [prod_facturacion_limpia]   (Registros validados listos para operación)
        └──► [audit_rechazos_calidad]    (Trazabilidad exacta del motivo de rechazo)
```

## Capacidades Técnicas Demostradas

* **Deduplicación Determinística:** Uso de expresiones de tabla común (`CTE`) y funciones de ventana (`ROW_NUMBER() OVER (PARTITION BY ...)`) para conservar únicamente la versión más reciente y válida de cada transacción.
* **Aislamiento de Errores (Quarantine Pattern):** Los registros corruptos no detienen la operación completa; se desvían automáticamente a una tabla de auditoría con su código de error específico para revisión operativa.
* **Atomicidad Transaccional:** Ejecución encapsulada dentro de bloques `PL/pgSQL` con manejo de excepciones para garantizar que no queden cargas a medias.

## Contenido del Módulo

* `01_schema_staging_production.sql`: Definición DDL de tablas de *staging*, producción y auditoría de calidad.
* `02_reconciliation_deduplication.sql`: Lógica SQL de transformación, limpieza y conciliación.
* `03_data_quality_validator.py`: Orquestador en Python para pre-validación de archivos e ingesta controlada.
