# Rowan 9.4.2 · Prototipe animasi pekerjaan

Basis `df73cb2`, branch `milestone-9-living-world`. Menunggu tinjauan visual. F5 tetap menggunakan gameplay 9.4.1.

[Rekaman dari Godot](work.mp4) · [Bara](bara.png) · [Rami](rami.png) · [Laras](laras.png)

## Audit dan usulan

Di 9.4.1, gerak kerja warga biasa mengayunkan ikon lewat `daily/motion.gd`. Bara memegang pedang, Rami mendapat apel dan Laras tidak memiliki pose khusus untuk menawarkan barang. Titik kerja Rami ada di dekat rumah pertanian sehingga tangannya tidak mencapai tanaman.

Contoh ini menggunakan enam pose tersendiri per warga, dengan waktu tahan yang berbeda pada setiap gerakan.

- Bara mengangkat palu, memukul landasan dan menarik tangan kembali. Percikan muncul ketika palu menyentuh besi.
- Rami membungkuk, meraih gandum, berdiri membawa ikatan dan menurunkannya kembali.
- Laras memilih apel, mengulurkannya, mengembalikan apel dan menyapa dengan tangan terbuka.

Usulan setelah disetujui adalah memilih animasi dan titik kerja dari data pekerjaan, memasang alat tetap di dunia, lalu menguji akses, jam layanan, percakapan dan cuaca di setiap lokasi. Tidak ada hasil panen, konsumsi stok, atau transaksi tambahan dalam prototipe.

## Berkas baru dan cara kerja

- `tests/work_preview/jobs.png` dan `.import` berisi atlas 6 × 3 sel 56 × 52 px, dibuat dengan generasi gambar berdasarkan sprite Rowan dan diproses untuk menjaga skala serta posisi kaki.
- `tests/work_preview/action.gd` beserta UID mengatur urutan pose, bayangan, alat dan interupsi. Komponen aktif saat warga berada di dekat pemain, sedang bekerja, tidak berjalan dan tidak diajak bicara.
- `tests/work_preview/review.gd` beserta UID memuat RowanV3, menahan waktu pagi, memasang komponen satu per satu dan mengatur kamera 3×. Pemain diposisikan untuk setiap cuplikan dan Rami ditempatkan di sisi gandum. Kamera dan penempatan ini hanya untuk uji.
- `docs/m942/` berisi laporan ini, tiga PNG dan video MP4 tanpa suara. Tidak ada modifikasi berkas gameplay sebelumnya.

## Reproduksi lokal

Dari root proyek dengan Godot 4.8 pada PATH. Mode grafis menulis ulang tiga PNG di folder laporan.

```powershell
godot --headless --import
godot --headless --fixed-fps 24 --script tests/work_preview/review.gd
godot --headless --fixed-fps 15 --script tests/work_preview/review.gd
godot --fixed-fps 24 --script tests/work_preview/review.gd
```

## Hasil dan batasan

Checkpoint kode lokal `547fe23`. Godot 4.8 stable Linux, llvmpipe. Uji headless 24 dan 15 FPS lulus untuk semua pose, siklus, interupsi dengan simulasi penanda percakapan, pemulihan, dan berhenti saat penugasan berubah. Uji dasar life.gd (267 pemeriksaan) dan traffic_live.gd (nol kegagalan) lulus selama tahap prototipe. Belum diuji menyeluruh lewat input E, cuaca, muat ulang save, atau Windows.

Rekaman pertama memperlihatkan pagar menutupi Rami dan kepala palu tertutup landasan. Titik berdiri dan urutan gambar disesuaikan. Rekaman ulang lulus dengan 5 siklus Bara, 2 Rami, 2 Laras. Sebagian pemain masih tertutup tepi kios ketika mendekati Laras. Sprite pekerjaan hanya menghadap kanan. Posisi alat dan ladang masih khusus demonstrasi. Tidak ada pengujian collision landasan atau penentuan rute ke titik panen baru.

Movie Maker menghasilkan 623 frame pada 24 FPS, durasi 25,96 detik, waktu proses 56 detik dan waktu render CPU 44,56 ms/frame. Dekode MP4 lulus. Driver tidak mendukung pengubahan VSync. Angka ini tidak mengukur FPS permainan normal atau biaya animasi seluruh desa. Perlu persetujuan tampilan sebelum integrasi, serta izin unggah branch tanpa merge.
