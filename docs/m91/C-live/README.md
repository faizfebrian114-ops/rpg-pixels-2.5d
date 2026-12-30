# Rowan V3 • 9.1 • Regional Trading Village

Implementasi C untuk review pemilik di branch `milestone-9-living-world`, berbasis greybox 2529359 dan checkpoint 8.1 bbeac41. Gunakan `git log -1 --oneline -- RowanV3.tscn` untuk hash implementasi. Tahap 9.2 belum dimulai.

## Review

[Denah C](../C.png) · [Rowan 8.1](before.png) · [Alun-alun V3](fountain.png) · [Peta dalam game](chart.png) · [Video](walk.mp4)

| Distrik | Tampilan dan interior |
|---|---|
| A | [Plaza](A.png) dan [balai](inside_hall.png) |
| B | [Pasar](B.png), [toko](shop.png), [interior toko](inside_store.png), [tavern](inside_inn.png), [gudang](inside_depot.png) |
| C | [Gereja](C.png), [altar](inside_church.png), [rumah Elysia](inside_elysia.png) |
| D | [Markas](D.png), [ruang penjaga](inside_watch.png), [rumah Scarlett](inside_scarlett.png) |
| E | [Hunian](E.png), [rumah warga](inside_house2.png), [Guild Raid](inside_guild.png) |
| F | [Pandai besi](F.png), [rak senjata](inside_forge.png), [bengkel](inside_workshop.png) |
| G | [Alkemis](G.png), [laboratorium](inside_lab.png), [rumah Selene](inside_selene.png) |
| H | [Rumah pemain](H.png), [buku simpan](inside_player.png), [klinik](inside_clinic.png) |
| I | [Gazebo](I.png), [dermaga](pier.png) |
| J | [Gerbang](J.png), [pos](inside_post.png) |

Video aktual Godot Movie Maker, 1.052 frame pada 24 FPS, 640 × 384, durasi 43,83 detik. Skrip memosisikan pemain di tiap lokasi lalu menggerakkannya dengan input. Transisi antarlokasi dipercepat dengan memindah titik awal. Video direkam sebelum perbaikan posisi Bram, penyelarasan jembatan kedua dan perubahan furnitur terakhir termasuk tempat tidur pemain. PNG interior diperbarui untuk perubahan tersebut. Foto memakai posisi kamera uji. Kecepatan video tetap dan tidak mengukur FPS gameplay.

## Kontrol dan penyimpanan

Impor project.godot di Godot 4.8, F5 untuk RowanV3. WASD, Shift, E, M, I tetap berlaku. OpenWorld.tscn bisa dijalankan sendiri dengan F6 untuk 8.1. Tombol Muat/Lanjut membaca rowan_v3.sav atau cadangannya. Jika kedua file belum ada, ia membaca rowan.sav atau cadangannya. Untuk meneruskan progres lama, muat dulu sebelum membuat simpanan V3. Tidak ada pemuatan otomatis saat F5. Save lama dalam wilayah desa lama dipindah ke plaza. Pintu lama dan peti rusa disesuaikan. Pintu V3 disimpan dengan ID. Simpan manual lewat menu atau buku di rumah. Portal dungeon tetap memakai autosave. Jangan menimpa file lama dengan file V3.

## Struktur dan keputusan

- RowanV3.tscn memakai struktur node OpenWorld dan skrip turunan. project.godot membuka scene ini. OpenWorld asli tetap ada. Peta baru berada di X −8192 sampai 0, Y 0 sampai 7168. Hutan dan dungeon tetap di koordinat lama. Dua jembatan timur dapat dilalui langsung. Papan ujung jalan utara dan selatan menawarkan perjalanan pintas melalui E. Jalur lama melewati bekas desa yang menjadi padang.
- rowan_v3/live/land.gd membaca Grid(2), memakai TileMapLayer dan terrain V2, water.gdshader dan collider air. town.gd menyusun lokasi, bangunan, tanda dan jalur AStarGrid2D yang memperhitungkan penghalang. Panggil route(start,goal) dengan koordinat tile desa setelah bangunan siap. Hasil berupa posisi dunia. Ukuran greybox merupakan batas lahan. Bangunan menyesuaikan aset V2 di dalamnya. Nomor lokasi dan gerbang mengacu ke denah C.
- residents.gd menambah 16 warga dengan nama dan interaksi. Empat warga lama dan tiga heroine tetap ada. Laras memakai katalog Sari. service.gd menangani klinik, istirahat di taman, penunjuk jalan dan buku simpan. Beberapa rumah dan tempat kerja masih berfungsi sebagai tempat tinggal, percakapan atau informasi. Tidak ada jadwal harian, simulasi produksi, sistem berkuda, penyimpanan barang rumah atau romance baru.
- world.gd, map.gd dan save.gd dalam folder live mengatur dunia, peta dan migrasi. Perubahan shared terdapat pada overworld/world.gd, paths.gd, stream.gd, chart.gd dan dungeon/interior.gd. Portal memakai titik pulang dari dunia aktif.
- landmarks.png dan people.png adalah dua atlas orisinal dari image generation dalam sesi ini, dipotong saat runtime dengan AtlasTexture. Aset lain dari proyek. Tidak ada aset eksternal baru. Metadata .import dan .uid disertakan.
- Bukti render di folder ini. tests/rowan_live.gd menguji akses, perdagangan dan foto. tests/rowan_links.gd memeriksa migrasi, rute dan layanan. tests/rowan_profile.gd mengukur performa dan memperbarui interior. tests/royal.gd kini mendukung --v3.

## Pengujian

Gunakan profil data uji terpisah. Perintah render menulis ulang dokumentasi.

```bash
godot --headless --import
godot --headless --fixed-fps 24 --script tests/rowan_live.gd
godot --headless --fixed-fps 60 --script tests/rowan_links.gd
godot --headless --fixed-fps 60 --script tests/royal.gd -- --v3
godot --fixed-fps 24 --script tests/rowan_live.gd -- --photos
godot --audio-driver Dummy --disable-vsync --script tests/rowan_profile.gd
godot --fixed-fps 24 --write-movie /tmp/rowan.avi --script tests/rowan_live.gd -- --film
```

Lulus di Godot 4.8 stable Linux. 23 pintu dan atap, tiga dialog, jual beli tiga titik, save dan baca ulang, migrasi fixture 8.1 termasuk posisi, emas, pintu gereja dan afeksi. Jalur dari gerbang ke 27 lokasi diuji dengan bentuk kaki pemain dan kedua jembatan dilalui bolak-balik. Pemeriksaan layanan dan 20 warga lulus. Uji raja V3 mencakup tiga fase, retry, item, portal terhalang, kembali, reload dan masuk lagi. Regresi pada scene lama lulus 20 proses yang tercantum di [laporan desain](../README.md). Bukan semua tes lama dijalankan ulang di dunia V3.

Masalah awal yang diperbaiki mencakup resource bocor saat mengganti skrip scene, portal yang menolak sektor barat, tabrakan dermaga, koordinat jembatan dan Sari hilang akibat cabang kondisi duplikat. Percobaan render panjang awal terkena batas waktu. Uji fungsional headless, pengambilan foto dan film dipisahkan kemudian lulus. H.264 dan AAC berhasil didekode penuh. Belum diuji pada save asli pemilik, GTX 1650 atau dengan puluhan NPC bergerak bersamaan.

| Lokasi | FPS | ms/frame | Draw calls | Tekstur MiB |
|---|---:|---:|---:|---:|
| Plaza | 6,14 | 162,78 | 93,4 | 85,51 |
| Pasar | 13,30 | 75,18 | 62,7 | 85,51 |
| Gereja | 7,59 | 131,84 | 96,5 | 85,64 |

Mesa llvmpipe merender dengan CPU, 60 frame tiap lokasi sesudah pemanasan. Peringatan V-Sync dari driver dan proses uji lain di cloud membatasi interpretasi. Desa masih dimuat sekaligus. Performa, repetisi modul hunian dan tepi air yang mengikuti grid perlu dinilai lagi sebelum persetujuan. Target 60 FPS belum terbukti.
