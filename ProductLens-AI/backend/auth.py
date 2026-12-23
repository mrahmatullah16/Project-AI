
# =====================================================
# PRODUCTLENS.AI - AUTH.PY
# Authentication: Register, Login, JWT
# Database: PostgreSQL
# Password Hashing: Argon2
# =====================================================

import os
import re
import jwt

from pathlib import Path
from datetime import datetime, timedelta, timezone

from dotenv import load_dotenv

from fastapi import (
    APIRouter,
    HTTPException,
    Depends,
    status
)

from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from pydantic import BaseModel, Field

from pwdlib import PasswordHash
from jwt.exceptions import InvalidTokenError
from psycopg.errors import UniqueViolation

from database import get_connection


# =====================================================
# 1. KONFIGURASI
# =====================================================

BASE_DIR = Path(__file__).resolve().parent

load_dotenv(BASE_DIR / ".env")

AUTH_SECRET_KEY = os.getenv("AUTH_SECRET_KEY", "")

ALGORITHM = "HS256"

try:
    ACCESS_TOKEN_EXPIRE_MINUTES = int(
        os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "480")
    )
except ValueError:
    ACCESS_TOKEN_EXPIRE_MINUTES = 480

password_hash = PasswordHash.recommended()

# Dummy hash untuk membantu mengurangi perbedaan waktu
# respons ketika email pengguna tidak ditemukan.
DUMMY_HASH = password_hash.hash("dummy-password-for-timing")

bearer_scheme = HTTPBearer(auto_error=False)

router = APIRouter(
    prefix="/auth",
    tags=["Authentication"]
)


# =====================================================
# 2. MODEL DATA
# =====================================================

class RegisterRequest(BaseModel):

    name: str = Field(
        min_length=2,
        max_length=100
    )

    email: str = Field(
        min_length=5,
        max_length=254
    )

    password: str = Field(
        min_length=8,
        max_length=128
    )


class LoginRequest(BaseModel):

    email: str = Field(
        min_length=5,
        max_length=254
    )

    password: str = Field(
        min_length=1,
        max_length=128
    )


# =====================================================
# 3. VALIDASI EMAIL
# =====================================================

def normalize_email(email):

    email = email.strip().lower()

    pattern = r"^[^@\s]+@[^@\s]+\.[^@\s]+$"

    if not re.fullmatch(pattern, email):

        raise HTTPException(
            status_code=400,
            detail="Format email tidak valid."
        )

    return email


# =====================================================
# 4. HASH PASSWORD
# =====================================================

def hash_password(password):

    return password_hash.hash(password)


def verify_password(password, hashed_password):

    return password_hash.verify(
        password,
        hashed_password
    )


# =====================================================
# 5. MEMBUAT JWT TOKEN
# =====================================================

def create_access_token(user_id):

    if not AUTH_SECRET_KEY:

        raise HTTPException(
            status_code=503,
            detail="AUTH_SECRET_KEY belum dikonfigurasi."
        )

    expire = datetime.now(timezone.utc) + timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    payload = {
        "sub": str(user_id),
        "iat": datetime.now(timezone.utc),
        "exp": expire
    }

    token = jwt.encode(
        payload,
        AUTH_SECRET_KEY,
        algorithm=ALGORITHM
    )

    return token


# =====================================================
# 6. MEMERIKSA TOKEN DAN PENGGUNA
# =====================================================

def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(
        bearer_scheme
    )
):

    if credentials is None:

        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Silakan login terlebih dahulu.",
            headers={"WWW-Authenticate": "Bearer"}
        )

    if not AUTH_SECRET_KEY:

        raise HTTPException(
            status_code=503,
            detail="Konfigurasi autentikasi belum tersedia."
        )

    token = credentials.credentials

    try:

        payload = jwt.decode(
            token,
            AUTH_SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        user_id = payload.get("sub")

        if not user_id:

            raise InvalidTokenError("Token tidak memiliki user ID.")

        user_id = int(user_id)

    except (InvalidTokenError, ValueError, TypeError):

        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token tidak valid atau sudah kedaluwarsa.",
            headers={"WWW-Authenticate": "Bearer"}
        )

    try:

        with get_connection() as conn:

            user = conn.execute(
                """
                SELECT id, name, email, created_at
                FROM users
                WHERE id = %s
                """,
                (user_id,)
            ).fetchone()

        if not user:

            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Akun tidak ditemukan."
            )

        return {
            "id": user[0],
            "name": user[1],
            "email": user[2],
            "created_at": user[3]
        }

    except HTTPException:
        raise

    except Exception as error:

        print("[AUTH] User verification error:", repr(error))

        raise HTTPException(
            status_code=503,
            detail="Gagal memverifikasi akun."
        )


# =====================================================
# 7. REGISTER
# =====================================================

@router.post("/register", status_code=201)
def register_user(request: RegisterRequest):

    name = request.name.strip()
    email = normalize_email(request.email)
    password = request.password

    if len(name) < 2:

        raise HTTPException(
            status_code=400,
            detail="Nama minimal 2 karakter."
        )

    hashed_password = hash_password(password)

    try:

        with get_connection() as conn:

            # Memeriksa email yang sudah digunakan
            existing_user = conn.execute(
                """
                SELECT id
                FROM users
                WHERE LOWER(email) = LOWER(%s)
                """,
                (email,)
            ).fetchone()

            if existing_user:

                raise HTTPException(
                    status_code=409,
                    detail="Email sudah terdaftar."
                )

            # Menyimpan akun baru
            user = conn.execute(
                """
                INSERT INTO users (
                    name,
                    email,
                    password_hash
                )
                VALUES (%s, %s, %s)
                RETURNING id, name, email, created_at
                """,
                (
                    name,
                    email,
                    hashed_password
                )
            ).fetchone()

        return {
            "success": True,
            "message": "Akun berhasil dibuat!",
            "user": {
                "id": user[0],
                "name": user[1],
                "email": user[2],
                "created_at": user[3].isoformat()
            }
        }

    except HTTPException:
        raise

    except UniqueViolation:

        raise HTTPException(
            status_code=409,
            detail="Email sudah digunakan."
        )

    except Exception as error:

        print("[AUTH] Register error:", repr(error))

        raise HTTPException(
            status_code=503,
            detail="Gagal membuat akun. Periksa koneksi database."
        )


# =====================================================
# 8. LOGIN
# =====================================================

@router.post("/login")
def login_user(request: LoginRequest):

    email = normalize_email(request.email)
    password = request.password

    try:

        with get_connection() as conn:

            user = conn.execute(
                """
                SELECT
                    id,
                    name,
                    email,
                    password_hash,
                    created_at
                FROM users
                WHERE LOWER(email) = LOWER(%s)
                """,
                (email,)
            ).fetchone()

        if not user:

            verify_password(
                password,
                DUMMY_HASH
            )

            raise HTTPException(
                status_code=401,
                detail="Email atau password salah."
            )

        # Memeriksa password
        if not verify_password(password, user[3]):

            raise HTTPException(
                status_code=401,
                detail="Email atau password salah."
            )

        # Membuat token
        access_token = create_access_token(user[0])

        return {
            "success": True,
            "message": "Login berhasil!",
            "access_token": access_token,
            "token_type": "bearer",
            "expires_in": ACCESS_TOKEN_EXPIRE_MINUTES * 60,

            "user": {
                "id": user[0],
                "name": user[1],
                "email": user[2],
                "created_at": (
                    user[4].isoformat()
                    if user[4]
                    else None
                )
            }
        }

    except HTTPException:
        raise

    except Exception as error:

        print("[AUTH] Login error:", repr(error))

        raise HTTPException(
            status_code=503,
            detail="Gagal melakukan login. Periksa koneksi database."
        )


# =====================================================
# 9. PROFIL PENGGUNA YANG SEDANG LOGIN
# =====================================================

@router.get("/me")
def get_my_profile(
    current_user: dict = Depends(get_current_user)
):

    return {
        "success": True,
        "user": current_user
    }
