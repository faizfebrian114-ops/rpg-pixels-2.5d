# Rowan 9.4 · Kehidupan sehari-hari

Status siap untuk evaluasi pemilik pada branch `milestone-9-living-world`. Basis 9.3 `84fde02`, [prototipe](PROTOTYPE.md) `519d079`, kode integrasi `d9a8e67`. Tidak ada merge ke main. 9.5 menunggu persetujuan.

[Rekaman integrasi Godot 4.8](meeting.mp4) · [Perjalanan](approach.png) · [Elysia](talk1.png) · [Scarlett](talk2.png) · [Selene](talk3.png)

Movie Maker, 640 × 384, 24 fps, 30,3 detik dengan audio. Untuk reproduksi, tests/meeting.gd menempatkan pemain di selatan air mancur, mengatur cuaca cerah dan memajukan jam ke 11.59. Scheduler menentukan gerak, waktu bertemu dan tiga giliran percakapan. Tidak ada input E atau perintah langsung untuk menggerakkan heroine. Video diambil sebelum perapian akhir pemetaan ID, batas percobaan ulang, RNG acara dan posisi teks dekat tepi layar. Video lulus uji dekode.

## Cara mencoba

Buka project.godot di Godot 4.8 dan tekan F5. Pakai profil terpisah atau salin save jika ingin mempertahankan permainan lama. Simpan lewat menu seperti biasa.

1. Dari awal 08.00, bergerak sekitar dua tile ke selatan dari spawn alun-alun. Tekan T dan pilih empat jam. Saat cerah atau berkabut, tunggu ketiga heroine datang ke selatan air mancur. Jadwal makan 12.00–13.15. Saat hujan atau badai mereka berteduh, jadi pertemuan tidak dijamin setiap hari. Tombol E tetap memulai dialog pemain.
2. Bandingkan klinik sekitar 10.30, pasar pukul 11.00 dan halaman markas pukul 14.45. Ketiga percakapan lokal memiliki peluang pemicu ketika peserta sudah berdekatan. Perhatikan status pekerjaan pada indikator E.
3. Gunakan E pada papan layanan di kanan pintu. Coba sebelum dan sesudah jam buka. Pintu tetap dapat digunakan untuk eksplorasi dan keluar. Penutupan berlaku pada layanan. Dialog pribadi dan perawatan dalam cerita tetap tersedia.
4. Simpan saat warga berjalan, lalu muat. Coba hujan ketika mereka akan bepergian, tidur di rumah pemain, lalu kunjungi markas pada malam hari.

| Lokasi | Jam layanan | Fungsi |
|---|---|---|
| Gereja | 07.00–20.00 | Pemulihan hingga 20 HP |
| Pandai besi | 08.00–18.00 | Peralatan Bara |
| Toko umum | 08.00–19.00 | Stok Sari |
| Kios Laras | 08.00–19.00 | Stok umum, tutup saat badai |
| Toko alkemis | 09.00–21.00 | Dua ramuan dari katalog Sari |
| Tavern | 10.00–00.00 | Apel dan roti dari katalog Sari |
| Markas penjaga | 24 jam | Informasi regu siang dan malam |

## Arsitektur dan berkas

- Baru di daily/ beserta UID yang relevan. roster.json mendefinisikan 23 ID dan profil. routines.json memuat 11 pola dengan menit mulai, lokasi, aktivitas, dan gestur opsional. schedule.gd menyediakan resolve dan notice. Jadwal ketiga heroine berbeda. Variasi mencakup akhir pekan, cuaca dan kemenangan di crypt.
- life.gd menghubungkan jam, cuaca, aktor, pintu, save dan interaksi. refresh menghitung tugas, capture dan restore mengelola field daily versi 1. ID, posisi perjalanan, dan cooldown disimpan bila relevan. Rute dihitung ulang. Save tanpa daily menggunakan jadwal saat dimuat. Dialog yang sedang tampil tidak disimpan sebagai acara baru.
- routes.gd memakai AStarGrid2D beresolusi 16 px, bobot jalan, air, hutan, geometri statis dan pintu. motion.gd menjalankan perjalanan, menunggu pemain, mencari detour dan mencoba lagi jika terhalang. stride.gdshader menggerakkan langkah pada atlas warga. Properti menggunakan ikon inventaris proyek. Tidak ada aset eksternal baru.
- social.gd mengatur acara dengan prioritas urutan daftar, jarak, cuaca, pemeriksaan per menit dan jeda 180 menit game. lunch.json dan remark.gd berasal dari prototipe. remark.gd diubah untuk menggeser teks di tepi layar. hours.gd dan counter.gd menghubungkan jam dan transaksi.
- Diubah di rowan_v3/live/ — town.gd mendaftarkan staf dan loket, world.gd memasang pengendali, save.gd memvalidasi dan memuat daily. inventory/menu.gd menambah penyaringan stok. village/interaction/focus.gd menampilkan status serta menahan gerakan selama interaksi. weather/responses.gd menyerahkan gerak warga terjadwal ke satu pengendali.
- Tes baru di tests/ — life.gd, meeting.gd, day_routes.gd, daily_events.gd, life_profile.gd beserta UID. daily_preview.gd disesuaikan agar uji prototipe tetap terisolasi. Laporan dan bukti di docs/m94.

## Pengujian

Godot 4.8 stable Linux. Jalankan dari root di PowerShell dengan godot pada PATH. Buat docs/m94 jika memakai ZIP dan ingin merekam PNG.

```powershell
godot --headless --import
foreach ($test in 'life','day_routes','daily_events','meeting','weather','calendar','rowan_links','royal','combat','fluidity','inventory','save') {
    godot --headless --fixed-fps 60 --script "tests/$test.gd" -- --v3
}
foreach ($test in 'rowan_live','dialogue_controls') {
    godot --headless --fixed-fps 24 --script "tests/$test.gd" -- --v3
}
godot --audio-driver Dummy --disable-vsync --script tests/life_profile.gd
```

- 267 pemeriksaan life lulus, termasuk 207 permintaan rute dari pusat desa ke tujuan jadwal, batas jam, variasi hari, cuaca, stok, load di tengah perjalanan, jeda percakapan, makan bersama dan pergantian hari. Sejumlah tujuan berulang. Pencarian rute berbeda dari berjalan penuh di semua lintasan.
- Uji pintu lulus untuk Selene keluar rumah, pemulihan pintu, toko alkimia, dua warga lewat pintu yang sama dan tengah malam. Uji acara lulus untuk klinik, pasar, latihan, penghentian saat badai dan cooldown dengan seed uji. Pertemuan siang lulus headless dan grafis.
- Regresi lulus untuk 130 pemeriksaan cuaca, 45 kalender, 27 rute dan jembatan, 23 pintu, combat, fluidity, inventaris, penyimpanan, kontrol dialog serta Fallen King tiga fase dan kembali ke Rowan.
- Kegagalan awal meliputi Selene tertahan oleh Scarlett, skrip tengah malam melompati target, serta tes pasar dan latihan memeriksa lokasi saat kamera lama masih aktif. Perbaikan meliputi reroute terhadap warga terdekat, waktu absolut 00.00 dan menunggu kamera stabil. Tidak ada kegagalan tersisa di rangkaian yang dijalankan.

## Performa dan batasan

Linux OpenGL Compatibility, Mesa llvmpipe CPU. Driver tidak mendukung pengubahan VSync. Snapshot satu sesi sebelum perapian akhir, 12 frame pemanasan dan 45 frame sampel per kondisi.

| Kondisi | FPS | ms/frame | Aktor aktif dari 23 | Draw call akhir | Tekstur MiB |
|---|---:|---:|---:|---:|---:|
| Pagi di alun-alun | 9,15 | 109,24 | 0 | 103 | 85,97 |
| Kedatangan | 9,68 | 103,28 | 8 | 118 | 115,97 |
| Makan siang | 12,45 | 80,34 | 8 | 128 | 116,08 |
| Badai | 13,24 | 75,51 | 8 | 125 | 116,08 |

- Startup termasuk dua frame 9,20 detik, CPU proses rata-rata 221% dengan render software, puncak RSS 544 MiB, memori statis sekitar 210 MiB. Sampel 24 pencarian rute kumulatif 37,45 ms. Uji headless 207 permintaan 773,84 ms total. Baseline OpenWorld sebelum Rowan V3 tercatat 86,90 ms/frame pada [profil 9.3](../m93/README.md). Lokasi, beban mesin dan kamera berbeda. Biaya partikel tidak diisolasi.
- Jarak diperiksa setiap 0,25 detik. Hingga 460 px gerak diperbarui per physics tick, hingga 820 px sekitar 10 Hz, perjalanan jauh sekitar 2 Hz. Perjalanan dengan kedua ujung jauh dapat diselesaikan abstrak. Warga diam di luar jangkauan tidak diperbarui per frame. Belum ada pengujian ratusan NPC, seluruh rute berhari-hari, Windows atau GTX 1650.
- Tiga heroine memakai animasi asli. Warga biasa memakai variasi sprite, gerak shader atau ayunan properti. Belum semuanya punya sprite delapan arah atau pose tidur khusus. Tidur adalah status di rumah. Belanja warga dan percakapan tidak memindahkan stok. Warga yang sedang berjalan tidak menjadi penghalang fisik pemain dan bisa saling berimpitan. Antrean pintu padat belum dijamin bebas macet.

ZIP tanpa docs lulus uji arsip, impor dari direktori kosong dan pengulangan 267 pemeriksaan life.
