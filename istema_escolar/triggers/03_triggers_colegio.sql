CREATE TRIGGER trg_validar_nota_mismo_curso
BEFORE INSERT OR UPDATE OF estudiante_id, evaluacion_id ON nota
FOR EACH ROW
EXECUTE FUNCTION fn_validar_nota_mismo_curso();
