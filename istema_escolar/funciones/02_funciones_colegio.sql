-- Valida que la asignatura registrada en una nota pertenezca al mismo curso del estudiante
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

  SELECT curso_id INTO curso_asig
  FROM asignatura
  WHERE id = NEW.asignatura_id;

  IF curso_est IS DISTINCT FROM curso_asig THEN
    RAISE EXCEPTION 'El estudiante % (curso %) no pertenece al curso % de la asignatura %',
      NEW.estudiante_id, curso_est, curso_asig, NEW.asignatura_id;
  END IF;

  RETURN NEW;
END;
$$;
