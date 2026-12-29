# rpg_pixels — Environment Asset Pack V1

Buka project.godot dengan Godot 4.8 dan tekan F5. Spasi atau Enter menukar tampilan desa dan katalog. Di editor, ubah properti Catalog pada node AssetPreview.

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
