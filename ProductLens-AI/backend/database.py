
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv

# Membaca konfigurasi dari file .env
load_dotenv(Path(__file__).with_name(".env"))


# Fungsi untuk membuat koneksi PostgreSQL
def get_connection():

    return psycopg.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        connect_timeout=5
    )
