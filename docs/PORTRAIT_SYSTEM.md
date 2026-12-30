# Portrait Rowan · 8.2

Persetujuan visual kedua diberikan untuk [prototipe lima ekspresi](PORTRAIT_REVIEW.md). Buka PortraitPreview.tscn dan tekan F6 untuk mencoba paket lengkap. Klik nama dan ekspresi, tekan H untuk melihat ilustrasi sampai paha atau A untuk mematikan gerakan. Dialog di sini adalah contoh untuk menguji nada suara tiap tokoh.

![Perbandingan hasil render](m82/expressions27.png)

Urutan kolom pada tiap baris mengikuti tombol di layar.

| Tokoh | Ekspresi dari kiri ke kanan |
|---|---|
| Elysia | Normal, malu, senang, merona, romantis, terkejut, gugup, panik, sedih |
| Scarlett | Normal, malu, senang, marah, romantis, serius, kesal, percaya diri, cemburu |
| Selene | Normal, menggoda, senyum, serius, romantis, terkejut, kedip, percaya diri, sedih |

## Lapisan dan data

Di portraits/portrait.gd, present(id, mood) menerima indeks karakter dan ekspresi mulai nol. SLOTS memetakan tombol ke dasar netral, atlas faces (1–4), atlas extra (5–8) atau dua kombinasi (9–10). Wajah merona Elysia menggabungkan mata malu dengan mulut gugup dan tambahan rona pipi. Selene menggoda memakai lirikan dan senyum dari pose kedip. Shader menggunakan koordinat sumber dan batas lembut di dalam garis rahang. Perubahan kecil pada poni, bekas luka dan tepi mata masih mungkin terjadi.

Setiap pembicara memakai satu PNG transparan asli 1024 × 1536 dan dua atlas wajah 1254 × 1254 yang diimpor pada 512 × 512. Sekitar 8 MiB untuk ketiganya bila RGBA8 tanpa mipmap. Angka ini perkiraan, di luar latar dan buffer. Target master 2048 × 3072 belum tercapai. Tidak dilakukan pembesaran semu pada sumber.

Untuk memperluas daftar, tambahkan PNG dengan akhiran yang sama di portraits/art, lalu isi IDS, BRIDGE, ANCHOR, FACTOR dan SLOTS. Perbarui label, contoh dialog serta jumlah tombol dan ukuran matriks tinjauan. Semua perubahan tersebut berada di modul preview. Aset dibuat dengan OpenAI Image Generation dari desain revisi 2. Ketentuan sumber ada di [panduan visual](CHARACTER_ART_DIRECTION.md).

Tes Godot 4.8 melalui `godot --script tests/portrait_review.gd` memeriksa 27 pilihan, lebar teks, kontrol otomatis, kedipan, mode statis, putaran kembali dan empat ukuran viewport. Matriks berisi potongan hasil render 1280 × 720. Video 15 ekspresi terdahulu tetap tersedia sebagai arsip.
