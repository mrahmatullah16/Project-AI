# Cara Menjalankan ProductLens.AI di Laptop Lain

Web ini berjalan di laptop sendiri (localhost), jadi setiap laptop perlu disiapkan satu kali.

## B. Persiapan (cukup sekali)

### 1. Instal aplikasi

- [Python 3.14](https://www.python.org/downloads/) (centang **Add Python to PATH**)
- [PostgreSQL 18](https://www.postgresql.org/download/windows/) (ingat password yang dibuat saat instalasi)
- [Ollama](https://ollama.com/download)

Siapkan internet, RAM minimal 8 GB, dan ruang kosong sekitar 10 GB.

### 2. Unduh model chatbot (sekitar 2,5 GB)

```powershell
ollama pull qwen3:4b
```

### 3. Instal paket Python

Ekstrak `Produclens AI ChatBot.zip`. Buka folder `Produclens AI ChatBot` (yang berisi `requirements.txt`) di File Explorer, klik kanan, pilih **Open in Terminal**. Lalu jalankan satu per satu:

```powershell
py -m venv .venv
```

```powershell
.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Laptop yang punya GPU NVIDIA bisa lebih cepat dengan PyTorch versi CUDA (lihat https://pytorch.org/get-started/locally/). Tanpa itu web tetap jalan memakai CPU.

### 4. Buat database

Masukkan password PostgreSQL milikmu setiap kali diminta.

```powershell
& "C:\Program Files\PostgreSQL\18\bin\createdb.exe" -U postgres productlens
```

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d productlens -f database.sql
```

### 5. Buat file `.env`

Buat file baru di `ProductLens-AI\backend\` dengan nama `.env` (bukan `.env.txt`):

```
DB_HOST=localhost
DB_PORT=5432
DB_NAME=productlens
DB_USER=postgres
DB_PASSWORD=isi_password_postgresql_kamu
AUTH_SECRET_KEY=isi_teks_acak_minimal_32_karakter
ACCESS_TOKEN_EXPIRE_MINUTES=480
```

## C. Menjalankan web (setiap kali mau dipakai)

Pastikan Ollama sudah terbuka. Buka **dua** terminal dari folder `Produclens AI ChatBot`.

**Terminal 1, backend:**

```powershell
.venv\Scripts\python.exe -m uvicorn main:app --app-dir ProductLens-AI\backend --host 127.0.0.1 --port 8000
```

Tunggu sampai muncul `YOLO26s berhasil dimuat!` dan `Application startup complete`.

**Terminal 2, tampilan web:**

```powershell
py -m http.server 5501 --bind 127.0.0.1 --directory ProductLens-AI\frontend
```

Buka di browser: **http://127.0.0.1:5501/landing.html**

Daftar akun baru dulu, lalu login. Kedua terminal jangan ditutup selama web dipakai.

## D. Kalau ada masalah

| Masalah | Solusi |
|---|---|
| Web terbuka tapi login atau daftar gagal | Pastikan Terminal 1 masih jalan dan PostgreSQL aktif |
| `password authentication failed` | Periksa `DB_PASSWORD` di `.env` |
| `AUTH_SECRET_KEY belum dikonfigurasi` | Isi `AUTH_SECRET_KEY` di `.env`, lalu jalankan ulang backend |
| Chatbot tidak menjawab | Buka Ollama, cek dengan `ollama list` bahwa `qwen3:4b` ada |
| `Model tidak ditemukan` | Pastikan `best.pt` ada di `ProductLens-AI\backend\models` |
| Port sudah dipakai | Tutup terminal lama yang masih menjalankan web |
