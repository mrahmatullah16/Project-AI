# ProductLens.AI

Aplikasi web untuk mengenali produk sehari-hari dari foto, lalu menjawab pertanyaan tentang produk tersebut lewat chatbot. Pengenalan gambar, chatbot, dan database berjalan secara lokal, tanpa API AI dari luar.

## Fitur

- Pengenalan produk dari foto yang diunggah atau dari kamera laptop
- Peringatan saat model kurang yakin dengan hasilnya (skor di bawah 60%)
- Informasi produk: merek, kategori, deskripsi, dan kemasan
- Chatbot yang menjawab berdasarkan data produk di database
- Rekomendasi pertanyaan sesuai jenis produk
- Riwayat analisis dan riwayat chat
- Daftar akun dan login

## Teknologi

| Bagian | Teknologi |
|---|---|
| Frontend | HTML, CSS, JavaScript |
| Backend | Python, FastAPI |
| Pengenalan produk | YOLO26s (Ultralytics) |
| Chatbot | Qwen3 4B lewat Ollama |
| Database | PostgreSQL |

## Cara kerja

1. Pengguna mengunggah foto atau mengambilnya dengan kamera.
2. Backend menjalankan YOLO26s untuk mengenali produk.
3. Informasi produk diambil dari PostgreSQL dan hasilnya disimpan ke riwayat.
4. Pertanyaan pengguna dijawab Qwen3 berdasarkan data produk. Kalau Qwen3 tidak tersedia, jawaban diambil langsung dari database.

## Cara menjalankan

Unduh repo ini (**Code > Download ZIP**), ekstrak, lalu ikuti [CARA-MENJALANKAN.md](CARA-MENJALANKAN.md). Di catatan itu, folder `Produclens AI ChatBot` berarti folder hasil ekstrak yang berisi `requirements.txt`.

## Struktur folder

```
├── ProductLens-AI/
│   ├── backend/
│   │   ├── main.py          API, pengenalan produk, dan chatbot
│   │   ├── auth.py          Daftar akun dan login
│   │   ├── database.py      Koneksi PostgreSQL
│   │   └── models/best.pt   Model YOLO26s
│   └── frontend/            Halaman web
├── database.sql             Struktur tabel dan data produk
├── requirements.txt         Paket Python
└── CARA-MENJALANKAN.md      Panduan instalasi
```

## Produk yang dikenali (25 kelas)

| Jenis | Produk |
|---|---|
| Air mineral | Aqua 600ml, Le Minerale 600ml |
| Minuman berkarbonasi | Coca-Cola, Fanta, Sprite |
| Susu dan minuman cokelat | Ultramilk 250ml, Ultramilk Coklat 125ml, Ultramilk Strawberry, Milo 110ml |
| Teh | Sariwangi Original, Teh Kepala Djenggot |
| Mi instan | Indomie Goreng, Indomie Ayam Bawang, Mie Sedaap |
| Makanan ringan | Chitato Sapi 35gr, Chitato Sapi 68gr, Potabee, Silverqueen Chunky Bar |
| Perawatan diri | Sabun Lifebuoy, Shampo Dove, Head and Shoulders, Closeup, Pepsodent |
| Tisu | Tisu Nice, Tisu Paseo |

## Keterbatasan

- Produk di luar 25 kelas bisa salah dikenali sebagai kelas yang mirip, kadang dengan skor tinggi.
- Hasil terbaik didapat dari foto yang dekat, terang, dan tidak buram.
- Data komposisi, gizi, dan alergen belum lengkap. Selalu periksa label pada kemasan.
- Riwayat analisis belum dipisahkan per akun, dan halaman utama belum mewajibkan login. Aplikasi ini ditujukan untuk dijalankan di laptop sendiri, bukan di server publik.
