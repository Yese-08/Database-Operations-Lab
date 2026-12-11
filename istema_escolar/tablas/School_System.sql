--
-- PostgreSQL database dump
--

-- Dumped from database version 16.3
-- Dumped by pg_dump version 16.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: asignatura; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.asignatura (
    id bigint NOT NULL,
    nombre character varying(255) NOT NULL,
    curso_id bigint NOT NULL,
    profesor_id bigint NOT NULL
);


ALTER TABLE public.asignatura OWNER TO postgres;

--
-- Name: asignatura_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.asignatura_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.asignatura_id_seq OWNER TO postgres;

--
-- Name: asignatura_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.asignatura_id_seq OWNED BY public.asignatura.id;


--
-- Name: curso; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.curso (
    id bigint NOT NULL,
    jornada character varying(15),
    nombre character varying(20) NOT NULL,
    nivel_academico bigint NOT NULL,
    director_grado bigint NOT NULL
);


ALTER TABLE public.curso OWNER TO postgres;

--
-- Name: curso_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.curso_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.curso_id_seq OWNER TO postgres;

--
-- Name: curso_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.curso_id_seq OWNED BY public.curso.id;


--
-- Name: estudiante; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.estudiante (
    id bigint NOT NULL,
    apellidos_completos character varying(150) NOT NULL,
    ciudad_residencia character varying(100) NOT NULL,
    condiciones_medicas_relevantes character varying(300),
    contacto_emergencia_nombre character varying(100) NOT NULL,
    contacto_emergencia_parentesco character varying(50) NOT NULL,
    contacto_emergencia_telefono character varying(20) NOT NULL,
    correo_institucional character varying(100) NOT NULL,
    direccion_residencia character varying(200) NOT NULL,
    estado boolean,
    fecha_nacimiento timestamp(6) without time zone NOT NULL,
    genero_sexo character varying(20) NOT NULL,
    nacionalidad character varying(50) NOT NULL,
    nombre_completo character varying(150) NOT NULL,
    numero_documento character varying(50) NOT NULL,
    telefono_celular character varying(20) NOT NULL,
    telefono_secundario character varying(20),
    tipo_documento_identidad character varying(20) NOT NULL,
    tipo_sangre character varying(5),
    fecha_ingreso timestamp(6) without time zone NOT NULL,
    fecha_matricula timestamp(6) without time zone NOT NULL,
    curso_id bigint NOT NULL
);


ALTER TABLE public.estudiante OWNER TO postgres;

--
-- Name: estudiante_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.estudiante_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.estudiante_id_seq OWNER TO postgres;

--
-- Name: estudiante_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.estudiante_id_seq OWNED BY public.estudiante.id;


--
-- Name: nivel_academico; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nivel_academico (
    id bigint NOT NULL,
    nombre character varying(255)
);


ALTER TABLE public.nivel_academico OWNER TO postgres;

--
-- Name: nivel_academico_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nivel_academico_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nivel_academico_id_seq OWNER TO postgres;

--
-- Name: nivel_academico_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nivel_academico_id_seq OWNED BY public.nivel_academico.id;


--
-- Name: nota; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nota (
    id bigint NOT NULL,
    calificacion double precision,
    periodo character varying(255) NOT NULL,
    asignatura_id bigint NOT NULL,
    estudiante_id bigint NOT NULL
);


ALTER TABLE public.nota OWNER TO postgres;

--
-- Name: nota_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nota_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nota_id_seq OWNER TO postgres;

--
-- Name: nota_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nota_id_seq OWNED BY public.nota.id;


--
-- Name: profesor; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.profesor (
    id bigint NOT NULL,
    apellido character varying(255) NOT NULL,
    correo_institucional character varying(255) NOT NULL,
    estado boolean,
    nombre character varying(255) NOT NULL,
    numero_identificacion character varying(255) NOT NULL,
    telefono character varying(255)
);


ALTER TABLE public.profesor OWNER TO postgres;

--
-- Name: profesor_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.profesor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.profesor_id_seq OWNER TO postgres;

--
-- Name: profesor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.profesor_id_seq OWNED BY public.profesor.id;


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario (
    id bigint NOT NULL,
    cod_recu_expiracion timestamp(6) without time zone,
    cod_recuperacion character varying(255),
    contrasena character varying(100) NOT NULL,
    estado boolean,
    rol character varying(20),
    usuario character varying(100) NOT NULL,
    id_student bigint,
    id_teacher bigint
);


ALTER TABLE public.usuario OWNER TO postgres;

--
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuario_id_seq OWNER TO postgres;

--
-- Name: usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuario_id_seq OWNED BY public.usuario.id;


--
-- Name: asignatura id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asignatura ALTER COLUMN id SET DEFAULT nextval('public.asignatura_id_seq'::regclass);


--
-- Name: curso id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curso ALTER COLUMN id SET DEFAULT nextval('public.curso_id_seq'::regclass);


--
-- Name: estudiante id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante ALTER COLUMN id SET DEFAULT nextval('public.estudiante_id_seq'::regclass);


--
-- Name: nivel_academico id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nivel_academico ALTER COLUMN id SET DEFAULT nextval('public.nivel_academico_id_seq'::regclass);


--
-- Name: nota id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nota ALTER COLUMN id SET DEFAULT nextval('public.nota_id_seq'::regclass);


--
-- Name: profesor id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profesor ALTER COLUMN id SET DEFAULT nextval('public.profesor_id_seq'::regclass);


--
-- Name: usuario id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id SET DEFAULT nextval('public.usuario_id_seq'::regclass);


--
-- Name: asignatura asignatura_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asignatura
    ADD CONSTRAINT asignatura_pkey PRIMARY KEY (id);


--
-- Name: curso curso_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curso
    ADD CONSTRAINT curso_pkey PRIMARY KEY (id);


--
-- Name: estudiante estudiante_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_pkey PRIMARY KEY (id);


--
-- Name: nivel_academico nivel_academico_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nivel_academico
    ADD CONSTRAINT nivel_academico_pkey PRIMARY KEY (id);


--
-- Name: nota nota_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nota
    ADD CONSTRAINT nota_pkey PRIMARY KEY (id);


--
-- Name: profesor profesor_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profesor
    ADD CONSTRAINT profesor_pkey PRIMARY KEY (id);


--
-- Name: usuario uk_3awkjy2qhpu7l64na37dhont6; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uk_3awkjy2qhpu7l64na37dhont6 UNIQUE (id_student);


--
-- Name: curso uk_krrn9swy49cw5wxi647yvp4ai; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curso
    ADD CONSTRAINT uk_krrn9swy49cw5wxi647yvp4ai UNIQUE (director_grado);


--
-- Name: estudiante uk_rs6nxl3fnxlosq7esh18x4db6; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT uk_rs6nxl3fnxlosq7esh18x4db6 UNIQUE (numero_documento);


--
-- Name: profesor uk_sh7flp968yhrf6o625b0tgaxr; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profesor
    ADD CONSTRAINT uk_sh7flp968yhrf6o625b0tgaxr UNIQUE (correo_institucional);


--
-- Name: profesor uk_sr0w5w1titbpyopp107gd7kl2; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.profesor
    ADD CONSTRAINT uk_sr0w5w1titbpyopp107gd7kl2 UNIQUE (numero_identificacion);


--
-- Name: usuario uk_t96vg5bcs9s1bicrta89chpyp; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT uk_t96vg5bcs9s1bicrta89chpyp UNIQUE (id_teacher);


--
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- Name: usuario fk696gx1bp71n1axn8am6i68lro; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk696gx1bp71n1axn8am6i68lro FOREIGN KEY (id_teacher) REFERENCES public.profesor(id);


--
-- Name: usuario fk91b1l9vdvbqh2ydqjjiwt1hlg; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT fk91b1l9vdvbqh2ydqjjiwt1hlg FOREIGN KEY (id_student) REFERENCES public.estudiante(id);


--
-- Name: curso fk9jv669oj0oaixatts0w8i6sfc; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curso
    ADD CONSTRAINT fk9jv669oj0oaixatts0w8i6sfc FOREIGN KEY (director_grado) REFERENCES public.profesor(id);


--
-- Name: curso fkcrrxeeiw62iicgwhi59dgs7ji; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curso
    ADD CONSTRAINT fkcrrxeeiw62iicgwhi59dgs7ji FOREIGN KEY (nivel_academico) REFERENCES public.nivel_academico(id);


--
-- Name: estudiante fkf3vm3thu6ei7gf33g1isi4o8g; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT fkf3vm3thu6ei7gf33g1isi4o8g FOREIGN KEY (curso_id) REFERENCES public.curso(id);


--
-- Name: asignatura fkjhllm9n76alli736cacvtl64u; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asignatura
    ADD CONSTRAINT fkjhllm9n76alli736cacvtl64u FOREIGN KEY (profesor_id) REFERENCES public.profesor(id);


--
-- Name: nota fkl1om7crs9kaglhtoq6ilcv9av; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nota
    ADD CONSTRAINT fkl1om7crs9kaglhtoq6ilcv9av FOREIGN KEY (asignatura_id) REFERENCES public.asignatura(id) ON DELETE CASCADE;


--
-- Name: nota fklq9solsvrxf95xi95hj1kflvm; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nota
    ADD CONSTRAINT fklq9solsvrxf95xi95hj1kflvm FOREIGN KEY (estudiante_id) REFERENCES public.estudiante(id) ON DELETE CASCADE;


--
-- Name: asignatura fkr7icgav26emducg973dp80fga; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asignatura
    ADD CONSTRAINT fkr7icgav26emducg973dp80fga FOREIGN KEY (curso_id) REFERENCES public.curso(id);


--
-- PostgreSQL database dump complete
--

