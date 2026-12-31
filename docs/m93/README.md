# Rowan V3 · 9.3 · Cuaca dan atmosfer

Branch `milestone-9-living-world` · basis `e0bd687` · kode `a8761d8`. Prototipe empat cuaca disetujui. Implementasi siap ditinjau. Tahap 9.4 menunggu izin pemilik. Tidak ada merge ke main.

[Video Godot 4.8](weather.mp4) · [Cerah](clear.png) · [Hujan](rain.png) · [Badai](storm.png) · [Kabut](fog.png) · [Sebelum hujan](porch.png) · [Berteduh](shelter.png)

Movie Maker merekam RowanV3.tscn dengan input skrip pada 640 × 384 dan 24 FPS. Untuk perbandingan, skrip menentukan urutan cuaca di alun-alun lalu memindahkan pemain ke depan rumah. Transisi memakai durasi normal. Rekaman 29,58 detik termasuk audio dan telah diuji dekode. Video tidak mengukur FPS saat bermain.

## Mencoba di laptop

1. Buka project.godot di root branch pada Godot 4.8. Tekan F5. Periksa jam di bagian atas. Hari baru permainan dimulai cerah pukul 08.00.
2. Tekan T di desa, pilih dua jam, lalu Enter. Tunggu empat detik untuk transisi penuh. Gunakan langkah satu jam untuk melihat perubahan berikutnya. Urutan acak dan lompatan panjang bisa melewati seluruh interval.
3. Saat hujan, periksa teras hunian distrik E. Ketika badai, coba ajak Laras bicara di pasar lalu periksa toko Sari. Masuk rumah atau crypt untuk memeriksa efek luar ruangan.
4. Simpan saat transisi berlangsung, lewati waktu dan muat kembali. Gunakan slot uji atau cadangkan save dahulu. Tidak ada autosave baru.
5. Tekan F4 saat bermain untuk berganti antara Minimal, Ringan dan Penuh. Preferensi tersimpan di user://rowan_weather.cfg. Minimal mempertahankan pencahayaan, warna dan audio tanpa partikel atau tekstur kabut. Bandingkan FPS di panel Debugger → Monitors pada posisi yang sama.

## Data, arsitektur, dan batasan

| ID | Menit game | Respons |
|---|---:|---|
| clear | 100–260 | Warga kembali, Laras berdagang, suara burung atau jangkrik sesuai jam |
| rain | 50–140 | Tujuh warga bergerak ke teras, suara hujan |
| fog | 45–115 | Kabut lebih tipis di tengah, angin, Bram dan Tegar memberi keterangan setempat |
| storm | 25–65 | Hujan miring, gemuruh, lampu menguat, warga berteduh dan kios Laras tutup |

- Baru di weather/ — climate.json menyimpan label, rentang menit dan bobot tujuan menurut urutan clear, rain, fog, storm. forecast.gd memiliki satu instance per dunia. Sinyal changed(id) menyampaikan hasil akhir sesudah lompatan waktu. advance(now) menerima menit absolut. begin(id,end_minute) memulai interval. fade(dt) mencampur efek selama empat detik permainan aktif. Tidak mengubah Engine.time_scale.
- atmosphere.gd memasang lapisan veil.gd di bawah HUD dan menangani F4. Batas partikel 0, 86 atau 220. Hujan biasa memakai 64% batas. Tekstur kabut dibuat sekali dengan FastNoiseLite. fields.py menghasilkan rain.wav, mist.wav dan storm.wav dengan Python dan NumPy, tanpa sampel luar. UID dan berkas impor disertakan. Cerah menggunakan audio asli 9.2.
- responses.gd menerima sinyal perubahan. Hanya warga yang sedang bergerak diperbarui pada physics tick. Tujuh lintasan pendek diuji terhadap collider. Warga menunggu saat pemain menghalangi. Sprite warga tetap statis saat berpindah. Belum ada animasi langkah atau jadwal harian. Reaksi kabut berupa teks, tanpa simulasi kapal atau patroli. Hujan merupakan efek layar yang hilang saat memasuki rumah dan dungeon. Saat di luar, atap individual belum memiliki masker hujan.
- Diubah di rowan_v3/live/ — world.gd memasang sistem, residents.gd menandai 16 warga berdasarkan lokasi dan save.gd menyimpan skema weather versi 1. ID, batas waktu, state RNG, bobot awal serta progres transisi dipulihkan. Save lama tanpa cuaca diberi dua jam cerah dari waktu muat. Posisi warga diturunkan dari cuaca, sehingga gerak ke teras dapat terulang saat load. world_time/sky.gd menangani pencahayaan dan audio. world_time/dial.gd menampilkan label.
- Baru di tests/ — weather.gd dan weather_render.gd beserta UID. Diubah di tests/ — calendar.gd menyesuaikan fixture lama, rowan_live.gd menyamakan durasi gerak keluar pada berbagai FPS. Bukti visual dan laporan di docs/m93.

## Verifikasi

Jalankan dari root proyek di profil uji terpisah dengan godot di PATH. Skrip render menulis PNG ke docs/m93 dan perlu folder itu jika menggunakan ZIP.

```powershell
godot --headless --import
foreach ($t in 'weather','calendar','rowan_links','royal','combat','fluidity','inventory','save') {
    godot --headless --fixed-fps 60 --script "tests/$t.gd" -- --v3
}
foreach ($t in 'rowan_live','dialogue_controls') {
    godot --headless --fixed-fps 24 --script "tests/$t.gd" -- --v3
}
godot --disable-vsync --script tests/weather_render.gd -- --bench
godot --disable-vsync --script tests/weather_render.gd -- --legacy
```

Godot 4.8 stable Linux lulus 130 pemeriksaan cuaca, 45 kalender, 27 rute, 23 pintu, 60 combat, 242 fluidity, 19 save, inventory, dialog dan tiga fase Fallen King. Pengujian mencakup load di tengah transisi, data rusak, batas partikel, kios, pergerakan ke teras, pause, perpindahan crypt dan hasil waktu yang dilewati. Tes awal keluar gereja, markas, lab dan guild gagal pada 60 FPS karena tombol ditahan 34 frame render. Setelah memakai durasi fisika ekuivalen 34 frame pada 24 FPS, semua pintu lulus pada 24 dan 60 FPS. Tidak ada kegagalan akhir pada rangkaian ini.

## Profil cloud

Linux OpenGL Compatibility Mesa llvmpipe, tanpa GPU khusus. Kamera alun-alun, 12 frame pemanasan dan 45 frame sampel, semua warga terpasang. VSync tidak dapat diubah pada driver cloud.

| Kondisi | FPS | ms/frame | Draw call akhir |
|---|---:|---:|---:|
| Cerah penuh | 13,16 | 75,96 | 102 |
| Badai penuh | 10,49 | 95,34 | 105 |
| Badai ringan | 10,73 | 93,18 | 105 |
| Badai minimal | 17,65 | 56,67 | 103 |
| Kabut penuh | 14,78 | 67,66 | 104 |

Scene siap setelah 3,54 detik, tekstur 85,95 MiB, memori statis sekitar 189 MiB, puncak RSS sekitar 447 MiB. CPU rata-rata 246% untuk proses benchmark termasuk render perangkat lunak. Uji 27 rute dan collision memerlukan 70,75 ms total. Selisih antarmode mencakup seluruh frame. Biaya partikel terisolasi belum diukur. OpenWorld lama di titik awalnya membutuhkan 86,90 ms/frame dan 2,53 detik untuk memuat. Lokasi dan kepadatan berbeda sehingga angka ini hanya konteks. Belum ada uji Windows, perangkat GPU laptop, sesi berjam-jam atau seluruh kombinasi save/event.

ZIP proyek tanpa docs lolos pemeriksaan arsip, impor bersih, serta 130 pemeriksaan cuaca.
