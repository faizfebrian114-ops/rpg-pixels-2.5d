# Rowan 9.5 • Rumah dan bonus harian

Implementasi untuk review pemilik pada branch `milestone-9-living-world`, kode `45d28fc`. Scene utama tetap `RowanV3.tscn`. Tahap berikutnya menunggu persetujuan.

## Cara mencoba di Godot 4.8

Jalankan F5. Pergi ke distrik H dan buka pintu rumah pemain dengan E. Dekati furnitur dari lorong tengah lalu tekan E. Kalender menandai hari pada siklus empat minggu. Ranjang meminta konfirmasi tidur sampai pukul 06.00. T hanya menunggu dan tidak memberi bonus tidur.

- Peti memiliki 30 slot. Pilih dengan panah atas dan bawah, Tab untuk membalik arah, Enter untuk memindahkan satu barang, Esc untuk menutup. Barang yang dipakai perlu dilepas dulu. Buku catatan menyimpan permainan.
- Beli makanan dari Sari atau konter tavern pada jam buka. Gunakan lewat I atau meja makan. Arahkan kursor ke ikon di bawah stamina untuk melihat efek dan sisa waktu. Makan dan tidur opsional.
- Tidur memberi regenerasi stamina +15% selama 8 jam. Sup menambah kapasitas HP 10% dan steak menambah serangan 10% selama 4 jam. Roti memulihkan hingga 10 HP dan menambah kapasitas stamina 10% selama 3 jam. Teh memulihkan 1 HP setiap 10 menit selama 2 jam. Efek sejenis memperbarui durasi. Angka dihitung setelah perlengkapan dan dibulatkan. Durasi mengikuti menit permainan, termasuk saat menunggu dan menjelajahi dungeon.
- Selesaikan pilihan dialog dengan orang yang sama pada tiga hari berbeda untuk menjadi teman. Ini aturan awal 9.5. Pertemuan berulang hari itu tidak menambah hitungan. Teman yang diajak bicara sebelum jam tutup memberi undangan untuk malam itu. Scarlett menerima pukul 19.30–21.00, Elysia 20.00–21.30 dan Selene 21.00–23.00. Tunggu pemilik tiba. Saat kunjungan selesai atau save di dalam rumah pribadi dimuat, pemain kembali ke depan pintu. Undangan hari itu tetap berlaku selama syarat terpenuhi.

## Arsitektur

[Daftar perubahan kode dan aset](files.txt) terhadap prototipe. Dokumentasi ini, daftar berkas, dan tujuh PNG melengkapi perubahan tersebut.

- `housing/interiors.gd.install` memasang sprite individual dan collision di empat rumah. Aset dipindah dari tests/housing/art ke housing/art. Sumber 16 gambar orisinal prototipe dan empat potongan atlas proyek dijelaskan di laporan prototipe. Medali Scarlett digambar piksel demi piksel untuk proyek ini. Tidak ada aset eksternal baru.
- `housing/state.gd.bind` memakai inventaris, statistik dan jam milik dunia. `transfer` memeriksa kapasitas penerima sebelum pengurangan. `use` mengaktifkan efek. `combat/hero.gd` menghitung ulang efek saat perlengkapan berganti. Panel bersama ada di `housing/panel.gd`. `household.request` membuka layanan rumah dan menjeda simulasi.
- `housing/visits.gd.converse` mengelola hitungan hari dan undangan dalam personal milik setiap heroine. `reason` memeriksa izin dan rutinitas. Di daily/life, hanya penghuni terkait mendapat pengecualian collision pintunya. Pemain tetap terhalang saat penghuni melewati pintu terkunci.
- Format save dunia versi 2 mendapat bagian opsional housing versi 1. `snapshot`, `valid` dan `load_snapshot` menangani level, isi peti dan menit tersisa. Save lama tanpa bagian itu dimulai dengan peti kosong dan tanpa bonus. Posisi lama di dalam rumah pemain dipindahkan ke lorong aman. Sistem checksum dan cadangan sebelumnya tetap digunakan. Tidak ada autosave baru saat transfer. Gunakan buku atau Simpan di tas sebelum keluar.

## Bukti dan pengujian

[Interior](room.png) · [Peti](storage.png) · [Makanan](meals.png) · [Efek](effects.png) · [Scarlett](scarlett.png) · [Elysia](elysia.png) · [Selene](selene.png)

Tangkapan langsung dari RowanV3 dengan input otomatis. Skrip mempercepat waktu, memindahkan pemain antarlokasi dan memulai percakapan lewat manager. Pintu kunjungan diuji dengan input E dan berjalan masuk.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/housing/live.gd
godot --fixed-fps 60 --resolution 640x384 --script tests/housing/live.gd
```

Godot 4.8 stable 6b1d9928d. Uji utama headless lulus 44 pemeriksaan dalam 13,06 detik termasuk pemuatan ulang. Uji render lulus 51 pemeriksaan termasuk tujuh PNG. Uji prototipe lulus 32. Regresi lulus untuk inventory, save (19), calendar (45), combat (60), equipment (1849), weather (130), life (267), daily_events, day_routes, rowan_links dan rowan_live. Uji awal menemukan Selene tidak bisa keluar, posisi pendekatan layanan lama tidak cocok, pembacaan balasan terlalu dini, kunjungan sebelum penghuni tiba dan teks peti bertumpuk. Diperbaiki dan diuji ulang.

Renderer cloud menggunakan llvmpipe tanpa VSync dan audio Dummy. Durasi tes bukan tolok ukur FPS laptop. Belum diuji manual di Windows, dalam sesi panjang atau melalui seluruh pertarungan bos. Upgrade rumah lanjutan dan sistem romansa tidak termasuk tahap ini.
