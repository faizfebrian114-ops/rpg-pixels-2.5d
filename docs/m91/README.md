# Rowan Village V3 • 9.1 • Persetujuan desain

Status menunggu pilihan A, B, C atau revisi. Branch `milestone-9-living-world` bermula dari `checkpoint-m8.1` di `bbeac41`. Hash hasil review dapat diperiksa dengan `git log -1 --oneline -- docs/m91`. F5 tetap menjalankan OpenWorld 8.1.

## Pilihan denah

| Prototipe | Rata-rata langkah dari alun-alun | Dari gerbang | Kelebihan dan konsekuensi |
|---|---:|---:|---|
| [A • Compact Medieval Village](A.png) | 79,9 | 145,0 | Perjalanan lokal terpendek. Jarak antarhalaman sempit, terutama di sekitar guild dan permukiman. |
| [B • Organic Fantasy Village](B.png) | 99,2 | 155,1 | Rekomendasi. Jalur barat mengikuti ladang, lintasan utara mengitari gereja dan markas, akses gazebo tetap terpisah dari kios. Perjalanan dari gerbang paling panjang. |
| [C • Regional Trading Village](C.png) | 104,5 | 153,8 | Pasar, tavern, toko dan gudang lebih besar. Ada jalan distribusi tambahan dengan risiko lalu lintas lebih padat di timur. |

Satu langkah adalah perpindahan horizontal atau vertikal satu tile pada rute AStarGrid2D, dengan sedikit penalti untuk jalan kecil. Titik awal plaza enam tile di selatan air mancur. Sampel mencakup 27 lokasi, tanpa antrean atau waktu berhenti. Semua denah memakai 256 × 224 tile, setara 8192 × 7168 px. Jalan utama A/B 6 tile, C 7 tile, sekunder 4 tile dan akses 3 tile. Angka ini lebar rancangan pada ruas lurus. Simpang dan tikungan dapat berbeda.

[Ukuran, koordinat dan fungsi rencana semua lokasi](locations.csv) · [Gereja](church.png) · [Markas](watch.png) · [Alkemis](lab.png) · [Rumah pemain](player.png)

Titik nol di kiri atas. X bertambah ke timur dan Y ke selatan. Segitiga menunjukkan akses di sisi selatan, koordinat CSV menunjukkan tile tepat di depan ambang. Tapak termasuk ceruk masuk satu tile. Grid dekat menggunakan petak 32 px dan Player.tscn asli dengan radius kaki 7 px. Kamera tinjauan memperbesar 3×. Pintu hanya bisa diuji hingga ambang.

## Membaca peta

- A pusat desa, B perdagangan, C gereja, D penjaga, E hunian, F pengrajin, G alkimia, H rumah pemain, I taman dan danau, J gerbang selatan. Nomor 1–17 mengikuti daftar nama pada blueprint. Guild Raid dipertahankan sebagai lokasi 18. Area I dicadangkan untuk interaksi romantis mendatang.
- Biru menunjukkan patroli, merah muda Elysia, jingga Scarlett, ungu Selene dan hijau pengiriman gerbang–pasar ketika jalur utama diputus pada satu ruas. Garis sedikit digeser agar rute yang berbagi tile lebih terbaca. Penanda bergerak mengulang jejak uji.
- Tiga bidang bertanda + disediakan untuk ekspansi. Dua jalur timur menyeberangi sungai. Arah luar desa masih berupa konektor usulan.
- 24 titik hijau adalah calon posisi aktivitas yang berbeda. Usulan populasi 3 heroine, 6 warga hunian, 2 pengrajin, 3 petugas perdagangan, 2 petani/peternak, 1 petugas guild, 1 petugas klinik, 1 penjaga dan 5 pengunjung. Peran ini dapat bergantian memakai titik kerja dan rumah. Belum ada 24 agen aktif atau simulasi antrean.

## Audit dan risiko

Rowan lama memakai kawasan sekitar 100 × 100 tile di dunia 400 × 400. Sembilan lot dasar dipetakan kembali oleh overworld/rowan.gd. Dialogue/workplace memakai indeks lot dan rute lokal. Katalog menentukan siapa bekerja di mana. Affection dan flag perkenalan disimpan per ID. Merchant dihubungkan lewat caption dan inventory/bag menangani perlengkapan. Save v2 menyimpan posisi absolut pemain, pintu terbuka, loot dan status crypt. Jalur luar pada overworld/atlas.gd menyambung dari sisi timur dan selatan. Menimpa area lama dengan V3 langsung akan bertabrakan dengan sektor hutan, rute pedagang dan koordinat save.

Integrasi dunia dan migrasi save berkompleksitas tinggi. Setelah ada persetujuan, petakan lot dan pintu ke ID stabil, tentukan transformasi sektor dan uji save lama di setiap pintu serta portal. Penyesuaian jalan dan tapak berkompleksitas sedang. Kerumunan di plaza, perabot, elevasi, biaya simulasi 20–30 agen dan akses antarsektor belum diuji di V3. Visual final V2, interior berfungsi, video walkthrough final dan jadwal NPC menunggu tahap berikutnya.

## File dan pengujian

Semua file baru. Tidak ada file gameplay lama yang diubah.

- RowanGreybox.tscn dan rowan_v3/review.gd mengatur pilihan, TileMapLayer dan pemain. plan.gd mendefinisikan ID, tapak, zona dan variasi. grid.gd membangun sel dan navigasi. Site.tscn dan site.gd menyediakan collider. overlay.gd menampilkan legenda, lintasan dan skala. Overview mengelompokkan sel sewarna per baris. Tampilan berjalan memakai TileMapLayer. PNG hanya bukti render.
- tests/rowan_plan.gd menguji geometri dan fisika. tests/rowan_render.gd merekam tujuh gambar di docs/m91. Setiap skrip disertai .uid dari Godot. Folder ini juga memuat README dan locations.csv.
- Buka RowanGreybox.tscn lalu F6. 1/2/3 mengganti alternatif, Tab beralih ke skala pemain, R mengatur jejak di denah. Q/E memilih lokasi dan memindahkan pemain untuk inspeksi. WASD atau panah untuk berjalan dan Shift untuk berlari.

```bash
godot --headless --import
godot --headless --fixed-fps 60 --script tests/rowan_plan.gd -- --csv
godot --resolution 2048x1536 --audio-driver Dummy --script tests/rowan_render.gd -- --bench
```

Regresi baseline Godot 4.8 stable lulus 20 proses tanpa error atau warning. Pada 60 FPS tetap diuji combat, fluidity, equipment, inventory, economy, save, crypt, king_controls, royal, royal_paths, seamless, halls dan restart tulis/baca terpisah. Pada 24 FPS diuji dialogue, dialogue_controls dan studio_checks. Pada 30 FPS diuji journey, market_movie dan coronation, termasuk kembali ke Rowan.

Percobaan awal gagal parse karena tipe dan indentasi, lalu pendekatan dermaga terhalang air pada ketiga denah. Keduanya diperbaiki. Hasil akhir nol kegagalan untuk akses dan sisi pintu di 81 tapak, jalur dari gerbang dan plaza, tiga pintu perbatasan tiap denah, jalur alternatif, collision air mancur, empat contoh lintasan utama per denah, posisi aktivitas unik serta berjalan masuk dan keluar ceruk gereja. Pengujian ini tidak mencakup akses ruang di balik ambang.

Satu pengukuran headless memberi waktu pembuatan data dan node sekitar 127/139/113 ms untuk A/B/C sebelum render dan sinkronisasi fisika. Overview C 2048 × 1536 dengan rute aktif pada Linux Mesa llvmpipe memerlukan rata-rata 240,2 ms/frame atau 4,2 FPS selama 60 frame. Ini lambat di renderer CPU cloud. Beban proses lain dapat memengaruhi angka ini. Driver melaporkan V-Sync tidak dapat diganti. Belum diuji di GTX 1650 atau sebagai permainan penuh.
