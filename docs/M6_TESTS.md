# Verifikasi Milestone 6

Basis de0adc6, Godot 4.8 stable 6b1d9928d, Linux x86_64. Grafik OpenGL Compatibility dengan llvmpipe di Xvfb. Audio Dummy saat uji render. Tidak ada uji ekspor Windows, uji laptop fisik atau pengukuran subjektif oleh pemain.

[Video satu pengambilan](m6/gameplay.mp4) direkam lewat Godot Movie Maker dengan input sintetis. 2.126 frame pada 30 fps, 70,87 detik. Skrip tests/market_movie.gd memakai rute tests/journey.gd, tanpa memindahkan pemain lewat assignment, mengubah saldo, atau menyuntikkan item. Slime pertama mati, pemain kembali dengan 2 emas dan 1 gel. Saldo setelah jual 54, setelah beli 2. Steel Sword dan Leather Armor menghasilkan attack 27, defense 3 dan maksimum stamina 112. Setelah memburu Slime kedua saldo 4 dan gel 1. Screenshot diambil dari viewport saat rute ini dijalankan.

| Uji | Hasil |
|---|---|
| inventory | Lulus sebelum integrasi. 30 slot, split, tumpukan lintas slot, pertukaran, sortir, kapasitas paket campuran |
| economy | 190 pemeriksaan lulus termasuk input mouse, pause, drop, Q, Sari, harga, pencegahan jual ganda, stat ulang, 3 tameng × 8 arah × 6 state dan retry loot penuh |
| save | 19 pemeriksaan lulus termasuk korupsi, backup, status peti, pintu, monster, drop, gear dan sesi baru |
| restart | Tulis dan baca lulus dalam dua proses terpisah |
| menus | Batas menu dan tombol untuk tas serta dua toko di 640 × 384, 800 × 600, 1024 × 768 dan 1280 × 720 lulus. Semua ikon termuat |
| Aset V1, move, v2 | 32 PNG dan 408 tepi, gerak dan render V2 lulus |
| village, combat, fluidity, equipment, forest, seamless | 138, 60, 242, 1.849, 298 dan 142 pemeriksaan lulus |
| Render | village_render, combat_render, fluid_render, forest_render dan world_render selesai. Pemeriksaan render fluidity 7, forest 7 dan world 11 lulus. equipment_movie dengan --block dan --gameplay selesai |
| journey | Rute lengkap 5.1 lulus, selisih per tick maksimal pemain 3,42 piksel dan kamera 6,84 piksel |

Dalam beberapa percobaan awal tes lama, audio WAV masih dirujuk saat proses berhenti. Setelah menambah jeda 500 ms di akhir combat.gd dan equipment_movie.gd, tiga pengulangan combat dan uji gameplay equipment selesai tanpa laporan tersebut. Driver virtual menolak pengaturan VSync.

Sampel world_performance dengan 135 frame grafis per area memberi rata-rata waktu frame Rowan 16,19 ms, perbatasan 13,68 ms dan Deep Forest 15,00 ms. Puncak memori statis 180,1 MiB. Juga dijalankan headless 480 frame per area. Angka ini bergantung pada mesin dan beban, bukan jaminan FPS. Pemeriksaan pose memvalidasi frame, visibilitas dan tekstur, bukan semua piksel setiap kombinasi.

## Reproduksi dari root proyek

Gunakan salinan kerja untuk pengujian render karena beberapa skrip menulis ulang screenshot dokumentasi.

```bash
godot --headless --import
python tests/validate_assets.py
for suite in inventory economy save move village combat fluidity equipment forest seamless world_performance
do
  godot --headless --fixed-fps 60 --script tests/$suite.gd
done
godot --headless --script tests/restart.gd -- --write
godot --headless --script tests/restart.gd -- --read
godot --audio-driver Dummy --script tests/menus.gd
godot --headless --fixed-fps 30 --script tests/journey.gd
godot --fixed-fps 30 --write-movie /tmp/market.avi --script tests/market_movie.gd
ffmpeg -i /tmp/market.avi -c:v libx264 -preset faster -crf 22 -pix_fmt yuv420p -c:a aac -movflags +faststart docs/m6/gameplay.mp4
```

[Daftar perubahan](M6_FILES.txt) · [Tas](INVENTORY.md) · [Equipment](EQUIPMENT.md) · [Simpanan](SAVE_SYSTEM.md)
