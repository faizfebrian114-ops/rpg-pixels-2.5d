# Rowan 9.6 • Interaksi sosial

Implementasi untuk review pemilik pada branch `milestone-9-living-world`. Kode `ed78f8a` melanjutkan prototipe `a229846` dan Rowan 9.5 `7b2e7b4`. [Daftar berkas implementasi](files.txt) dilengkapi laporan ini, tujuh PNG dan tautan dari dokumen prototipe.

## Cara mencoba

Jalankan RowanV3.tscn dengan F5 di Godot 4.8. Cari Elysia di gereja, Scarlett di markas dan Selene di toko alkimia sekitar pukul 09.15. Jadwal dapat berubah. Tekan E dan selesaikan pilihan perkenalan. Tekan E lagi untuk membuka panel. Pilih dengan mouse, gulir, atau panah dan Enter. Esc kembali atau menutup menu. Mengobrol membuka dialog VN yang sudah ada.

- Sari menjual buket lili, buku doa, medali penjaga, buku alkimia dan kristal magis. Elysia juga menyukai roti, Scarlett sarung tangan besi dan Selene besi orc. Apel merupakan contoh hadiah biasa. Hadiah diambil dari tas. Lepaskan peralatan lebih dulu bila sedang dipakai.
- Hadiah favorit memberi 6 poin, lainnya 2. Nilai dibagi dua lalu dibulatkan ke bawah setiap kali hadiah sama terulang dalam tujuh hari, hingga nol. Satu hadiah per orang per hari.
- Mengobrol, membantu pekerjaan dan makan siang juga memberi poin. Percakapan bisa diulang tanpa poin. Makan pukul 12.00–13.15 saat tokoh sudah tiba di tempat makan memerlukan satu roti dan menggunakan efek roti 9.5. Bantuan pekerjaan berupa pilihan dialog sesuai profesi.
- Ajakan kencan tersedia mulai Close Friend pukul 12.00 hingga sebelum 20.00. Jadwal tugas, cuaca dan kegiatan saat itu dapat menyebabkan penolakan tanpa penalti. Tutup panel untuk mengikuti NPC. Jalan bersama menuju taman, kencan menuju dermaga. Dekati tokoh di tujuan dan pilih **Nikmati waktu bersama** untuk menyelesaikan pertemuan. Ada batas dua jam game. Cuaca yang tidak cerah atau pembatalan menghentikan perjalanan tanpa bonus. Pemain bergerak sendiri dan boleh menyusul di tujuan.
- Mulai Friend, pilih Mengobrol dan selesaikan pilihan harian untuk menerima undangan rumah sesuai jam kunjungan 9.5. Hubungan antarheroine terpisah. Persetujuan kencan tidak menyatakan persetujuan terhadap hubungan lain.

## Data dan keputusan

`dialogue/bonds.gd` tetap menyimpan hubungan. `personal.social` versi 1 menambah riwayat hadiah dan kencan, aksi harian, status pengakuan dan perjalanan aktif. Catatan lama tanpa bagian ini memperoleh riwayat kosong dan membawa hari percakapan terakhir. Tahap yang sudah dicapai tetap berlaku. Save tetap melalui sistem simpan Rowan, tanpa autosave baru setiap interaksi.

| Tahap | Kedekatan minimum | Kepercayaan minimum | Syarat tambahan |
|---|---:|---:|---|
| Stranger | 0 | 0 | Awal |
| Acquaintance | 10 | 1 | Berkenalan |
| Friend | 25 | 8 | Menggantikan aturan tiga hari |
| Close Friend | 45 | 18 | Pernah membantu pekerjaan |
| Love Interest | 65 | 30 | Menyelesaikan kencan yang disetujui |
| Lover | 85 | 50 | Pengakuan diterima |

Syarat bersifat kumulatif. Love Interest membuka ucapan rindu pada situasi santai. Pengakuan belum tersedia di gameplay. Lover tidak terbuka hanya dengan menaikkan angka. Adegan romansa utama dipisahkan ke 9.7.

`social/progress.gd` mengelola katalog, validasi, reward dan tahap. `session.gd` berbagi aturan dengan prototipe. `live.gd` mengikatnya ke jadwal, tas, perlengkapan, HP, lokasi, cuaca dan kemenangan raja. `panel.gd` menangani input, portrait dan jeda. `outing.gd` mengatur tujuan, pemulihan rute dan penyelesaian perjalanan melalui daily/life. Aset berasal dari portrait dan furnitur proyek yang sudah disetujui. Tidak ada impor aset eksternal.

## Bukti dari RowanV3

[Panel](elysia.png) · [Tas](gifts.png) · [Hadiah](thanks.png) · [Close Friend](friend.png) · [Dermaga](lake.png) · [Hujan](rain.png) · [Selene](selene.png)

Godot 4.8 stable 6b1d9928d. Uji headless integrasi lulus 62 pemeriksaan, sekitar 18,6 detik pada satu pengukuran termasuk pemuatan ulang. Uji render lulus 57 pemeriksaan dengan Mesa llvmpipe, VSync tidak tersedia, audio Dummy. Skenario otomatis mengatur waktu, nilai hubungan dan posisi pemain. Uji render mempercepat kedatangan NPC di dermaga. Uji headless menunggu NPC benar-benar berjalan ke dermaga dan taman. Kedua rangkaian tidak mengukur FPS laptop.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/social/live.gd
godot --resolution 1280x768 --audio-driver Dummy --fixed-fps 60 --script tests/social/live.gd
```

Regresi lulus untuk social/review (52), housing/live (44), kontrol dialog (9 pilihan), dialogue pada 24 fps, inventory, save (19), calendar (45), life (267), day_routes, rowan_links dan rowan_live (23 pintu). Uji rumah menyiapkan nilai mendekati Friend untuk memeriksa undangan dengan aturan baru. Uji awal ucapan romantis gagal saat Selene sedang bekerja. Skenario diulang saat makan siang dan lulus. Tidak ada kegagalan tersisa dalam rangkaian akhir.

Belum diuji manual di Windows, dengan save pribadi pemilik atau melalui permainan panjang. Menunggu review sebelum 9.7.
