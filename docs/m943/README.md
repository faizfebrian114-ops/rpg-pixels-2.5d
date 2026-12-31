# Rowan 9.4.3 · Peta yang menyala

Prototipe lokal untuk penilaian pemilik. Branch `milestone-9-living-world`, basis 9.4.2 `d0a5c5e`, kode uji `c38f329`. F5 tetap menjalankan 9.4.2.

[Rekaman Godot](rowan.mp4) · [Markas](scarlett.png) · [Laboratorium](selene.png) · [Alun-alun](lunch.png) · [Gereja](elysia.png)

## Temuan dan usulan

Jadwal 9.4.2 sudah membedakan tiga karakter. Namun, Scarlett melipat tangan ketika memeriksa laporan, Selene memeriksa botol ketika meracik, dan Elysia hanya memiliki dua frame untuk membaca. Percakapan siang di daily/lunch.json membahas bekal tanpa merujuk ke pekerjaan mereka.

Contoh ini menguji satu kisah pendek dengan empat bagian. Scarlett memeriksa rute timur di peta, Selene bereksperimen dengan tinta, ketiganya membahas hasilnya saat makan siang, lalu Elysia menemukan pesan di buku doa. Gerakan masing-masing memakai enam pose dan waktu tahan yang berbeda. Urutan ini menonjolkan perhatian Scarlett pada patroli, humor Selene, serta kecemasan Elysia terhadap keselamatan warga.

Jika disetujui, usul integrasi adalah mengikat aktivitas ke jadwal saat warga tiba, memprioritaskan dialog pemain, dan menyediakan respons alternatif jika cuaca atau perjalanan mencegah pertemuan. Cerita di sini ditulis khusus untuk pratinjau. Belum ada memori kejadian, cabang cuaca, poin hubungan, quest, atau data save baru.

## Reproduksi

Dari direktori proyek dengan Godot 4.8 di PATH. Mode grafis memperbarui PNG di folder ini.

```powershell
godot --headless --import
godot --headless --fixed-fps 24 --script tests/heroine_preview/review.gd
godot --fixed-fps 24 --script tests/heroine_preview/review.gd
```

Berkas baru di `tests/heroine_preview/` mencakup `moments.gd`, `review.gd`, dua UID, `tasks.png` dan berkas impornya. Atlas 6 × 3 dengan sel 48 × 48 dibuat menggunakan generasi gambar dengan referensi sprite proyek, lalu dipotong dan dinormalisasi. Komponen sementara menyembunyikan sprite asli dan bayangannya saat tugas cocok dan memulihkan keduanya saat interupsi. Tidak ada berkas gameplay lama yang diubah. Bukti di `docs/m943/` mencakup laporan ini, empat PNG dan MP4 di atas.

Scene RowanV3 dijalankan dengan waktu yang ditetapkan per cuplikan. Skrip menyegarkan posisi warga berdasarkan jadwal, memindahkan pemain dan kamera 3×, serta memasang panel teks pratinjau. Percakapan makan siang diatur oleh skrip uji. Perjalanan antarcuplikan dan pemicu cerita otomatis belum diuji. Semua pose kerja baru menghadap satu arah.

## Hasil

Godot 4.8 stable Linux, llvmpipe. Uji headless dan rekaman grafis lulus untuk enam pose per tokoh, interupsi simulasi dan pemulihan tubuh serta bayangan, lebar teks dan posisi ketiganya saat makan siang. Regresi life.gd (267 pemeriksaan), meeting.gd dan dialogue_controls.gd lulus. Tidak ada kegagalan pada uji yang dijalankan. Belum diuji dengan interupsi input E langsung dalam prototipe, pada Windows atau selama sesi panjang.

Movie Maker menghasilkan 843 frame pada 24 FPS, 640 × 384, MP4 tanpa suara 35,125 detik. Dekode FFmpeg lulus. Waktu perekaman 147 detik dengan rata-rata waktu render CPU 102,54 ms per frame. Driver tidak mendukung perubahan VSync. Ini bukan pengukuran FPS bermain normal. Jubah Selene kurang kontras dengan karpet ungu dan ketiganya masih berdiri sejajar saat makan siang. Tinjau keterbacaan pose dan nada dialog sebelum integrasi.
