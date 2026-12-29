# Monster Rowan Forest · Milestone 5

Basis 4.2 di `958a490`, tag `checkpoint-m4`. Arena latihan masih memakai Enemy.tscn dan aturan 4.2. Hutan memakai instance Monster.tscn per slot. Tidak ada perubahan pada hero, pose, stamina, input, weapon, balance atau HUD lama.

## Konfigurasi

Buka resource di `forest/species/` melalui Inspector. Nilai bawaan yang tidak ditimpa berasal dari `forest/spec.gd`. Jarak dalam piksel dunia, waktu dalam detik. Timing adalah Vector3 persiapan, aktif, pemulihan.

| Resource | HP | Damage | Deteksi / aggro / leash | Timing | Perilaku |
|---|---:|---:|---|---|---|
| slime | 25 | 5 | 165 / 260 / 320 | 0,48 / 0,22 / 0,64 | Mengumpulkan tenaga, melompat, menggigit |
| wolf | 40 | 10 | 223 / 333 / 378 | 0,43 / 0,23 / 0,78 | Mengitari target kemudian menerkam ke arah terkunci |
| bone | 60 | 15 | 203 / 313 / 358 | 0,53 / 0,16 / 0,81 | Guard frontal selama 0,55 detik, tebasan, jeda terbuka |
| archer | 45 | 12 | 285 / 395 / 440 | 0,75 / 0,19 / 0,80 | Mengambil jarak di bawah 120 px, menembak dari jarak maksimal 236 px |
| goblin | 50 | 12 | 190 / 300 / 345 | 0,32 / 0,17 / 0,35 | Mengapit, menusuk cepat, mundur |
| orc | 120 | 30 | 208 / 318 / 363 | 0,95 / 0,24 / 1,22 | Mendekat perlahan dan menghantam dengan kapak |

## Alur satu musuh

- `forest/monster.gd` mengoordinasikan state, keputusan jarak dan respons damage. HP memakai combat/vitals.gd. Area, sektor, pemeriksaan dinding dan deduplikasi hit memakai combat/weapon.gd. Serangan yang mengenai musuh dapat memutus wind-up.
- `vision.gd` mendeteksi dalam radius lewat ray layer 1. Alert memanggil anggota pack yang terlihat dalam awareness. Target di luar aggro, melewati leash dari home, gugur atau berada di area aman memicu RETURN. HP pulih di rumah. Musuh yang sudah melihat pemain bisa mengikuti di balik rintangan hingga batas itu.
- `motion.gd` meminta rute AStarGrid2D tiap 0,19 detik dengan grid 16 px, offset 8 px, clearance statis 12 px. Vektor pemisah untuk tetangga di bawah 35 px membantu menjaga jarak. Kaki CharacterBody2D radius 9 memakai move_and_slide. Kemacetan pada lorong sempit tetap mungkin.
- `strike.gd` mengunci arah sebelum telegraph. Cooldown pribadi dihitung dari awal WINDUP. Satu jeda bersama seluruh hutan membatasi awal telegraph berikutnya selama 0,85 detik untuk Slime atau 1,15 detik untuk jenis lain. Waktu kontak masih bisa berbeda karena durasi persiapan dan waktu terbang. Permintaan serangan jarak dekat hanya terjadi pada fase aktif. `arrow.gd` menguji segmen dari posisi lama ke posisi baru setiap tick dengan mask 1 dan 4. Bidikan tidak mengikuti target setelah dilepas.
- `animation.gd` menyelaraskan body dan bayangan. Atlas 6 kolom, sel 64 × 56. Slime memiliki 12 pose. Atlas lain memakai 16 sel terisi. Wolf dan Warrior memakai gerakan 4.1 dengan empat pose tambahan untuk luka dan kematian. Sprite lain dibuat dari lembar pose orisinal, dipotong dan diperkecil untuk viewport V2. ATTACKS menentukan urutan fase. Arah grafis kiri dan kanan memakai flip horizontal. Arah tabrakan dan panah kontinu. Serangan vertikal belum memiliki atlas khusus dan beberapa pose bertahan lebih lama daripada yang lain.
- `spawns.gd` mengatur slot dan cooldown. `loot.gd` menjatuhkan kantong per kematian. Tabel loot menentukan jumlah tetap per jenis, tanpa pengacakan. Pickup otomatis dalam 29 px dengan garis pandang. `world.bag` hanya berlaku selama kunjungan ini. Angka dalam kurung di notifikasi menunjukkan total.

Untuk menambah varian, duplikasi resource dan pertahankan kind untuk memakai perilaku serta tata letak atlas yang sama. Jenis dengan serangan baru perlu konfigurasi fase di animation.gd, keputusan di monster.gd atau strike.gd dan uji spesifik. Pastikan timing positif dan atlas memakai tinggi kelipatan 56. Jangan mengganti data FOES milik arena lama.

## Diagnostik

F3 mengaktifkan overlay 4.2 dan `forest/debug.gd`. Lingkaran emas menandai area pencarian spawn, putih radius deteksi, jingga radius aggro, garis biru rute terakhir, merah sektor serang atau garis tembak. Teks di kaki menunjukkan state. Jalur dapat tetap terlihat sampai permintaan navigasi berikutnya.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/forest.gd
```

Tes memeriksa gerbang, jumlah dan jarak spawn, rute, loot, cooldown, batas populasi, perlindungan, animasi luka dan kematian, serangan masing-masing jenis, jalan memutar, tembakan dan pukulan terhalang, peringatan kelompok, jeda antarmusuh, zona aman, serta 36 patroli bersamaan selama 240 tick. Sebagian kasus menempatkan pemain, menciptakan musuh terisolasi, atau mempercepat cooldown setelah memeriksa nilai awal. Hasil jumlah pemeriksaan mencakup pengulangan jarak antarmusuh per tick. Simulasi headless tidak mengukur FPS grafis atau kenyamanan bermain.
