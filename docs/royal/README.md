# 7.1 · Bukti integrasi OpenWorld

[Video perjalanan lengkap](expedition.mp4) · [Denah](map.png) · [Panduan](../DUNGEON.md) · [Daftar file](../M71_INTEGRATION.txt)

## Rekaman

Godot Movie Maker 4.8 stable Linux, 640 × 384, H.264 + AAC, 6.388 frame pada 30 FPS, 3 menit 32,93 detik. Satu sesi OpenWorld dari alun-alun ke Ancient Ruins, kunci kapel, Guardian, Sanctuary, pertarungan, peti lalu portal kembali ke (1456, 1518). Input mouse dan keyboard disimulasikan oleh tests/coronation.gd yang mewarisi rute tests/crypt_movie.gd. Tidak memakai opsi --gate, pemindahan pemain oleh skrip uji, pengisian HP lewat skrip uji atau pengubahan damage. Skrip membaca state musuh untuk menentukan kapan melakukan blok dan dodge. Durasi optimal ini belum mengukur target eksplorasi pertama 10–20 menit. Belum ada sesi uji manusia untuk menilai tingkat kesulitan dan keluwesan animasi.

Setelah tiba, skrip membaca ulang file autosave dan memeriksa posisi Rowan serta status klaim. Uji render mengatur posisi karakter untuk mengisolasi lokasi. Karakter pada screenshot takhta melihat raja dalam pose awal.

| Bagian | Tangkapan viewport |
|---|---|
| Dunia | [Ancient Ruins](Ruins.png) |
| Aula | [Entrance](Entrance.png) · [Forgotten Hall](Forgotten_Hall.png) |
| Barat | [Royal Crypt](Royal_Crypt.png) · [Chapel of Keys](Chapel_of_Keys.png) · [Vault of Ash](Vault_of_Ash.png) |
| Timur | [Guardian Chamber](Guardian_Chamber.png) · [Watch Gallery](Watch_Gallery.png) |
| Utara | [Sanctuary](Sanctuary.png) · [Throne Room](Throne_Room.png) |
| Setelah portal | [Rowan](Rowan.png) · [Isi tas](Royal_loot.png) · [Hadiah terpasang](Royal_gear.png) |

## Uji fungsional

- royal_paths memeriksa sembilan ruang pada grid navigasi, membuka lima pintu, memeriksa ray collision pada batas sel dan perubahan transparansi objek.
- royal memeriksa intro dan skip, penyimpanan di arena, waktu kontak, shield frontal dan belakang, stamina, dodge, serangan ungu, batas dua summon, mati, retry, fase, kemenangan, tas penuh, load sebelum dan sesudah klaim, pemasangan empat hadiah, tekstur equipment, portal, kondisi saat tiba serta masuk ulang. Uji terisolasi menggunakan posisi dan damage terkendali.
- coronation menguji perjalanan keseluruhan dengan input. Pemeriksaan akhir mensyaratkan status klaim dan posisi dekat titik awal Rowan.
- Regresi di salinan terpisah mencakup validate_assets (32 PNG dan 408 tepi), move, village (138), combat (60), fluidity (242), equipment (1.849), forest (298), seamless (142), inventory, economy (190), save (19), journey, market_movie, crypt (19), crypt_movie, king_controls, restart tulis/baca, v2, fluid_render, combat_render, village_render, forest_render, world_render, menus, crypt_render dan king_render. Seluruh proses selesai tanpa kegagalan pemeriksaan. Uji terpisah membaca save yang dibuat dari commit M6 6c33e17 dan lulus 20 pemeriksaan crypt termasuk migrasi. Peringatan resource audio saat penutupan tes crypt ditangani dengan menghentikan audio dan memberi waktu untuk menyelesaikan pemutaran sebelum keluar.
- legacy_crypt membaca save yang ditulis pada M7 c917299 dan memeriksa checkpoint, gerbang besi, status elite, loot dan raja yang belum dikalahkan. Uji portal juga menyertakan satu kantong dungeon yang belum diambil. Versi awal salah menghitung kantong ini sebagai loot luar saat interior sedang dihapus. Penyimpanan kini hanya menerima loot luar dari cabang Depth dunia.
- Uji tambahan memblokir titik tujuan Rowan, menguji serangan yang terhalang dinding, lalu memeriksa posisi genggaman pedang dan perisai kerajaan pada delapan arah. Percobaan perjalanan yang terhalang membiarkan pemain di arena.

## Performa

Godot 4.8 stable 6b1d9928d, Linux Xvfb, OpenGL Compatibility Mesa llvmpipe, 640 × 384, audio dummy, VSync nonaktif. Sampel 120 interval proses setelah 30 frame pemanasan per titik. Aktif menghitung callback proses atau fisika yang bisa berjalan. Memori memakai alokasi statis Godot. Jumlah node juga mencakup dunia yang ditahan saat pemain di dalam dungeon.

| Lokasi | FPS rata-rata | ms rata-rata | p95 ms | Puncak ms | MiB | Draw calls | Aktif/total |
|---|---:|---:|---:|---:|---:|---:|---:|
| Ruins | 33.4 | 29.95 | 54.39 | 81.35 | 161.2 | 169.8 | 15/11972 |
| Hall | 47.0 | 21.29 | 29.28 | 33.47 | 173.3 | 155.9 | 9/13204 |
| Throne | 36.1 | 27.66 | 41.30 | 127.67 | 173.3 | 159.0 | 7/13204 |
| Fight | 36.4 | 27.44 | 35.44 | 43.55 | 173.4 | 164.1 | 7/13207 |

Pengelompokan per tekstur menurunkan draw calls rata-rata di aula dari 385,5 ke 155,9 dan di takhta dari 541 menjadi 159. Beban CPU cloud bervariasi. Sampel awal juga berbagi CPU dengan enkoder video. Jangan menafsirkan selisih FPS sebagai percepatan pasti. Target 60 FPS stabil belum terbukti. Belum ada pengukuran langsung Windows atau GTX 1650.

## Reproduksi

Gunakan profil uji terpisah. Untuk legacy_crypt salin skrip uji ke checkout M7 dan jalankan dengan -- --write di sana terlebih dahulu. Archive M6 memakai tests/restart.gd -- --write untuk pengujian opsional crypt.gd -- --legacy.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/royal.gd
godot --headless --fixed-fps 60 --script tests/royal_paths.gd
godot --headless --script tests/legacy_crypt.gd -- --read
godot --headless --fixed-fps 30 --script tests/coronation.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/royal_equipment.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/royal_render.gd
godot --resolution 640x384 --audio-driver Dummy --disable-vsync --script tests/royal_perf.gd
godot --resolution 640x384 --fixed-fps 30 --write-movie royal.avi --script tests/coronation.gd
```
