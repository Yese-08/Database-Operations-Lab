-- 1. Trigger function: valida que la asignatura de la evaluación pertenezca al curso del estudiante
CREATE OR REPLACE FUNCTION fn_validar_nota_mismo_curso()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  curso_est BIGINT;
  curso_asig BIGINT;
BEGIN
  SELECT curso_id INTO curso_est
  FROM estudiante
  WHERE id = NEW.estudiante_id;

  SELECT a.curso_id INTO curso_asig
  FROM evaluacion_asignatura ea
  JOIN asignatura a ON a.id = ea.asignatura_id
  WHERE ea.id = NEW.evaluacion_id;

  IF curso_est IS DISTINCT FROM curso_asig THEN
    RAISE EXCEPTION 'El estudiante % (curso %) no pertenece al curso % de la evaluación %',
      NEW.estudiante_id, curso_est, curso_asig, NEW.evaluacion_id;
  END IF;

  RETURN NEW;
END;
$$;

-- 2. Función de cálculo: devuelve la nota definitiva ponderada de un estudiante en una asignatura y período
CREATE OR REPLACE FUNCTION fn_calcular_definitiva(
  p_estudiante_id BIGINT,
  p_asignatura_id BIGINT,
  p_periodo VARCHAR
)
RETURNS NUMERIC(4,2)
LANGUAGE plpgsql
AS $$
DECLARE
  suma_ponderada NUMERIC(12,4);
  suma_porcentajes NUMERIC(12,4);
BEGIN
  SELECT
    COALESCE(SUM(n.calificacion * ea.porcentaje), 0),
    COALESCE(SUM(ea.porcentaje), 0)
  INTO suma_ponderada, suma_porcentajes
  FROM evaluacion_asignatura ea
  LEFT JOIN nota n
    ON n.evaluacion_id = ea.id
   AND n.estudiante_id = p_estudiante_id
  WHERE ea.asignatura_id = p_asignatura_id
    AND ea.periodo = p_periodo;

  IF suma_porcentajes = 0 THEN
    RETURN NULL;
  END IF;

  RETURN ROUND((suma_ponderada / suma_porcentajes)::NUMERIC, 2);
END;
$$;
