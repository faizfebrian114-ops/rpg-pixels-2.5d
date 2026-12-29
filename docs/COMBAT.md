# Rowan · Real-Time Combat System V1

Godot 4.8 Stable · branch `milestone-4-combat` · checkpoint M3 `263b11b` (`checkpoint-m3`).

## Cara bermain

F5 membuka Rowan. Ikuti jalan timur dari sumur sampai gerbang batu di hutan, koordinat (2448,1615). Berdiri dekat tengah gerbang, tekan E. Latihan berlangsung dalam scene terpisah. Berjalan ke timur dari pintu masuk untuk berlatih pada boneka, melewati pagar ke Skeleton Warrior lalu menuju Wild Wolf di tenggara. Untuk kembali, tekan E di gerbang barat (176,528). F6 pada CombatTest.tscn langsung memulai arena. Jika dibuka langsung, keluar akan memuat Rowan dari awal.

| Input | Fungsi |
| --- | --- |
| WASD atau panah | Gerak 8 arah. Shift untuk sprint |
| Mouse dan klik kiri | Arah bidik dihitung dari dada dan dibulatkan ke delapan arah. Klik lagi saat tebasan aktif atau pemulihan untuk menyambung hingga tiga kali |
| Klik kanan | Tahan untuk menangkis serangan dari depan. Arahkan mouse ke penyerang |
| Spasi | Berguling sesuai input gerak atau arah mouse jika diam |
| Q | Gunakan satu dari tiga ramuan saat dalam state MOVE dan HP kurang dari penuh |
| Esc | Jeda atau lanjut |
| C | Aktifkan atau matikan getaran kamera untuk sesi arena ini, termasuk saat jeda |

Masuk arena menangguhkan Rowan bersama status pintu dan petinya. Keluar menghapus sesi latihan. Pemain kembali ke titik aman setelah gugur. HP, stamina dan ramuan diisi ulang. Lawan yang kalah muncul lagi setelah tujuh detik. Dummy memulihkan HP setelah lepas dari serangan. Level 1 hanya penanda.

## Angka awal dan ritme

Sumber angka utama ada di [balance.gd](../combat/balance.gd). Satuan waktu dalam detik, jarak dalam piksel dunia. Maksimum HP dan stamina pemain 100, tebasan 20, kecepatan jalan 121 dan sprint 205. Sprint menghabiskan 22 stamina/detik, menahan perisai 6/detik ditambah 16 per benturan. Regenerasi 29/detik mulai 0,55 detik setelah pengeluaran terakhir. Saat habis, tunggu hingga 25 sebelum menggunakan stamina lagi. Roll memakai 25, berlangsung 0,37 dengan 0,20 detik kebal di awal. Ramuan memulihkan paling banyak 40.

| Serangan | Persiapan | Aktif | Pemulihan |
| --- | ---: | ---: | ---: |
| I | 0,10 | 0,13 | 0,20 |
| II | 0,09 | 0,14 | 0,21 |
| III | 0,17 | 0,16 | 0,37 |
| Skeleton | 0,52 | 0,15 | 0,68 |
| Wolf | 0,39 | 0,22 | 0,82 |

Serangan mengunci arah hanya selama satu tahap. Buffer menyimpan satu klik untuk tahap berikutnya. Menahan klik tidak menghasilkan serangan otomatis. Pemain tidak dapat memotong recovery dengan dodge atau block. Damage dapat memutus kombo. Hitstop menghentikan waktu aktor sekitar 47 ms. Skeleton ber-HP 60 bergerak 77 px/detik dan memberi 15 damage. Wolf ber-HP 40 bergerak 147 px/detik dan memberi 10 damage. Perhatikan tanda seru dan warna hangat sebelum musuh menyerang. Bergerak ke samping untuk menghindari terkaman.

## Modul dan kontrak

- `PlayableVillage.tscn` hanya menambah node ForestGate. `gate.gd` menonaktifkan dan menyembunyikan desa, memindahkan grup player, kemudian mengganti current_scene. `arena.gd` menangani perjalanan pulang, lanskap, navigasi dan spawn. Biarkan project.godot dan arsip V2 tetap utuh.
- `CombatTest.tscn` menggunakan scene pemain M3 dengan skrip khusus arena. `hero.gd` memiliki state MOVE, ATTACK, DODGE, BLOCK, HURT, DEATH. `pose.gd` menyusun frame delapan arah M3, pose tubuh, ayunan, perisai, jejak dan proyeksi bayangan. Roll, hurt dan death adalah animasi prosedural. Belum ada set sprite per-frame terpisah untuk setiap aksi.
- `vitals.gd` memisahkan HP dan stamina. Signal changed menggerakkan bar musuh. `weapon.gd` menyiapkan dua Area2D per aktor. Hanya hurtbox terdaftar untuk dideteksi. Bentuk hitbox dipakai lewat intersect_shape pada tick physics aktif, sehingga tidak bergantung pada urutan sinyal overlap. Set struck dibersihkan oleh begin sekali per tahap. Kerucut dan raycast terhadap dunia menyaring hasil. Koordinat fisik di kaki walaupun bilah terlihat di tangan.
- `Enemy.tscn` dan `enemy.gd` menggunakan state IDLE, PATROL, CHASE, ATTACK, HURT, DEATH, RETURN. Untuk menambah tipe, buat entri FOES, empat sprite dengan awalan kunci tipe dan nomor 0–3, lalu panggil summon. Tambah pola serangan khusus di state ATTACK jika diperlukan. Jarak deteksi 210 dan batas pengejaran 305 dari rumah. AStarGrid2D memakai sel 16 px dan clearance tambahan pada obstacle statis. Bangun ulang grid setelah menambah obstacle. AI belum merencanakan jalur terhadap aktor dinamis.
- `feedback.gd` mengelola partikel, angka, getaran, hitstop dan empat suara WAV sintetis orisinal. `hud.gd` menggambar pada CanvasLayer dengan ukuran berdasarkan viewport dan tema perunggu. Resolusi dasar 640 × 384 memakai integer scaling M3. Pengaturan getaran tidak dipersistenkan.
- Sprite baru ada di `combat/art`. Lembar sumber orisinal dibuat dengan generator gambar lalu dipisahkan, dikecilkan dan disesuaikan dengan proporsi V2. Rendering menggunakan nearest. Tidak ada combat di jalan desa atau penambahan sistem progresi.

### Collision khusus arena

| Layer Godot | Nilai bit | Fungsi dan mask |
| --- | ---: | --- |
| 1 | 1 | StaticBody2D lingkungan. Raycast penghalang hanya memakai 1 |
| 2 | 2 | Kaki CharacterBody2D pemain dan musuh. Mask 3 untuk dunia dan aktor |
| 3 | 4 | Hurtbox pemain, mask 0. Dicari serangan musuh dengan mask 4 |
| 4 | 8 | Hurtbox musuh dan boneka, mask 0. Dicari pedang dengan mask 8 |

Hitbox memakai layer 0. Saat berjalan di Rowan, pemain tetap memakai layer dan mask M3. HUD dan efek tidak menghalangi pergerakan.

## Verifikasi dan bukti

Jalankan dari akar checkout dengan Godot 4.8. Skrip render memerlukan display dan menimpa hasil di docs/m4. Jalankan juga rangkaian [regresi M3](ROWAN.md).

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/combat.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/combat_render.gd
godot --fixed-fps 30 --write-movie game.png --script tests/combat_movie.gd
```

Pilih lokasi output rekaman di luar checkout jika ingin menghindari impor frame PNG. Rekaman memakai input sintetis dalam satu sesi kontinu dari titik spawn, tanpa teleport. Screenshot memakai penempatan pemain di tiap zona dan input serangan. Pengujian logika memasukkan input dan juga mengatur kondisi terkendali untuk mengisolasi jendela kebal, collider dan batas stamina. Pengujian ini belum mengukur latensi mouse fisik, performa GPU laptop, atau kenyamanan kontrol pemain manusia.

[Video gameplay MP4](m4/gameplay.mp4) · [Daftar perubahan](M4_FILES.txt)

| Rowan | Gerbang | Latihan |
| --- | --- | --- |
| ![Rowan](m4/rowan.png) | ![Gerbang](m4/gate.png) | ![Latihan](m4/training.png) |
| ![Tebasan](m4/slash.png) | ![Skeleton](m4/skeleton.png) | ![Benturan](m4/impact.png) |
| ![Wolf](m4/wolf.png) | ![Terkaman](m4/leap.png) | ![HUD](m4/hud.png) |

### Hasil uji pada checkout tanpa cache

- Godot 4.8 Stable resmi, Linux x86_64, renderer Compatibility Mesa llvmpipe. Impor bersih berhasil.
- tests/combat.gd lulus 60 pemeriksaan. Meliputi gerbang dua arah, movement, sprint, delapan arah serangan, fase dan batas kombo, damage tunggal, dodge, guard, stamina, potion, jeda, toggle getaran, respawn, pagar, detour skeleton, telegraph, leash, pounce dan kematian musuh.
- tests/village.gd lulus 138 pemeriksaan. tests/village_render.gd menghasilkan enam gambar M3 di salinan pengujian. Selisih kamera saat berjalan sekitar 13 px dan perbandingan piksel karakter di belakang/depan sumur 38/462. Arsip V2 lulus tests/move.gd. Arsip V1 lulus validasi 32 PNG dan 408 tepi.
- tests/combat_render.gd menghasilkan sembilan gambar. Movie Maker merekam 365 frame 640 × 384 pada 30 fps dengan audio. Hasil MP4 H.264/AAC sekitar 12,17 detik. Rekaman mengalahkan skeleton dan wolf, HP akhir 80.
- Driver virtual menampilkan peringatan V-Sync. Waktu rekaman offline tidak menunjukkan frame rate perangkat pengguna. Uji movie tanpa display yang dipercepat sempat mengakhiri proses sebelum mixer selesai. Setelah penambahan waktu drain khusus skrip headless, tiga pengulangan selesai bersih.
