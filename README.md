# Enterprise Database Operations & Reliability Engineering

Arquitectura, gobernanza, afinamiento de rendimiento (*Query Tuning*) y continuidad operativa para entornos de bases de datos empresariales en **PostgreSQL**, **MySQL** y **SQL Server**.

Este repositorio centraliza soluciones de producción diseñadas para garantizar la integridad transaccional, automatizar el saneamiento de datos críticos y asegurar la disponibilidad del servicio bajo acuerdos de nivel de servicio (SLA).

---

## Portafolio de Soluciones en Producción

| Módulo | Área Operativa | Stack Tecnológico | Impacto Técnico y de Negocio |
| :--- | :--- | :--- | :--- |
| **[`data-governance-etl/`](./data-governance-etl)** | Gobernanza y Calidad de Datos | `PostgreSQL` `Python` `Pandas` `SQL` | Detección automatizada de anomalías, eliminación de duplicados y conciliación financiera previo a la carga en producción. |
| **[`core-db-architecture-tuning/`](./core-db-architecture-tuning)** | Arquitectura y Rendimiento | `PostgreSQL` `PL/pgSQL` `Indexing` | Modelado transaccional (3FN), trazabilidad mediante *Triggers* de auditoría y reducción de latencia mediante análisis de planes de ejecución (`EXPLAIN ANALYZE`). |
| **[`disaster-recovery-monitoring/`](./disaster-recovery-monitoring)** | Continuidad de Negocio (DRP) | `PowerShell` `Bash` `SQL` `pg_dump` | Automatización de respaldos con políticas de retención, diagnóstico de bloqueos (*deadlocks*) y protocolos de restauración ante fallos. |

---

## Estándares de Ingeniería Implementados

* **Integridad Transaccional:** Control explícito de transacciones (`BEGIN`, `COMMIT`, `ROLLBACK`) y manejo de excepciones para evitar corrupción de datos ante fallos parciales.
* **Trazabilidad y Auditoría:** Registro automático de operaciones DML (`INSERT`, `UPDATE`, `DELETE`) con captura de usuario, marca de tiempo y valores previos/posteriores.
* **Optimización Basada en Evidencia:** Diagnóstico de cuellos de botella mediante lectura de planes de ejecución, uso estratégico de índices compuestos/parciales y refactorización de subconsultas.
* **Automatización Operativa:** Eliminación de tareas manuales recurrentes mediante scripts desatendidos con generación de *logs* de ejecución.

---

## Arquitectura General del Entorno

```text
Enterprise-DB-Operations/
├── data-governance-etl/             # Pipelines de validación, limpieza y conciliación de datos
├── core-db-architecture-tuning/     # Esquemas relacionales, procedimientos almacenados y benchmarks
└── disaster-recovery-monitoring/    # Scripts de respaldo automatizado, monitoreo y planes DRP
```

---

## Contacto Profesional

* **Perfil:** Yesenia Castro — Ingeniera de Sistemas 
* **correo:** yesecastro08@gmail.com
