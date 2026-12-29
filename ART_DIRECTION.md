# rpg_pixels — Standar visual resmi

**Environment Asset Pack V2** pada commit `adb3fd1` menjadi acuan untuk Playable Village V1 dan pengembangan selanjutnya. Lihat [panduan Rowan](docs/ROWAN.md). F5 menjalankan PlayableVillage.tscn.

Pertahankan grid 32 px, kamera ortografis menatap dari atas, tinggi aktor dewasa sekitar 41 px, tekstur nearest tanpa mipmap, atap dengan kedua sisi kemiringan terlihat, serta warna hangat sisi kiri atas dan bayangan sejuk menuju kanan bawah. Pakai landmark dengan siluet berbeda untuk orientasi. Saat menambah aset, bandingkan di viewport 640 × 384 dengan karakter berdiri di depan pintu.

## Arsip — Environment Asset Pack V1

Buka AssetPreview.tscn di Godot 4.8 dan tekan F6. Spasi atau Enter menukar tampilan desa dan katalog. Di editor, ubah properti Catalog pada node AssetPreview.

## Bahasa visual

- Kamera 2D dari atas dengan fasad menghadap selatan. Pertahankan garis atap horizontal dan tampilkan permukaan atas tong, batu, dan sumur. Gunakan tumpang tindih tajuk untuk memberi kedalaman.
- Cahaya hangat dari kiri atas. Gunakan hijau zaitun dan lumut, kayu cokelat tua, tanah oker, terakota dan batu kelabu kebiruan. Batasi merah jenuh pada aksen buah dan bunga.
- Gunakan kelompok piksel terang untuk tonjolan daun, tepi genting dan serat kayu. Pertahankan kontras tinggi di bawah lis atap dan pangkal pohon.
- Sumber gambar orisinal dibuat dengan generator gambar, kemudian dipotong, diperkecil, dan dirapikan. Sprite memakai maksimum 96 warna per objek dan alfa 0 atau 255. Bayangan jatuh digambar oleh scene.
- Grid 32 × 32 piksel. Gunakan PNG lossless, nearest, tanpa mipmap, posisi piksel bulat dan skala tampilan bilangan bulat. Pratinjau memakai viewport 640 × 384 pada skala awal 2×.

## Isi assets/environment

| Folder | Isi |
| --- | --- |
| terrain | Tiga rumput, tanah, jalur tanah, jalan batu dan enam atlas |
| vegetation | Ek, apel, pinus, semak, rumput tinggi dan dua rumpun bunga |
| buildings | Rumah kayu dan batu lengkap, atap genting dan sabak terpisah, pintu, jendela |
| props | Pagar, tong, peti kayu, peti harta, sumur, batu dan batang rebah |

Titik penempatan sprite berada di tengah bawah kanvas. Rumah berukuran 192 × 160 dan sudah mencakup atap. Atap lepas 192 × 96 merupakan komponen tambahan. Rumah belum memiliki interior atau lapisan dinding tanpa atap.

## Sambungan terrain

Setiap atlas A_B.png berisi 4 × 4 tile tanpa jarak. Tentukan material pada setiap simpul grid. Untuk sudut bermaterial B jumlahkan bobot kiri atas 1, kanan atas 2, kanan bawah 4, kiri bawah 8. Material A bernilai nol. Indeks 0–15 dibaca dari kiri ke kanan lalu ke bawah. Misalnya, indeks 3 memberi B di atas dan A di bawah. Potong pada kolom indeks modulo 4 dan baris indeks dibagi 4 dibulatkan ke bawah.

Gunakan simpul bersama agar warna tepi cocok. Setiap tile mendukung dua material. Pertemuan tiga material pada pratinjau menggunakan potongan dua atlas dengan batas bergerigi. Atlas disediakan sebagai PNG untuk pemetaan manual, tanpa konfigurasi autotile TileSet.

## Pengujian

Dari akar proyek dengan Python 3 dan Pillow, jalankan `python tests/validate_assets.py` untuk memeriksa ukuran, alfa dan kesamaan piksel tepi berdasarkan pasangan material. Jalankan `godot --headless --import` dengan Godot 4.8 lalu periksa kedua tampilan melalui F5.

## V2 — Lembah kebun apel

V1 menyusun dua fasad setinggi hampir setengah layar pada sumbu yang sama. Jalan berbentuk T dan pengulangan batu memperkuat kesan panggung. Acuan awal memperlihatkan lantai dan tajuk dari atas serta jarak antarobjek yang mudah dinilai dari sosok manusia. Di V2, gunakan tinggi karakter 41 px dan bukaan pintu sekitar 30 px sebagai patokan. Pertahankan orientasi selatan, cahaya kiri atas dan bayangan ke kanan bawah.

Buka AssetPreviewV2.tscn lalu tekan F6. Gunakan WASD atau panah. Dari titik awal, bergerak ke kiri lalu ke utara melewati celah rumah kayu. Ikuti jalan ke timur menuju gerbang hutan. Rumah batu berada di ujung cabang utara sebelum gerbang. F6 pada AssetPreview.tscn tetap menjalankan V1.

- Peta 80 × 52 tile dibangun saat runtime oleh v2/valley.gd. Objek diurutkan menurut kaki. Collision ditempatkan di batang dan bagian bawah objek. Tajuk acak meredup di dekat pemain.
- Rumah menggunakan titik tengah bawah sebagai acuan. Gabungkan inside dan walls pada posisi 25 px di atas titik ini, front pada titik acuan dan roof 24 px di atasnya. Perabot menyatu dengan gambar ruangan. Dua rancangan digunakan ulang untuk empat rumah.
- v2/roads.tres berisi dua terrain set dengan mode Match Corners and Sides. Gunakan Dust untuk jalan tanah dan Paving untuk lapisan batu. Masing-masing berisi 47 pola × 4 variasi. Meadow adalah tekstur berulang di bawah kedua layer. Pengecatan manual pada layer scene akan bercampur dengan jalan yang dibuat saat runtime.
- Pose delapan arah pada v2/ranger.png memakai frame 32 × 48 dari selatan ke tenggara, timur, timur laut, utara, barat laut, barat, barat daya. Gerakan memakai ayunan vertikal sementara.

### Verifikasi Godot 4.8

Jalankan dari akar proyek. Perintah terakhir membutuhkan tampilan grafis dan menulis ulang empat PNG di docs.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/move.gd
godot --audio-driver Dummy --script tests/v2.gd
```

![Desa](docs/village.png)
![Rumah kayu](docs/inside.png)
![Hutan](docs/forest.png)
![Rumah batu](docs/kitchen.png)
