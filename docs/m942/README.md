# Rowan 9.4.2 · Pekerjaan warga dan bengkel Bara

Branch `milestone-9-living-world`. Basis `df73cb2`, [prototipe](PROTOTYPE.md) `7890d6a`, integrasi `1ba64e9`. Menunggu penilaian pemilik sebelum 9.4.3. Jalankan proyek seperti biasa dengan F5 atau buka RowanV3.tscn.

[Video dari Godot](live/work.mp4) · [Bara](live/bara.png) · [Rami](live/rami.png) · [Laras](live/laras.png) · [Mira](live/mira.png) · [Bram](live/bram.png) · [Sari](live/sari.png)

## Mencoba di Rowan

1. Datang ke bengkel distrik F pada pagi hari. Buka pintu dengan E, masuk lurus lalu belok kiri setelah melewati landasan. Atap menghilang dan Bara bekerja di depan tungku. Dekati Bara dari sebelah kanan lalu tekan E untuk berdagang. Papan pemesanan di luar tetap tersedia.
2. Jadwal Senin normal mencakup berangkat pukul 07.30, toko buka pukul 08.00, makan siang pukul 12.00, kembali menempa pukul 12.45 dan tutup pukul 18.00. Beri waktu untuk perjalanan. Bara tetap bisa menempa di dalam saat badai.
3. Saat cuaca cerah sekitar pukul 09.45, periksa ladang gandum, pasar, klinik, dermaga dan toko. Jika jadwal berubah saat mendekat, tunggu sampai pekerja tiba. Save lama dengan perjalanan aktif dapat membutuhkan waktu untuk menghitung ulang jalur.

## Implementasi dan berkas

- `daily/work/action.gd` dan UID, `jobs.png`, `crafts.png` serta kedua berkas impor. Setiap warga memiliki baris atlas dan durasi pose. Bara, Rami dan Laras memiliki masing-masing enam pose. Tujuh belas warga lain menggunakan empat pose masing-masing. Total 86 pose kerja pada sel 56 × 52 px. Atlas tambahan dibuat dengan generasi gambar dari referensi sprite proyek lalu dipotong, disesuaikan skalanya dan diperiksa. Animasi tiga heroine tetap seperti 9.4.1.
- `daily/life.gd` dan `daily/motion.gd` mengatur aktivasi. Hanya pekerja dekat pemain yang sedang berada di posnya dan memiliki tugas cocok yang berganti pose. Komponen mengikuti langkah simulasi yang sudah ada. Perjalanan, percakapan dan perubahan tugas menghentikan pose. Animasi penawaran berhenti saat kios tutup. Ketika menu toko menjeda dunia, animasi juga berhenti.
- `village/buildings/house.gd` dan `rowan_v3/live/town.gd` mengatur tungku, cahaya, landasan, tabrakan dan posisi kerja Bara di dalam bengkel. Hanya bengkel Bara yang menggunakan susunan ini. Landasan digambar di belakang palu dengan tabrakan tetap pada kaki landasan. `rowan_v3/live/residents.gd` memindahkan pos Rami ke barisan gandum.
- `tests/work_preview/review.gd` dan UID menjalankan pemeriksaan pada scene utama. `docs/m942/live/` berisi MP4 dan enam PNG di atas. Folder induk menyimpan laporan serta arsip prototipe berupa PROTOTYPE.md, work.mp4, bara.png, rami.png, laras.png. Untuk mereproduksi prototipe lama gunakan commit 7890d6a.

## Verifikasi

Gunakan Godot 4.8 di PATH dari root proyek. Untuk merekam ulang dari ZIP tanpa dokumentasi buat folder docs/m942/live dahulu. Mode grafis menulis ulang PNG.

```powershell
godot --headless --import
godot --headless --fixed-fps 24 --script tests/work_preview/review.gd
godot --fixed-fps 24 --script tests/work_preview/review.gd
godot --disable-vsync --script tests/life_profile.gd -- --bench --crowd
```

Rekaman terkontrol memakai jam pagi 09.00. Skrip menempatkan pemain di depan pintu, menggunakan input E, bergerak masuk dan membuka toko. Kemudian skrip memindahkan pemain dan kamera di antara lokasi contoh dengan jam dibekukan. Gambar memakai kamera 2× atau 3×. Animasi berasal dari sistem pekerjaan yang dipakai F5. Video dibuat sebelum penyesuaian lebar tabrakan landasan dan penghentian penawaran saat pasar tutup.

Uji awal gagal ketika perubahan tanda tangan build tidak cocok dengan skrip bangunan turunan. Tanda tangan dipulihkan dan bengkel memakai pengaturan tersendiri. Uji Ina pukul 09.00 mendapati ia berbelanja. Uji kios setelah badai pukul 12.45 mendapati Laras masih makan siang. Pengujian mengikuti jadwal asli dengan memeriksa seluruh pekerja pukul 09.45 dan kios setelah pukul 13.15.

Uji akhir review.gd 24 FPS dari ZIP kode 1ba64e9 lulus sesudah impor bersih. Mencakup seluruh pose 20 warga, interupsi melalui penanda percakapan dan lanjut bekerja, akses toko dengan E, atap, jam makan, kerja di dalam saat badai, kios berhenti dan kembali menawarkan barang, keluar setelah tutup, posisi kerja bebas pada grid, perjalanan pagi ke bengkel dan jam buka. Pemeriksaan arsip dan dekode video H.264 787 frame (32,79 detik) lulus.

Lima belas skrip regresi lulus dalam rangkaian integrasi. Setelah penyesuaian tabrakan dan kondisi kios, sembilan skrip terkait dijalankan ulang dan lulus (life, weather, rowan_links, rowan_live, day_routes, traffic_live, meeting, daily_events, save). Enam lainnya (calendar, royal, combat, fluidity, dialogue_controls, inventory) terakhir dijalankan sebelum dua penyesuaian tersebut. Tidak ada kegagalan tersisa yang diketahui dalam kasus yang diuji.

## Profil dan keterbatasan

Godot 4.8 Linux llvmpipe, VSync tidak didukung. Startup 11,77 detik. Pagi 12,88 FPS, kedatangan 10,38, makan siang 11,78, badai 11,11, kerumunan 23 NPC aktif 10,72 (93,25 ms per frame, 145 draw call). Uji kerumunan sintetis mengukur aktivitas populasi, bukan 20 animasi pekerjaan serentak. Pembanding 9.4.1 sebesar 12,85 FPS dalam kerumunan dan profil sebelum V3 sebesar 86,90 ms per frame dalam kondisi berbeda. CPU proses rata-rata 211%, RSS puncak 528 MiB, tekstur akhir 118 MiB. Total pencarian rute 96 selama 51,98 ms. Biaya partikel tidak diisolasi dan performa mesin cloud bervariasi.

Belum diuji pada Windows, seluruh kombinasi jadwal mingguan atau migrasi semua save lama. Interupsi 20 pekerja memakai penanda percakapan, bukan input manual satu per satu. Animasi tugas satu arah, sementara gerak perjalanan tetap delapan arah. Peralatan kecil merupakan bagian sprite. Tidak ada perubahan ekonomi, penambahan hasil panen atau konsumsi barang dari animasi. Tinjau posisi Bara dan tempo gerak sebelum memulai 9.4.3.
