-- ============================================================================
-- MÓDULO: Gobernanza y Calidad de Datos
-- ARCHIVO: 02_reconciliation_deduplication.sql
-- DESCRIPCIÓN: Procedimiento almacenado para deduplicación determinística,
--              estandarización y aislamiento de anomalías (Quarantine Pattern).
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_procesar_lote_facturacion(p_lote_id VARCHAR)
LANGUAGE plpgsql
AS $$
DECLARE
    v_insertados INT := 0;
    v_rechazados INT := 0;
BEGIN
    -- 1. AISLAR REGISTROS CON ERRORES CRÍTICOS DE NEGOCIO O FORMATO
    INSERT INTO audit_rechazos_calidad (
        lote_id, 
        id_carga_origen, 
        numero_factura_crudo, 
        motivo_rechazo, 
        registro_completo
    )
    SELECT 
        lote_id,
        id_carga,
        numero_factura,
        CASE 
            WHEN numero_factura IS NULL OR TRIM(numero_factura) = '' THEN 'ERR_01: Número de factura nulo o vacío'
            WHEN nit_cliente IS NULL OR TRIM(nit_cliente) !~ '^[0-9\-]+$' THEN 'ERR_02: NIT inválido o con caracteres no permitidos'
            WHEN fecha_emision_txt !~ '^\d{4}-\d{2}-\d{2}$' THEN 'ERR_03: Formato de fecha inválido (esperado YYYY-MM-DD)'
            WHEN monto_total_txt !~ '^[0-9]+(\.[0-9]{1,2})?$' OR CAST(monto_total_txt AS NUMERIC) <= 0 THEN 'ERR_04: Monto inválido o menor/igual a cero'
            ELSE 'ERR_99: Inconsistencia general de esquema'
        END AS motivo_rechazo,
        row_to_json(stg)::JSONB
    FROM stg_facturacion_cruda stg
    WHERE lote_id = p_lote_id
      AND (
          numero_factura IS NULL OR TRIM(numero_factura) = ''
          OR nit_cliente IS NULL OR TRIM(nit_cliente) !~ '^[0-9\-]+$'
          OR fecha_emision_txt !~ '^\d{4}-\d{2}-\d{2}$'
          OR monto_total_txt !~ '^[0-9]+(\.[0-9]{1,2})?$' 
          OR CAST(monto_total_txt AS NUMERIC) <= 0
      );

    GET DIAGNOSTICS v_rechazados = ROW_COUNT;

    -- 2. DEDUPLICAR E INSERTAR REGISTROS VÁLIDOS EN PRODUCCIÓN
    WITH registros_validos AS (
        SELECT 
            id_carga,
            UPPER(TRIM(numero_factura)) AS num_factura_limpio,
            TRIM(nit_cliente) AS nit_limpio,
            INITCAP(TRIM(COALESCE(razon_social, 'CLIENTE NO ESPECIFICADO'))) AS razon_limpia,
            CAST(fecha_emision_txt AS DATE) AS fecha_limpia,
            CAST(monto_total_txt AS NUMERIC(15,2)) AS monto_limpio,
            -- Función de ventana para detectar duplicados dentro del mismo lote
            ROW_NUMBER() OVER (
                PARTITION BY UPPER(TRIM(numero_factura)) 
                ORDER BY id_carga DESC
            ) AS fila_num
        FROM stg_facturacion_cruda
        WHERE lote_id = p_lote_id
          AND numero_factura IS NOT NULL AND TRIM(numero_factura) <> ''
          AND nit_cliente ~ '^[0-9\-]+$'
          AND fecha_emision_txt ~ '^\d{4}-\d{2}-\d{2}$'
          AND monto_total_txt ~ '^[0-9]+(\.[0-9]{1,2})?$' 
          AND CAST(monto_total_txt AS NUMERIC) > 0
    )
    INSERT INTO prod_facturacion_limpia (
        numero_factura, 
        nit_cliente, 
        razon_social, 
        fecha_emision, 
        monto_total, 
        lote_origen
    )
    SELECT 
        num_factura_limpio,
        nit_limpio,
        razon_limpia,
        fecha_limpia,
        monto_limpio,
        p_lote_id
    FROM registros_validos
    WHERE fila_num = 1
    -- Idempotencia: Si la factura ya existía de un lote anterior, se actualiza el monto
    ON CONFLICT (numero_factura) 
    DO UPDATE SET 
        monto_total = EXCLUDED.monto_total,
        lote_origen = EXCLUDED.lote_origen,
        fecha_procesamiento = CURRENT_TIMESTAMP;

    GET DIAGNOSTICS v_insertados = ROW_COUNT;

    -- 3. REGISTRAR DUPLICADOS DESCARTADOS EN AUDITORÍA PARA TRAZABILIDAD
    INSERT INTO audit_rechazos_calidad (lote_id, id_carga_origen, numero_factura_crudo, motivo_rechazo)
    SELECT 
        p_lote_id,
        id_carga,
        numero_factura,
        'WARN_01: Registro duplicado en el mismo lote (conservada última versión)'
    FROM (
        SELECT id_carga, numero_factura,
               ROW_NUMBER() OVER (PARTITION BY UPPER(TRIM(numero_factura)) ORDER BY id_carga DESC) AS rn
        FROM stg_facturacion_cruda
        WHERE lote_id = p_lote_id AND numero_factura IS NOT NULL
    ) sub
    WHERE rn > 1;

    RAISE NOTICE 'Lote % procesado exitosamente. Válidos cargados/actualizados: %, Rechazados por error: %', 
                 p_lote_id, v_insertados, v_rechazados;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Fallo crítico procesando el lote %. Transacción revertida. Detalle: %', p_lote_id, SQLERRM;
END;
$$;
