# Rowan 9.4.3 · Aktivitas dan percakapan heroine

Integrasi gameplay pada `milestone-9-living-world` di commit `726b47b`. Basis 9.4.2 `d0a5c5e`, [prototipe](PROTOTYPE.md) `ca47801`. Menunggu tinjauan pemilik sebelum 9.4.4.

[Rekaman integrasi](live/rowan.mp4) · [Scarlett](live/scarlett.png) · [Selene](live/selene.png) · [Makan siang](live/lunch.png) · [Elysia](live/elysia.png)

## Mencoba di desa

Buka proyek di Godot 4.8 dan tekan F5. Untuk melihat cerita tinta, gunakan hari pertama yang cerah sebelum mengalahkan Fallen King. Beri waktu sampai masing-masing tiba. Jam di bawah adalah waktu kunjungan yang disarankan.

| Waktu | Lokasi | Yang bisa dilihat |
|---|---|---|
| 08.00 | Markas penjaga | Scarlett membuka laporan dan menunjuk peta. |
| 10.00 | Toko alkemis | Selene menuang dan mengamati larutan. |
| 12.00–13.15 | Selatan air mancur alun-alun | Tunggu ketiganya tiba. Selene berdiri sedikit lebih jauh ke utara. |
| 13.30 | Gereja | Elysia membalik halaman buku doa dan memeluk bukunya. |

Masuk dan dekati sampai sekitar 116 px untuk membaca komentar kerja. Panel tidak menghentikan permainan. Dua kalimat lengkap ditampilkan sekali per karakter per hari. Menjauh sebelum selesai memungkinkan komentar dimulai lagi. E memberi prioritas ke percakapan visual novel. Pertemuan kelompok yang sudah dimulai memiliki jeda 180 menit sekalipun terputus.

## Variasi

- Hari cerah bergantian antara tinta dan bekal. Pada hari ganjil kelipatan tiga, percakapan makan siang lama tentang roti dan selai tetap tersedia.
- Hujan dan badai membatalkan pertemuan luar ruang. Di dalam, Scarlett menandai jalur bukit, Selene menyaring air dan Elysia menyiapkan doa. Saat berkabut Selene meneliti relik di dalam alih-alih pergi mencari bahan jika raja masih hidup.
- Seusai kemenangan atas Fallen King, pekerjaan dan percakapan cuaca cerah beralih ke peta, serbuk dan nama di makam. Cuaca buruk lebih diprioritaskan. Elysia mengunjungi klinik Rabu dan Sabtu pukul 16.00–17.30. Scarlett memimpin pemanasan Selasa pukul 14.00–14.45.
- Cerita dipilih menurut kondisi saat adegan dimulai. Game tidak mensyaratkan pemain melihat semua adegan sebelumnya. Kalimat merupakan variasi tertulis. Tidak ada perubahan poin hubungan atau quest.

## Arsitektur dan berkas

- Baru di `daily/heroines/` — `moments.gd`, `ambient.gd`, `stories.gd`, tiga UID serta `tasks.png` dan berkas impor. Atlas enam kolom, tiga baris memakai 18 pose dari prototipe. Animasi pekerjaan menghadap satu arah. Variasi pekerjaan yang menggunakan alat serupa berbagi pose. Selene diberi sedikit tambahan kecerahan agar lebih terbaca di atas karpet ungu.
- Diubah di `daily/` — `schedule.gd` memilih tugas, `routes.gd` mengatur formasi, `motion.gd` mengatur pose, `social.gd` memilih dialog dan `life.gd` mengatur panel serta penyimpanan. Field opsional `daily.heard` memetakan ID ke hari terakhir komentar lengkap diputar. Save lama boleh tidak memiliki field ini. `dialogue/manager.gd` menyela aktivitas sebelum dialog utama.
- Baru di `tests/heroine_preview/` — `review.gd` dan UID. Di `docs/m943/` ada laporan ini, PROTOTYPE.md, empat PNG (scarlett, selene, lunch, elysia) dan rowan.mp4 dari prototipe. Subfolder live berisi empat PNG dan video dengan nama yang sama dari integrasi.

## Uji lokal

Jalankan dari root proyek dengan Godot 4.8 di PATH. Mode grafis menimpa empat PNG. Buat folder docs/m943/live bila memakai ZIP tanpa dokumentasi.

```powershell
godot --headless --import
godot --headless --fixed-fps 24 --script tests/heroine_preview/review.gd
godot --fixed-fps 24 --script tests/heroine_preview/review.gd
godot --headless --fixed-fps 60 --script tests/meeting.gd
godot --disable-vsync --script tests/life_profile.gd -- --bench --crowd
```

Skrip grafis memakai RowanV3 dengan kamera uji 2,5×, cuaca cerah dan waktu pagi sampai siang yang diatur per cuplikan. Posisi pemain dan NPC disiapkan ulang antarcuplikan. Panel, pemilihan kalimat dan animasi berasal dari gameplay. Perjalanan menuju pertemuan diuji terpisah oleh meeting.gd. Rekaman dimulai sebelum penyempurnaan pergantian kondisi di tengah kalimat dan jadwal mingguan.

## Hasil

Godot 4.8 stable Linux. Rekaman H.264 tanpa suara 640 × 384, 827 frame pada 24 FPS, durasi 34,46 detik, dekode FFmpeg lulus. Impor pertama gagal karena nama variabel owner berbenturan dengan properti Panel. Nama diubah. Uji pergantian badai ke keadaan setelah Fallen King sempat menampilkan kalimat lama. Panel kini memeriksa ulang tema dan tes ulang lulus.

Uji integrasi review.gd lulus untuk 18 pose, dua komentar per tokoh, empat giliran makan siang hari pertama, interupsi tombol E dan kembalinya pose Elysia, penyimpanan serta pemulihan penanda komentar, data lama tanpa heard, kondisi kabut, hujan, badai, hari kedua, jadwal mingguan, status raja dan jarak pemain. Perubahan dunia dan cuaca disimulasikan. ZIP tanpa folder docs lulus pemeriksaan arsip, impor bersih, review.gd dan 267 pemeriksaan life.gd.

Sebanyak 17 skrip regresi lulus selama integrasi, termasuk meeting, life, life_profile pada 15 FPS, daily_events, weather, day_routes, traffic_live, rowan_live, rowan_links, calendar, dialogue_controls, work_preview/review, royal, combat, fluidity, inventory dan save. Sebagian berjalan sebelum perbaikan pergantian tema terakhir. Belum diuji di Windows, semua kombinasi hari dan cuaca, atau sesi bermain panjang. Tidak ada kegagalan yang diketahui tersisa dari kasus uji tersebut.

## Profil

Linux llvmpipe, driver tanpa pengaturan VSync, startup 14,19 detik. Pagi 6,10 FPS, kedatangan 4,77, makan siang 6,33, badai 10,72 dan simulasi 23 warga aktif 12,95 FPS (77,22 ms per frame, 145 draw call). CPU proses rata-rata 195%, RSS puncak 550 MiB, tekstur 118,52 MiB, 87 pencarian rute selama total 212,32 ms. Biaya partikel tidak diukur terpisah. Profil kerumunan 9.4.2 mencatat 10,72 FPS dan baseline pra-V3 86,90 ms per frame di kondisi berbeda. Variasi besar pada renderer software tidak membuktikan peningkatan maupun pencapaian target FPS laptop.
