# Milestone 7.1 · Review visual Crypt of the Fallen King

> Integrasi Tahap E–H sudah tersedia lewat [OpenWorld F5](../DUNGEON.md). Dokumen ini mengarsipkan tahap persetujuan F6.

Tahap A–C. Checkpoint lokal `checkpoint-m7` menunjuk ke `c917299`. Jalankan **CryptReview.tscn dengan F6** di Godot 4.8. F5 tetap memuat OpenWorld M7. Kelima studi ini terpisah dari save dan progres dungeon.

[Perbandingan 1×](compare_1.png) · [Perbandingan 2×](compare_2.png) · [Video raja](king.mp4) · [Video portal](portal.mp4)

Setiap baris menempatkan M7 di kiri dan usulan 7.1 di kanan. Gambar diambil dari viewport 640 × 384. Kamera disesuaikan ke titik perhatian tiap set. Tampilan M7 untuk D berasal dari FallenKingPreview karena arena lama kosong. E memperlihatkan sisi timur takhta sebelum dan sesudah penambahan portal.

| Tombol | Studi | M7 | Usulan 7.1 |
|---|---|---|---|
| 1 | Ancient Ruins Entrance | [1×](A_before_1.png) · [2×](A_before_2.png) | [1×](A_after_1.png) · [2×](A_after_2.png) |
| 2 | Forgotten Hall | [1×](B_before_1.png) · [2×](B_before_2.png) | [1×](B_after_1.png) · [2×](B_after_2.png) |
| 3 | Throne Room | [1×](C_before_1.png) · [2×](C_before_2.png) | [1×](C_after_1.png) · [2×](C_after_2.png) |
| 4 | The Fallen King | [1×](D_before_1.png) · [2×](D_before_2.png) | [1×](D_after_1.png) · [2×](D_after_2.png) |
| 5 | Portal Rowan | [1×](E_before_1.png) · [2×](E_before_2.png) | [1×](E_after_1.png) · [2×](E_after_2.png) |

## Cara memeriksa

- **1–3** menampilkan area terbatas. WASD atau panah menggerakkan pemain, Shift untuk berlari. Kamera mulai mengikuti setelah bergerak. Tekan nomor yang sama untuk mengulang. Musuh di aula hanya pembanding skala.
- **4** memutar klip berurutan. Panah kiri dan kanan memilih klip untuk diulang. A mengubah putar otomatis. Titik memajukan satu langkah dan menjeda.
- **5** memulai portal dalam keadaan padam. E menyalakan atau memadamkannya untuk review. Tidak ada perpindahan atau penulisan save.
- **Z** mengubah zoom. **H** menyembunyikan petunjuk. Di 4 dan 5 gunakan Spasi untuk jeda, S untuk 1× atau ¼×, V untuk menonaktifkan efek karakter, kabut, berkas cahaya, debu dan energi portal. Api dan lampu lingkungan tetap menyala.

## Audit dan keputusan visual

Berdasarkan [rekaman M7](../m7/expedition.mp4), layout dan renderer lama, rumput mencapai gerbang, pilar berdiri terpisah, dan lantai dengan sedikit variasi mendominasi perjalanan. Area luar dinding gelap dan pengulangan properti membuat batas dan fungsi ruang sulit dibaca. Rute lama berakhir di takhta kosong. [Denah M7](../m7/map.png) masih berlaku untuk F5.

1. **Ancient Ruins.** Jalur batu melebar ke hutan dan menyempit pada tangga. Fasad, dua patung dan api membingkai ambang. Lengkungan patah dan tanaman menutupi sisi struktur. Ambang belum terhubung ke peta.
2. **Forgotten Hall.** Kaca biru memberi cahaya dingin pada deretan pilar. Mosaik matahari menandai pusat aula. Gerbang, akar dan puing membedakan arah. Periksa keterbacaan pemain di atas emas dan kontras musuh di dekat api.
3. **Throne Room.** Karpet merah mengarahkan pandangan ke singgasana di atas undakan. Lambang matahari mengulang motif aula. Raja duduk di pusat, peti di barat dan portal padam di timur. Periksa pemisahan mahkota dari latar emas.
4. **The Fallen King.** Pose duduk, membuka mata dan berdiri dilihat dari depan. Kamera beralih ke lantai arena untuk uji gerakan. Belum ada langkah menuruni tangga. Periksa transisi perspektif, ukuran zirah, tangan, arah pedang dan jubah saat berganti atlas. Video memutar seluruh urutan pada 1× lalu ¼× dengan zoom 2× dan efek boss dimatikan.
5. **Portal.** Cincin rune menetap saat padam. Aktivasi 1,2 detik menambah pusaran, cahaya biru dan partikel dengan bunyi terpisah. Video memperlihatkan kedua skala dan dua kecepatan. Sumber cahaya biru membedakannya dari api di sisi tangga.

## Katalog dan kode

[Folder aset](../../review71/art/) berisi 21 PNG. Aset baru dibuat dari lembar gambar orisinal, dipotong dan diolah untuk transparansi dan palet terbatas. Noise dipakai sebagai masukan shader. Tidak ditemukan berkas boss khusus pengguna di repositori atau lampiran yang tersedia. Atlas M7 tetap dipakai sebagai dasar.

| Kelompok | PNG |
|---|---|
| Eksterior | abbey, arcade, breach, monarch, sanctum, steps |
| Interior | vault, pier, glass, portcullis, seraph, throne, dais, dial |
| Permukaan dan variasi | slate, marble, path, shards, noise |
| Animasi dan portal | [ceremony](../../review71/art/ceremony.png), [portal](../../review71/art/portal.png) |

- `review71/review.gd` mengatur kamera, kontrol dan audio. `stage.gd` menyusun objek individual dengan Y-sort, collision dasar dan transparansi beberapa pilar. Vegetasi, karakter pemain, musuh, karpet, api dan properti lama tetap dipakai. Geometri set hanya untuk pengamatan lokal. Batas, pintu, sudut dan seluruh collision masih perlu integrasi di tahap E.
- `stone.gdshader` mencampur batu, marmer, rumput dan puing. `air.gdshader` mengatur kabut dan cahaya. `flame.gdshader` menggerakkan api. `rift.gdshader` dan `portal.gd` menangani pusaran dan partikel. Audio sintetis orisinal terdiri dari ambience crypt, bunyi awaken dan rift.
- `actor.gd` memilih 21 pose tambahan dan sebagian atlas [king](../../dungeon/art/king.png). Desain masih bersifat studi. Beberapa klip memakai ulang pose, termasuk recovery. Duduk adalah pose tahan. Berjalan di tempat dan putaran belum menjadi locomotion delapan arah. Perubahan siluet antarlembar masih perlu penilaian manual.

## Verifikasi

Jalankan dari root dengan Godot 4.8. Gunakan direktori data pengujian terpisah untuk regresi game lama.

```sh
godot --headless --import
godot --headless --fixed-fps 30 --script tests/check71.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/baseline71.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/review71.gd
godot --fixed-fps 30 --write-movie king.avi --script tests/film71.gd
godot --fixed-fps 30 --write-movie portal.avi --script tests/film71.gd -- --portal
godot --audio-driver Dummy --disable-vsync --script tests/perf71.gd
```

Video direkam dengan Movie Maker Godot pada 30 fps dan dikodekan ke H.264/AAC. Skrip memilih klip dan waktu secara deterministik. Kecepatan rekaman tidak mengukur performa interaktif.

Pengujian kontrol melewati 5 set, gerak dan kamera, 17 klip, 215 langkah, 58 indeks pose berbeda, sinkronisasi bayangan, batas horizontal 21 pose baru, jeda, kecepatan, zoom, efek dan sakelar portal tanpa perpindahan. Ini tidak mengukur keluwesan gerakan atau keadilan pertarungan.

Regresi pada salinan terpisah berhasil untuk validasi aset V1 (32 PNG dan 408 tepi), move, village (138), combat (60), fluidity (242), equipment (1849), forest (298), seamless (142), inventory, economy (190), save (19), restart tulis/baca, journey, market_movie, crypt (19), crypt_movie dan king_controls. Render v2, fluid_render, combat_render, village_render, forest_render, world_render, menus dan crypt_render selesai. Ini menguji perilaku M7 yang ada. Belum ada pengujian dungeon 7.1 dari awal sampai akhir.

Pengujian king_render M7 juga menyelesaikan 10 klip pada kedua kecepatan. [Rencana penyelesaian dan perjalanan pulang](../DUNGEON_COMPLETION.md) menunggu persetujuan atas kelima studi. Belum ada AI boss, damage, fase, skip intro, hadiah, retry baru, teleportasi atau migrasi save 7.1.

## Pengukuran set review

Godot 4.8 stable 6b1d9928d, Linux Xvfb, GL Compatibility Mesa llvmpipe, viewport 640 × 384. Setiap baris memakai 30 frame pemanasan dan 120 interval tanpa batas FPS saat kamera awal diam. Memori adalah alokasi statis Godot, bukan VRAM. Aktif menghitung node yang dapat memproses callback proses atau fisika relatif terhadap seluruh node di tree. Nilai puncak adalah satu interval terpanjang. Pengukuran tidak mencakup biaya perpindahan set, AI atau performa di GTX 1650.

| Set | FPS rata-rata | ms rata-rata | p95 ms | Puncak ms | MiB | Draw calls rata-rata | Aktif/total |
|---|---:|---:|---:|---:|---:|---:|---:|
| Ancient Ruins | 57.4 | 17.43 | 26.54 | 37.96 | 54.7 | 117.0 | 3/194 |
| Forgotten Hall | 59.8 | 16.73 | 23.19 | 85.21 | 54.7 | 45.0 | 3/148 |
| Throne Room | 49.0 | 20.41 | 39.20 | 122.22 | 54.7 | 36.0 | 3/152 |
| The Fallen King | 45.0 | 22.20 | 32.23 | 144.39 | 55.0 | 36.7 | 2/152 |
| Portal Rowan | 57.2 | 17.48 | 23.25 | 47.15 | 55.1 | 36.0 | 2/152 |

Pengukuran terakhir belum membuktikan 60 FPS stabil. Pada percobaan awal rentang rata-rata antarset 35,6–61,4 FPS dan proses melaporkan resource audio tersisa saat keluar. Skrip kini menghentikan seluruh pemutar sebelum keluar. Pengulangan di tabel selesai tanpa error tersebut. Variasi antarpercobaan besar, sehingga perlu profil pada perangkat target sebelum menentukan anggaran render.

[Daftar berkas perubahan](../M71_FILES.txt)
