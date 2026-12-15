# Módulo Colegio (`School_System`)

Modelo académico transaccional en PostgreSQL para administrar niveles académicos, cursos, docentes, estudiantes, asignaturas, evaluaciones ponderadas por porcentaje, calificaciones y cuentas de usuario.

---

## Estructura de Archivos

- `tablas/01_tablas_colegio_completo.sql`: Definición de tablas normalizadas, relaciones, restricciones e índices.
- `funciones/02_funciones_colegio.sql`: Validación de coherencia entre estudiante y asignatura, y función `fn_calcular_definitiva` para calcular la nota definitiva ponderada.
- `triggers/03_triggers_colegio.sql`: Trigger que impide registrar una nota de un estudiante en una evaluación de otro curso distinto al suyo.

---

## Reglas de Negocio Clave

- **Múltiples evaluaciones y porcentajes:** Cada asignatura define sus ítems de evaluación por período (`evaluacion_asignatura`) con su porcentaje de peso; un estudiante puede registrar varias notas en la misma asignatura y repetir valores numéricos libremente.
- **Cálculo de definitiva:** `fn_calcular_definitiva(p_estudiante_id, p_asignatura_id, p_periodo)` pondera cada calificación según el porcentaje configurado en `evaluacion_asignatura`.
- **Cuenta de usuario acotada:** Evita que un registro en `usuario` apunte al mismo tiempo a `estudiante_id` y a `profesor_id`.

---

## Orden de Ejecución

1. `tablas/01_tablas_colegio_completo.sql`
2. `funciones/02_funciones_colegio.sql`
3. `triggers/03_triggers_colegio.sql`
