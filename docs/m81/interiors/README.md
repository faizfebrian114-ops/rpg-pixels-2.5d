# Rowan • Milestone 8.1 • Gate 3

[Rekaman OpenWorld](rooms.mp4) · [Denah gereja](plan.png)

Jalankan F5, lihat peta dengan M dan gunakan E di pintu. Berdiri di samping jalur kerja beberapa detik. Dekati tokoh lalu tekan E untuk berbicara.

| Lokasi dan tile pintu | Tangkapan layar Godot |
|---|---|
| Gereja Rowan (24,37) | [Luar](elysia_outside.png) · [Masuk](elysia.png) · [Elysia 1](elysia4.png) · [2](elysia5.png) · [3](elysia6.png) |
| Markas penjaga (65,51) | [Luar](scarlett_outside.png) · [Masuk](scarlett.png) · [Scarlett 1](scarlett4.png) · [2](scarlett5.png) · [3](scarlett6.png) · [4](scarlett7.png) |
| Toko alkemis (35,63) | [Luar](selene_outside.png) · [Masuk](selene.png) · [Selene 1](selene4.png) · [2](selene5.png) · [3](selene6.png) |

## Implementasi

- `village/buildings/hall.gd` mempertahankan ruang masuk selatan, dua baris bangku, altar utara dan ruang samping barat. Kaca patri, lilin, sinar dan bayangan memakai lapisan visual. `studio.gd` mengatur perlengkapan penjaga serta alkimia dari atlas `village/art/workshops.png`. `interior.gdshader` meredupkan luar ruangan.
- `village/world/village.gd` dan `overworld/rowan.gd` mengatur ruang bangunan dan vegetasi. Periksa lintasan di belakang markas bila dimensi berubah.
- `dialogue/catalog.gd` dan `dialogue/workplace.gd` mengatur sepuluh titik beserta gestur. Jalur lokal tetap. Bila pemain menghalangi, beri ruang agar tokoh bisa kembali. Properti tetap di tempat dan kegiatan tidak menghasilkan barang.
- `inventory/save.gd` menambahkan studio_revision = 1. Posisi save lama dalam area renovasi dipindahkan ke depan pintu. Rute kerja dimulai ulang saat memuat. Bila posisi tersimpan bertumpuk dengan tokoh di titik awal, pemain digeser 24 px ke selatan.

## Verifikasi

Godot 4.8 stable 6b1d9928d, Linux, Compatibility, Mesa llvmpipe. Jalankan dari akar proyek setelah impor, dengan direktori data uji terpisah.

```bash
godot --headless --fixed-fps 24 --script tests/rooms.gd
godot --fixed-fps 24 --script tests/studio_checks.gd
```

Lulus untuk masuk, rute kerja, dialog dan keluar di tiga lokasi. Pemeriksaan studio mencakup tabrakan, kamera, urutan gambar di dua sisi objek dan pemulihan posisi. Regresi lulus untuk halls, dialogue, save (19), seamless (142), journey dan market_movie.

Video 1280×768, 24 fps, 1.978 frame tanpa suara. Mode `--film` pada rooms.gd menulis JPEG ke user:// dan memperbarui PNG. Skrip memosisikan pemain di luar tiap lokasi lalu menjalankan input di dunia game. Denah memakai zoom khusus tanpa HUD. Rekaman mendahului koreksi terakhir untuk lintasan luar di belakang bangunan dan pemulihan posisi save. Pengujian ulang mencakup kedua koreksi. Belum ada tolok ukur perangkat pemain atau validasi akhir Gate 4.
