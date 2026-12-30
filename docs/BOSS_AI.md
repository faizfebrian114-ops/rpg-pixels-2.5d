# The Fallen King · OpenWorld 7.1

`dungeon/sovereign.gd` mengendalikan CharacterBody2D. `review71/actor.gd` memutar pose dan bayangan. HUD, indikator fase dan Retry ada di `dungeon/crown_ui.gd`. Dari jarak kurang dari 167 px setelah gerbang mahkota terbuka, arena terkunci dan kamera menekankan raja. Enter melewati intro 2,9 detik. Mulai dari 1.200 HP, stamina pemain dan arah perisai mengikuti combat M4.

| HP | Fase | Pola |
|---|---|---|
| 1200–781 | Fallen Warrior | Tebasan horizontal, sapuan dan pukulan berat, sesekali kombo |
| 780–361 | Undead King | Slam, hingga dua skeleton, tebasan, gelombang dan kombo |
| 360–1 | King’s Wrath | Gelombang pembuka, sambungan sapuan, jeda lebih singkat |

Raja mencari jalur dengan AStar, lalu mengunci arah saat persiapan. Bidang emas menunjukkan jangkauan dan arah. Lingkaran ungu menembus perisai. Gunakan Space atau keluar dari area. Tembok tetap memutus garis serang. Blok frontal memakai stamina. Serangan diambil sekali saat memasuki frame kontak berbasis nol.

| Klip | Frame | Damage dasar | Jangkauan px |
|---|---:|---:|---:|
| Horizontal | 5 | 25 | 88 |
| Sweep | 6 | 29 | 101 |
| Heavy | 7 | 42 | 114 |
| Slam | 7 | 45 | 118 |
| Death wave | 6 | 34 | 219 |
| Summon | 7 | 0 | Dua titik samping |

Kecepatan klip serang naik dari 10 ke 10,9 dan 12,1 langkah per detik. Recovery normal turun dari 0,9 ke 0,72 dan 0,53 detik. Perubahan fase memutus serangan. Kematian menonaktifkan target, menghentikan panggilan dan memulai penyelesaian setelah pose akhir. [Aturan hadiah dan retry](DUNGEON_COMPLETION.md).

Batas visual saat ini tetap menggunakan atlas persetujuan. Raja memakai pose depan dan samping yang dicerminkan. Sudut serang mengikuti target dalam 2D. Busur peringatan lebih akurat untuk arah vertikal daripada orientasi bilah. Death wave mengenai sektor saat kontak. Belum ada proyektil gelombang terpisah.

## Arsip preview M7

> [Review 7.1 dan rekaman Godot](m71/README.md) memakai CryptReview.tscn lewat F6. Dokumentasi di bawah menjelaskan M7.

[Video normal dan ¼×](m7/king.mp4) · [Pose berdiri](m7/King.png) · [Atlas](../dungeon/art/king.png)

Buka FallenKingPreview.tscn lalu F6. Scene ini terpisah dari OpenWorld agar pengujian animasi tidak memengaruhi save. Desain orisinal dibuat dari tiga lembar pose baru. Tidak ditemukan aset boss pengguna yang sesuai di checkout Milestone 6.

| Kontrol | Fungsi |
|---|---|
| ← dan → | Pilih klip dan ulangi |
| Spasi | Jeda atau lanjut |
| Titik | Maju satu frame dalam keadaan jeda |
| Z | Ukuran asli atau pembesaran 2× |
| S | Kecepatan normal atau ¼× |
| V | Mata, reaksi kena serangan dan efek partikel |
| A | Ganti otomatis atau ulangi klip |

Atlas berisi 40 sel 208 × 160. 37 pose dipakai, tiga pose langkah dari versi pertama disimpan di indeks 2–4. Tinggi idle sekitar 100 piksel dibandingkan pemain 41 piksel. Titik kaki berada di (104,150). Kontur, panjang pedang dan lipatan jubah masih bervariasi di beberapa pose. Animasi berjalan diputar di tempat. Klip memakai pengulangan frame untuk menahan anticipation dan recovery. Preview terpisah ini tidak memakai hitbox. Periksa momentum pedang saat transisi dari windup ke ayunan, pergantian kaki, keterbacaan heavy slash dibandingkan slam, serta jatuhnya tubuh di akhir death.

dungeon/king.gd menyimpan urutan idle, jalan, antisipasi, tebas horizontal, tebas berat, hantaman tanah, pemanggilan, terluka, transisi fase dan kematian. dungeon/preview.gd mengatur waktu pemutaran. tests/king_controls.gd menguji kontrol dan sinkronisasi bayangan. tests/king_render.gd memeriksa setiap indeks klip pada kedua kecepatan, sekaligus merekam tampilan Godot. Video 2.053 frame pada 30 fps, 68,43 detik. Penilaian gerak tetap memerlukan review visual.

```bash
godot --headless --fixed-fps 60 --script tests/king_controls.gd
godot --fixed-fps 30 --write-movie /tmp/king.avi --script tests/king_render.gd
```
