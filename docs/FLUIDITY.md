# Milestone 4.1 · Gerak tempur

Branch `milestone-4-1-fluidity` berangkat dari `362004f`. F5 tetap membuka Rowan. Tekan E di gerbang hutan atau buka CombatTest.tscn dan tekan F6. Kontrol dasar mengikuti [Milestone 4](COMBAT.md). Perubahan di bawah menggantikan keterangan roll, animasi dan cancel M4.

[Gameplay 32,8 detik](m41/gameplay.mp4) · [Perbandingan 1× dan 0,25×](m41/comparison.mp4) · [Sprite roll](../combat/art/roll.png)

![Perbandingan pada frame yang sama](m41/comparison.png)

## Evaluasi

Sumber pembanding adalah docs/m4/gameplay.mp4 dan implementasi M4. Sekitar detik 7,7, pose jalan berputar dengan kaki terentang. Di arah vertikal, skala Y dan pembalikan 180° mengubah orientasi secara mendadak. Gerakan melambat linear dan ketika tombol arah dilepas, mouse menentukan arah roll.

Pada 4.1 posisi tangan mendahului kepala, bahu menyentuh tanah lalu kaki melewati kepala. Ujung roll beralih dari duduk ke satu lutut sebelum berdiri. Bandingkan bagian tengah gerakan pada video berdampingan. Kedua versi direkam dengan tests/roll_comparison.gd, lokasi dan input identik di arena. Video dipotong di sekitar karakter dan diperbesar dengan nearest. Bagian kedua memperlambat frame yang sama.

Rekaman panjang memakai Godot Movie Maker 640 × 384 dan audio game, satu sesi dengan input sintetis tanpa teleport. Awal sampai sekitar detik 15 memperlihatkan empat pasang roll berlawanan, lalu kombo tiga tahap pada dummy dan cancel ke arah diagonal. Bagian selanjutnya menunjukkan dodge saat skeleton mengejar, duel, perjalanan ke timur dan wolf. Ini rekaman offline pada 30 fps. Angka ini tidak mengukur kinerja perangkat.

## Aturan kendali

- Spasi menangkap arah gerak saat tombol ditekan, termasuk diagonal yang dinormalisasi. Tanpa gerak, arah hadap terakhir dipakai. Kamera dan posisi mouse tidak mengganti arah roll yang sudah dipesan.
- Durasi 0,36 detik dan jarak bebas 88 px. Posisi kumulatif sepanjang lintasan adalah 88 × (1 − (1 − u)⁴ × (1 + 4u)), u adalah proporsi durasi. Selisih dua sampel menjadi kecepatan untuk move_and_slide. Dorongan mencapai puncak pada seperempat lintasan waktu lalu mereda. Dinding dan badan aktor tetap solid.
- Biaya 25 stamina dipotong hanya saat roll mulai. Perlindungan dimulai di 0,033 detik dan berakhir sebelum 0,213 detik. Persiapan awal dan pendaratan tetap bisa terkena damage. Fisika 60 Hz menghasilkan 22 tick gerak dan 11 tick perlindungan dalam uji tanpa hitstop.
- Buffer aksi 120 ms mengikuti waktu simulasi aktor. Input terbaru menggantikan permintaan yang tertunda. Klik kiri saat block memulai serangan. Kombo memakai satu slot lanjutan setelah wind-up, sama seperti M4. Spasi dapat membatalkan hanya 36% terakhir recovery tiap tebasan. Input lebih awal kedaluwarsa bila jendela belum terbuka. Hitstop 52 ms menghentikan waktu aktor.
- F3 mengaktifkan overlay. Angka frame dimulai dari nol. Lingkaran menandai hurtbox kaki dan menjadi sian selama kebal. Sektor merah menunjukkan area serangan dasar, sebelum radius target dan filter garis pandang. C mengubah getaran kamera.

![Serangan](m41/debug-strike.png)
![Roll](m41/debug-roll.png)

## Aset dan batasan

- combat/art/roll.png memiliki delapan kolom pose per arah, sel 56 × 48. Baris berurutan S, SE, E, NE, N, NW, W, SW. Lima sudut pandang sumber dibuat dengan generator gambar, dipotong, diselaraskan dan dikuantisasi. Tiga arah kiri dicerminkan. Senjata disembunyikan saat berguling. Kematian memakai rangkaian pose merendah dan jatuh dari atlas ini.
- strike.png memakai delapan kolom dan 24 baris berukuran 48 × 48. Setiap tahap mengambil delapan arah. Bahu dan kaki disusun ulang dari aset Rowan. Ayunan maju, balik dan tebas turun memakai lintasan berbeda. Efek mengikuti arah bilah. Jangkauan fisik tetap sektor M4 selama fase aktif, bukan collider per piksel pedang.
- bone_motion.png dan wolf_motion.png masing-masing berisi dua baris enam pose 64 × 56 untuk langkah dan serangan. Frame diselaraskan ke tanah. Gerak musuh memakai profil kiri/kanan, sehingga gerak vertikal masih kurang presisi. Merah hangat dan tanda seru tetap menandakan wind-up. Animasi lompat memakai ketinggian visual terpisah dari collision kaki.
- Serangan pemain masih menggunakan transformasi torso dan senjata. Beberapa perpindahan frame terlihat saat diperlambat. Evaluasi rasa kontrol langsung, khususnya latensi mouse, ritme kombo dan respons saat menabrak sudut, tetap memerlukan playtest manusia.

## Reproduksi

Dari akar proyek gunakan Godot 4.8 Stable. Jalankan skrip visual dengan display. Skrip fluid_render menimpa tiga PNG di docs/m41. Untuk rekaman, ganti folder output dengan direktori kosong yang sudah ada di luar repositori.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/fluidity.gd
godot --headless --fixed-fps 60 --script tests/combat.gd
godot --headless --fixed-fps 60 --script tests/village.gd
godot --audio-driver Dummy --fixed-fps 60 --script tests/fluid_render.gd
godot --audio-driver Dummy --fixed-fps 60 --script tests/village_render.gd
godot --audio-driver Dummy --fixed-fps 30 --script tests/combat_render.gd
godot --fixed-fps 30 --write-movie /tmp/take/f.png --script tests/fluid_movie.gd
```

Uji 4.1 memeriksa 242 kondisi fisika dan animasi, termasuk sinkronisasi bayangan per tick. Tambahan tujuh pemeriksaan render mencakup overlay, hit, roll, kematian, respawn dan penyimpanan gambar. Regresi memakai 60 pemeriksaan combat dan 138 pemeriksaan Rowan yang tidak diubah, ditambah render M3/M4, tests/move.gd serta validasi 32 PNG dan 408 sisi tile V1. Linux virtual memakai llvmpipe tanpa V-Sync. Untuk pengujian headless dipercepat skrip memberi waktu mixer menyelesaikan audio sebelum keluar.
