# Rowan • Milestone 8.1 • Gate 4

[Gameplay dengan audio](rowan.mp4) · [Elysia](elysia.png) · [Scarlett](scarlett.png) · [Selene](selene.png)

[Bandingkan UI](../comparison.png) · [Sprite dan ekspresi](../sprites/README.md) · [Denah dan aktivitas](../interiors/README.md) · [Kontrol](../../DIALOGUE_SYSTEM.md)

## Cara meninjau

F5 membuka OpenWorld. Gunakan M untuk peta dan E untuk pintu serta interaksi. Tunggu tokoh menyelesaikan kegiatan atau bicara di titik awal. Pilih jawaban lewat angka 1–3. Setelah dialog, tekan I lalu Simpan. Memuat save yang sudah mencatat perkenalan tidak memberi hadiah lagi. Untuk menguji perkenalan tanpa mengubah save utama, jalankan DialogueReview.tscn lewat F6 dan gunakan F4 untuk mengganti tokoh.

- Panel A menampilkan hati singkat di bawah teks saat balasan pertama memberi poin. Angka hanya muncul lewat F8. Pembaruan ini tidak mengubah aturan poin atau format save.
- Lima bunyi untuk membuka, melanjutkan, menyorot, memilih dan menandai afeksi. Tiga suasana berupa lonceng dan angin gereja, bara dan logam di markas, serta gelembung dan kaca di toko. Tanpa sulih suara.
- Rekaman memakai Godot Movie Maker dan input otomatis di OpenWorld. Skrip menempatkan pemain di depan setiap pintu, berjalan masuk, menunggu sepuluh aktivitas di tiga ruangan, memilih jawaban dan berjalan keluar. Ini bukan perjalanan kontinu antarlokasi. PNG terpisah dari viewport dialog beresolusi 1280 × 768.
- Setelah pengambilan video, proses animasi portrait saat panel tertutup dinonaktifkan dan pengujian diperketat. Alur masuk, dialog dan keluar diuji lagi secara headless.

## Reproduksi

Gunakan profil pengguna uji terpisah untuk menghindari penulisan save utama. Jalankan dari akar proyek setelah impor. Perintah perekaman memperbarui tiga PNG di folder dokumentasi ini.

```bash
godot --headless --fixed-fps 24 --script tests/dialogue.gd
godot --headless --fixed-fps 24 --script tests/dialogue_controls.gd
godot --audio-driver Dummy --disable-vsync --script tests/dialogue_perf.gd
mkdir -p /tmp/rowan81
godot --write-movie /tmp/rowan81/g.png --fixed-fps 24 --script tests/rooms.gd -- --final
ffmpeg -framerate 24 -i /tmp/rowan81/g%08d.png -i /tmp/rowan81/g.wav -c:v libx264 -preset veryfast -pix_fmt yuv420p -crf 15 -c:a aac -b:a 160k -movflags +faststart /tmp/rowan81/rowan.mp4
```

## Regresi Godot 4.8 stable

| FPS tetap | Skrip headless dalam tests/ | Hasil |
|---|---|---|
| 60 | combat, fluidity, equipment, inventory, economy, save | Lulus, termasuk dodge, perisai, perlengkapan dan transaksi |
| 60 | crypt, king_controls, royal, royal_paths, seamless, halls | Lulus, termasuk tiga fase raja, retry, portal dan masuk kembali |
| 60 | restart dengan --write lalu --read | Save terbaca setelah proses baru |
| 30 | journey, market_movie, coronation | Lulus, termasuk pedagang, perjalanan dan kembali ke Rowan |
| 24 | dialogue, dialogue_controls, studio_checks | Lulus, termasuk sembilan pilihan, ekspresi, kondisi sesudah boss, input terkunci dan pulih, afeksi dan penanda perkenalan setelah muat ulang |

Peringatan resource saat menutup proses sesekali muncul pada pengulangan tes dialog. Skrip tes kini menghentikan audio dan menunggu sebelum keluar. Tiga pengulangan masing-masing dialogue dan dialogue_controls bersih sesudahnya. Pemeriksaan UI pada jendela 1280×720, 1600×900, 1920×1080 dan 2560×1440 lulus untuk ukuran viewport proporsional serta sembilan kontrol saat memilih.

## Performa dan batas pengukuran

Linux, Godot 4.8 stable 6b1d9928d, Compatibility, Mesa llvmpipe (CPU), satu pengukuran 90 frame per kondisi pada jendela 1280×768, terpisah dari perekaman.

| Tampilan | FPS | ms/frame | Draw calls | Tekstur MiB | Memori video menurut engine MiB |
|---|---:|---:|---:|---:|---:|
| Desa | 33,82 | 29,57 | 104,4 | 67,66 | 78,16 |
| Dialog bergerak | 11,04 | 90,57 | 111 | 86,04 | 96,26 |
| Dialog dengan animasi mati | 10,79 | 92,70 | 111 | 86,04 | 96,26 |

Pintu gereja ke frame interior pertama 610,7 ms. Interior sudah ada di scene. Pembukaan dialog Elysia 11,3 ms pada CPU dan 265,6 ms sampai frame pertama selesai digambar. Perbedaan dua sampel portrait belum cukup untuk menyimpulkan biaya animasi. Shader portrait tetap digunakan saat animasi mati. Angka memori engine tidak mengukur VRAM fisik GTX 1650. Target 60 FPS belum terverifikasi pada perangkat tersebut.

Video 640×384 24 fps, 2.597 frame, 108,21 detik, H.264 dan AAC. Kedua stream berhasil didekode penuh. Kecepatan tetap Movie Maker tidak mengukur performa real-time. Level suara belum dinilai lewat speaker laptop.
