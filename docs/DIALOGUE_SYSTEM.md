# Rowan · Pertemuan di OpenWorld

F5 menjalankan OpenWorld. Tekan M untuk koordinat, lalu E di depan pintu. Dekati tokoh sampai namanya muncul dan tekan E sekali lagi. Setelah percakapan, gunakan **I → Simpan** sebelum keluar.

| Titik masuk (tile) | Petunjuk |
|---|---|
| Gereja Rowan (24,37) | Masuk dari selatan, ikuti karpet di antara enam pasang bangku. Elysia berdiri di depan altar. Sakristi terhubung di barat, di belakang mimbar. |
| Guild Raid (43,44) | Papan di atas permadani bisa dibaca dengan E. Di barat ada loket dan kantor, di timur ada tiga meja makan, perapian dan bar. |
| Markas Penjaga (65,51) | Scarlett berada di tengah ruangan dekat rak senjata. |
| Toko Alkemis (35,63) | Selene memeriksa relik di antara meja kerja. |

[Denah gereja](m8final/church.png) · [Denah guild](m8final/guild.png) · [Rekaman](m8final/rowan.mp4) · [Pengujian](M8_TESTS.md)

## Kendali

- E, Enter, Spasi atau klik untuk membuka satu baris penuh, lalu lanjut. Panah dan Enter atau 1–3 memilih jawaban.
- L membuka riwayat sesi (60 baris). Gulir atau tekan panah. H atau klik kanan menyembunyikan UI. Tekan lagi untuk kembali.
- A mengaktifkan mode otomatis. S melewati teks yang telah dibaca. Keduanya berhenti di pilihan.
- T memilih 22, 43 atau 80 karakter per detik. B mengatur animasi. F8 untuk debug. Esc menutup dialog. Menutup setelah memilih tetap mencatat pilihan.

## Alur dan perluasan

1. `overworld/rowan.gd` memakai nomor lot dari `village/world/village.gd`. Rumah biasa tetap memakai House. Untuk bangunan besar, `village/buildings/hall.gd` mengukur lantai, dinding, prop dan collision relatif terhadap pintu selatan. Ukuran mengikuti kebutuhan pergerakan pemain. Daerah pengecualian vegetasi menjaga jalur lama. Scene pratinjau lama tetap terpisah.
2. `dialogue/catalog.gd` memetakan ID tetap ke profil, lot, indeks visual, posisi awal lokal (`station`), gestur (`work`), tujuan (`stops`) dan percakapan. Untuk tokoh baru tambahkan satu entri dengan lot kosong, tiga opsi [jawaban, poin, indeks ekspresi, respons], teks awal dan variasi. Gunakan nama berkas huruf kecil yang sesuai nama di katalog. Tambahkan data sprite dan daftar gestur di `heroines/resident.gd` serta tabel titik wajah di [panduan portrait](PORTRAIT_SYSTEM.md). Tambahkan ruang pada legenda peta bila jumlah penanda bertambah.
3. `dialogue/workplace.gd` menempatkan Resident dan meminta tiga tekstur saat jarak ke tokoh di bawah 220 px. `village/interaction/focus.gd` menyaring garis pandang dan jarak 48 px. `dialogue/manager.gd` mengunci input, menjeda dunia, memuat baris dari `events.gd`, lalu memulihkan kamera, mode viewport, UI dan simulasi. `panel.gd` menangani gambar dan klik.
4. Kondisi sebelum dan sesudah kemenangan dibedakan lewat flag completed. Selene memprioritaskan relik bila dimiliki atau dipakai setelah menang. Variasi setelah kemenangan biasa dibaca sekali. Sesudah berkenalan, affection minimal 3 memicu sapaan hangat. Lihat [data pertemuan](RELATIONSHIP_FOUNDATION.md).
5. Perluas tes pilihan dan rute. Cek juga save tanpa ID baru. Tambahkan mekanisme baru di modul yang sesuai, hindari pemeriksaan nama tokoh di UI.

## Aset dan batas

Atlas `village/art/halls.png`, `hall_items.png` dan `dialogue/furnishings.png` dibuat dengan OpenAI Image Generation untuk proyek ini. Dua denah pengguna memandu tata ruang. Potongan atlas, skala, tabrakan dan pencahayaan disusun di Godot dengan tekstur desa dan dungeon proyek. Ketentuan penggunaan OpenAI berlaku untuk hasil generasi. Tidak ada lisensi aset pihak ketiga baru. Lihat juga [arah visual](CHARACTER_ART_DIRECTION.md).

Pintu utama memakai satu interaksi untuk kedua daun. Ambang kedua gereja selalu terbuka. Papan memberi informasi, tanpa sistem misi atau raid baru. Tokoh berjalan antartitik kerja saat pemain berada di dalam. Pasangkan setiap gestur dengan satu tujuan pada indeks yang sama. Lihat [interior Gate 3](m81/interiors/README.md). Belum ada jadwal harian, rute dinamis, kendali gamepad khusus dialog atau sulih suara.

## Umpan balik Gate 4

Pada baris balasan, perubahan afeksi positif memicu satu bunyi dan hati selama 2,25 detik, selama dialog masih terbuka. F8 menampilkan nilai. B menonaktifkan gerakan dan transisi ikon. H, pengaturan dan riwayat menahan waktu notifikasi. Poin tetap dicatat saat pilihan dikonfirmasi, termasuk jika pengguna segera menutup dialog.

`dialogue/sound.gd` mengatur efek dan suasana pada ID lokasi yang sama dengan katalog. Suasana mengikuti status interior, mengecil selama dialog dan memudar saat keluar. Setelan gain ada di CUES dan target volume bed. Semua berkas di `dialogue/audio` disintesis untuk proyek ini oleh `build.py` dengan Python dan NumPy, tanpa sampel atau rekaman pihak ketiga. Godot hanya membutuhkan WAV dan data impor. Lihat [hasil Gate 4](m81/final/README.md).
