> **Pembaruan** • [Implementasi Rowan 9.5, cara bermain dan bukti uji](live/README.md). Laporan di bawah mencatat tahap prototipe sebelumnya.

# Rowan 9.5 • Rumah dan istirahat

Prototipe lokal untuk review pemilik di `milestone-9-living-world`, commit kode `eae07ac` di atas 9.4.3 (`9fdab4d`). Belum masuk dunia utama. F5 dan simpanan Rowan tetap seperti 9.4.3.

[Rekaman pengujian Godot](home.mp4) · [Rumah](home.png) · [Peti](chest.png) · [Menu](menu.png) · [Istirahat](sleep.png) · [Bonus](bonuses.png) · [Kalender](calendar.png)

[Elysia](elysia.png) · [Scarlett](scarlett.png) · [Selene](selene.png)

## Audit dan usulan

Rumah lama di village/buildings/house.gd dan rowan_v3/live/town.gd sudah melayani tidur dan penyimpanan progres. Furnitur menyatu dengan sebagian gambar lantai. Usulan integrasi memakai lantai terpisah dengan posisi interaksi dan collision per objek, sambil mempertahankan buku simpan dan layanan tidur. Jam Rowan menjadi satu-satunya sumber waktu. Bonus tetap opsional tanpa lapar atau haus.

- Rumah Lv. 1 memakai dua instance inventory/bag.gd dengan 30 slot per wadah. Peti menerima satu barang per transaksi jika ada ruang. Isi awal khusus demo. Data level berikutnya belum diisi.
- Tidur sampai 06.00 memberi regenerasi stamina +15% selama 8 jam. Sup menambah batas HP 10% dan steak menambah serangan 10% selama 4 jam. Roti tetap memulihkan 10 HP dan menambah batas stamina 10% selama 3 jam. Teh memulihkan 1 HP tiap 10 menit selama 2 jam. Efek berbeda dapat aktif bersamaan. Efek sama mengulang durasi. Panel menampilkan sisa jam dan menit.
- Tiga kamar adalah galeri tanpa pemain. Usulan kunjungan memerlukan undangan, minimal Friend dan kesediaan pemilik. Tes memeriksa delapan kombinasi syarat. Belum ada integrasi undangan, dialog, jadwal atau pintu dunia. Medali Scarlett belum dibuat terpisah.
- Prototipe memakai jam world_time/clock.gd, statistik combat/vitals.gd, pemain desa dan VillageArt. Nilai serangan diuji sebagai statistik saja. Integrasi equipment, damage, pemulihan stamina di combat, konsumsi lewat tas utama, merchant, migrasi save, serta pengujian dungeon dan permainan panjang menunggu review. Kalender 28 hari hanya tampilan. Belum diuji manual di laptop atau seluruh rute collision.

## Cara mencoba

Buka `tests/housing/HousePreview.tscn` di Godot 4.8 lalu F6. WASD dan E untuk bergerak serta memakai fasilitas. Pintasan uji B peti, M makan, R tidur, C kalender, T maju satu jam. Pilih dengan panah atas/bawah lalu Enter. Tab membalik arah transfer, Esc menutup menu. F2 simpan dan F3 muat secara manual di `user://housing95_preview.dat`. Tombol 1–4 berpindah antara rumah dan galeri.

```sh
godot --headless --import
godot --headless --script tests/housing/review.gd
godot --fixed-fps 12 --write-movie /tmp/house.avi --script tests/housing/review.gd
```

## Berkas dan verifikasi

Semua berkas baru. Di tests/housing terdapat HousePreview.tscn, preview.gd (ruang, kontrol, panel), state.gd (transfer, waktu, validasi snapshot), review.gd (input otomatis, pemeriksaan dan tangkapan layar), tiga UID dan art/ berisi 20 PNG beserta metadata impor. Empat elemen berasal dari dialogue/furnishings.png, sisanya dari lembar aset baru. docs/m95 berisi laporan ini dan media di atas. Daftar lengkap melalui `git diff --name-only 9fdab4d HEAD` pada checkpoint ini.

Godot 4.8 stable 6b1d9928d. Regresi headless dengan --fixed-fps 60 dan -- --v3 lulus untuk tests/inventory.gd, tests/save.gd (19) dan tests/calendar.gd (45). Uji awal gagal membaca ID StringName dan satu render kehilangan peti. Keduanya diperbaiki. Uji mencakup peti penuh, pemindahan dua arah, waktu kedaluwarsa, pembaruan bonus, validasi simpanan, pemulihan data dan akses privat.

Menunggu persetujuan gaya interior, aturan akses, nilai bonus serta izin integrasi dan unggah branch tanpa merge.

Hasil akhir 32 pemeriksaan headless lulus dan 41 pemeriksaan render lulus, termasuk sembilan PNG. Tidak ada kegagalan tersisa di rangkaian tersebut. Rekaman input otomatis 218 frame, 640 × 384, 12 fps, sekitar 18 detik. Godot melaporkan rata-rata render CPU 3,71 ms dan GPU 28,26 ms per frame pada Mesa llvmpipe tanpa VSync. Angka ini hanya berlaku untuk perekaman scene terisolasi dengan renderer perangkat lunak.
