-- ============================================================================
-- MÓDULO: Gobernanza y Calidad de Datos
-- ARCHIVO: 01_schema_staging_production.sql
-- MOTOR: PostgreSQL 14+
-- DESCRIPCIÓN: Arquitectura de 3 capas (Staging, Producción, Auditoría de Rechazos)
-- ============================================================================

-- 1. CAPA DE STAGING (Área de aterrizaje sin restricciones estrictas para evitar fallos de ingesta)
CREATE TABLE IF NOT EXISTS stg_facturacion_cruda (
    id_carga SERIAL PRIMARY KEY,
    lote_id VARCHAR(50) NOT NULL,
    numero_factura VARCHAR(50),
    nit_cliente VARCHAR(30),
    razon_social VARCHAR(150),
    fecha_emision_txt VARCHAR(30),
    monto_total_txt VARCHAR(30),
    estado_origen VARCHAR(20),
    fecha_ingesta TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. CAPA DE PRODUCCIÓN (Tabla maestra con integridad referencial, tipos estrictos y constraints)
CREATE TABLE IF NOT EXISTS prod_facturacion_limpia (
    factura_id SERIAL PRIMARY KEY,
    numero_factura VARCHAR(30) NOT NULL UNIQUE,
    nit_cliente VARCHAR(20) NOT NULL,
    razon_social VARCHAR(150) NOT NULL,
    fecha_emision DATE NOT NULL,
    monto_total NUMERIC(15, 2) NOT NULL CHECK (monto_total > 0),
    estado_factura VARCHAR(20) NOT NULL DEFAULT 'EMITIDA',
    lote_origen VARCHAR(50) NOT NULL,
    fecha_procesamiento TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Índice para acelerar consultas financieras por cliente y fecha
CREATE INDEX IF NOT EXISTS idx_prod_facturacion_cliente_fecha 
ON prod_facturacion_limpia (nit_cliente, fecha_emision);

-- 3. CAPA DE AUDITORÍA Y CUARENTENA (Trazabilidad de registros rechazados)
CREATE TABLE IF NOT EXISTS audit_rechazos_calidad (
    rechazo_id SERIAL PRIMARY KEY,
    lote_id VARCHAR(50) NOT NULL,
    id_carga_origen INT,
    numero_factura_crudo VARCHAR(50),
    motivo_rechazo VARCHAR(255) NOT NULL,
    registro_completo JSONB,
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
