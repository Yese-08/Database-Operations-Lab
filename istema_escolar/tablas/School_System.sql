CREATE TABLE nivel_academico (
  id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE profesor (
  id BIGSERIAL PRIMARY KEY,
  numero_identificacion VARCHAR(50) NOT NULL UNIQUE,
  nombre VARCHAR(120) NOT NULL,
  apellido VARCHAR(120) NOT NULL,
  correo_institucional VARCHAR(150) NOT NULL UNIQUE,
  telefono VARCHAR(30),
  estado BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE curso (
  id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(40) NOT NULL,
  jornada VARCHAR(20),
  nivel_academico_id BIGINT NOT NULL REFERENCES nivel_academico(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  director_grado_id BIGINT UNIQUE REFERENCES profesor(id) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT uq_curso_nombre_jornada_nivel UNIQUE (nombre, jornada, nivel_academico_id)
);

CREATE TABLE estudiante (
  id BIGSERIAL PRIMARY KEY,
  tipo_documento_identidad VARCHAR(20) NOT NULL,
  numero_documento VARCHAR(50) NOT NULL UNIQUE,
  nombre_completo VARCHAR(150) NOT NULL,
  apellidos_completos VARCHAR(150) NOT NULL,
  fecha_nacimiento DATE NOT NULL,
  genero_sexo VARCHAR(20) NOT NULL,
  tipo_sangre VARCHAR(10),
  nacionalidad VARCHAR(60) NOT NULL,
  ciudad_residencia VARCHAR(100) NOT NULL,
  direccion_residencia VARCHAR(200) NOT NULL,
  telefono_celular VARCHAR(30) NOT NULL,
  telefono_secundario VARCHAR(30),
  correo_institucional VARCHAR(150) NOT NULL UNIQUE,
  condiciones_medicas_relevantes VARCHAR(300),
  contacto_emergencia_nombre VARCHAR(120) NOT NULL,
  contacto_emergencia_parentesco VARCHAR(50) NOT NULL,
  contacto_emergencia_telefono VARCHAR(30) NOT NULL,
  fecha_ingreso DATE NOT NULL,
  fecha_matricula DATE NOT NULL,
  estado BOOLEAN NOT NULL DEFAULT TRUE,
  curso_id BIGINT NOT NULL REFERENCES curso(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_estudiante_fechas CHECK (fecha_matricula >= fecha_ingreso)
);

CREATE TABLE asignatura (
  id BIGSERIAL PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  curso_id BIGINT NOT NULL REFERENCES curso(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  profesor_id BIGINT NOT NULL REFERENCES profesor(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT uq_asignatura_curso_nombre UNIQUE (curso_id, nombre)
);

-- Ítems de evaluación de cada asignatura (ej: quiz1, quiz2, taller1, taller2, proyecto)
CREATE TABLE evaluacion_asignatura (
  id BIGSERIAL PRIMARY KEY,
  asignatura_id BIGINT NOT NULL REFERENCES asignatura(id) ON UPDATE CASCADE ON DELETE CASCADE,
  periodo VARCHAR(60) NOT NULL,
  nombre VARCHAR(80) NOT NULL,
  porcentaje NUMERIC(5,2) NOT NULL CHECK (porcentaje > 0 AND porcentaje <= 100),
  CONSTRAINT uq_evaluacion_asignatura_periodo_nombre UNIQUE (asignatura_id, periodo, nombre)
);

-- Calificación del estudiante en cada evaluación
CREATE TABLE nota (
  id BIGSERIAL PRIMARY KEY,
  estudiante_id BIGINT NOT NULL REFERENCES estudiante(id) ON UPDATE CASCADE ON DELETE CASCADE,
  evaluacion_id BIGINT NOT NULL REFERENCES evaluacion_asignatura(id) ON UPDATE CASCADE ON DELETE CASCADE,
  calificacion NUMERIC(4,2) NOT NULL CHECK (calificacion >= 0 AND calificacion <= 5.00),
  CONSTRAINT uq_nota_estudiante_evaluacion UNIQUE (estudiante_id, evaluacion_id)
);

CREATE TABLE usuario (
  id BIGSERIAL PRIMARY KEY,
  usuario VARCHAR(100) NOT NULL UNIQUE,
  contrasena VARCHAR(255) NOT NULL,
  rol VARCHAR(30) NOT NULL,
  estado BOOLEAN NOT NULL DEFAULT TRUE,
  cod_recuperacion VARCHAR(255),
  cod_recu_expiracion TIMESTAMP,
  estudiante_id BIGINT UNIQUE REFERENCES estudiante(id) ON UPDATE CASCADE ON DELETE CASCADE,
  profesor_id BIGINT UNIQUE REFERENCES profesor(id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_usuario_vinculo_max_uno CHECK (
    NOT (estudiante_id IS NOT NULL AND profesor_id IS NOT NULL)
  )
);

CREATE INDEX idx_estudiante_curso ON estudiante(curso_id);
CREATE INDEX idx_asignatura_curso ON asignatura(curso_id);
CREATE INDEX idx_asignatura_profesor ON asignatura(profesor_id);
CREATE INDEX idx_evaluacion_asignatura_periodo ON evaluacion_asignatura(asignatura_id, periodo);
CREATE INDEX idx_nota_estudiante ON nota(estudiante_id);
CREATE INDEX idx_nota_evaluacion ON nota(evaluacion_id);
