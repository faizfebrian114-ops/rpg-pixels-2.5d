# Milestone 6 • Perlengkapan Rowan

Slot aktif adalah Head, Chest, Legs, Hands, Boots, Main hand, Off hand, Necklace dan Ring. Klik kanan item dalam tas untuk memasang. Barang sebelumnya mengisi slot asal. Klik kanan perlengkapan yang dipakai untuk melepas. Jika tas penuh, perlengkapan tetap terpasang.

| Nilai | Perhitungan |
|---|---|
| HP maksimum | 100 + hp |
| Stamina maksimum | 100 + sp |
| Serangan | 12 + attack |
| Pertahanan | def, minimal satu poin damage masuk |
| Biaya menahan satu pukulan | 18 dikurangi block, minimal 1 stamina |

Iron Sword memberi +8 dan Wooden Shield menghemat 2 stamina. Nilai awal sama dengan M5.1. hero.refresh_gear menghitung ulang bonus dari gear setiap kali tas berubah. HP dan stamina dipotong ke batas baru bila perlu. Naiknya batas tidak menyembuhkan. Tanpa tameng, blok dinonaktifkan. Tanpa senjata, animasi dasar tetap dipakai dengan serangan 12.

## Visual dan ekstensi

Visual mengacu ke nama dasar file di inventory/art. Pedang dan tameng memakai akhiran _held.png. Pertahankan kanvas 13 × 34 untuk pedang dan 8 sel 24 × 24 untuk tameng. Genggaman, urutan depan-belakang, rotasi dan fase tetap berasal dari combat/grips.gd dan combat/pose.gd. Iron Sword, Iron Shield dan Adventurer Outfit memakai tekstur asli. Senjata disembunyikan selama roll dan death seperti pada 4.2.

Untuk kostum baru buat empat lembar dengan akhiran _walk.png, _strike.png, _east.png dan _roll.png. Samakan ukuran dan urutan frame dengan lembar sumber di village/art serta combat/art. Pose.dress mengganti tekstur termasuk lengan dan bayangan tanpa mengganti timing. Leather Armor dan Iron Armor adalah variasi palet pada siluet lama. Saat Chest kosong, badan dasar petualang tetap terlihat. Enam slot selain tangan senjata, tangan tameng dan dada hanya memberi statistik dan ikon. Pratinjau memakai pose depan tetap. Karakter lain bisa memakai katalog dan Bag terpisah tetapi perlu rig yang kompatibel.

[Perbandingan awal](m6/inventory.png) · [Setelah mengganti pedang dan armor](m6/equipment.png)

---

# Milestone 4.2 · Pedang dan tameng

Buka `AttackAnimationPreview.tscn` lalu tekan F6 di Godot 4.8. Untuk bermain, jalankan `CombatTest.tscn` atau masuk melalui gerbang hutan Rowan seperti biasa. Desa dan scene utama tidak berubah.

[Combo tanpa trail pada ¼×](m42/clean.mp4) · [Gameplay dengan trail](m42/gameplay.mp4) · [Block delapan arah](m42/block.mp4) · [Atlas timur](../combat/art/east.png) · [Atlas tameng](../combat/art/guard.png)

![Block sebelum dan sesudah](m42/comparison.png)

![Tiga combo sebelum dan sesudah](m42/attacks.png)

Perbandingan menggunakan render Godot pada commit 60ef826 dan cabang ini. Untuk tiap serangan, tiga cuplikan diambil pada 73% anticipation, 46% active dan 15% recovery tanpa efek. Gambar block penuh 4× tersedia untuk [S](m42/block-0.png), [SE](m42/block-1.png), [E](m42/block-2.png), [NE](m42/block-3.png), [N](m42/block-4.png), [NW](m42/block-5.png), [W](m42/block-6.png), [SW](m42/block-7.png).

## Diagnosis

Lampiran 4.2 yang tersedia hanya teks. Acuan analisis video adalah [rekaman 4.1](m41/gameplay.mp4) dalam repositori. Di sana lambang rusa masih terlihat penuh saat protagonis menghadap kanan. Di pose.gd lama, perubahan arah memilih frame tubuh tetapi hanya menggeser satu gambar shield.png. Offset istirahat memakai sisi berlawanan, tameng selalu dirender sesudah badan, sedangkan pedang mengorbit pivot tetap. Efek slash bergerak berdasarkan rumus busur terpisah. Delapan frame serangan lama mengulang sejumlah pose jalan. Arah logika block sudah mengikuti mouse tetapi batas dot > 0,15 melindungi sekitar 163°. Koreksi 18 piksel di layar juga meleset ketika kamera diperbesar.

## Arah dan perlengkapan

`combat/hero.gd` menyimpan vektor unit face. Arah mouse dihitung di koordinat lokal lewat invers transformasi canvas dari titik dada (0, -18), dibulatkan per 45°. direction_index mengikuti urutan kolom walk dan guard dari selatan ke tenggara, timur, timur laut, utara, barat laut, barat, barat daya.

| State | Sumber arah | Perlengkapan |
|---|---|---|
| Diam | arah terakhir | titik tangan istirahat |
| Jalan, sprint | WASD atau panah | fase langkah mengikuti kecepatan |
| Attack | mouse terkunci saat memasuki masing-masing serangan | metadata timur atau titik perkiraan atlas 4.1 |
| Block | mouse diperbarui tiap tick, gerak independen 52 px/s | interpolasi naik/turun 100 ms, reaksi 140 ms |
| Dodge | input gerak saat meminta roll, fallback face | disembunyikan sepanjang roll 4.1 |
| Hurt | arah terakhir | titik ikut rotasi recoil |
| Death | arah terakhir | disembunyikan selama jatuh |

Inspector Hero menyediakan protection_degrees. Batas inklusif ±60° terhadap arah menuju penyerang, biaya tetap 6 stamina/detik dan 16 per benturan, damage nol jika stamina cukup. Perlindungan aktif saat masuk state, turun langsung saat dilepas. Animasi naik dan turun tidak menambah jeda input.

`combat/grips.gd` menyimpan Vector4 dalam piksel lokal dari pusat Body. xy tangan kanan, zw tangan kiri. `combat/pose.gd` menerapkan transformasi badan dan pembulatan piksel, mengatur sisi depan/belakang dengan urutan anak di dalam Hero, serta menjaga jarak tepi tameng saat tampak samping. Bagian depan memakai lambang V2, bagian belakang memakai papan kayu dan tali. Lengan penjaga memakai potongan atlas timur. Hilt berada di origin Sprite2D dengan offset gambar -11 pada Y. Trail meruncing menyimpan maksimal tiga titik ujung pedang di ruang dunia, dihapus saat active berakhir.

## Serangan timur

Atlas hasil generasi pose orisinal dipotong, diselaraskan ke kaki, diperkecil ke proporsi sekitar 41 px dan dibersihkan alphanya. Grid 12 × 3, sel 48 × 48, satu baris per combo. Tangan dan sudut bilah ditandai per pose. Indeks berikut dimulai dari nol.

| Baris | Anticipation / active / recovery (ms) | Pose active | Langkah terukur tanpa penghalang |
|---|---|---|---|
| Horizontal | 80 / 100 / 140 | 5–7 | 6,04 px |
| Reverse | 70 / 110 / 150 | 5–8 | 7,56 px |
| Overhead | 140 / 120 / 220 | 7–8 | 10,69 px |

`combat/balance.gd` mengatur durasi untuk semua arah. Gerak memakai kurva sinus dan move_and_slide. Damage tetap memakai sektor radius 46 px dengan ambang dot 0,32, garis pandang dan satu hit per target saat active. Sektor menguji pusat target beserta hurtbox melingkar, sehingga jangkauan efektif bisa lebih jauh dari radius. Bentuk ini tidak melacak tiap piksel pedang. Combo berikutnya dapat diantrekan setelah anticipation, buffer aksi 120 ms, dodge cancel setelah 64% recovery. Hitstop memperpanjang durasi di layar.

## Inspeksi

![Inspector dengan sudut perlindungan](m42/inspector.png)

| Tombol | Fungsi |
|---|---|
| ← / → | ganti arah |
| 1 / 2 / 8 | diam, jalan, sprint |
| 3 / 4 / 5 | ketiga serangan |
| 6 / 7 / 9 / 0 | block, dodge, hurt, death |
| Spasi, koma, titik | jeda atau lanjut, mundur atau maju 1 tick 60 Hz |
| S / Z | ¼× atau 1×, zoom 4× atau 2× untuk melihat sektor penuh |
| E / T | perlengkapan, trail |
| H / F | hitbox dan hurtbox, arah dan sudut perlindungan |
| D / I | dummy, teks kontrol |

Preview menampilkan animasi di tempat dengan dummy statis. Gunakan CombatTest untuk menguji damage, mobilitas dan benturan. Hanya timur memakai atlas serangan baru. Tujuh arah lain masih memakai pose 4.1 dan penempatan tangan pendekatan, sehingga sebagian pose bisa tampak kurang pas. Pada 30 fps sebagian fase cepat tidak terlihat setiap frame. Uji otomatis tidak menilai keluwesan subjektif atau menjamin tidak ada tumpang tindih kecil.

## Verifikasi dan reproduksi

Godot 4.8 stable official 6b1d9928d, Linux, renderer GL Compatibility llvmpipe. Pengujian di 60 tick/detik. Rekaman memakai Godot Movie Maker 640 × 384 30 fps dan FFmpeg H.264/AAC. Input gameplay disimulasikan oleh tests/equipment_movie.gd. Dummy 200 → 140 HP, skeleton 60 → 0, pemain tersisa 100 HP. Block memutar bidikan lewat input mouse dan memanggil receive dua kali untuk memperlihatkan benturan. Video tanpa trail mengambil sampel pose di preview pada ¼×.

```powershell
godot --headless --import
foreach ($suite in "village","combat","fluidity","equipment") {
    godot --headless --fixed-fps 60 --script "tests/$suite.gd"
}
```

| Pengujian | Hasil |
|---|---|
| village.gd | 138 lulus |
| combat.gd | 60 lulus |
| fluidity.gd | 242 lulus, termasuk 8 arah roll sejauh 88 px |
| equipment.gd | 1.849 lulus, termasuk semua pose timur pada 60 Hz, arah, stamina, batas cone, posisi relatif, trail dan kontrol preview |
| fluid_render.gd | 7 lulus |
| combat_render.gd, village_render.gd | render arena dan desa dalam salinan terpisah untuk menjaga bukti lama |

Pada putaran awal 5 pemeriksaan combat dan 2 fluidity gagal. Jadwal input lama melewati batas cancel baru. tests/combat.gd kini menekan dodge di fase aktif tiap serangan, tests/fluidity.gd menempatkan permintaan tepat sebelum batas cancel kedua, dan fluid_render.gd memeriksa titik trail sebagai pengganti sprite slash. Pengujian baru memeriksa status cancel setiap tick ketiga serangan. Skrip render historis menulis ulang gambar dokumentasi jika dijalankan langsung.

Untuk merekam ulang, gunakan folder keluaran kosong dan ganti --gameplay dengan --block atau --clean sesuai kebutuhan. Mode block juga menyimpan delapan PNG di docs/m42.

```powershell
godot --fixed-fps 30 --write-movie f.png --script tests/equipment_movie.gd -- --gameplay
ffmpeg -framerate 30 -i f%08d.png -i f.wav -c:v libx264 -crf 14 -pix_fmt yuv420p -c:a aac -shortest gameplay.mp4
```
