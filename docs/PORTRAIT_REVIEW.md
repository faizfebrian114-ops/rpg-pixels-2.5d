# Rowan · Tinjauan visual 8.2
> Arsip persetujuan kedua. Untuk 27 ekspresi dan konfigurasi terbaru lihat [sistem portrait](PORTRAIT_SYSTEM.md). Perintah uji di bawah merujuk commit 29fd2ae.

Dasar ilustrasi adalah revisi 2 pada 8df41c4. Buka PortraitPreview.tscn dengan Godot 4.8 lalu tekan F6. F5 tetap membuka dunia. Prototipe berdiri sendiri dan tidak mengakses save permainan.

[Rekaman 30 detik](m82/preview.mp4) · [Elysia](m82/elysia.png) · [Scarlett](m82/scarlett.png) · [Selene](m82/selene.png)

Baris dari atas mengikuti urutan Elysia, Scarlett, Selene. Kolom dari kiri menunjukkan normal, malu, senang, serius dan romantis. Matriks berasal dari potongan viewport Godot dengan animasi dimatikan.

![Lima ekspresi per karakter](m82/expressions.png)

## Cara meninjau

- Klik nama atau ekspresi untuk memilih langsung. Spasi, Enter dan panah kanan maju, panah kiri mundur.
- Auto berpindah setiap 3,6 detik. A mengaktifkan atau mematikan animasi untuk sesi ini. H menyembunyikan panel dan memperlihatkan ilustrasi sampai paha. Klik untuk memulihkan. Esc menutup preview.
- Teks percakapan digunakan untuk menilai ekspresi. Pilihan cerita, riwayat, skip, progres hubungan dan integrasi dunia menunggu tahap berikutnya.

## Struktur aset

- portraits/art memuat tujuh PNG orisinal dari OpenAI Image Generation. Tiga dasar transparan 1024 × 1536 adalah keluaran asli. Target master 2048 × 3072 belum tercapai. Latar senja khusus UI berdiri terpisah dari dunia pixel art.
- portrait.gd memuat tekstur pembicara aktif berdasarkan ID. Atlas wajah berukuran asli 1254 × 1254 memakai batas impor 512 piksel. Satu dasar RGBA8 dan satu atlas RGBA8 memerlukan sekitar 7 MiB tanpa mipmap, di luar latar dan buffer. Ini perkiraan ukuran tekstur.
- face.gdshader memadukan area wajah dengan batas lembut. Tiap kuadran atlas berukuran sumber 627 piksel. Urutan baca mulai kiri atas adalah malu, senang, serius, romantis. Kedipan memakai daerah kelopak dari ekspresi senang. BRIDGE, ANCHOR dan FACTOR menyelaraskan wajah dengan dasar. Periksa poni, bekas luka dan tahi lalat saat mengganti atlas. Detail ini masih bisa sedikit bergeser. Mata, alis dan bibir belum menjadi lapisan terpisah.
- preview.gd mengatur pergantian, redup dan terang pembicara, panel serta kontrol. Napas berupa gerakan vertikal lembut tanpa meregangkan gambar. Font DejaVu Serif disertai lisensi di portraits.
- Lima ekspresi ini digunakan untuk tinjauan bersama. Daftar sembilan ekspresi akhir berbeda tiap tokoh. Tunggu persetujuan visual kedua sebelum melengkapi paket.

## Verifikasi

Jalankan pada build editor dengan layar grafis dan direktori data pengujian terpisah.

```sh
godot --headless --import
godot --resolution 1280x720 --script tests/portrait_review.gd
godot --resolution 1280x720 --fixed-fps 24 --script tests/portrait_review.gd -- --film
```

Tes menulis ulang tangkapan layar di docs/m82. Mode film menghasilkan 720 frame JPEG di user:// untuk disusun dengan FFmpeg pada 24 fps. Rekaman menggunakan waktu tetap. Pengujian Linux Godot 4.8 stable GL Compatibility dengan Mesa llvmpipe memeriksa ukuran viewport 1280 × 720, 1600 × 900, 1920 × 1080 dan 2560 × 1440, lebar teks, 15 pilihan, putaran kembali, kedipan, mode statis, sembunyikan UI dan Auto. Performa GTX 1650 dan regresi permainan penuh belum diuji dalam revisi ini.
