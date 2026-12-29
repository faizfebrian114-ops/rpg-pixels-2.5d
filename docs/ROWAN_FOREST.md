# Menjelajahi Rowan Forest

Godot 4.8. F5 membuka desa. Ikuti jalan timur dari sumur ke gerbang batu di (2448,1615). Tekan **F** untuk masuk hutan atau **E** untuk arena latihan lama. Dari hutan, kembali ke gerbang barat di (176,528) lalu tekan **E**. Desa dinonaktifkan selama perjalanan dan dilanjutkan ketika pulang. Jika memulai dari RowanForest.tscn dengan F6, keluar akan memuat desa baru.

WASD atau panah untuk berjalan, Shift untuk sprint, klik kiri menyerang, klik kanan menahan tameng, Spasi untuk dodge, Q untuk ramuan, Esc untuk jeda. Tanda tanya menunjukkan alert, tanda seru berarti serangan sedang dipersiapkan dan berlian biru berarti guard. F3 menampilkan [diagnostik AI](ENEMY_AI.md).

## Jalur

- Wilayah barat x < 320 aman. Setelah papan kayu, jalan melewati Slime. Di utara tikungan pertama ada jalan kecil menuju peti (784,293). Tekan E untuk mengambil 30 Gold satu kali per kunjungan.
- Jalur berbelok ke tenggara melalui wilayah Wolf. Kawanan kedua berada di selatan jalan. Di sekitar papan persimpangan (1280,656), pilih jalur selatan ke tenda hijau Goblin dan tenda merah Orc.
- Jalur utara menuju pilar reruntuhan. Perhatikan panah di belakang Warrior. Gerbang besi di (2032,270) tertutup dan belum mengarah ke dungeon.
- Saat mati, pemain muncul lagi dekat gerbang barat. Kembali ke desa mengakhiri sesi hutan, termasuk loot dan status peti. Belum ada inventaris atau simpan permanen.

## Peta dan populasi

RowanForest.tscn adalah kerangka scene 72 × 45 tile berukuran 32 piksel. world.gd menggunakan layanan arena lama untuk gerbang keluar, kamera, HUD dan navigasi. land.gd membuat lanskap saat runtime dengan seed 5277, jalan autotile V2, tree Y-sort, collision, naungan dan lampu lokal. Urutan pengisian peta menentukan posisi pohon. Bangun ulang grid setelah memindahkan obstacle statis.

Terdapat sembilan resource zona dalam properti zones di root, dengan total 12 titik. Center memakai piksel dunia. Points adalah offset lokal per slot, radius menentukan alternatif delapan arah jika titik pusat terhalang. Pack menyatukan alarm kelompok. Spawn diperiksa setiap 0,2 detik. Titik harus berada di grid bebas, lolos probe fisika, di luar viewport ditambah margin 48 px dan minimal 375 px dari pemain. Setelah animasi kematian 1,2 detik, cooldown bawaan 20 detik dimulai. Musuh jauh berhenti memproses AI di luar 560 px kecuali sedang kembali. Population limit 16 membatasi total penghuni termasuk yang tidur. Bila jumlah titik melebihi limit, slot diperiksa sesuai urutan array.

## Bukti Godot

[Gameplay enam pertemuan](m5/forest.mp4) direkam dengan Godot Movie Maker pada 640 × 384, 30 fps. Skrip memindahkan pemain ke tiap lokasi untuk mempercepat demonstrasi. Di dalam setiap pertemuan, input mouse dan gerak disimulasikan pada game sebenarnya. Teleport antarcuplikan hanya ada dalam skrip pengujian.

| Slime | Wild Wolf |
|---|---|
| ![Slime](m5/slime.png) | ![Wolf](m5/wolf.png) |
| Goblin | Orc Warrior |
| ![Goblin](m5/goblin.png) | ![Orc](m5/orc.png) |
| Skeleton Warrior | Skeleton Archer |
| ![Warrior](m5/bone.png) | ![Archer](m5/archer.png) |

Rekam ulang dari root dengan display grafis dan folder keluaran kosong. Skrip juga mengganti enam screenshot di docs/m5.

```sh
godot --fixed-fps 30 --write-movie /tmp/take/f.png --script tests/forest_movie.gd
ffmpeg -framerate 30 -i /tmp/take/f%08d.png -i /tmp/take/f.wav -c:v libx264 -crf 14 -pix_fmt yuv420p -c:a aac -shortest forest.mp4
```

| Gerbang Rowan | Jalur peti |
|---|---|
| ![Gerbang](m5/entrance.png) | ![Peti](m5/hidden.png) |
| Reruntuhan | F3 |
| ![Segel](m5/seal.png) | ![Debug](m5/debug.png) |

## Hasil pengujian

Godot 4.8 stable 6b1d9928d, Linux, Compatibility Mesa llvmpipe. Impor bersih dan uji regresi dijalankan di salinan proyek agar screenshot lama tidak tertimpa. V-Sync tidak tersedia pada display virtual.

| Tes | Hasil |
|---|---|
| validate_assets.py, move.gd, v2.gd | 32 PNG dan 408 tepi valid, gerak dan render V2 selesai |
| village.gd, village_render.gd | 138 lulus, visual Y-sort 38 / 462 piksel dan lag kamera 12,99 px |
| combat.gd | 60 lulus |
| fluidity.gd dan fluid_render.gd | 242 dan 7 lulus |
| equipment.gd | 1.849 lulus |
| forest.gd | 298 lulus, termasuk jalur menuju semua titik spawn dan landmark |
| forest_render.gd | 7 lulus, empat PNG dan pemeriksaan peti, segel dan F3 |

Di uji terisolasi, satu serangan tiap jenis menghasilkan damage sesuai resource. Dua Wolf memulai persiapan pada tick 51, 120 dan 189. Archer mundur dari 45 px hingga sekitar 65 px pada kasus jarak dekat yang diuji. Hasil tidak menjamin AI dapat keluar dari setiap sudut. Dengan 36 aktor aktif yang dibuat langsung untuk uji beban, 240 tick headless memerlukan sekitar 1,38 detik pada salinan bersih dengan pekerjaan render lain berlangsung. Batas populasi sesi biasa tetap 16.

Perubahan terpusat pada RowanForest.tscn, folder forest, tests/forest*.gd dan docs/m5. Dua skrip lama yang diubah adalah combat/gate.gd untuk pilihan F dan combat/arena.gd untuk ukuran grid yang mengikuti peta. [Daftar file](M5_FILES.txt).
