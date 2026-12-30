# Rowan · Prototipe sprite 8.3

[Video Godot](m83/rowan.mp4) · [Alun-alun](m83/normal.png) · [Perbandingan](m83/zoom.png) · [Jalan](m83/walk.png) · [Gestur](m83/work3.png) · [Portrait](PORTRAIT_SYSTEM.md)

![Perbandingan skala](m83/zoom.png)

Buka HeroinePreview.tscn dengan F6. Demo memuat PlayableVillage, menempatkan tiga tokoh pada lapisan Depth bersama pemain dan menjalankan peragaan berulang. F5 tetap membuka OpenWorld. Demo ini menonaktifkan interaksi desa lama secara lokal. Karakter belum diintegrasikan ke permainan utama.

| Tombol | Fungsi |
|---|---|
| Spasi | Hentikan atau mulai ulang urutan otomatis |
| WASD atau panah | Gerakkan protagonis |
| Z | Ganti pembesaran kamera 1×, 2×, 3× |
| P | Tampilkan atau tutup pembanding wajah di posisi awal |
| T | Ikuti lintasan delapan arah |
| E | Ganti gestur tokoh terdekat dalam 45 piksel |
| 0 | Kembali diam |
| 1–4 | Bicara, menyapa, senang, malu |
| 5–8 | Empat gestur pekerjaan sesuai tabel |
| Esc | Tutup demo |

| Tokoh | Tinggi termasuk rambut atau topi | 5 | 6 | 7 | 8 |
|---|---:|---|---|---|---|
| Elysia | 39 px | Berdoa | Membuka buku | Meracik ramuan | Gugup |
| Scarlett | 42 px | Berjaga | Melipat tangan | Memeriksa pedang | Memberi aba-aba |
| Selene | 44 px | Membaca | Memeriksa ramuan | Meneliti relik | Menggoda |

## Produksi dan perluasan

Sumber transparan di docs/m83/source dibuat dengan OpenAI Image Generation berdasarkan desain 8.1 revisi 2 dan skala village/art/walk.png. Sprite digambar khusus untuk dunia. Pemakaian mengikuti ketentuan layanan akun pembuat. Sumber di docs dikecualikan dari impor Godot. Tekstur permainan di heroines/art masing-masing 320 × 384 dengan grid 8 × 8, sel 40 × 48 dan kaki di baris 46. Kolom arah berawal di selatan, lalu tenggara, timur dan seterusnya. Dua baris pertama untuk diam, empat berikutnya untuk jalan, dua terakhir untuk gestur berpasangan.

Untuk menambahkan karakter di modul ini, sediakan lembar 5 × 4 menghadap selatan hingga utara melalui timur dan lembar 4 × 4 berakhiran _actions. Daftarkan nama dan tinggi di tests/pack_heroines.gd, sesuaikan koreksi orientasi bila perlu. Tambahkan nama dan gestur di heroines/resident.gd. Buat instans Resident.tscn dan isi actor sebelum add_child. Untuk tinjauan lebih dari tiga tokoh, sesuaikan posisi dan tes di scene demo. Tidak perlu mengubah OpenWorld.

Jalankan dari direktori proyek dengan Godot 4.8. Gunakan layar grafis untuk dua perintah terakhir.

```sh
godot --headless --script tests/pack_heroines.gd
godot --headless --import
godot --script tests/heroine_depth.gd
godot --fixed-fps 24 --write-movie /tmp/rowan.avi --script tests/heroine_review.gd
```

Tes lintasan mencatat kedelapan arah, posisi akhir, 16 frame gestur, kesesuaian frame bayangan, collision pemain dan respons E. Tes kedalaman membandingkan piksel saat protagonis di depan dan belakang setiap tokoh. Video memakai waktu tetap 24 fps, viewport 640 × 384 diperbesar dua kali dengan nearest. Lingkungan uji Linux Godot 4.8 stable GL Compatibility memakai Mesa llvmpipe. Performa GTX 1650 dan regresi lengkap belum diuji.

## Batas tinjauan

Tiga arah dicerminkan sehingga aksesori asimetris dapat berpindah sisi. Beberapa langkah samping terlihat mirip. Gestur memakai dua pose per aksi dan menghadap ke depan. Gerak diam memakai pergeseran satu piksel di atas pinggang. Lintasan menggunakan titik tujuan tetap dengan collision fisik. Jika dihalangi, karakter dapat tertahan sampai jalur kosong. Belum ada pencarian rute dinamis, percakapan bercabang atau integrasi save. Tunggu persetujuan visual ketiga sebelum integrasi penuh.
