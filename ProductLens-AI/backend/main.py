
# =====================================================
# PRODUCTLENS.AI - MAIN.PY
# Backend: FastAPI + YOLO26s + PostgreSQL + Ollama
#
# VERSION: 2.1.0
#
# FEATURES:
# 1. Product Recognition with YOLO26s
# 2. Dynamic Product Type Recognition
# 3. Product Catalog from PostgreSQL
# 4. Product Specifications (JSONB)
# 5. Product Knowledge / FAQ
# 6. AI Chatbot with Ollama
# 7. PostgreSQL RAG
# 8. Product-specific Chat Context
# 9. Analysis History
# 10. Chat History
# 11. Login and Registration Integration
# 12. PostgreSQL Chatbot Fallback
# =====================================================


# =====================================================
# 1. IMPORT LIBRARIES
# =====================================================

import os
import re
import uuid
import json
import time
import asyncio
import threading

from pathlib import Path
from urllib.request import Request, urlopen

import torch

from dotenv import load_dotenv

from fastapi import (
    FastAPI,
    UploadFile,
    File,
    Form,
    HTTPException
)

from fastapi.responses import FileResponse
from fastapi.middleware.cors import CORSMiddleware

from pydantic import BaseModel, Field

from ultralytics import YOLO

from database import get_connection
from auth import router as auth_router


# =====================================================
# 2. PENGATURAN DASAR
# =====================================================

BASE_DIR = Path(__file__).resolve().parent

UPLOAD_DIR = BASE_DIR / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

MODEL_DIR = BASE_DIR / "models"

load_dotenv(BASE_DIR / ".env")


# =====================================================
# 2A. KONFIGURASI YOLO26s
# =====================================================

YOLO_MODEL_PATH = MODEL_DIR / "best.pt"

YOLO_MODEL_NAME = "YOLO26s"

YOLO_CONF = float(os.getenv("YOLO_CONF", "0.25"))

YOLO_DEVICE = (
    0 if torch.cuda.is_available() else "cpu"
)

YOLO_LOCK = threading.Lock()

yolo_model = None

try:

    if not YOLO_MODEL_PATH.is_file():

        raise FileNotFoundError(
            f"Model tidak ditemukan: {YOLO_MODEL_PATH}"
        )

    yolo_model = YOLO(str(YOLO_MODEL_PATH))

    print("[ProductLens.AI] YOLO26s berhasil dimuat!")

    print(
        f"[ProductLens.AI] Total kelas: "
        f"{len(yolo_model.names)}"
    )

    print(
        f"[ProductLens.AI] Device: {YOLO_DEVICE}"
    )

except Exception as error:

    yolo_model = None

    print(
        "[ProductLens.AI] Gagal memuat YOLO:",
        repr(error)
    )


# =====================================================
# 2B. KONFIGURASI OLLAMA
# =====================================================

OLLAMA_BASE_URL = os.getenv(
    "OLLAMA_BASE_URL",
    "http://127.0.0.1:11434"
).rstrip("/")

OLLAMA_MODEL = os.getenv(
    "OLLAMA_MODEL",
    "qwen3:4b"
)

OLLAMA_TIMEOUT = float(
    os.getenv("OLLAMA_TIMEOUT", "120")
)


# =====================================================
# 2C. KONFIGURASI UPLOAD
# =====================================================

ALLOWED_TYPES = {
    "image/jpeg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp"
}

MAX_FILE_SIZE = 10 * 1024 * 1024


# =====================================================
# 2D. NAMA JENIS PRODUK
# =====================================================

PRODUCT_TYPE_LABELS = {

    "bottled_water": "Air mineral",

    "carbonated_drink": "Minuman berkarbonasi",

    "instant_noodles": "Mi instan",

    "chocolate_drink": "Minuman cokelat",

    "tea": "Teh",

    "uht_milk": "Susu UHT",

    "snack": "Makanan ringan",

    "oral_care": "Perawatan gigi dan mulut",

    "shampoo": "Sampo",

    "body_soap": "Sabun mandi",

    "chocolate": "Cokelat",

    "tissue": "Tisu",

    "general": "Produk umum"
}


# =====================================================
# 2E. PANDUAN PENGETAHUAN BERDASARKAN JENIS PRODUK
# =====================================================

PRODUCT_TYPE_GUIDANCE = {

    "bottled_water": [
        "deskripsi air minum",
        "komposisi mineral",
        "sumber air",
        "volume",
        "informasi penyajian",
        "penyimpanan",
        "produsen"
    ],

    "carbonated_drink": [
        "jenis minuman",
        "komposisi",
        "informasi gizi",
        "kandungan gula",
        "volume",
        "penyajian",
        "penyimpanan"
    ],

    "instant_noodles": [
        "deskripsi produk",
        "komposisi",
        "informasi gizi",
        "alergen",
        "berat bersih",
        "cara memasak",
        "cara penyajian",
        "penyimpanan"
    ],

    "chocolate_drink": [
        "jenis minuman",
        "komposisi",
        "informasi gizi",
        "alergen",
        "volume",
        "cara penyajian",
        "penyimpanan"
    ],

    "tea": [
        "jenis teh",
        "bahan atau komposisi",
        "berat bersih",
        "cara penyeduhan",
        "penyajian",
        "penyimpanan"
    ],

    "uht_milk": [
        "jenis susu",
        "komposisi",
        "informasi gizi",
        "alergen",
        "volume",
        "penyajian",
        "penyimpanan"
    ],

    "snack": [
        "jenis makanan ringan",
        "varian rasa",
        "komposisi",
        "informasi gizi",
        "alergen",
        "berat bersih",
        "penyimpanan"
    ],

    "oral_care": [
        "jenis produk perawatan mulut",
        "kegunaan",
        "komposisi",
        "kandungan bahan aktif",
        "petunjuk penggunaan",
        "peringatan",
        "ukuran kemasan"
    ],

    "shampoo": [
        "jenis sampo",
        "kegunaan",
        "komposisi",
        "petunjuk penggunaan",
        "peringatan",
        "ukuran kemasan"
    ],

    "body_soap": [
        "jenis sabun",
        "kegunaan",
        "komposisi",
        "petunjuk penggunaan",
        "peringatan",
        "ukuran kemasan"
    ],

    "chocolate": [
        "jenis cokelat",
        "komposisi",
        "informasi gizi",
        "alergen",
        "berat bersih",
        "penyimpanan"
    ],

    "tissue": [
        "jenis tisu",
        "bahan",
        "jumlah lembar",
        "lapisan",
        "ukuran",
        "kegunaan"
    ],

    "general": [
        "identitas produk",
        "merek",
        "kategori",
        "deskripsi",
        "informasi kemasan"
    ]
}


# =====================================================
# 3. MEMBUAT APLIKASI FASTAPI
# =====================================================

app = FastAPI(
    title="ProductLens.AI",
    description=(
        "AI Product Recognition using YOLO26s, "
        "PostgreSQL and Ollama"
    ),
    version="2.1.0"
)

app.include_router(auth_router)


# =====================================================
# 4. PENGATURAN CORS
# =====================================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"]
)


# =====================================================
# 5. MODEL DATA CHATBOT
# =====================================================

class ChatRequest(BaseModel):

    message: str = Field(
        min_length=1,
        max_length=2000
    )

    session_id: str = Field(
        min_length=1,
        max_length=100
    )

    product_id: int | None = Field(
        default=None,
        ge=1
    )


# =====================================================
# 6. HELPER FORMAT DATA
# =====================================================

def parse_json_value(value):

    if isinstance(value, dict):
        return value

    if isinstance(value, list):
        return value

    if isinstance(value, str):

        try:

            return json.loads(value)

        except (json.JSONDecodeError, TypeError):
            return {}

    return {}


def safe_text(value, fallback):

    if isinstance(value, str) and value.strip():

        return value.strip()

    return fallback


# =====================================================
# 7. STATUS APLIKASI
# =====================================================

@app.get("/")
def home():

    return {
        "application": "ProductLens.AI",
        "message": "Selamat datang di ProductLens.AI!",
        "status": "Backend berhasil dijalankan",
        "version": "2.1.0",
        "recognition": "YOLO26s",
        "database": "PostgreSQL",
        "chatbot": "Ollama"
    }


@app.get("/status")
def check_status():

    return {
        "application": "ProductLens.AI",
        "status": "Online",
        "version": "2.1.0"
    }


# =====================================================
# 7A. STATUS YOLO
# =====================================================

@app.get("/yolo-status")
def check_yolo_status():

    if isinstance(yolo_model.names, dict) if yolo_model else False:
        classes = list(yolo_model.names.values())
    elif yolo_model:
        classes = list(yolo_model.names)
    else:
        classes = []

    return {
        "application": "ProductLens.AI",
        "yolo_loaded": yolo_model is not None,
        "model": YOLO_MODEL_NAME,
        "total_classes": len(classes),
        "device": (
            str(YOLO_DEVICE)
            if yolo_model is not None
            else None
        ),
        "classes": classes
    }


# =====================================================
# 7B. STATUS OLLAMA
# =====================================================

def get_ollama_status():

    try:

        request = Request(
            f"{OLLAMA_BASE_URL}/api/tags",
            method="GET"
        )

        with urlopen(request, timeout=3) as response:

            data = json.loads(
                response.read().decode("utf-8")
            )

        models = data.get("models", [])

        installed_models = [
            item.get("name", "")
            for item in models
        ]

        model_installed = (
            OLLAMA_MODEL in installed_models
        )

        return {
            "running": True,
            "model": OLLAMA_MODEL,
            "model_installed": model_installed,
            "available": model_installed,
            "installed_models": installed_models
        }

    except Exception:

        return {
            "running": False,
            "model": OLLAMA_MODEL,
            "model_installed": False,
            "available": False,
            "installed_models": []
        }


@app.get("/ollama-status")
def check_ollama_status():

    return {
        "application": "ProductLens.AI",
        **get_ollama_status()
    }


# Kompatibilitas sementara dengan frontend lama.

@app.get("/gemini-status")
def legacy_ai_status():

    ollama_status = get_ollama_status()

    return {
        "application": "ProductLens.AI",
        "gemini_configured": False,
        "chat_gemini_configured": False,
        "gemini_removed": True,
        "ollama_configured": ollama_status["available"],
        "ollama_running": ollama_status["running"],
        "model": OLLAMA_MODEL,
        "message": "Sistem menggunakan Ollama, bukan Gemini."
    }


# =====================================================
# 8. DETEKSI PRODUK MENGGUNAKAN YOLO
# =====================================================

def detect_products(image_path):

    if yolo_model is None:

        raise RuntimeError(
            "Model YOLO belum berhasil dimuat."
        )

    with YOLO_LOCK:

        results = yolo_model.predict(
            source=str(image_path),
            conf=YOLO_CONF,
            device=YOLO_DEVICE,
            verbose=False
        )

    detections = []

    if not results:
        return detections

    result = results[0]

    if result.boxes is None:
        return detections

    for box in result.boxes:

        class_id = int(box.cls[0].item())

        confidence = float(box.conf[0].item())

        if isinstance(yolo_model.names, dict):

            class_name = yolo_model.names.get(
                class_id,
                str(class_id)
            )

        else:

            class_name = yolo_model.names[class_id]

        detections.append({
            "class_id": class_id,
            "class_name": str(class_name),
            "confidence": round(confidence, 4)
        })

    detections.sort(
        key=lambda item: item["confidence"],
        reverse=True
    )

    return detections


# =====================================================
# 9. MENGAMBIL KATALOG PRODUK DARI POSTGRESQL
# =====================================================

def get_catalog_product(class_name):

    with get_connection() as conn:

        row = conn.execute(
            """
            SELECT
                id,
                class_name,
                product_name,
                brand,
                category,
                description,
                packaging_info,
                product_type,
                specifications,
                source_name,
                source_url,
                verified_at
            FROM yolo_product_catalog
            WHERE class_name = %s
            LIMIT 1
            """,
            (class_name,)
        ).fetchone()

    if not row:
        return None

    product_type = row[7] or "general"

    return {
        "catalog_id": row[0],
        "class_name": row[1],
        "product_name": row[2],
        "brand": row[3],
        "category": row[4],
        "description": row[5],
        "packaging_info": row[6],
        "product_type": product_type,
        "product_type_label": PRODUCT_TYPE_LABELS.get(
            product_type,
            "Produk umum"
        ),
        "specifications": parse_json_value(row[8]),
        "source_name": row[9],
        "source_url": row[10],
        "verified_at": row[11]
    }


# =====================================================
# 9A. MENGAMBIL FAQ / PRODUCT KNOWLEDGE
# =====================================================

def get_product_knowledge(catalog_id):

    if not catalog_id:
        return []

    with get_connection() as conn:

        rows = conn.execute(
            """
            SELECT
                topic,
                question,
                answer,
                source_name,
                source_url,
                verified_at
            FROM product_knowledge
            WHERE catalog_id = %s
            ORDER BY id ASC
            LIMIT 100
            """,
            (catalog_id,)
        ).fetchall()

    return [
        {
            "topic": row[0],
            "question": row[1],
            "answer": row[2],
            "source_name": row[3],
            "source_url": row[4],
            "verified_at": row[5]
        }
        for row in rows
    ]


# =====================================================
# 9B. MENGAMBIL KATALOG DAN FAQ SEKALIGUS
# =====================================================

def get_complete_catalog_product(class_name):

    product = get_catalog_product(class_name)

    if not product:
        return None

    product["knowledge"] = get_product_knowledge(
        product["catalog_id"]
    )

    return product


# =====================================================
# 10. MENYIMPAN PRODUK KE POSTGRESQL
# =====================================================

def save_product_to_database(
    product_name,
    brand,
    category,
    description,
    packaging_info,
    raw_analysis,
    filename,
    catalog_id,
    model_name=YOLO_MODEL_NAME
):

    with get_connection() as conn:

        existing_product = conn.execute(
            """
            SELECT id
            FROM products
            WHERE LOWER(product_name) = LOWER(%s)
              AND LOWER(COALESCE(brand, '')) = LOWER(%s)
            ORDER BY id DESC
            LIMIT 1
            """,
            (product_name, brand)
        ).fetchone()

        if existing_product:

            product_id = existing_product[0]

            conn.execute(
                """
                UPDATE products
                SET category = %s,
                    description = %s,
                    packaging_info = %s,
                    raw_analysis = %s,
                    catalog_id = %s
                WHERE id = %s
                """,
                (
                    category,
                    description,
                    packaging_info,
                    raw_analysis,
                    catalog_id,
                    product_id
                )
            )

        else:

            result = conn.execute(
                """
                INSERT INTO products (
                    product_name,
                    brand,
                    category,
                    description,
                    packaging_info,
                    raw_analysis,
                    catalog_id
                )
                VALUES (%s, %s, %s, %s, %s, %s, %s)
                RETURNING id
                """,
                (
                    product_name,
                    brand,
                    category,
                    description,
                    packaging_info,
                    raw_analysis,
                    catalog_id
                )
            ).fetchone()

            product_id = result[0]

        conn.execute(
            """
            INSERT INTO analysis_history (
                product_id,
                filename,
                model
            )
            VALUES (%s, %s, %s)
            """,
            (
                product_id,
                filename,
                model_name
            )
        )

        return product_id


# =====================================================
# 11. UPLOAD GAMBAR PRODUK
# =====================================================

@app.post("/upload")
async def upload_image(file: UploadFile = File(...)):

    if file.content_type not in ALLOWED_TYPES:

        raise HTTPException(
            status_code=400,
            detail="Format gambar harus JPG, PNG, atau WEBP."
        )

    try:

        content = await file.read()

        if not content:

            raise HTTPException(
                status_code=400,
                detail="File gambar kosong."
            )

        if len(content) > MAX_FILE_SIZE:

            raise HTTPException(
                status_code=400,
                detail="Ukuran gambar maksimal 10 MB."
            )

        extension = ALLOWED_TYPES[file.content_type]

        filename = f"{uuid.uuid4().hex}{extension}"

        file_path = UPLOAD_DIR / filename

        file_path.write_bytes(content)

        return {
            "success": True,
            "message": "Gambar berhasil diunggah!",
            "filename": filename,
            "content_type": file.content_type,
            "size": len(content)
        }

    except HTTPException:
        raise

    except Exception as error:

        print(
            "[ProductLens.AI] Upload error:",
            repr(error)
        )

        raise HTTPException(
            status_code=500,
            detail="Terjadi kesalahan saat menyimpan gambar."
        )

    finally:

        await file.close()


# =====================================================
# 12. ANALISIS GAMBAR MENGGUNAKAN YOLO26s
# =====================================================

@app.post("/analyze")
async def analyze_product(filename: str = Form(...)):

    request_start = time.perf_counter()

    # -------------------------------------------------
    # 12A. VALIDASI YOLO
    # -------------------------------------------------

    if yolo_model is None:

        raise HTTPException(
            status_code=503,
            detail="Model YOLO belum berhasil dimuat."
        )

    if (
        not filename
        or filename != Path(filename).name
        or "/" in filename
        or "\\" in filename
    ):

        raise HTTPException(
            status_code=400,
            detail="Nama file tidak valid."
        )

    file_path = UPLOAD_DIR / filename

    if not file_path.is_file():

        raise HTTPException(
            status_code=404,
            detail="Foto tidak ditemukan di folder uploads."
        )

    if file_path.suffix.lower() not in {
        ".jpg",
        ".jpeg",
        ".png",
        ".webp"
    }:

        raise HTTPException(
            status_code=400,
            detail="Format gambar tidak didukung."
        )

    # -------------------------------------------------
    # 12B. DETEKSI YOLO
    # -------------------------------------------------

    yolo_start = time.perf_counter()

    try:

        detections = await asyncio.to_thread(
            detect_products,
            file_path
        )

        yolo_time = time.perf_counter() - yolo_start

        print(
            f"[ProductLens.AI] YOLO detection: "
            f"{yolo_time:.2f} detik"
        )

    except Exception as error:

        print(
            "[ProductLens.AI] YOLO detection error:",
            repr(error)
        )

        raise HTTPException(
            status_code=500,
            detail="Terjadi kesalahan saat mendeteksi produk."
        )

    if not detections:

        raise HTTPException(
            status_code=422,
            detail=(
                "YOLO tidak berhasil mengenali produk pada gambar. "
                "Coba gunakan foto yang lebih jelas."
            )
        )

    # Produk dengan confidence tertinggi menjadi produk utama.

    best_detection = detections[0]

    class_name = best_detection["class_name"]

    confidence = best_detection["confidence"]

    # -------------------------------------------------
    # 12C. MENGAMBIL DATA KATALOG DAN FAQ
    # -------------------------------------------------

    database_start = time.perf_counter()

    try:

        catalog_product = await asyncio.to_thread(
            get_complete_catalog_product,
            class_name
        )

    except Exception as error:

        print(
            "[ProductLens.AI] Catalog error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal mengambil katalog produk dari PostgreSQL."
        )

    if not catalog_product:

        raise HTTPException(
            status_code=409,
            detail=(
                f"Kelas YOLO '{class_name}' berhasil dikenali, "
                "tetapi belum ditemukan dalam katalog PostgreSQL."
            )
        )

    # -------------------------------------------------
    # 12D. MENGAMBIL DATA KATALOG
    # -------------------------------------------------

    catalog_id = catalog_product["catalog_id"]

    product_name = safe_text(
        catalog_product["product_name"],
        class_name
    )

    brand = safe_text(
        catalog_product["brand"],
        "Belum diketahui"
    )

    category = safe_text(
        catalog_product["category"],
        "Belum ditentukan"
    )

    description = safe_text(
        catalog_product["description"],
        "Informasi belum tersedia."
    )

    packaging_info = safe_text(
        catalog_product["packaging_info"],
        "Informasi kemasan belum tersedia."
    )

    product_type = catalog_product["product_type"]

    product_type_label = catalog_product["product_type_label"]

    specifications = catalog_product["specifications"]

    knowledge = catalog_product["knowledge"]

    # -------------------------------------------------
    # 12E. KESIMPULAN ANALISIS
    # -------------------------------------------------

    conclusion = (
        f"Model YOLO26s mengenali produk {product_name} "
        f"dengan merek {brand}. "
        f"Skor confidence deteksi sebesar {confidence:.2%}. "
        f"Produk termasuk kategori {category}."
    )

    # -------------------------------------------------
    # 12F. DATA TERSTRUKTUR
    # -------------------------------------------------

    structured_analysis = {
        "class_name": class_name,
        "product_name": product_name,
        "brand": brand,
        "category": category,
        "product_type": product_type,
        "product_type_label": product_type_label,
        "description": description,
        "packaging_info": packaging_info,
        "specifications": specifications,
        "knowledge": knowledge,
        "conclusion": conclusion,
        "confidence": confidence,
        "detected_objects": detections,
        "model": YOLO_MODEL_NAME,
        "source_name": catalog_product["source_name"],
        "source_url": catalog_product["source_url"]
    }

    raw_analysis = json.dumps(
        structured_analysis,
        ensure_ascii=False,
        default=str
    )

    # -------------------------------------------------
    # 12G. FORMAT HASIL UNTUK FRONTEND
    # -------------------------------------------------

    analysis = f"""
Berikut adalah hasil analisis produk menggunakan YOLO26s:

**1. NAMA PRODUK**

{product_name}

**2. MEREK**

{brand}

**3. KATEGORI**

{category}

**4. JENIS PRODUK**

{product_type_label}

**5. DESKRIPSI PRODUK**

{description}

**6. INFORMASI KEMASAN**

{packaging_info}

**7. HASIL DETEKSI YOLO**

Kelas produk: {class_name}

Confidence: {confidence:.2%}

**8. KESIMPULAN**

{conclusion}
"""

    # -------------------------------------------------
    # 12H. SIMPAN KE POSTGRESQL
    # -------------------------------------------------

    try:

        # PENTING:
        # catalog_id dan model_name dikirim terpisah.
        # Ini mencegah kesalahan tipe data pada catalog_id.

        product_id = await asyncio.to_thread(
            save_product_to_database,
            product_name,
            brand,
            category,
            description,
            packaging_info,
            raw_analysis,
            filename,
            catalog_id,
            YOLO_MODEL_NAME
        )

        database_time = (
            time.perf_counter() - database_start
        )

    except Exception as error:

        print(
            "[ProductLens.AI] Database save error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail=(
                "YOLO berhasil mengenali produk, "
                "tetapi gagal menyimpan hasil ke PostgreSQL."
            )
        )

    # -------------------------------------------------
    # 12I. RESPONS ANALISIS
    # -------------------------------------------------

    total_time = time.perf_counter() - request_start

    print(
        f"[ProductLens.AI] Total analysis: "
        f"{total_time:.2f} detik"
    )

    return {
        "success": True,
        "message": "Produk berhasil dikenali dan disimpan!",
        "filename": filename,
        "model": YOLO_MODEL_NAME,
        "product_id": product_id,

        "product": {
            "id": product_id,
            "catalog_id": catalog_id,
            "product_name": product_name,
            "brand": brand,
            "category": category,
            "product_type": product_type,
            "product_type_label": product_type_label,
            "description": description,
            "packaging_info": packaging_info,
            "specifications": specifications,
            "conclusion": conclusion,
            "raw_analysis": raw_analysis
        },

        "detection": {
            "class_name": class_name,
            "confidence": confidence,
            "device": str(YOLO_DEVICE),
            "detected_objects": detections
        },

        "analysis": analysis,

        "performance": {
            "yolo_seconds": round(yolo_time, 2),
            "database_seconds": round(database_time, 2),
            "total_seconds": round(total_time, 2)
        }
    }


# =====================================================
# 13. PENCARIAN INFORMASI PRODUK UNTUK CHATBOT
# =====================================================

STOP_WORDS = {
    "apa", "apakah", "itu", "ini", "yang", "dan",
    "atau", "di", "ke", "dari", "untuk", "dengan",
    "bagaimana", "gimana", "tolong", "dong", "saya",
    "aku", "mau", "ingin", "produk", "tersebut",
    "jelaskan", "sebutkan", "tentang", "adalah",
    "merupakan", "bisa", "tidak", "ada", "yg", "ya",
    "nya", "sih", "nih", "kan", "kah",
    "halo", "hai", "selamat", "pagi", "siang", "sore",
    "malam", "terima", "kasih", "dalam", "pada", "buat",
    "dapat", "anda", "kamu", "kok", "saja",
    "kemasan", "bentuk", "ukuran", "warna", "detail",
    "lengkap", "lebih", "merek", "brand", "kategori",
    "category", "nama", "jenis", "deskripsi", "kesimpulan",
    "informasi", "manfaat", "fungsi", "berapa", "cara",
    "pakai", "penggunaan", "kandungan", "komposisi",
    "mengandung", "kandung", "bahan", "aktif", "isi",
    "rasanya", "rasa", "kalori", "gizi", "nutrisi",
    "protein", "lemak", "gula", "natrium", "karbohidrat",
    "vitamin", "mineral", "serat", "aman", "cocok",
    "harga", "harganya", "bpom", "expired", "kedaluwarsa",
    "kadaluarsa", "tanggal", "efek", "samping", "dosis"
}


def extract_search_terms(message):

    words = re.findall(
        r"[a-zA-Z0-9]+",
        message.lower()
    )

    search_terms = []

    for word in words:

        if word.endswith("nya") and len(word) > 5:
            word = word[:-3]

        if (
            word not in STOP_WORDS
            and len(word) >= 2
            and word not in search_terms
        ):

            search_terms.append(word)

    return search_terms[:8]


# =====================================================
# 13A. QUERY PRODUK UTAMA
# =====================================================

PRODUCT_SELECT = """
    SELECT
        p.id,
        p.product_name,
        p.brand,
        p.category,
        p.description,
        p.packaging_info,
        p.raw_analysis,
        c.id,
        c.class_name,
        c.product_type,
        c.specifications,
        c.source_name,
        c.source_url,
        c.verified_at,
        c.description,
        c.packaging_info
    FROM products p
    LEFT JOIN yolo_product_catalog c
        ON c.id = p.catalog_id
"""


# =====================================================
# 13B. KONVERSI BARIS PRODUK MENJADI DICTIONARY
# =====================================================

def product_row_to_dict(row):

    if not row:
        return None

    product_type = row[9] or "general"

    catalog_description = row[14]

    catalog_packaging = row[15]

    description = (
        catalog_description
        if catalog_description
        and catalog_description != "Informasi belum tersedia."
        else row[4]
    )

    packaging_info = (
        catalog_packaging
        if catalog_packaging
        and catalog_packaging != "Informasi kemasan belum tersedia."
        else row[5]
    )

    return {
        "id": row[0],
        "product_name": row[1],
        "brand": row[2],
        "category": row[3],
        "description": description,
        "packaging_info": packaging_info,
        "raw_analysis": row[6],

        "catalog_id": row[7],
        "class_name": row[8],
        "product_type": product_type,
        "product_type_label": PRODUCT_TYPE_LABELS.get(
            product_type,
            "Produk umum"
        ),
        "specifications": parse_json_value(row[10]),
        "source_name": row[11],
        "source_url": row[12],
        "verified_at": row[13],

        "knowledge": []
    }


# =====================================================
# 13C. MEMPERKAYA PRODUK DENGAN DATA KATALOG DAN FAQ
# =====================================================

def enrich_product_context(conn, product):

    if not product:
        return product

    catalog_id = product.get("catalog_id")

    # Kompatibilitas untuk produk lama yang belum
    # memiliki catalog_id, tetapi nama dan mereknya cocok.

    if catalog_id is None:

        catalog = conn.execute(
            """
            SELECT id
            FROM yolo_product_catalog
            WHERE LOWER(TRIM(product_name)) =
                  LOWER(TRIM(%s))
              AND LOWER(TRIM(COALESCE(brand, ''))) =
                  LOWER(TRIM(COALESCE(%s, '')))
            ORDER BY id
            LIMIT 1
            """,
            (
                product["product_name"],
                product["brand"]
            )
        ).fetchone()

        if catalog:

            catalog_id = catalog[0]

            product["catalog_id"] = catalog_id

            conn.execute(
                """
                UPDATE products
                SET catalog_id = %s
                WHERE id = %s
                  AND catalog_id IS NULL
                """,
                (catalog_id, product["id"])
            )

    if catalog_id:

        rows = conn.execute(
            """
            SELECT
                topic,
                question,
                answer,
                source_name,
                source_url,
                verified_at
            FROM product_knowledge
            WHERE catalog_id = %s
            ORDER BY id ASC
            LIMIT 100
            """,
            (catalog_id,)
        ).fetchall()

        product["knowledge"] = [
            {
                "topic": row[0],
                "question": row[1],
                "answer": row[2],
                "source_name": row[3],
                "source_url": row[4],
                "verified_at": row[5]
            }
            for row in rows
        ]

    return product


# =====================================================
# 13D. MENGAMBIL PRODUK BERDASARKAN ID
# =====================================================

def fetch_product_by_id(conn, product_id):

    row = conn.execute(
        PRODUCT_SELECT + """
        WHERE p.id = %s
        LIMIT 1
        """,
        (product_id,)
    ).fetchone()

    product = product_row_to_dict(row)

    if product:

        enrich_product_context(
            conn,
            product
        )

        return [product]

    return []


# =====================================================
# 13E. MENCARI PRODUK DAN RIWAYAT CHAT
# =====================================================

def get_chat_data(
    session_id,
    message,
    requested_product_id=None
):

    search_terms = extract_search_terms(message)

    products = []

    history = []

    with get_connection() as conn:

        # -------------------------------------------------
        # A. PRODUCT ID DARI FRONTEND
        # -------------------------------------------------

        if requested_product_id is not None:

            products = fetch_product_by_id(
                conn,
                requested_product_id
            )

            if products:

                history_rows = conn.execute(
                    """
                    SELECT role, message, product_id
                    FROM chat_messages
                    WHERE session_id = %s
                      AND product_id = %s
                    ORDER BY id DESC
                    LIMIT 8
                    """,
                    (
                        session_id,
                        requested_product_id
                    )
                ).fetchall()

                history = [
                    {
                        "role": row[0],
                        "message": row[1],
                        "product_id": row[2]
                    }
                    for row in reversed(history_rows)
                ]

        # -------------------------------------------------
        # B. TANPA PRODUCT ID
        # -------------------------------------------------

        else:

            history_rows = conn.execute(
                """
                SELECT role, message, product_id
                FROM chat_messages
                WHERE session_id = %s
                ORDER BY id DESC
                LIMIT 8
                """,
                (session_id,)
            ).fetchall()

            all_history = [
                {
                    "role": row[0],
                    "message": row[1],
                    "product_id": row[2]
                }
                for row in reversed(history_rows)
            ]

            previous_product_id = next(
                (
                    item["product_id"]
                    for item in reversed(all_history)
                    if item["product_id"] is not None
                ),
                None
            )

            # -------------------------------------------------
            # C. PENCARIAN IDENTITAS PRODUK
            # -------------------------------------------------

            if search_terms:

                conditions = []

                parameters = []

                columns = [
                    "p.product_name",
                    "p.brand",
                    "p.category",
                    "c.class_name"
                ]

                for term in search_terms:

                    pattern = f"%{term}%"

                    term_conditions = []

                    for column in columns:

                        term_conditions.append(
                            f"{column} ILIKE %s"
                        )

                        parameters.append(pattern)

                    conditions.append(
                        "(" + " OR ".join(term_conditions) + ")"
                    )

                query = PRODUCT_SELECT + f"""
                    WHERE {" OR ".join(conditions)}
                    ORDER BY p.created_at DESC, p.id DESC
                    LIMIT 5
                """

                rows = conn.execute(
                    query,
                    parameters
                ).fetchall()

                products = [
                    product_row_to_dict(row)
                    for row in rows
                ]

                # Pencarian tambahan di deskripsi dan kemasan.

                if not products:

                    secondary_conditions = []

                    secondary_parameters = []

                    for term in search_terms:

                        if len(term) < 4:
                            continue

                        pattern = f"%{term}%"

                        secondary_conditions.append(
                            """
                            (
                                p.description ILIKE %s
                                OR p.packaging_info ILIKE %s
                                OR c.description ILIKE %s
                                OR c.packaging_info ILIKE %s
                            )
                            """
                        )

                        secondary_parameters.extend(
                            [
                                pattern,
                                pattern,
                                pattern,
                                pattern
                            ]
                        )

                    if secondary_conditions:

                        secondary_query = PRODUCT_SELECT + f"""
                            WHERE {" OR ".join(secondary_conditions)}
                            ORDER BY p.created_at DESC, p.id DESC
                            LIMIT 5
                        """

                        rows = conn.execute(
                            secondary_query,
                            secondary_parameters
                        ).fetchall()

                        products = [
                            product_row_to_dict(row)
                            for row in rows
                        ]

                for product in products:

                    enrich_product_context(
                        conn,
                        product
                    )

                if len(products) == 1:

                    selected_id = products[0]["id"]

                    history = [
                        item for item in all_history
                        if item["product_id"] == selected_id
                    ]

                else:

                    history = []

            # -------------------------------------------------
            # D. PERTANYAAN LANJUTAN
            # -------------------------------------------------

            elif previous_product_id is not None:

                products = fetch_product_by_id(
                    conn,
                    previous_product_id
                )

                if products:

                    history = [
                        item for item in all_history
                        if item["product_id"] == previous_product_id
                    ]

    return products, history


# =====================================================
# 14. PENCARIAN FAQ BERDASARKAN PERTANYAAN
# =====================================================

def find_matching_knowledge(message, products):

    if not products or len(products) != 1:
        return None

    question = message.lower()

    question_tokens = set(
        re.findall(r"[a-z0-9]+", question)
    )

    ignored_tokens = {
        "apa", "apakah", "bagaimana", "gimana",
        "cara", "untuk", "dari", "produk",
        "ini", "itu", "yang", "dan", "di",
        "ke", "saya", "tolong", "jelaskan",
        "berapa", "mengapa", "kenapa"
    }

    question_tokens -= ignored_tokens

    best_match = None

    best_score = 0

    for item in products[0].get("knowledge", []):

        searchable_text = (
            f"{item.get('topic', '')} "
            f"{item.get('question', '')}"
        ).lower()

        knowledge_tokens = set(
            re.findall(r"[a-z0-9]+", searchable_text)
        )

        knowledge_tokens -= ignored_tokens

        common = question_tokens.intersection(
            knowledge_tokens
        )

        score = len(common)

        if score > best_score:

            best_score = score
            best_match = item

    if best_score >= 1:
        return best_match

    return None


# =====================================================
# 15. CHATBOT FALLBACK DARI POSTGRESQL
# =====================================================

def generate_offline_reply(message, products):

    question = message.lower().strip()

    # SAPAAN

    greeting_pattern = (
        r"\b(halo|hai|hello|selamat pagi|selamat siang|"
        r"selamat sore|selamat malam)\b"
    )

    if re.search(greeting_pattern, question):

        return (
            "Halo! Saya ProductLens.AI. "
            "Saya siap membantu memberikan informasi produk "
            "berdasarkan data yang tersedia."
        )

    # PRODUK TIDAK DITEMUKAN

    if not products:

        return (
            "Maaf, saya belum menemukan informasi produk "
            "yang sesuai di database PostgreSQL.\n\n"
            "Silakan analisis foto produk terlebih dahulu "
            "atau sebutkan nama produk yang ingin dicari."
        )

    # LEBIH DARI SATU PRODUK

    if len(products) > 1:

        product_list = []

        for product in products:

            product_list.append(
                f"- {product.get('product_name')} "
                f"(Merek: {product.get('brand')})"
            )

        return (
            "Saya menemukan beberapa produk yang cocok:\n\n"
            + "\n".join(product_list)
            + "\n\nSilakan pilih produk yang ingin dibahas."
        )

    product = products[0]

    product_name = safe_text(
        product.get("product_name"),
        "Nama produk tidak tersedia"
    )

    brand = safe_text(
        product.get("brand"),
        "Informasi merek belum tersedia"
    )

    category = safe_text(
        product.get("category"),
        "Kategori belum tersedia"
    )

    product_type = product.get("product_type", "general")

    product_type_label = product.get(
        "product_type_label",
        "Produk umum"
    )

    description = safe_text(
        product.get("description"),
        "Deskripsi belum tersedia di database."
    )

    packaging_info = safe_text(
        product.get("packaging_info"),
        "Informasi kemasan belum tersedia di database."
    )

    specifications = product.get("specifications") or {}

    # -------------------------------------------------
    # A. CARI FAQ YANG SESUAI
    # -------------------------------------------------

    matched_knowledge = find_matching_knowledge(
        message,
        products
    )

    if matched_knowledge:

        answer = matched_knowledge.get("answer", "")

        if answer:

            source_name = matched_knowledge.get("source_name")

            if source_name:

                answer += f"\n\nSumber: {source_name}"

            return answer

    # -------------------------------------------------
    # B. INFORMASI KHUSUS BERDASARKAN SPESIFIKASI
    # -------------------------------------------------

    specification_patterns = {

        "serving_info": [
            r"\bpenyajian\b",
            r"\bdisajikan\b"
        ],

        "storage_info": [
            r"\bpenyimpanan\b",
            r"\bmenyimpan\b",
            r"\bsimpan\b"
        ],

        "composition": [
            r"\bkomposisi\b",
            r"\bkandungan\b",
            r"\bbahan\b",
            r"\bprotein\b",
            r"\bkalori\b",
            r"\bgizi\b",
            r"\bnutrisi\b",
            r"\bgula\b"
        ],

        "allergen_info": [
            r"\balergen\b",
            r"\balergi\b"
        ],

        "usage_info": [
            r"\bcara menggunakan\b",
            r"\bcara memakai\b",
            r"\bpetunjuk penggunaan\b",
            r"\bpenggunaan\b"
        ],

        "cooking_info": [
            r"\bcara memasak\b",
            r"\bmemasak\b",
            r"\bmerebus\b",
            r"\bpenyeduhan\b",
            r"\bmenyeduh\b"
        ],

        "manufacturer": [
            r"\bprodusen\b",
            r"\bpabrik\b",
            r"\bdiproduksi oleh\b"
        ]
    }

    for key, patterns in specification_patterns.items():

        if any(
            re.search(pattern, question)
            for pattern in patterns
        ):

            value = specifications.get(key)

            if value:

                if isinstance(value, (dict, list)):
                    value = json.dumps(
                        value,
                        ensure_ascii=False,
                        indent=2
                    )

                return (
                    f"Informasi {product_name}:\n\n"
                    f"{value}"
                )

            return (
                f"Informasi mengenai hal tersebut untuk "
                f"{product_name} belum tersedia di database. "
                "Saya tidak akan menebak informasinya."
            )

    # -------------------------------------------------
    # C. MEREK
    # -------------------------------------------------

    if re.search(r"\b(merek|brand)\b", question):

        return (
            f"Merek produk {product_name} adalah {brand}."
        )

    # -------------------------------------------------
    # D. KATEGORI
    # -------------------------------------------------

    if re.search(
        r"\b(kategori|category|jenis produk)\b",
        question
    ):

        return (
            f"{product_name} termasuk jenis "
            f"{product_type_label}, dengan kategori {category}."
        )

    # -------------------------------------------------
    # E. KEMASAN
    # -------------------------------------------------

    if re.search(
        r"\bkemasan\b|\bbungkus\b|\bbotol\b|\bsachet\b",
        question
    ):

        return (
            f"Informasi kemasan {product_name}:\n\n"
            f"{packaging_info}"
        )

    # -------------------------------------------------
    # F. DESKRIPSI
    # -------------------------------------------------

    if re.search(
        r"\b(deskripsi|jelaskan|ceritakan|apa itu|informasi lengkap)\b",
        question
    ):

        return (
            f"{product_name} merupakan produk dari merek "
            f"{brand}.\n\n"
            f"Jenis produk: {product_type_label}\n"
            f"Kategori: {category}\n\n"
            f"Deskripsi:\n{description}\n\n"
            f"Informasi kemasan:\n{packaging_info}"
        )

    # -------------------------------------------------
    # G. JAWABAN DEFAULT
    # -------------------------------------------------

    return (
        f"Produk yang sedang dibahas adalah {product_name} "
        f"dari merek {brand}.\n\n"
        f"Jenis produk: {product_type_label}\n"
        f"Kategori: {category}\n\n"
        f"Deskripsi:\n{description}\n\n"
        "Informasi tambahan dapat diberikan berdasarkan "
        "spesifikasi dan FAQ produk yang tersedia di database. "
        "Informasi yang belum tersedia tidak akan saya tebak."
    )


# =====================================================
# 16. MEMBANGUN KONTEKS KHUSUS OLLAMA
# =====================================================

def build_ollama_prompt(products):

    product_context = json.dumps(
        products,
        ensure_ascii=False,
        indent=2,
        default=str
    )

    if not products:

        product_context = (
            "Tidak ditemukan informasi produk aktif "
            "dalam PostgreSQL."
        )

    type_guidance = []

    for product in products:

        product_type = product.get(
            "product_type",
            "general"
        )

        guidance = PRODUCT_TYPE_GUIDANCE.get(
            product_type,
            PRODUCT_TYPE_GUIDANCE["general"]
        )

        type_guidance.append({
            "product_name": product.get("product_name"),
            "product_type": product_type,
            "product_type_label": product.get(
                "product_type_label"
            ),
            "relevant_topics": guidance
        })

    guidance_context = json.dumps(
        type_guidance,
        ensure_ascii=False,
        indent=2
    )

    return f"""
Kamu adalah ProductLens.AI, asisten informasi produk
berbahasa Indonesia yang ramah, cerdas, jelas,
dan mampu memahami pertanyaan lanjutan.

KONTEKS PRODUK DARI POSTGRESQL:

{product_context}

PROFIL PENGETAHUAN BERDASARKAN JENIS PRODUK:

{guidance_context}

ATURAN UTAMA IDENTITAS PRODUK:

1. PostgreSQL merupakan sumber utama untuk identitas produk.
2. Jika hanya satu produk tersedia, produk tersebut adalah konteks aktif.
3. Jangan mengganti produk aktif dengan produk lain.
4. Jangan mencampur informasi dari produk berbeda.
5. Jangan mengarang nama produk, merek, kategori, atau varian.
6. Jika produk tidak ditemukan, jelaskan bahwa datanya belum tersedia.

ATURAN PENGGUNAAN SPESIFIKASI:

7. Perhatikan product_type untuk menentukan jenis pertanyaan
   yang relevan terhadap produk.
8. Gunakan specifications untuk mengambil detail produk.
9. Gunakan knowledge untuk menjawab FAQ yang telah disimpan.
10. Gunakan description dan packaging_info untuk informasi dasar.
11. Jika informasi sudah tersedia dalam FAQ, utamakan jawaban FAQ.
12. Jangan menyamakan cara penggunaan semua jenis produk.

CONTOH PENYESUAIAN INFORMASI:

- Air mineral: penyajian, volume, komposisi mineral,
  sumber air, dan penyimpanan.

- Mi instan: komposisi, informasi gizi, alergen,
  cara memasak, dan penyajian.

- Sampo: kegunaan, komposisi, cara pemakaian,
  dan peringatan.

- Pasta gigi: kegunaan, kandungan bahan aktif,
  cara penggunaan, dan peringatan.

- Makanan ringan: varian, komposisi, informasi gizi,
  alergen, dan penyimpanan.

- Tisu: jenis, bahan, jumlah lembar, lapisan,
  dan kegunaan.

ATURAN AKURASI:

13. Jangan menganggap daftar topik di atas sebagai fakta produk.
14. Topik hanya menjadi panduan untuk mencari data yang relevan.
15. Jangan mengarang komposisi, nilai gizi, alergen,
    volume, berat bersih, atau ukuran produk.
16. Jangan mengarang harga, nomor BPOM, produsen,
    atau tanggal kedaluwarsa.
17. Jangan membuat klaim kesehatan yang tidak didukung database.
18. Jika informasi belum tersedia, katakan secara jujur.
19. Bedakan informasi dari database dan pengetahuan umum.
20. Jangan mengaku telah mencari internet.
21. Jika terdapat informasi sumber, gunakan sumber tersebut
    secara tepat dan jangan membuat sumber palsu.

ATURAN PERCAKAPAN:

22. Gunakan bahasa Indonesia yang natural.
23. Jawab langsung sesuai pertanyaan.
24. Jangan selalu memulai jawaban dengan Halo atau Tentu.
25. Jangan selalu menutup jawaban dengan pertanyaan yang sama.
26. Jangan menampilkan JSON, SQL, atau proses internal.
27. Pahami pertanyaan lanjutan berdasarkan produk aktif.
28. Hindari jawaban terlalu panjang jika pertanyaannya sederhana.

Buat jawaban yang relevan, akurat, dan tidak mengarang informasi.
"""


# =====================================================
# 16A. MENGIRIM PERMINTAAN KE OLLAMA
# =====================================================

# Qwen3 menulis proses berpikir yang panjang sebelum menjawab.
# Format JSON ini membuatnya langsung menjawab, sehingga jauh
# lebih cepat. "fakta_relevan" menjaga jawaban sesuai data produk.
CHAT_REPLY_FORMAT = {
    "type": "object",
    "properties": {
        "fakta_relevan": {"type": "string"},
        "jawaban_untuk_pengguna": {"type": "string"}
    },
    "required": ["fakta_relevan", "jawaban_untuk_pengguna"]
}

CHAT_REPLY_INSTRUCTION = (
    "\n\nFORMAT: balas JSON. "
    "Isi \"fakta_relevan\" dengan satu kalimat singkat berisi "
    "data produk yang menjawab pertanyaan. "
    "Isi \"jawaban_untuk_pengguna\" dengan jawaban lengkap dalam "
    "bahasa Indonesia, bukan mengulang pertanyaan."
)


def generate_ollama_reply(
    system_prompt,
    user_message,
    history
):

    # Membersihkan teks proses berpikir Qwen3.
    def clean_thinking(text):

        if not isinstance(text, str):
            return ""

        text = text.strip()

        # Menangani penutup </think>, \</think>,
        # dan <\/think>, termasuk tanpa tag pembuka.
        closing_pattern = re.compile(
            r"(?:\\\s*)?<\s*\\?/\s*think\s*>|"
            r"&lt;\s*/\s*think\s*&gt;",
            re.IGNORECASE
        )

        matches = list(
            closing_pattern.finditer(text)
        )

        if matches:
            # Ambil hanya teks setelah penutup terakhir.
            text = text[matches[-1].end():].strip()

        elif re.search(
            r"<\s*think\s*>",
            text,
            flags=re.IGNORECASE
        ):
            # Jangan tampilkan proses berpikir jika
            # tag pembuka ada tetapi penutup tidak ditemukan.
            text = ""

        # Bersihkan sisa tag yang mungkin tertinggal.
        text = re.sub(
            r"\\?\s*<\s*think\s*>",
            "",
            text,
            flags=re.IGNORECASE
        )

        text = re.sub(
            r"\\?\s*<\s*/\s*think\s*>",
            "",
            text,
            flags=re.IGNORECASE
        )

        text = re.sub(
            r"<\s*\\?/\s*think\s*>",
            "",
            text,
            flags=re.IGNORECASE
        )

        return text.strip()

    # Instruksi agar Qwen tidak melakukan thinking.
    messages = [
        {
            "role": "system",
            "content": (
                "/no_think\n"
                + system_prompt
                + CHAT_REPLY_INSTRUCTION
            )
        }
    ]

    # Masukkan riwayat percakapan.
    for item in history:

        role = item.get("role")
        message = item.get("message")

        if (
            role in ("user", "assistant")
            and isinstance(message, str)
            and message.strip()
        ):

            # Bersihkan jawaban lama dari proses berpikir.
            if role == "assistant":
                message = clean_thinking(message)

            if message.strip():

                messages.append({
                    "role": role,
                    "content": message
                })

    # Pertanyaan terbaru.
    messages.append({
        "role": "user",
        "content": "/no_think\n" + user_message
    })

    # Kirim permintaan ke Ollama.
    payload = {
        "model": OLLAMA_MODEL,
        "messages": messages,
        "think": False,
        "stream": False,
        "format": CHAT_REPLY_FORMAT,
        "options": {
            "temperature": 0.3,
            "num_predict": 800
        }
    }

    request = Request(
        f"{OLLAMA_BASE_URL}/api/chat",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json"
        },
        method="POST"
    )

    with urlopen(
        request,
        timeout=OLLAMA_TIMEOUT
    ) as response:

        result = json.loads(
            response.read().decode("utf-8")
        )

    assistant_message = (
        result.get("message", {}).get("content", "")
    )

    # Ambil jawaban dari JSON. JSON yang tidak lengkap dianggap
    # gagal, sehingga chatbot memakai jawaban dari PostgreSQL.
    try:

        assistant_message = json.loads(
            assistant_message
        )["jawaban_untuk_pengguna"]

    except (json.JSONDecodeError, KeyError, TypeError) as error:

        raise ValueError(
            "Format jawaban Ollama tidak valid."
        ) from error

    # Pastikan hanya jawaban akhir yang diteruskan.
    assistant_message = clean_thinking(
        assistant_message
    )

    if not assistant_message:

        raise ValueError(
            "Ollama tidak menghasilkan jawaban akhir."
        )

    return assistant_message


# =====================================================
# 17. MENYIMPAN RIWAYAT CHATBOT
# =====================================================

def save_chat_messages(
    session_id,
    product_id,
    user_message,
    assistant_message
):

    with get_connection() as conn:

        conn.execute(
            """
            INSERT INTO chat_messages (
                session_id,
                product_id,
                role,
                message
            )
            VALUES (%s, %s, %s, %s)
            """,
            (
                session_id,
                product_id,
                "user",
                user_message
            )
        )

        conn.execute(
            """
            INSERT INTO chat_messages (
                session_id,
                product_id,
                role,
                message
            )
            VALUES (%s, %s, %s, %s)
            """,
            (
                session_id,
                product_id,
                "assistant",
                assistant_message
            )
        )


# =====================================================
# 18. CHATBOT PRODUCTLENS.AI
# =====================================================

@app.post("/chat")
async def chat_with_productlens(request: ChatRequest):

    chat_start = time.perf_counter()

    user_message = request.message.strip()

    session_id = request.session_id.strip()

    requested_product_id = request.product_id

    if not user_message or not session_id:

        raise HTTPException(
            status_code=400,
            detail="Pesan dan session ID tidak boleh kosong."
        )

    # -------------------------------------------------
    # 18A. MENCARI PRODUK DAN RIWAYAT
    # -------------------------------------------------

    retrieval_start = time.perf_counter()

    try:

        products, history = await asyncio.to_thread(
            get_chat_data,
            session_id,
            user_message,
            requested_product_id
        )

        retrieval_time = (
            time.perf_counter() - retrieval_start
        )

    except Exception as error:

        print(
            "[ProductLens.AI] Database search error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal mengambil informasi dari PostgreSQL."
        )

    # -------------------------------------------------
    # 18B. MENENTUKAN PRODUK AKTIF
    # -------------------------------------------------

    selected_product_id = None

    if requested_product_id is not None:

        if (
            products
            and products[0]["id"] == requested_product_id
        ):

            selected_product_id = requested_product_id

    elif len(products) == 1:

        selected_product_id = products[0]["id"]

    # -------------------------------------------------
    # 18C. MENYIAPKAN KONTEKS OLLAMA
    # -------------------------------------------------

    system_prompt = build_ollama_prompt(products)

    # -------------------------------------------------
    # 18D. MENCOBA OLLAMA
    # -------------------------------------------------

    ollama_start = time.perf_counter()

    ollama_time = 0.0

    used_fallback = False

    fallback_reason = None

    assistant_message = ""

    try:

        print(
            "[ProductLens.AI] Menghubungi Ollama..."
        )

        assistant_message = await asyncio.to_thread(
            generate_ollama_reply,
            system_prompt,
            user_message,
            history
        )

        ollama_time = (
            time.perf_counter() - ollama_start
        )

        print(
            "[ProductLens.AI] Ollama berhasil menjawab."
        )

    except Exception as error:

        ollama_time = (
            time.perf_counter() - ollama_start
        )

        print(
            "[ProductLens.AI] Ollama error:",
            repr(error)
        )

        used_fallback = True

        fallback_reason = (
            "Ollama belum tersedia atau gagal menjawab. "
            "Sistem menggunakan jawaban cadangan PostgreSQL."
        )

    # -------------------------------------------------
    # 18E. FALLBACK POSTGRESQL
    # -------------------------------------------------

    if used_fallback:

        assistant_message = generate_offline_reply(
            user_message,
            products
        )

    if not assistant_message:

        raise HTTPException(
            status_code=503,
            detail="Chatbot tidak berhasil menghasilkan jawaban."
        )

    # -------------------------------------------------
    # 18F. MENYIMPAN RIWAYAT PERCAKAPAN
    # -------------------------------------------------

    save_start = time.perf_counter()

    try:

        await asyncio.to_thread(
            save_chat_messages,
            session_id,
            selected_product_id,
            user_message,
            assistant_message
        )

        save_time = (
            time.perf_counter() - save_start
        )

    except Exception as error:

        print(
            "[ProductLens.AI] Chat history save error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal menyimpan riwayat percakapan."
        )

    # -------------------------------------------------
    # 18G. RESPONS CHATBOT
    # -------------------------------------------------

    total_time = (
        time.perf_counter() - chat_start
    )

    response_mode = (
        "database_fallback"
        if used_fallback
        else "ollama"
    )

    response_source = (
        "PostgreSQL"
        if used_fallback
        else "PostgreSQL + Ollama"
    )

    print(
        f"[ProductLens.AI] Chat mode: {response_mode}"
    )

    print(
        f"[ProductLens.AI] Product ID: "
        f"{selected_product_id}"
    )

    print(
        f"[ProductLens.AI] Database search: "
        f"{retrieval_time:.2f} detik"
    )

    print(
        f"[ProductLens.AI] Ollama: "
        f"{ollama_time:.2f} detik"
    )

    print(
        f"[ProductLens.AI] Database save: "
        f"{save_time:.2f} detik"
    )

    print(
        f"[ProductLens.AI] Total chat: "
        f"{total_time:.2f} detik"
    )

    return {
        "success": True,
        "mode": response_mode,
        "source": response_source,
        "fallback": used_fallback,
        "fallback_reason": fallback_reason,

        "session_id": session_id,

        "product_id": selected_product_id,

        "message": user_message,

        "reply": assistant_message,

        "matched_products": [
            {
                "id": product["id"],
                "product_name": product["product_name"],
                "brand": product["brand"],
                "category": product["category"],
                "product_type": product.get("product_type"),
                "product_type_label": product.get(
                    "product_type_label"
                )
            }
            for product in products
        ],

        "performance": {
            "database_search_seconds": round(
                retrieval_time, 2
            ),
            "ollama_seconds": round(
                ollama_time, 2
            ),
            "database_save_seconds": round(
                save_time, 2
            ),
            "total_seconds": round(
                total_time, 2
            )
        }
    }


# =====================================================
# 19. RIWAYAT PERCAKAPAN CHATBOT
# =====================================================

@app.get("/chat/history/{session_id}")
async def get_chat_history(session_id: str):

    if not session_id or len(session_id) > 100:

        raise HTTPException(
            status_code=400,
            detail="Session ID tidak valid."
        )

    try:

        with get_connection() as conn:

            rows = conn.execute(
                """
                SELECT
                    id,
                    role,
                    message,
                    product_id,
                    created_at
                FROM chat_messages
                WHERE session_id = %s
                ORDER BY id ASC
                """,
                (session_id,)
            ).fetchall()

        return {
            "success": True,
            "session_id": session_id,
            "total_messages": len(rows),

            "messages": [
                {
                    "id": row[0],
                    "role": row[1],
                    "message": row[2],
                    "product_id": row[3],
                    "created_at": (
                        row[4].isoformat()
                        if row[4]
                        else None
                    )
                }
                for row in rows
            ]
        }

    except Exception as error:

        print(
            "[ProductLens.AI] Chat history error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal mengambil riwayat percakapan."
        )


# =====================================================
# 20. RIWAYAT ANALISIS PRODUK
# =====================================================

@app.get("/history")
def get_analysis_history(limit: int = 100):

    if limit < 1 or limit > 100:

        raise HTTPException(
            status_code=400,
            detail="Limit riwayat harus antara 1 sampai 100."
        )

    try:

        with get_connection() as conn:

            rows = conn.execute(
                """
                SELECT
                    ah.id,
                    ah.filename,
                    ah.model,
                    ah.created_at,
                    p.id,
                    p.product_name,
                    p.brand,
                    p.category,
                    p.description,
                    p.packaging_info,
                    p.raw_analysis,
                    c.product_type,
                    c.product_type
                FROM analysis_history AS ah
                LEFT JOIN products AS p
                    ON ah.product_id = p.id
                LEFT JOIN yolo_product_catalog AS c
                    ON c.id = p.catalog_id
                ORDER BY
                    ah.created_at DESC,
                    ah.id DESC
                LIMIT %s
                """,
                (limit,)
            ).fetchall()

        history = []

        for row in rows:

            product = None

            if row[4] is not None:

                product_type = row[11] or "general"

                product = {
                    "id": row[4],
                    "product_name": row[5],
                    "brand": row[6],
                    "category": row[7],
                    "description": row[8],
                    "packaging_info": row[9],
                    "raw_analysis": row[10],
                    "product_type": product_type,
                    "product_type_label": PRODUCT_TYPE_LABELS.get(
                        product_type,
                        "Produk umum"
                    )
                }

            history.append({
                "id": row[0],
                "filename": row[1],
                "model": row[2],
                "created_at": (
                    row[3].isoformat()
                    if row[3]
                    else None
                ),
                "product_id": row[4],
                "product": product,
                "image_url": (
                    f"/uploads/{row[1]}"
                    if row[1]
                    else None
                )
            })

        return {
            "success": True,
            "total": len(history),
            "history": history
        }

    except Exception as error:

        print(
            "[ProductLens.AI] History error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal mengambil riwayat analisis dari PostgreSQL."
        )


# =====================================================
# 21. MENAMPILKAN FOTO DARI FOLDER UPLOADS
# =====================================================

@app.get("/uploads/{filename}")
def get_uploaded_image(filename: str):

    if (
        not filename
        or filename != Path(filename).name
        or "/" in filename
        or "\\" in filename
    ):

        raise HTTPException(
            status_code=400,
            detail="Nama file tidak valid."
        )

    file_path = UPLOAD_DIR / filename

    if not file_path.is_file():

        raise HTTPException(
            status_code=404,
            detail="Foto produk tidak ditemukan."
        )

    return FileResponse(file_path)


# =====================================================
# 22. MENGHAPUS SATU RIWAYAT ANALISIS
# =====================================================

@app.delete("/history/{history_id}")
def delete_analysis_history(history_id: int):

    if history_id < 1:

        raise HTTPException(
            status_code=400,
            detail="ID riwayat tidak valid."
        )

    try:

        with get_connection() as conn:

            history = conn.execute(
                """
                SELECT filename
                FROM analysis_history
                WHERE id = %s
                """,
                (history_id,)
            ).fetchone()

            if not history:

                raise HTTPException(
                    status_code=404,
                    detail="Riwayat analisis tidak ditemukan."
                )

            filename = history[0]

            conn.execute(
                """
                DELETE FROM analysis_history
                WHERE id = %s
                """,
                (history_id,)
            )

            remaining = conn.execute(
                """
                SELECT COUNT(*)
                FROM analysis_history
                WHERE filename = %s
                """,
                (filename,)
            ).fetchone()[0]

        image_deleted = False

        if (
            remaining == 0
            and filename
            and Path(filename).name == filename
        ):

            file_path = UPLOAD_DIR / filename

            if file_path.is_file():

                try:

                    file_path.unlink()

                    image_deleted = True

                except OSError as error:

                    print(
                        "[ProductLens.AI] Gagal menghapus foto:",
                        repr(error)
                    )

        return {
            "success": True,
            "message": "Riwayat analisis berhasil dihapus.",
            "history_id": history_id,
            "filename": filename,
            "image_deleted": image_deleted
        }

    except HTTPException:
        raise

    except Exception as error:

        print(
            "[ProductLens.AI] Delete history error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal menghapus riwayat analisis."
        )


# =====================================================
# 23. MENGHAPUS SEMUA RIWAYAT ANALISIS
# =====================================================

@app.delete("/history")
def delete_all_analysis_history():

    try:

        with get_connection() as conn:

            filenames = conn.execute(
                """
                SELECT DISTINCT filename
                FROM analysis_history
                """
            ).fetchall()

            total = conn.execute(
                """
                SELECT COUNT(*)
                FROM analysis_history
                """
            ).fetchone()[0]

            conn.execute(
                """
                DELETE FROM analysis_history
                """
            )

        deleted_files = 0

        for row in filenames:

            filename = row[0]

            if (
                not filename
                or Path(filename).name != filename
            ):
                continue

            file_path = UPLOAD_DIR / filename

            if file_path.is_file():

                try:

                    file_path.unlink()

                    deleted_files += 1

                except OSError as error:

                    print(
                        "[ProductLens.AI] Gagal menghapus foto:",
                        repr(error)
                    )

        return {
            "success": True,
            "message": "Semua riwayat analisis berhasil dihapus.",
            "deleted_records": total,
            "deleted_files": deleted_files
        }

    except Exception as error:

        print(
            "[ProductLens.AI] Delete all history error:",
            repr(error)
        )

        raise HTTPException(
            status_code=503,
            detail="Gagal menghapus seluruh riwayat analisis."
        )
