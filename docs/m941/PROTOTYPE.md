# 9.4.1 · Prototipe navigasi warga

Basis f9ae485 di milestone-9-living-world. Hanya skrip uji yang memanggil daily/traffic.gd. F5 masih menjalankan 9.4. Prototipe lokal menunggu tinjauan pemilik sebelum integrasi dan izin unggah.

[Perbandingan dan antrean](review/traffic.mp4) · [Dua arah](review/opposed.mp4)

Pada 9.4, Motion.travel menonaktifkan layer warga bergerak. Uji lama memeriksa tujuan akhir dua warga yang memakai satu pintu. Uji tambahan mengukur jarak antarposisi kaki dan jumlah warga di ambang setiap tick fisika. Skrip mengatur ulang titik awal antarcontoh, menahan jam desa, lalu menjalankan langkah Motion pada scene RowanV3. Teks penanda hanya muncul dalam pengujian. Rekaman Game Movie Maker pada 24 FPS tidak mengukur performa bermain.

- Berpapasan tanpa pengaturan jarak mencapai 0,39 px. Dengan satu rute memutar titik terdekat berjarak 31,37 px. Ketika pemain diam menghalangi jalan jaraknya 31,76 px.
- Tiga warga masuk berurutan. Awalnya dua berada dalam radius 30 px bersamaan. Pemeriksaan akses diagonal mengurangi jumlah maksimum menjadi satu. Ketiganya tiba dengan jarak minimum 31,73 px.
- Dua arah awalnya buntu. Pemberian prioritas keluar dan ruang menepi membuat kedua warga tiba dengan jarak minimum 30,62 px. Klip pertama direkam sebelum penambahan kasus berlawanan. Logika akhir hanya memberi prioritas keluar saat arah gerak memang berlawanan.
- Godot 4.8 Linux, llvmpipe. VSync tidak didukung. Uji dasar day_routes lulus. Belum menguji seluruh populasi bergerak, batas performa, perubahan tugas saat antre, pintu yang dihalangi lama, atau animasi delapan arah warga biasa. Tujuan prototipe ini menilai aturan menghindar. Tidak ada perubahan fisika pemain atau aset karakter.

Jalankan dari root dengan Godot 4.8 di PATH.

```powershell
godot --headless --fixed-fps 24 --script tests/traffic_preview.gd
godot --headless --fixed-fps 24 --script tests/traffic_preview.gd -- --opposed
godot --headless --fixed-fps 60 --script tests/traffic_preview.gd -- --60
godot --headless --fixed-fps 60 --script tests/traffic_preview.gd -- --60 --opposed
```
