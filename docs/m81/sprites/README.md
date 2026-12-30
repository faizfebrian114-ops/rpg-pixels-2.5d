# Gate 2 · Sprite Rowan

[Rekaman Godot](gate2.mp4) · [Perbandingan pose](poses.png) · [Delapan arah](steps.png) · [Skala dan portrait](zoom.png) · [27 ekspresi](expressions27.png)

F5 memakai A sesuai keputusan Gate 1. G membuka pengaturan dan H menyembunyikan panel. DialogueReview.tscn tetap menyediakan tiga varian untuk perbandingan. Portrait memakai aset yang sama, interval kedipan bervariasi, transisi ekspresi 170 ms dan pernapasan lembut. Angka afeksi dalam prototipe dapat dilihat melalui F8.

## Cara menilai

Buka HeroinePreview.tscn di Godot 4.8 dan tekan F6. Rekaman otomatis menampilkan skala asli, pembesaran dengan portrait dan protagonis, gerak delapan arah, gestur bersama, lalu empat gestur pekerjaan. Tekan 0 untuk tampilan portrait, T untuk berjalan, 1–8 untuk gestur, Spasi untuk mengatur pemutaran otomatis. F5 tetap menampilkan tokoh di tempat kerja tanpa jadwal keliling desa.

Kolom poses.png dari kiri ke kanan memperlihatkan sprite M8, pose baru, kedipan dan empat pose pekerjaan. Setiap baris mewakili Elysia, Scarlett dan Selene. Perbandingan dunia dapat dilihat pada [M8](../../m83/zoom.png) dan [Gate 2](zoom.png). Gambar steps.png memakai satu arah per kolom dan empat fase per tokoh.

## Aset

work.png dihasilkan melalui OpenAI Image Generation dengan lineup yang disetujui dan sprite M8 sebagai acuan. Berlaku ketentuan penggunaan OpenAI. Atlas lama tersedia di before. Skrip pack_heroines membangun atlas 320 × 432 dengan sel 40 × 48 dari strip pekerjaan dan sumber piksel M8. Tiga sel terakhir kosong. Bayangan mengikuti frame dengan tambahan bayangan kontak. Tinggi idle 39, 42 dan 44 piksel termasuk aksesori.

Empat pose baru per tokoh diputar maju dan kembali untuk doa, pemeriksaan pedang dan pengamatan relik. Gestur lainnya masih dua pose. Tiga arah jalan dicerminkan. Fase keempat diolah dari pose peralihan sebelumnya dengan penyesuaian kaki dan bayangan. Perbedaan piksel tidak menjamin keluwesan gerak. Aksesori asimetris dapat berpindah sisi. Wajah kecil dan sambungan ke pose lama perlu dinilai lewat video.

## Uji terarah

- tests/stride.gd memeriksa empat potongan kaki berbeda di delapan arah untuk setiap tokoh. Jalankan setelah impor ulang atlas.
- tests/heroine_review.gd mencatat delapan arah, 18 frame gestur per tokoh, kembali ke titik awal, bayangan, collision dan interaksi E. Video dari Movie Maker 24 fps, 778 frame, pembesaran nearest 2× ke 1280 × 768, tanpa audio.
- tests/heroine_depth.gd memeriksa Y-sort depan dan belakang melalui hasil render. tests/portrait_review.gd memeriksa 27 pilihan ekspresi, mode statis, kedipan dan empat ukuran layar.
- tests/dialogue.gd pada 24 fps serta tests/dialogue_controls.gd menguji perkenalan, sembilan pilihan, input, pemulihan kontrol dan save/load. tests/layouts.gd memeriksa pilihan, pengaturan, mouse, keyboard dan skala 720p hingga 1440p. Uji ulang pada display virtual terpisah lulus setelah error shared memory X11 pada percobaan awal.

Belum ada revisi interior Gate 3 atau regresi penuh Gate 4. Pengukuran cloud memakai Linux llvmpipe, tanpa GTX 1650.

tests/dialogue_perf.gd pada 1280 × 768 mengukur 90 frame per keadaan. Desa 54,60 FPS (18,31 ms), 150,14 MiB statis, 69,79 MiB memori video yang dilaporkan renderer, 107 draw calls. Dialog 16,83 FPS (59,42 ms), 153,74 MiB statis, 87,89 MiB video, 119,8 draw calls. Satu pembukaan hangat membutuhkan 10,59 ms CPU dan 90,63 ms hingga render pertama selesai. Target 60 FPS belum tercapai di lingkungan ini.
