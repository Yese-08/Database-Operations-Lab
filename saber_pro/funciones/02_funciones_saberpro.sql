-- Calcula el promedio general ponderado por número de estudiantes de una institución en un año/semestre
CREATE OR REPLACE FUNCTION fn_promedio_institucion_periodo(
  p_id_institucion INT,
  p_ano_prue VARCHAR,
  p_semestre_prue VARCHAR
)
RETURNS NUMERIC(5,2)
LANGUAGE plpgsql
AS $$
DECLARE
  suma_ponderada NUMERIC(14,4);
  total_estudiantes NUMERIC(14,4);
BEGIN
  SELECT
    COALESCE(SUM(f.media_general * COALESCE(f.numero_estu, 1)), 0),
    COALESCE(SUM(COALESCE(f.numero_estu, 1)), 0)
  INTO suma_ponderada, total_estudiantes
  FROM fact_saberpro f
  JOIN dim_tiempo t ON t.id_tiempo = f.id_tiempo
  WHERE f.id_institucion = p_id_institucion
    AND f.media_general IS NOT NULL
    AND t.ano_prue = p_ano_prue
    AND t.semestre_prue = p_semestre_prue;

  IF total_estudiantes = 0 THEN
    RETURN NULL;
  END IF;

  RETURN ROUND((suma_ponderada / total_estudiantes)::NUMERIC, 2);
END;
$$;
