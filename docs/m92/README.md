# Rowan V3 · 9.2 · Jam dunia dan kalender

Branch `milestone-9-living-world` · basis 9.1 `70add49` · kode 9.2 `61174ca`. Siap ditinjau pemilik. Tidak ada merge ke main. Tahap 9.3 menunggu persetujuan.

## Uji di Godot 4.8

Buka project.godot di root branch lalu F5 (RowanV3.tscn). Scene OpenWorld lama disimpan untuk regresi.

1. Mulai permainan baru di alun-alun pada Senin hari 1 pukul 08.00. Dalam dua menit permainan aktif jam maju satu jam. Buka inventaris, dialog atau jeda untuk membekukan jam.
2. Tekan **T** di zona aman sambil bebas bergerak. Gunakan ← dan → untuk 1, 2, 4, 8 atau 12 jam. Enter menyetujui, Esc membatalkan. Coba 12 jam untuk melihat malam. Perintah diblokir di dungeon. Petunjuk T tetap tercetak di HUD.
3. Masuk rumah pemain di distrik H. Dekati ranjang kiri dan tekan **E**, lalu Enter. Targetnya pukul 06.00 berikutnya. Jika sudah tepat pukul 06.00, bangun besok.
4. Gunakan **Simpan**, ubah waktu, lalu **Muat**. Tidur dan menunggu tidak memicu autosave. Jangan menimpa slot utama saat mencoba jika ingin mempertahankan progres lama.

[Rekaman Godot 20,58 detik](cycle.mp4) · [Pagi](morning.png) · [Siang](noon.png) · [Sore](dusk.png) · [Malam](night.png) · [Tunggu](wait.png) · [Rumah](house.png) · [Tidur](sleep.png) · [Bangun](wake.png)

Rekaman memakai input skrip. Kamera di alun-alun tetap selama siklus. Hanya kalender dipercepat menjadi 19,2 detik per hari untuk bagian awal. Setelah kecepatan normal dikembalikan, pemain menunggu 4 jam hingga Selasa dini hari. Skrip memindahkan pemain ke luar rumah untuk mempersingkat perjalanan, lalu memakai kontrol pintu, gerak, ranjang dan konfirmasi. Video 640 × 384 pada 24 fps adalah hasil Movie Maker, bukan pengukuran FPS real-time.

## Integrasi

- Baru di `world_time/` termasuk berkas pendamping UID dan impor. `calendar.gd` mendefinisikan Resource. `rowan.tres` mengatur durasi 48 menit, waktu awal, tujuh nama hari, batas pagi 06, siang 10, sore 16, malam 19 dan gradasi cahaya. Urutkan batas waktu menaik. `clock.gd` menyimpan menit pecahan sejak hari pertama. Satu node mengikuti pause SceneTree dan tetap hidup saat masuk atau keluar crypt. Modul wilayah baru dapat memakai world.clock dan sinyal minute_changed, day_changed, phase_changed, skipped. Lompatan memberi hasil akhir tanpa memutar ulang setiap menit atau mempercepat fisika.
- `sky.gd` menyesuaikan cahaya luar, lampu jalan dan bangunan, serta meredam suasana luar di rumah. Dungeon mempertahankan penerangannya sendiri. `fields.py` menyintesis `birds.wav` dan `crickets.wav` dengan NumPy. Python hanya diperlukan untuk regenerasi suara. `dial.gd` mengatur HUD dan dialog konfirmasi.
- Diubah di `rowan_v3/live/` — `world.gd` memasang modul, `town.gd` dan `service.gd` menghubungkan ranjang, `save.gd` memvalidasi dan memuat field clock versi 1 di user://rowan_v3.sav. Save tanpa jam mulai Senin 08.00. Data waktu rusak ditolak.
- Baru di `tests/` — calendar.gd dan calendar_render.gd beserta UID. Bukti dan laporan ada di docs/m92. Jam toko, jadwal NPC dan cuaca di luar tahap ini.

## Hasil uji

Godot 4.8 stable Linux. Contoh di PowerShell jika godot tersedia di PATH, dari root proyek dengan profil uji terpisah.

```powershell
godot --headless --import
godot --headless --fixed-fps 60 --script tests/calendar.gd
godot --headless --fixed-fps 60 --script tests/rowan_links.gd
foreach ($t in 'royal','combat','fluidity','inventory','save') {
    godot --headless --fixed-fps 60 --script "tests/$t.gd" -- --v3
}
foreach ($t in 'rowan_live','dialogue_controls') {
    godot --headless --fixed-fps 24 --script "tests/$t.gd" -- --v3
}
godot --disable-vsync --script tests/calendar_render.gd -- --bench
```

- Lulus 45 pemeriksaan kalender termasuk batas fase, pergantian pekan, pause, tidur, persistensi, dungeon dan time scale. Durasi sehari diuji lewat delta simulasi. Tiga kegagalan awal terjadi karena fixture unit membaca jam sebelum inisialisasi. Fixture sekarang memanggil restore dan menguji waktu awal scene nyata secara terpisah.
- Lulus 27 rute, 23 pintu, 60 pemeriksaan combat, 242 fluidity, 19 save, inventory, dialog dan tiga fase Fallen King termasuk reload dan kembali. Tidak ada kegagalan akhir pada suite yang dijalankan.
- OpenGL Compatibility Mesa llvmpipe CPU, satu posisi alun-alun, 15 frame pemanasan dan 45 frame sampel setiap waktu. Siang 6,91 FPS, malam 8,79 FPS. Keduanya 122 draw call pada frame akhir dan 85,64 MiB tekstur. VSync tidak didukung driver cloud. Belum diuji pada Windows atau GPU laptop, bermain penuh 48 menit, atau semua kombinasi save lama.
- Perekaman awal melaporkan empat objek tersisa saat keluar. Setelah skrip melepas scene dan menunggu empat frame, peringatan itu tidak muncul lagi pada rekaman ulang dengan log verbose. Frame penutupan dipotong dari video. Dekode audio dan video berhasil. ZIP proyek tanpa docs lolos uji arsip, impor bersih dan 45 pemeriksaan kalender.
