# Milestone 5.1 · Dunia Rowan

Mulai dengan **F5** atau jalankan **OpenWorld.tscn** dengan F6. Proyek Godot 4.8 ini memakai koordinat piksel dari (0,0) sampai (12800,12800), 400 × 400 tile. Rowan menempati 100 × 100 tile di barat laut. Checkpoint sebelum perubahan adalah `checkpoint-m5` pada db12a9c.

![Peta dunia dengan penanda pemain](m51/map.png)

## Petunjuk bermain

Ikuti jalan timur dari alun-alun di sisi utara rumah Karsa. Lewati gerbang batu ke arah timur laut lalu ikuti belokan ke timur. Pemain juga dapat berjalan keluar ke selatan dari ladang. Gerbang lama hanya penanda dalam scene utama. Tombol M membuka atau menutup peta yang mengikuti pemain dan menampilkan koordinat tile. Permainan tetap berjalan. E masih digunakan untuk interaksi, bukan perjalanan. Tombol F3 mengaktifkan debug combat dan AI.

- Dari Rowan Outskirts, ambil cabang utara ke peti dekat (136,13) atau teruskan ke timur. Wolf berburu di Outer Forest. Empat jembatan melintasi sungai di baris 48, 140, 240, dan 350.
- Cabang seberang utara menuju Ancient Ruins, gerbang dungeon tersegel di sekitar (372,30). Jalan lain menghubungkan Deep Forest dengan perkemahan Goblin. Di tenggara terdapat Orc Territory. Cabang buntu bisa berakhir di peti, monolit atau sisa perkemahan.
- Tidak ada fast travel. Kematian memakai respawn 4.2 di titik awal desa. Loot, peti dan pintu bertahan selama sesi dunia ini. Menutup game memulai ulang sesi.
- `CombatTest.tscn` tetap tersedia untuk latihan terpisah. `PlayableVillage.tscn` dan `RowanForest.tscn` adalah scene lama untuk pembanding dan regresi. Jika menjalankan PlayableVillage langsung dengan F6, prompt lama masih ada. Gunakan OpenWorld untuk 5.1.

[Video satu perjalanan](m51/journey.mp4) · [Pengukuran dan batasan](WORLD_TESTS.md) · [File perubahan](M51_FILES.txt)

| Desa Rowan | Rowan Outskirts |
|---|---|
| ![Alun-alun](m51/rowan.png) | ![Pinggiran](m51/outskirts.png) |
| Outer Forest | Sungai dan jembatan |
| ![Hutan luar](m51/outer.png) | ![Sungai](m51/river.png) |
| Deep Forest | Orc Territory |
| ![Rimba](m51/deep.png) | ![Orc](m51/orc.png) |
| Ancient Ruins | Menara |
| ![Gerbang tersegel](m51/ruins.png) | ![Menara](m51/tower.png) |
| Gerobak terbengkalai | Batu rune |
| ![Gerobak](m51/cart.png) | ![Rune](m51/rune.png) |

## Arsitektur

OpenWorld.tscn memakai satu Depth dengan Y-sort, satu Hero dengan skrip dan Camera2D 4.2, serta Feedback dan HUD lama. `overworld/world.gd` mewarisi layanan combat, loot dan AI milik forest/world.gd. Root menginisialisasi sendiri kamera dan grid serta menimpa penanganan gerbang. Tidak ada pemanggilan change_scene atau pemindahan posisi saat batas terlewati. Rumah, NPC, ladang dan flora Rowan dibuat oleh builder lama melalui `rowan.gd`. Dinding perimeter desa digantikan batas luar dunia. Persegi x dan y kurang dari 3300 px melindungi desa dan memberi margin 100 px. Pencahayaan berangsur lebih dingin di Deep Forest.

**Lapisan tetap.** Desa beserta collision dan interaksinya tetap resident. Dua tekstur berulang V2 (meadow dan shade) menutup peta tanpa sambungan sektor. Jaringan jalan berupa sel TileMapLayer jarang yang disiapkan saat startup. `paths.gd` memakai urutan 47 pola tetangga dan empat variasi V2. Mask dibentuk dari data global supaya sambungan tidak diputus batas sektor. Grid navigasi 800 × 800 dengan sel 16 px juga dialokasikan saat awal. Ini merupakan biaya memori tetap. Grid menyimpan tanda penghalang statis dari sektor yang sudah pernah dibangun. Collider fisik di luar desa dibuat bersama sektor.

**Lapisan dinamis.** `stream.gd` memilih ulang sektor setiap perubahan sel 128 px. Sektor 1024 × 1024 px (32 × 32 tile) masuk antrean ketika posisi pemain berada dalam persegi sektor yang diperbesar 1160 px. Urutan prioritas berdasarkan jarak ke pusat sektor. Collision dibuat ketika objek ditempatkan. Margin mendahului kamera dan cukup untuk laju sprint biasa pada rute uji. Tidak ada penghalang pemuatan paksa bila teleport debug melewati margin tersebut. Sektor di luar margin tampilan 622 px disembunyikan, di luar 1460 px dilepas bertahap, maksimal 20 child per tick. Anggaran pembangunan lunak 1,2 ms dengan maksimal lima langkah setiap tick. Satu langkah membangun satu baris atau maksimal tiga properti khusus. Godot menyelesaikan satu langkah sebelum melihat timer berikutnya.

**Penempatan.** `atlas.gd` berisi polyline jalan, posisi landmark, zona, habitat dan penunjuk arah. `chart.gd` membaca titik yang sama untuk peta skematis. `sector.gd` memilih vegetasi menurut region dan FastNoiseLite. Seed per sektor menghasilkan kembali letak identik tanpa bergantung pada urutan kunjungan. Bentang sungai memakai potongan tekstur 4 px dengan tepian mengikuti fungsi global dan collider per 16 px, kecuali pada bukaan jembatan. Enam aset baru berasal dari sprite orisinal yang dipotong, dibersihkan alphanya dan disesuaikan ke skala V2. Beberapa motif tebing, kamp dan tepian air berulang.

**Penyimpanan.** Data peti memakai kunci posisi tetap di opened_at. Pintu lama tetap ada di subtree Rowan. `population.gd` menyimpan satu slot per titik habitat, memeriksa jarak tiap 0,2 detik, memuat aktor sampai 870 px jika sektor siap dan lokasi aman di luar layar. Maksimal 16 penghuni, AI aktif dalam 560 px atau saat kembali. Di luar 980 px, slot merekam HP dan posisi, lalu melepas aktor. Cooldown kematian diteruskan. State taktis sesaat, animasi dan lintasan diinisialisasi ulang. Loot yang jatuh tetap berupa objek sampai diambil. Jumlah kantong dapat bertambah jika tidak dipungut.

**Perluasan.** Tambahkan polyline koordinat tile di ROADS, landmark lewat place, titik patroli lewat HABITATS dan penanda lewat POSTS. Lengkapi peta bila menambah region. Jangan memindahkan obstacle statis tanpa memperbarui grid. Perubahan ukuran peta harus memperbarui batas, grid, clipping sektor dan skala peta bersamaan. AI lama tetap menggunakan default offset patroli semula. Dunia baru memberi offset hingga 132 px untuk non-Slime, memperlebar aggro 20% dan leash 55% pada salinan Resource tanpa menimpa resource 5.0.
