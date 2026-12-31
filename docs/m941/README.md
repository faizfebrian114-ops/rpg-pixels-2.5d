# Rowan 9.4.1 · Gerak warga dan antrean pintu

Branch `milestone-9-living-world` · dasar 9.4 `f9ae485` · [prototipe 6d27f76](PROTOTYPE.md) · implementasi f27c004 · perbaikan jalur 579626e. Menunggu review pemilik. Main tetap terpisah.

[Video integrasi](live.mp4) · [Delapan warga](live/crowd.png) · [Berpapasan](live/after.png) · [Pemain](live/player.png) · [Antrean](live/door.png) · [Dua arah](live/opposed.png)

## Cara kerja

- `daily/life.gd` menjalankan satu pengatur lalu lintas untuk 23 warga sebelum langkah gerak. Di dekat pemain simulasi mengikuti fisika, di jarak menengah sekitar 10 Hz, dan perjalanan jauh diperbarui per setengah detik. Perjalanan di luar layar masih disederhanakan seperti 9.4. Tidak ada perubahan format save.
- `daily/traffic.gd` mengatur jarak kaki 21 px, memeriksa arah hingga 88 px, lalu meminta jalur A* alternatif dengan jeda 1,5 detik per warga. Satu pemegang akses per pintu. Warga yang datang bisa menepi ketika bertemu warga yang keluar. Penugasan ulang membatalkan reservasi. Urutan slot memecahkan konflik arah, sehingga antrean tidak dijamin FIFO.
- `daily/motion.gd` mempertahankan layer tabrakan ketika bergerak. Warga biasa berakselerasi menuju 52 px/detik dan melambat di akhir. Mereka masih mengikuti jalur grid dengan pemeriksaan lokal. Tiga heroine tetap memakai gerak CharacterBody2D dan animasi sebelumnya.
- `daily/gait.gd`, `daily/facing.png` dan `daily/stride.gdshader` menyesuaikan arah, langkah dan bayangan. Atlas 3 × 20 berisi depan, samping dan belakang dalam sel 48 px. Depan memakai aset lama, samping dan belakang dibuat dengan generasi gambar lalu dipotong dan dinormalisasi. Delapan arah memakai pencerminan dan pergeseran bagian tubuh untuk diagonal. Gerak kaki diproses shader berdasarkan jarak tempuh. Detail kostum bisa berubah sedikit saat berputar. Belum ada delapan set frame gambar tangan per orang. Pose tugas lama muncul kembali ketika sampai.

## Pengujian

Godot 4.8 stable Linux. `tests/traffic_live.gd` memuat RowanV3, membekukan jam, mengatur titik awal dan tujuan, lalu mengamati simulasi normal per tick fisika. Klip memakai Godot Movie Maker 24 FPS. Kamera digeser untuk mencakup delapan warga pada contoh pertama. Pergantian contoh mengatur ulang posisi. Klip ini menguji navigasi terkontrol. Pertemuan terjadwal diuji terpisah lewat `meeting.gd`.

| Skenario | Jarak minimum kaki (px) | Hasil |
|---|---:|---|
| 8 warga di alun-alun | 21,50 | Semua tiba |
| Berpapasan | 31,43 | Satu memutar |
| Pemain diam | 31,81 | Warga memutar |
| 3 warga masuk | 24,81 | Maksimal satu di radius 30 px |
| Masuk dan keluar | 31,20 | Keduanya tiba |

Langkah maksimum terukur 0,87 px per tick. Uji awal kerumunan gagal saat Rami dan Mira saling menunggu. Pemeriksaan sekarang memprediksi jarak setelah melangkah dan menyediakan ruang di awal jalur alternatif. Satu titik uji di dalam penghalang juga dikoreksi ke sel bebas terdekat. Uji headless tambahan mencakup 20 × 8 pilihan arah, enam detik pintu terhalang pemain, kelanjutan setelah pemain pergi, dan pembatalan reservasi saat jadwal berganti. Uji arah memeriksa indeks dan visibilitas, bukan kualitas visual.

Video 38,58 detik (926 frame, 640 × 384, dekode FFmpeg lulus) direkam pada f27c004. Profil awal dengan render tidak memicu makan siang. Reproduksi 15 FPS menunjukkan Selene tertahan di belakang Scarlett. Di 579626e, `daily/routes.gd` menerima beberapa penghalang sementara sekaligus agar warga dapat melewati kelompok dan pemain. Uji ulang 15 FPS memicu acara. Metrik kelima skenario video tetap sama pada pengujian ulang headless setelah perbaikan.

Enam belas skrip di bawah lulus pada pengujian akhir. Termasuk 267 pemeriksaan kehidupan desa, 130 cuaca, 45 kalender, 60 combat, 242 fluidity dan 19 save. Acara makan siang terjadwal selesai dan pengujian Rowan memeriksa 23 pintu. Tidak ada kegagalan tersisa dalam rangkaian ini.

## Berkas terhadap 9.4

- Diubah di `daily/` — `life.gd`, `motion.gd`, `routes.gd`, `stride.gdshader`. Diubah di `tests/` — `life_profile.gd`.
- Baru di `daily/` — `traffic.gd`, `gait.gd`, kedua berkas UID, `facing.png`, `facing.png.import`.
- Baru di `tests/` — `traffic_preview.gd`, `traffic_live.gd` beserta UID.
- Baru di `docs/m941/` — laporan ini, `PROTOTYPE.md`, `live.mp4`, lima PNG pada `live/` yang ditautkan di atas. Arsip `review/` memuat `traffic.mp4`, `opposed.mp4`, dan PNG before, after, player, door, opposed. Gunakan commit 6d27f76 untuk mereproduksi versi prototipe.

## Profil

Godot 4.8, OpenGL llvmpipe Linux, audio Dummy. Driver tidak mendukung perubahan VSync. Tiap sampel mencakup 45 frame. Baris terakhir menempatkan 23 warga di dekat pemain saat badai dengan tujuan sintetis dan jam dibekukan.

| Situasi | NPC aktif | FPS | ms/frame | Draw calls |
|---|---:|---:|---:|---:|
| Pagi | 0 | 5,48 | 182,40 | 103 |
| Kedatangan | 8 | 5,96 | 167,69 | 118 |
| Makan siang, acara terpicu | 8 | 12,80 | 78,14 | 128 |
| Badai | 8 | 14,16 | 70,63 | 125 |
| Kerumunan dalam badai | 23 | 12,85 | 77,83 | 145 |

Startup termasuk dua frame 17,20 detik. CPU rata-rata proses 209% (sekitar 2,09 inti), RSS puncak 588 MiB, memori statis akhir 210,23 MiB dan tekstur 116,79 MiB. Total 90 permintaan rute selama 71,03 ms. Biaya partikel tidak diisolasi. [Profil 9.4](../m94/README.md) mencatat pagi 109,24 ms dan badai 75,51 ms. [Baseline sebelum V3](../m93/README.md) 86,90 ms. Perbedaan beban mesin, cuaca dan lokasi membatasi perbandingan. Profil software awal sebelum perbaikan berkisar 6,28–16,15 FPS. Hasil sangat bervariasi dan belum membuktikan target performa perangkat pemain.

ZIP kode 579626e tanpa folder docs lulus pemeriksaan arsip, impor dari direktori baru, traffic_live dan life_profile dengan --check-lunch. Untuk merekam ulang dari ZIP buat folder docs/m941/live lebih dahulu.

## Uji ulang

Tutup editor sebelum menarik perubahan. Gunakan Godot 4.8 di PATH. Buka RowanV3.tscn dan jalankan dengan F6. Dekati pintu rumah warga menjelang pergantian tugas atau tunggu di alun-alun menjelang tengah hari. Untuk reproduksi terkontrol gunakan PowerShell di root proyek.

```powershell
godot --headless --import
godot --headless --fixed-fps 15 --script tests/life_profile.gd -- --bench --check-lunch
foreach ($test in 'life','meeting','daily_events','weather','rowan_links','calendar','royal','combat','fluidity','inventory','save','day_routes','traffic_live') {
    godot --headless --fixed-fps 60 --script "tests/$test.gd" -- --v3 --60
}
foreach ($test in 'rowan_live','dialogue_controls') {
    godot --headless --fixed-fps 24 --script "tests/$test.gd" -- --v3
}
godot --disable-vsync --script tests/life_profile.gd -- --bench --crowd
```

Belum diuji di Windows, pada GPU laptop, selama sesi berjam-jam, atau untuk semua kombinasi pintu dan jadwal. Uji profil 23 aktor mengukur beban saat seluruh warga aktif, tanpa jaminan semua kombinasi lalu lintas bebas kebuntuan. Review gerak dan antrean diperlukan sebelum 9.4.2 (animasi pekerjaan).
