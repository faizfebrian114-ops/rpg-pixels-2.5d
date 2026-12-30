# Crypt of the Fallen King • Tahap A dan B

> [Review 7.1 dan rekaman Godot](m71/README.md) memakai CryptReview.tscn lewat F6. Dokumentasi di bawah menjelaskan M7.

Buka OpenWorld.tscn lewat F5. Dari Rowan ikuti jalan timur, lintasi jembatan utara, lalu ikuti petunjuk ke Ancient Ruins. Gerbang ada di ujung timur laut dekat tile (372, 30). Berdiri di sisi selatan dan tekan **E**. Tekan **M** untuk melihat peta. Untuk keluar, kembali ke pintu paling selatan Entrance dan tekan E.

[Peta](m7/map.png) · [Perjalanan kontinu dari Rowan](m7/expedition.mp4) · [Prototipe terpisah](BOSS_AI.md)

## Rute dan petunjuk

1. [Entrance](m7/Entrance.png) memiliki peti perbekalan di barat laut. Ambil ramuan, lalu ke utara. Pelat merah memberi peringatan selama 0,8 detik sebelum paku aktif 0,4 detik. Sisakan stamina untuk mengelak.
2. Di [Forgotten Hall](m7/Forgotten_Hall.png), pintu timur memerlukan kunci. Palang utara hanya dapat dibuka dari Sanctuary. Pergi ke barat.
3. [Royal Crypt](m7/Royal_Crypt.png) memiliki dua jalur menuju [Chapel of Keys](m7/Chapel_of_Keys.png). Cari peti dekat karpet biru. Kunci disimpan sebagai status dungeon. Ada retakan di selatan menuju [Vault of Ash](m7/Vault_of_Ash.png).
4. Kembali ke aula dan buka pintu besi timur. Kalahkan penjaga berzirah emas di [Guardian Chamber](m7/Guardian_Chamber.png). Jalur utara dan sisi timur bertemu di [Watch Gallery](m7/Watch_Gallery.png). Pintu sumpah hanya terbuka setelah penjaga gugur.
5. Di [Sanctuary](m7/Sanctuary.png), tekan E dekat mata air biru untuk memulihkan HP, stamina, dan menetapkan titik respawn. Buka pintasan di selatan. Simpan manual lewat I. Checkpoint tidak menulis autosave.
6. Gerbang utara membuka [Throne Room](m7/Throne_Room.png). Arena masih kosong selama review animasi. F6 pada FallenKingPreview.tscn menampilkan raja.

## Integrasi

- dungeon/crypt.gd menyimpan definisi ruang, penghubung, dan ID objek permanen. World.enter_crypt memakai gerbang M5.1. Interior.tscn memakai koordinat terpisah mulai x=16384, menonaktifkan cabang Depth luar dan menghentikan streaming serta simulasi luar. Hero yang sama berpindah parent. Kamera, HP, stamina, tas dan gear tetap ada. Posisi keluar berasal dari posisi saat masuk.
- dungeon/interior.gd membuat dinding, collision, AStarGrid2D, lampu, 11 skeleton, 8 jebakan, 5 gerbang dan 5 peti. Guardian memakai rig Skeleton Warrior dengan parameter elite. Pemeriksaan jarak AI dan lampu dilakukan tiap 0,1 detik. masonry.gd memisahkan lantai ke blok 16 × 16 tile agar Godot dapat mengabaikan blok luar kamera. plan.gd menggambar peta termasuk area rahasia untuk review.
- Untuk dungeon selanjutnya, buat definisi tersendiri dan gunakan ulang pembangunan grid, navigasi, pintu, dan rendering. Dekorasi, syarat gerbang, dialog, dan titik masuk masih khusus Crypt. Pisahkan konfigurasi tersebut sebelum memasang dungeon kedua. ID boss dicadangkan sebagai king.throne.
- Simpanan versi 2 menambahkan crypt.flags, crypt.spot dan crypt.ground. Posisi luar tetap di pos. Saat membaca versi 1 dari M6, tambahkan status kosong di memori. File lama baru berubah ketika pemain menyimpan. Simpanan versi 2 tidak bisa dimuat oleh build M6. Buat cadangan sebelum berganti branch.
- Kematian musuh, pintu, peti, checkpoint dan loot di tanah dipertahankan. Musuh interior yang belum mati kembali ke posisi awal dengan HP penuh ketika masuk lagi. Animasi dan fase jebakan tidak disimpan. Respawn dasar memakai mekanik pemain yang ada. Retry boss dan hadiah menunggu tahap berikutnya.

## Bukti uji

Godot 4.8 stable Linux, renderer Compatibility di llvmpipe. tests/crypt_movie.gd memakai input sintetis. Rekaman 4.943 frame pada 30 fps berlangsung 164,77 detik tanpa potongan dari alun-alun ke singgasana. Opsi debug --gate tidak digunakan dalam rekaman. Rute membawa karakter melintasi dunia, mengambil kunci, bertarung, mengaktifkan Sanctuary, dan membuka arena. Rekaman dibuat sebelum optimasi interval pemeriksaan jarak. Rute yang sama diuji ulang headless setelah optimasi. tests/crypt_render.gd memindahkan karakter untuk screenshot terisolasi setiap ruang.

Tes crypt.gd mencakup 19 pemeriksaan dan satu pemeriksaan opsional migrasi memakai data asli dari M6. Untuk mengulang migrasi, jalankan tests/restart.gd -- --write pada checkout checkpoint-m6 terlebih dahulu di profil pengguna uji yang sama.

```bash
godot --headless --import
godot --headless --fixed-fps 60 --script tests/crypt.gd -- --legacy
godot --headless --fixed-fps 30 --script tests/crypt_movie.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/crypt_render.gd
godot --fixed-fps 30 --write-movie /tmp/crypt.avi --script tests/crypt_movie.gd
```

Target 10–20 menit belum terverifikasi. Rute optimal dengan sprint dan pengetahuan peta jauh lebih pendek. Belum ada uji pemain baru, benchmark GTX 1650 atau pengujian build Windows.

## Hasil regresi

Pengujian di salinan bersih sebelum fast-forward M6 dan setelah integrasi A/B mencakup validasi 32 PNG dan 408 tepi, move, village (138), combat (60), fluidity (242), equipment (1.849), forest (298), seamless (142), inventory, economy (190), save (19), restart lintas proses, journey dan market_movie. Semua selesai tanpa kegagalan pemeriksaan. Render v2, fluid_render, combat_render, village_render, forest_render, world_render dan menus juga selesai. Pada branch ini ditambah crypt, crypt_movie, crypt_render, king_render dan king_controls. Seluruh 20 pemeriksaan crypt termasuk pembacaan data M6 lulus. Perubahan akhir untuk animasi jalan diuji di preview terpisah.

[Daftar berkas](M7_FILES.txt)
