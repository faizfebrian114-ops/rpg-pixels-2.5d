> [Implementasi 9.6 di Rowan dan bukti pengujian](live/README.md). Bagian berikut mendokumentasikan prototipe sebelum integrasi.

# Rowan 9.6 • Review interaksi sosial

Status prototipe lokal pada `milestone-9-living-world`, kode `369c106` di atas `7b2e7b4`. Tidak ada perubahan pada scene utama, aset, atau save pemain. F5 tetap menjalankan 9.5.

[Percakapan](elysia.png) · [Tas](bag.png) · [Hadiah](gift.png) · [Bantuan](scarlett.png) · [Hujan](rain.png) · [Ajakan](selene.png)

## Coba sendiri

Buka tests/social/SocialPreview.tscn lalu F6. Pilih dengan mouse atau panah dan Enter. Esc menutup pilihan hadiah. Tombol 1–3 mengganti tokoh, T memilih waktu, C mengganti cuaca, N maju sehari, K menandai kemenangan atas raja dan R mengulang simulasi. Jam dan cuaca hanya mengubah skenario dialog, latar Rowan tetap sama.

1. Beri Elysia roti. Kedekatan naik dari 42 ke 48, tetapi status tetap Friend. Tekan N lalu beri roti lagi. Nilai kedua turun dari enam menjadi tiga.
2. Tekan R lalu 2. Bantu Scarlett memeriksa perlengkapan. Tekan T lalu C dan ajak berkencan. Saat hujan, ia menolak tanpa penalti.
3. Tekan R lalu 3. Bantu Selene memilah mineral. Tekan T dan ajak berkencan saat cerah. Ini hanya simulasi persetujuan, belum ada adegan kencan.

## Audit dan usulan

9.5 memakai catatan Bonds dari 8 dan memberi status Friend setelah tiga hari percakapan. Usulan migrasi mempertahankan status yang telah dicapai. Ambang kedekatan mengikuti brief, dengan usulan ambang kepercayaan 0, 1, 8, 18, 30 dan 50. Bantuan pekerjaan menjadi contoh peristiwa pribadi untuk Close Friend. Love Interest membutuhkan penerimaan ajakan dan Lover memerlukan pengakuan yang diterima secara terpisah. Status tiap tokoh berdiri sendiri. Belum ada alur pengakuan.

Setiap tokoh dimulai sebagai Friend dengan kedekatan 42 dan kepercayaan 16 agar ambang mudah diuji. Satu aksi berhasil per jenis per hari per tokoh. Hadiah yang sama dalam tujuh hari bernilai separuh per pengulangan, dibulatkan ke bawah. Contoh preferensi sementara memakai roti, sarung tangan dan besi orc. Katalog khusus bunga, buku, medali dan artefak menunggu persetujuan. Tidak ada konsumsi barang dari save utama.

## Berkas dan pengujian

Berkas baru di tests/social meliputi SocialPreview.tscn, preview.gd untuk UI, session.gd untuk keputusan dan review.gd untuk pengujian beserta tiga UID. Session menggunakan instance Bonds dan Bag tersendiri, Schedule.resolve dan portrait proyek yang ada. actions menentukan menu, respond memeriksa kelayakan dan memperbarui riwayat, stage menghitung tahap berikutnya. docs/m96 memuat laporan ini dan enam PNG dari Godot.

Godot 4.8 stable. Uji headless lulus 52 pemeriksaan dalam 1,15 detik. Render 1280 × 768 lulus 58 pemeriksaan dalam 7,04 detik dengan llvmpipe tanpa VSync dan audio Dummy. Ini durasi tes, bukan pengukuran FPS laptop.

- `godot --headless --script tests/social/review.gd`
- `godot --audio-driver Dummy --fixed-fps 24 --resolution 1280x768 --script tests/social/review.gd`

Regresi 9.5 lulus 44 pemeriksaan. Kontrol dialog lulus sembilan pilihan. tests/dialogue.gd gagal pada 60 fps karena batas 170 frame berjalan sebelum interaksi. Pengujian ulang pada 24 fps sesuai panduan proyek lulus untuk ketiga kunjungan. Tes visual awal memilih baris makan saat susunan menu berubah. Pengujian akhir memilih ID ajakan dan memeriksa balasan cuaca.

Belum diuji atau diintegrasikan ke permainan utama untuk migrasi save, layanan rumah, dialog HP dan equipment, aktivitas fisik bersama, peristiwa pribadi lengkap atau penyeimbangan jangka panjang. Uji serialisasi hanya pada catatan di memori. Menunggu persetujuan rancangan dan izin unggah branch tanpa merge.
