CREATE TABLE dim_estudiantes (
  id_estudiante SERIAL PRIMARY KEY,
  estuconsecutivo VARCHAR(40),
  estu_genero VARCHAR(20),
  estu_estrato VARCHAR(20),
  estu_nivel_sisben VARCHAR(30),
  estu_ing_fmliar_mensual VARCHAR(60),
  estu_rango_edad VARCHAR(30),
  estu_estado_civil_nom VARCHAR(40),
  estu_discapacidad VARCHAR(60),
  estu_sn_vive_flia VARCHAR(10),
  estu_sn_pers_cargo VARCHAR(10),
  estu_max_nivel_educa_padres VARCHAR(80),
  estu_ocup_padre VARCHAR(80),
  estu_ocup_madre VARCHAR(80),
  estu_condicion_vivienda VARCHAR(80),
  estu_condicion_vive VARCHAR(80),
  estu_condicion_electrodomesticos VARCHAR(120),
  estu_condicion_tic VARCHAR(120),
  estu_sn_trabaja VARCHAR(10)
);

CREATE TABLE dim_instituciones (
  id_institucion SERIAL PRIMARY KEY,
  inst_cod_institucion VARCHAR(20),
  inst_nombre_institucion VARCHAR(160),
  inst_origen VARCHAR(50),
  inst_caracter_academico VARCHAR(80),
  inst_origen_general VARCHAR(50),
  inst_acreditada VARCHAR(30)
);

CREATE TABLE dim_lugares (
  id_lugar SERIAL PRIMARY KEY,
  inst_prgm_municipio VARCHAR(100),
  inst_prgm_dpto VARCHAR(100),
  inst_prgm_zonageo VARCHAR(50)
);

CREATE TABLE dim_programas (
  id_programa SERIAL PRIMARY KEY,
  prgrm_prac_id_academico VARCHAR(40),
  prgm_academico VARCHAR(160),
  prgrm_nivel_academico VARCHAR(80),
  prgm_metodologia VARCHAR(50),
  prgrm_nucleo_pregrado VARCHAR(120),
  prgrm_area_conoc VARCHAR(120),
  prgrm_cod_grupo_ref VARCHAR(30),
  prgrm_grupo_referencia VARCHAR(140),
  prgrm_area_grupo_referencia VARCHAR(120),
  prgm_acreditado VARCHAR(30)
);

CREATE TABLE dim_pruebas (
  id_prueba SERIAL PRIMARY KEY,
  cod_estuconsecutivo VARCHAR(40),
  cod_aplicacion VARCHAR(40),
  mod_sn_lectura_critica VARCHAR(10),
  mod_sn_comunica_escrita VARCHAR(10),
  mod_sn_razona_cuantitativo VARCHAR(10),
  mod_sn_ingles VARCHAR(10),
  mod_sn_comp_ciudadanas VARCHAR(10),
  mod_lectura_critica_desemp VARCHAR(40),
  mod_comunica_escrita_desemp VARCHAR(40),
  mod_razona_cuantitativo_desemp VARCHAR(40),
  mod_ingles_desemp VARCHAR(40),
  mod_comp_ciudadanas_desemp VARCHAR(40)
);

CREATE TABLE dim_tiempo (
  id_tiempo SERIAL PRIMARY KEY,
  prueba VARCHAR(40),
  semestre_prue VARCHAR(20),
  ano_prue VARCHAR(10)
);

CREATE TABLE fact_saberpro (
  id_estudiante INT NOT NULL REFERENCES dim_estudiantes(id_estudiante) ON UPDATE CASCADE ON DELETE RESTRICT,
  id_institucion INT NOT NULL REFERENCES dim_instituciones(id_institucion) ON UPDATE CASCADE ON DELETE RESTRICT,
  id_programa INT NOT NULL REFERENCES dim_programas(id_programa) ON UPDATE CASCADE ON DELETE RESTRICT,
  id_lugar INT NOT NULL REFERENCES dim_lugares(id_lugar) ON UPDATE CASCADE ON DELETE RESTRICT,
  id_prueba INT NOT NULL REFERENCES dim_pruebas(id_prueba) ON UPDATE CASCADE ON DELETE RESTRICT,
  id_tiempo INT NOT NULL REFERENCES dim_tiempo(id_tiempo) ON UPDATE CASCADE ON DELETE RESTRICT,
  cod_consecutivo VARCHAR(40),
  numero_estu INT CHECK (numero_estu IS NULL OR numero_estu >= 0),
  numero_estu_lectura_critica INT CHECK (numero_estu_lectura_critica IS NULL OR numero_estu_lectura_critica >= 0),
  numero_estu_comunica_escrita INT CHECK (numero_estu_comunica_escrita IS NULL OR numero_estu_comunica_escrita >= 0),
  numero_estu_razona_cuantitativo INT CHECK (numero_estu_razona_cuantitativo IS NULL OR numero_estu_razona_cuantitativo >= 0),
  numero_estu_ingles INT CHECK (numero_estu_ingles IS NULL OR numero_estu_ingles >= 0),
  numero_estu_comp_ciudadanas INT CHECK (numero_estu_comp_ciudadanas IS NULL OR numero_estu_comp_ciudadanas >= 0),
  media_general NUMERIC(4,1) CHECK (media_general IS NULL OR media_general >= 0),
  media_mod_lectura_critica NUMERIC(4,1) CHECK (media_mod_lectura_critica IS NULL OR media_mod_lectura_critica >= 0),
  media_mod_comunica_escrita NUMERIC(4,1) CHECK (media_mod_comunica_escrita IS NULL OR media_mod_comunica_escrita >= 0),
  media_mod_razona_cuantitativo NUMERIC(4,1) CHECK (media_mod_razona_cuantitativo IS NULL OR media_mod_razona_cuantitativo >= 0),
  media_mod_ingles NUMERIC(4,1) CHECK (media_mod_ingles IS NULL OR media_mod_ingles >= 0),
  media_mod_comp_ciudadanas NUMERIC(4,1) CHECK (media_mod_comp_ciudadanas IS NULL OR media_mod_comp_ciudadanas >= 0),
  PRIMARY KEY (id_estudiante, id_institucion, id_programa, id_lugar, id_prueba, id_tiempo)
);

-- Tablas auxiliares / de carga origen conservadas para trazabilidad ETL
CREATE TABLE ies (
  inst_cod_institucion VARCHAR(10) PRIMARY KEY,
  nombre_institucion VARCHAR(150) NOT NULL,
  inst_origen VARCHAR(50)
);

CREATE TABLE programas_ies (
  codigo_inst VARCHAR(10),
  nombre_inst VARCHAR(150),
  programa_inst VARCHAR(160),
  modalidad VARCHAR(60)
);

CREATE TABLE saberpro_2012_2014 (
  estuconsecutivo TEXT,
  estu_cod_aplicacion TEXT,
  estu_genero TEXT,
  estu_nacimiento_dia TEXT,
  estu_nacimiento_mes TEXT,
  estu_nacimiento_anno TEXT,
  estu_pais_reside TEXT,
  estu_estado_civil TEXT,
  estu_disc_invidente TEXT,
  estu_disc_sordo_con_interprete TEXT,
  estu_disc_sordo_sin_interprete TEXT,
  estu_disc_motriz TEXT,
  estu_disc_sordo_ceguera TEXT,
  estu_zona TEXT,
  estu_anno_egreso TEXT,
  econ_area_vive TEXT,
  estu_reside_codmpio TEXT,
  estu_exam_codmpio_presentacion TEXT,
  estu_exam_mpio_presentacion TEXT,
  estu_exam_dpto_presentacion TEXT,
  estu_exam_cod TEXT,
  estu_exam_nombre TEXT,
  inst_cod_institucion TEXT,
  inst_nombre_institucion TEXT,
  inst_origen TEXT,
  inst_caracter_academico TEXT,
  estu_prac_id_prgrm_academico TEXT,
  estu_prgm_academico TEXT,
  estu_nivel_prgm_academico TEXT,
  estu_metodo_prgm TEXT,
  dipo_codigomunicipio TEXT,
  inst_cod_jornada TEXT,
  estu_area_conoc TEXT,
  estu_nucleo_pregrado TEXT,
  estu_grupo_referencia TEXT,
  estu_cod_grupo_ref TEXT,
  estu_semestre_cursa TEXT,
  estu_pje_creditos TEXT,
  inst_vlr_matricula_ant TEXT,
  estu_sn_matricula_propio TEXT,
  estu_sn_matricula_padres TEXT,
  estu_sn_matricula_beca TEXT,
  estu_sn_matricula_credito TEXT,
  estu_titulo_bto TEXT,
  estu_exam_semestre_pretacion TEXT,
  estu_exam_anno_presentacion TEXT,
  estu_hogar_actual TEXT,
  fami_num_pers_grup_fam TEXT,
  estu_sn_cabeza_fmlia TEXT,
  fami_num_pers_cargo TEXT,
  fami_cod_educa_padre TEXT,
  fami_cod_educa_madre TEXT,
  fami_sn_lee_escribe_padre TEXT,
  fami_sn_lee_escribe_madre TEXT,
  fami_cod_ocup_padre TEXT,
  fami_cod_ocup_madre TEXT,
  estu_estrato TEXT,
  fami_num_hermanos TEXT,
  fami_nivel_hermano TEXT,
  econ_cuartos TEXT,
  fami_nivel_sisben TEXT,
  econ_material_pisos TEXT,
  econ_sn_televisor TEXT,
  econ_sn_motocicleta TEXT,
  econ_sn_energia TEXT,
  econ_sn_acueducto TEXT,
  econ_sn_alcantarillado TEXT,
  econ_sn_aseo TEXT,
  econ_sn_estufa TEXT,
  econ_sn_telefonia TEXT,
  econ_sn_internet TEXT,
  econ_sn_servicio_tv TEXT,
  econ_sn_computador TEXT,
  econ_sn_celular TEXT,
  econ_sn_dvd TEXT,
  econ_sn_lavadora TEXT,
  econ_sn_microondas TEXT,
  econ_sn_automovil TEXT,
  econ_sn_horno TEXT,
  econ_sn_nevera TEXT,
  infa_dormitorios TEXT,
  fami_ing_fmliar_mensual TEXT,
  estu_trabaja TEXT,
  estu_horas_trabajo TEXT,
  estu_otro_idioma_lee TEXT,
  estu_otro_idioma_habla TEXT,
  estu_nivel_postgrado TEXT,
  estu_etnia TEXT,
  mod_lectura_critica TEXT,
  mod_comunica_escrita_punt TEXT,
  mod_comunica_escrita_desem TEXT,
  mod_razona_cuantitativo_punt TEXT,
  mod_ingles_punt TEXT,
  mod_ingles_desem TEXT,
  prueba TEXT,
  mod_comp_ciudadanas_punt TEXT
);

CREATE INDEX idx_fact_saberpro_tiempo ON fact_saberpro(id_tiempo);
CREATE INDEX idx_fact_saberpro_institucion ON fact_saberpro(id_institucion);
CREATE INDEX idx_fact_saberpro_programa ON fact_saberpro(id_programa);
CREATE INDEX idx_programas_ies_codigo_inst ON programas_ies(codigo_inst);
