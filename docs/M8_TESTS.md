# Milestone 8 · Hasil pengujian Rowan

[Video 50 detik](m8final/rowan.mp4) · [Peta](m8final/map.png) · [Gereja](m8final/church.png) · [Guild Raid](m8final/guild.png) · [Pilihan Scarlett](m8final/heroine_scarlett_choice.png) · [Riwayat](m8final/history.png) · [Setelah dimuat](m8final/loaded.png)

Godot 4.8 stable 6b1d9928d, Linux, Compatibility, Mesa llvmpipe. Video merupakan hasil render OpenWorld dengan input terprogram pada 24 fps, 1.200 frame 1280 × 768 tanpa suara. Adegan dunia 640 × 384 diperbesar 2× nearest. Dialog dirender pada resolusi jendela. Tes memakai save kemenangan 7.1, menempatkan protagonis di depan tiap pintu, berjalan masuk dan keluar, memilih respons, menyimpan dan memuat lewat perintah menu. Ada lompatan lokasi antarpertemuan. Rekaman dibuat sebelum koreksi sebaran vegetasi di rute pasar, migrasi lokasi lama dan pembersihan permintaan tekstur. Empat gambar bangunan diambil ulang setelah perbaikan vegetasi dengan kamera dijauhkan dan HUD disembunyikan.

## Hasil dan reproduksi

Jalankan dari akar repo setelah impor dengan Godot 4.8 debug. Gunakan profil pengguna uji dan salinan proyek untuk tes render yang menulis gambar.

| Perintah setelah godot | Hasil |
|---|---|
| --headless --fixed-fps 60 --script tests/halls.gd | Pintu tertutup menahan pemain, berjalan ke sakristi, loket, kantor, papan dan ruang makan, pesan papan tersedia, keluar dan atap kembali. Koordinat lama di dua aula dialihkan ke pintu. |
| --fixed-fps 60 --script tests/halls.gd -- --photos | Empat tangkapan eksterior dan interior. |
| --headless --fixed-fps 24 --script tests/dialogue.gd | Tiga kunjungan sebelum boss, interaksi E, jeda, pilihan keyboard dan mouse, kontrol pulih, save dan load, poin tidak berulang. Data tanpa relationships diterima, nilai 101 ditolak. |
| --resolution 1280x768 --fixed-fps 24 --script tests/dialogue.gd -- --film | Sesudah boss dan pengambilan hadiah. Memerlukan user://expedition_test.sav dengan claimed. JPG berurutan di user:// dikodekan H.264 melalui FFmpeg. |
| --headless --script tests/dialogue_controls.gd | Kesembilan jawaban awal, pemulihan HP, auto, skip, kecepatan, flag dan relik terpasang lulus. |
| --script tests/heroine_depth.gd | Y-sort ketiga tokoh terverifikasi lewat perbandingan piksel depan dan belakang. |
| --resolution 1280x768 --disable-vsync --script tests/dialogue_perf.gd | Mode viewport pulih. Tombol dan ukuran area render dicek di 1280 × 720, 1600 × 900, 1920 × 1080 dan 2560 × 1440. Rasio 5:3 memberi ruang samping di 16:9. |

Regresi pada salinan bersih lulus. Validasi 32 PNG dan 408 tepi. Skrip headless move, village, combat, fluidity, equipment, forest, seamless, inventory, economy, save, crypt, king_controls, royal, royal_paths dan restart tulis/baca. Gunakan 30 fps untuk journey, market_movie, crypt_movie, check71 dan coronation, 60 fps untuk sisanya. Render v2, fluid_render, combat_render, village_render, forest_render, world_render, menus, crypt_render dan king_render selesai tanpa error. Save dari M6 (6c33e17) diuji dengan restart tulis di versi lama dan baca di versi baru. Tidak semua kombinasi save lama diuji.

Pada percobaan awal mimbar menghalangi akses ke sakristi dan perubahan vegetasi memblokir market_movie. Keduanya diperbaiki dan dites ulang. Peringatan ObjectDB saat keluar muncul di perjalanan dan tes aula. Setelah penambahan pembersihan pemuatan latar, pengulangan journey dan halls selesai tanpa peringatan itu. Setelah penyesuaian akhir lokasi save lama dan pembersihan, tes terarah halls, dialogue, dialogue_controls, save (19 pemeriksaan), journey, heroine_depth dan dialogue_perf diulang. Regresi lengkap dilakukan sebelum dua penyesuaian terakhir.

## Performa

Sampel 90 frame per kondisi setelah pemanasan. Node aktif menghitung node yang diizinkan memproses dan mempunyai proses frame atau fisika. Memori statis dari Godot, memori video dari monitor renderer perangkat lunak.

| Kondisi | FPS | ms/frame | Statis MiB | Video MiB | Aktif/total | Draw calls |
|---|---:|---:|---:|---:|---:|---:|
| Desa | 51,49 | 19,42 | 150,00 | 69,47 | 25/8374 | 107 |
| Dialog Elysia | 17,51 | 57,10 | 155,09 | 88,92 | 3/8374 | 93 |

Satu pembukaan hangat menggunakan 7,80 ms CPU dan 74,65 ms sampai frame pertama selesai. Angka ini tidak menjamin bebas jeda. Target 60 FPS belum tercapai di cloud. VRAM fisik dan performa GTX 1650 belum diuji. Peringatan VSync tidak tersedia di display virtual.

## Paket

- [Lembar desain](HEROINE_DESIGN.md), [arah visual](CHARACTER_ART_DIRECTION.md), [profil](HEROINE_PROFILES.md) dan [27 ekspresi](m82/expressions27.png).
- [Sprite](HEROINE_ASSET_PIPELINE.md) dan [portrait](PORTRAIT_SYSTEM.md). Master 1024 × 1536, ekspresi memakai lapisan, tiga arah sprite dicerminkan, gestur dua pose.
- [Integrasi dan kontrol](DIALOGUE_SYSTEM.md), [save](RELATIONSHIP_FOUNDATION.md) dan [rancangan jangka panjang](DYNAMIC_HAREM_DESIGN.md).
- Daftar berkas lengkap dari Git dengan `git diff --name-status checkpoint-m7.1..milestone-8-female-characters`.
