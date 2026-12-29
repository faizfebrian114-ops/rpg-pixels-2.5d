# Bukti pengujian 5.1

Godot 4.8 stable official 6b1d9928d, Linux, GL Compatibility OpenGL Mesa llvmpipe. Viewport 640 × 384, jendela 1280 × 768. Driver tampilan virtual melaporkan V-Sync tidak tersedia.

## Perjalanan yang direkam

[MP4 49,23 detik, 1.477 frame H.264 30 fps dengan audio AAC](m51/journey.mp4). Godot Movie Maker menjalankan tests/journey.gd dalam satu pengambilan dari alun-alun, melewati gerbang, mengalahkan Slime, mengambil loot, melanjutkan ke Outer Forest dan kembali lewat jalur yang sama. Skrip memakai input gerak, sprint dan mouse sintetis, tidak mengatur posisi atau kamera, tidak menekan E atau F. Titik awal (1456,1518), terjauh sekitar (4455,1329), akhir (1459,50; 1518,36). Di akhir ada 2 Gold dan 1 Slime gel. Tidak ada pemotongan atau perubahan kecepatan video.

Pemeriksaan tiap tick memastikan instance pemain, scene dan kamera tetap sama serta sektor kaki pemain siap. Perpindahan maksimum pemain 3,42 px per tick, selisih posisi kamera maksimum 6,84 px pada sampling physics dengan render 30 Hz. Tidak ditemukan lompatan posisi atau celah pada jalur yang diamati. Rekaman dibuat selama pengembangan 5.1 sebelum penyesuaian akhir jarak streaming, anggaran kerja dan patroli non-Slime. Skrip perjalanan diulangi secara headless setelah penyesuaian dengan hasil akhir sama. Screenshot wilayah memakai penempatan terkontrol secara terpisah. Video offline tidak mengukur FPS nyata.

## Pengukuran runtime

tests/world_performance.gd berjalan terpisah dari Movie Maker. Tiga sampel masing-masing 135 frame grafis tanpa fixed FPS. Pertama di desa. Kedua menempatkan pemain dekat batas lalu menahan arah kanan. Ketiga memindahkan pemain langsung ke Deep Forest untuk menguji pemuatan dingin. Angka terakhir menguji kondisi lebih berat daripada berjalan normal melalui sektor yang sudah dipersiapkan. Area dan waktu tempuh antar-run bisa bervariasi mengikuti FPS. Kolom node menghitung seluruh node dalam SceneTree termasuk yang tidak memproses AI. Draw calls dan AI adalah puncak. Memori adalah puncak static memory Godot, tidak mencakup seluruh RSS atau VRAM.

| Lokasi | FPS rata-rata | Frame rata-rata / p95 / terlama (ms) | Node | Draw calls | AI | MiB | Sektor akhir | Puncak kerja stream (ms) |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| Rowan | 17,0 | 58,70 / 101,25 / 165,33 | 8.568 | 123 | 0 | 147,6 | 0 | 0,16 |
| Perbatasan | 23,3 | 42,84 / 83,80 / 270,42 | 11.318 | 120 | 2 | 157,1 | 6 | 16,90 |
| Deep Forest | 19,0 | 52,52 / 101,73 / 255,44 | 17.843 | 139 | 2 | 179,8 | 9 | 90,45 |

Sebelum batas sektor dan batch disesuaikan, sampel Deep Forest mencatat 13,0 FPS, 23.810 node dan 200,6 MiB. Ini perbandingan dua run, bukan jaminan hasil pada mesin lain. Pengukuran headless setelah optimasi, 480 frame per lokasi pada fixed FPS 60, menghasilkan rata-rata waktu komputasi 0,20 / 0,50 / 1,04 ms dan p95 0,70 / 2,19 / 3,98 ms. Pengujian tersebut melewati rendering.

**Target kestabilan 60 FPS belum terbukti.** Render grafis cloud memakai CPU. Ada lonjakan waktu frame dan anggaran stream dapat terlampaui, khususnya saat pemuatan dingin. GTX 1650 belum diuji. Tidak semua sudut peta diuji secara manual.

## Pengujian dan reproduksi

- V1 memvalidasi 32 PNG dan 408 tepi. V2 move.gd serta render v2.gd selesai.
- village.gd 138 pemeriksaan, combat.gd 60, fluidity.gd 242, equipment.gd 1.849, forest.gd 298. Semua lulus. Render desa, arena dan fluidity selesai, termasuk tujuh pemeriksaan fluid_render.gd. Scene arsip dipakai untuk menjaga tes lama.
- seamless.gd 142 pemeriksaan lulus. Mencakup HP, stamina, tameng dan identitas pemain, pintu, M, collision bank, perjalanan fisik dan jalur navigasi di keempat jembatan, pelepasan sektor serta pemulihan status peti dan HP musuh. Termasuk pengulangan per tick. Penempatan di lokasi berjauhan hanya untuk isolasi kasus. world_render.gd memeriksa penyimpanan 11 PNG.
- Referensi [arsitektur dan peta](WORLD_STREAMING.md). Untuk mengulang, jalankan dari akar checkout. Tes render mengganti gambar dokumentasi, jadi gunakan salinan untuk menjaga bukti lama. Contoh Linux dengan direktori rekaman kosong.

```sh
godot --headless --import
python tests/validate_assets.py
for suite in move village combat fluidity equipment forest seamless; do
  godot --headless --fixed-fps 60 --script tests/$suite.gd
done
godot --headless --fixed-fps 30 --script tests/journey.gd
godot --headless --fixed-fps 60 --script tests/world_performance.gd
godot --audio-driver Dummy --disable-vsync --script tests/world_performance.gd
godot --audio-driver Dummy --fixed-fps 60 --script tests/world_render.gd
mkdir -p /tmp/rowan51
godot --fixed-fps 30 --write-movie /tmp/rowan51/f.png --script tests/journey.gd
ffmpeg -framerate 30 -i /tmp/rowan51/f%08d.png -i /tmp/rowan51/f.wav -c:v libx264 -crf 14 -pix_fmt yuv420p -c:a aac -shortest journey.mp4
```
