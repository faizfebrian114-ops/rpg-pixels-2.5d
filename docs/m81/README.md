# Milestone 8.1 · Gate 1

Checkpoint M8 di 0c85887. Buka DialogueReview.tscn dan tekan F6. F1, F2 dan F3 mengganti komposisi pada kalimat yang sama. F4 berganti lokasi dan tokoh, serta mengulang perkenalan dalam sesi uji. G untuk pengaturan, T untuk kecepatan teks, B untuk animasi, L untuk riwayat, A untuk otomatis, S untuk melewati kalimat terbaca, H untuk melihat seluruh gambar yang tersedia. E atau klik melanjutkan. Gunakan angka 1–3 atau panah dan Enter untuk memilih. F8 menampilkan afeksi. Pembaruan Gate 2 memilih A untuk F5. Lihat [hasil Gate 2](sprites/README.md).

## Audit

Panel lama berukuran 1152 × 253 pada kanvas 1280 × 768. Skala portrait 0,79 memotong kostum di bawah dada. Tujuh sampai delapan tombol dan angka afeksi mengambil ruang baca. Pilihan kanan berada dekat tepi topi Selene. Ketiga prototipe memakai aset dan shader yang sama dengan M8, memisahkan kontrol dari dialog serta menempatkan kecepatan dan animasi dalam pengaturan. Dua kelompok ikon menyediakan tooltip. Dialog tetap menggunakan manager, data dan input OpenWorld. Panel baru hanya dibuat di scene tinjauan.

| Komposisi | Elysia | Scarlett | Selene |
|---|---|---|---|
| A · Portrait kiri, panel kanan tetap | [Dialog](A_elysia_line.png) · [Pilihan](A_elysia.png) | [Dialog](A_scarlett_line.png) · [Pilihan](A_scarlett.png) | [Dialog](A_selene_line.png) · [Pilihan](A_selene.png) |
| B · Portrait tengah, panel bawah 183 px | [Dialog](B_elysia_line.png) · [Pilihan](B_elysia.png) | [Dialog](B_scarlett_line.png) · [Pilihan](B_scarlett.png) | [Dialog](B_selene_line.png) · [Pilihan](B_selene.png) |
| C · Portrait kanan, panel kiri adaptif | [Dialog](C_elysia_line.png) · [Pilihan](C_elysia.png) | [Dialog](C_scarlett_line.png) · [Pilihan](C_scarlett.png) | [Dialog](C_selene_line.png) · [Pilihan](C_selene.png) |

[Dialog pembuka](comparison_line.png) dan [pilihan](comparison.png) disusun dari atas ke bawah dengan urutan M8, A, B, C. Gambar lama berasal dari docs/m8final. Pilihan lama direkam setelah kemenangan dungeon, prototipe sebelum kemenangan. Ekspresi dan teks bisa berbeda. Gambar pembuka menggunakan teks yang sama.

## Uji

Godot 4.8 stable Linux, OpenGL Compatibility, Mesa llvmpipe. Jalankan dari akar proyek setelah impor.

- `godot --audio-driver Dummy --fixed-fps 24 --script tests/layouts.gd` menghasilkan 18 tangkapan 1280 × 768. Waktu kedipan diatur sebelum capture. Pergantian tokoh dan layout, sembunyi, pengaturan, pemilihan keyboard dan mouse, serta pemulihan kontrol lulus. Ukuran viewport 5:3 dan jumlah baris diuji pada contoh respons Selene di jendela 1280 × 720, 1600 × 900, 1920 × 1080 dan 2560 × 1440. Tepi samping tetap ada pada 16:9.
- `godot --headless --fixed-fps 24 --script tests/dialogue.gd` dan `godot --headless --script tests/dialogue_controls.gd` lulus pada panel default. Cakupan termasuk tiga kunjungan, sembilan pilihan awal, penguncian input, save/load dan hadiah satu kali.

C menyesuaikan lebar dan posisi menurut ambang 61 karakter serta keberadaan pilihan. Dukungan beberapa portrait bersamaan belum diuji atau diterapkan. Gate 1 belum mencakup revisi sprite, interior, efek audio, verifikasi ulang semua ekspresi, regresi penuh atau pengukuran GTX 1650. Pemilihan layout menunggu persetujuan.

## Integrasi

[Gate 3 · Interior](interiors/README.md) dan [Gate 4 · Uji terintegrasi](final/README.md). F5 sekarang memakai komposisi A. B dan C tersedia untuk perbandingan di DialogueReview.
