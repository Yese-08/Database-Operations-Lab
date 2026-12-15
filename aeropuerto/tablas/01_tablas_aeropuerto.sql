CREATE TABLE usuarios (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  pais_residencia VARCHAR(80) NOT NULL,
  tipo_documento VARCHAR(20) NOT NULL,
  numero_documento VARCHAR(30) NOT NULL UNIQUE,
  fecha_nacimiento DATE NOT NULL,
  tipo_usuario VARCHAR(30) NOT NULL,
  correo VARCHAR(120) NOT NULL UNIQUE,
  contrasena_hash VARCHAR(255) NOT NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE aerolineas (
  id SERIAL PRIMARY KEY,
  codigo VARCHAR(20) NOT NULL UNIQUE,
  nombre VARCHAR(120) NOT NULL,
  descripcion TEXT,
  correo VARCHAR(120) NOT NULL
);

CREATE TABLE aviones (
  id SERIAL PRIMARY KEY,
  codigo_avion VARCHAR(30) NOT NULL UNIQUE,
  modelo VARCHAR(80) NOT NULL,
  capacidad_pasajeros INT NOT NULL CHECK (capacidad_pasajeros > 0),
  aerolinea_id INT NOT NULL REFERENCES aerolineas(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE hangares (
  id SERIAL PRIMARY KEY,
  codigo_hangar VARCHAR(30) NOT NULL UNIQUE,
  nombre VARCHAR(100) NOT NULL,
  tamano VARCHAR(50) NOT NULL
);

CREATE TABLE pilotos (
  id SERIAL PRIMARY KEY,
  numero_documento VARCHAR(30) NOT NULL UNIQUE,
  nombre VARCHAR(120) NOT NULL,
  pais_residencia VARCHAR(80) NOT NULL,
  tipo_documento VARCHAR(20) NOT NULL,
  telefono VARCHAR(30) NOT NULL,
  correo VARCHAR(120) NOT NULL UNIQUE,
  aerolinea_id INT REFERENCES aerolineas(id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE pasajeros (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(120) NOT NULL,
  pais VARCHAR(80) NOT NULL,
  tipo_documento VARCHAR(20) NOT NULL,
  numero_documento VARCHAR(30) NOT NULL UNIQUE,
  fecha_nacimiento DATE NOT NULL,
  sexo VARCHAR(20),
  correo VARCHAR(120) NOT NULL UNIQUE,
  tipo_telefono VARCHAR(20),
  codigo_pais VARCHAR(10),
  telefono VARCHAR(30),
  medio_pago VARCHAR(40)
);

CREATE TABLE vuelos (
  id SERIAL PRIMARY KEY,
  numero_vuelo VARCHAR(30) NOT NULL UNIQUE,
  origen VARCHAR(80) NOT NULL,
  destino VARCHAR(80) NOT NULL,
  tiempo_estimado VARCHAR(30) NOT NULL,
  fecha_salida DATE NOT NULL,
  fecha_llegada DATE NOT NULL,
  hora_vuelo TIME NOT NULL,
  aerolinea_id INT NOT NULL REFERENCES aerolineas(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  avion_id INT NOT NULL REFERENCES aviones(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  piloto_id INT REFERENCES pilotos(id) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_vuelos_fechas CHECK (fecha_llegada >= fecha_salida),
  CONSTRAINT chk_vuelos_ruta CHECK (origen <> destino)
);

CREATE TABLE reservas_vuelo (
  id SERIAL PRIMARY KEY,
  vuelo_id INT NOT NULL REFERENCES vuelos(id) ON UPDATE CASCADE ON DELETE CASCADE,
  pasajero_id INT NOT NULL REFERENCES pasajeros(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  codigo_asiento VARCHAR(10),
  estado_reserva VARCHAR(20) NOT NULL DEFAULT 'CONFIRMADA'
    CHECK (estado_reserva IN ('RESERVADA', 'CONFIRMADA', 'CANCELADA', 'CHECK_IN')),
  tarifa NUMERIC(12,2) NOT NULL CHECK (tarifa >= 0),
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_reserva_pasajero_vuelo UNIQUE (vuelo_id, pasajero_id)
);

CREATE TABLE inspecciones_hangar (
  id SERIAL PRIMARY KEY,
  responsable_nombre VARCHAR(120) NOT NULL,
  responsable_documento VARCHAR(30) NOT NULL,
  responsable_correo VARCHAR(120) NOT NULL,
  avion_id INT NOT NULL REFERENCES aviones(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  hangar_id INT NOT NULL REFERENCES hangares(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  fecha_entrada DATE NOT NULL,
  fecha_salida DATE NOT NULL,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_inspeccion_fechas CHECK (fecha_salida >= fecha_entrada)
);

CREATE INDEX idx_vuelos_fecha_salida ON vuelos(fecha_salida);
CREATE INDEX idx_vuelos_aerolinea ON vuelos(aerolinea_id);
CREATE INDEX idx_vuelos_avion ON vuelos(avion_id);
CREATE INDEX idx_reservas_vuelo ON reservas_vuelo(vuelo_id);
CREATE INDEX idx_reservas_pasajero ON reservas_vuelo(pasajero_id);
CREATE INDEX idx_inspecciones_hangar_fechas ON inspecciones_hangar(hangar_id, fecha_entrada, fecha_salida);
