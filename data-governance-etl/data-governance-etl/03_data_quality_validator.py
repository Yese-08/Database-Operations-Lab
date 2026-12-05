"""
MÓDULO: Gobernanza y Calidad de Datos
ARCHIVO: 03_data_quality_validator.py
DESCRIPCIÓN: Orquestador ETL en Python. Realiza pre-validación estructural de
             archivos planos (CSV), ejecuta la ingesta masiva hacia PostgreSQL
             y dispara el procedimiento almacenado de conciliación y auditoría.
"""

import os
import logging
from datetime import datetime
import pandas as pd
import psycopg2
from psycopg2.extras import execute_values

# Configuración de logging operativo (estándar de producción)
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S"
)

# Parámetros de conexión obtenidos desde variables de entorno (Buenas prácticas de seguridad)
DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": os.getenv("DB_PORT", "5432"),
    "dbname": os.getenv("DB_NAME", "enterprise_erp"),
    "user": os.getenv("DB_USER", "etl_service_account"),
    "password": os.getenv("DB_PASSWORD", "********")
}

COLUMNAS_ESPERADAS = [
    "numero_factura",
    "nit_cliente",
    "razon_social",
    "fecha_emision_txt",
    "monto_total_txt",
    "estado_origen"
]


def validar_estructura_archivo(ruta_csv: str) -> pd.DataFrame:
    """Verifica que el archivo exista, no esté vacío y cumpla con el contrato de columnas."""
    if not os.path.exists(ruta_csv):
        raise FileNotFoundError(f"Archivo de entrada no encontrado: {ruta_csv}")

    df = pd.read_csv(ruta_csv, dtype=str)

    if df.empty:
        raise ValueError("El archivo CSV está vacío. Operación abortada.")

    columnas_faltantes = set(COLUMNAS_ESPERADAS) - set(df.columns)
    if columnas_faltantes:
        raise ValueError(f"Contrato de esquema violado. Columnas faltantes: {columnas_faltantes}")

    # Limpieza básica de espacios en extremos antes de enviar a Staging
    df = df[COLUMNAS_ESPERADAS].apply(lambda col: col.str.strip() if col.dtype == "object" else col)
    logging.info(f"Pre-validación estructural exitosa. Total registros leídos: {len(df)}")
    return df


def ejecutar_pipeline_etl(ruta_csv: str):
    """Orquesta la carga en Staging y la ejecución del procedimiento de conciliación."""
    lote_id = f"LOTE_{datetime.now().strftime('%Y%m%d_%H%M%S')}"
    conn = None

    try:
        df_crudo = validar_estructura_archivo(ruta_csv)
        df_crudo["lote_id"] = lote_id

        # Reordenar columnas para coincidir con stg_facturacion_cruda
        columnas_insert = ["lote_id"] + COLUMNAS_ESPERADAS
        registros = [tuple(x) for x in df_crudo[columnas_insert].to_numpy()]

        logging.info(f"Conectando a base de datos {DB_CONFIG['dbname']}...")
        conn = psycopg2.connect(**DB_CONFIG)
        
        with conn:
            with conn.cursor() as cursor:
                # 1. Ingesta masiva de alto rendimiento en Staging
                query_insert = """
                    INSERT INTO stg_facturacion_cruda (
                        lote_id, numero_factura, nit_cliente, razon_social,
                        fecha_emision_txt, monto_total_txt, estado_origen
                    ) VALUES %s
                """
                execute_values(cursor, query_insert, registros)
                logging.info(f"Ingesta en Staging completada para {lote_id} ({len(registros)} filas).")

                # 2. Ejecución del procedimiento almacenado de deduplicación y reglas de negocio
                logging.info("Ejecutando procedimiento almacenado sp_procesar_lote_facturacion...")
                cursor.execute("CALL sp_procesar_lote_facturacion(%s);", (lote_id,))

                # 3. Consulta de métricas de auditoría para reporte ejecutivo
                cursor.execute(
                    "SELECT COUNT(*) FROM audit_rechazos_calidad WHERE lote_id = %s;",
                    (lote_id,)
                )
                total_rechazos = cursor.fetchone()[0]

                logging.info(f"Pipeline finalizado para {lote_id}. Registros enviados a cuarentena: {total_rechazos}")

    except Exception as error:
        logging.error(f"Fallo en la ejecución del pipeline ETL: {error}")
        if conn:
            conn.rollback()
        raise
    finally:
        if conn:
            conn.close()
            logging.info("Conexión a base de datos cerrada de forma segura.")


if __name__ == "__main__":
    # Ruta de ejemplo para ejecución programada (Cron / Task Scheduler)
    ARCHIVO_ENTRADA = "data/facturacion_diaria_erp.csv"
    ejecutar_pipeline_etl(ARCHIVO_ENTRADA)
