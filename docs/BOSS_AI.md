# The Fallen King • Review satu arah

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

Atlas berisi 40 sel 208 × 160. 37 pose dipakai, tiga pose langkah dari versi pertama disimpan di indeks 2–4. Tinggi idle sekitar 100 piksel dibandingkan pemain 41 piksel. Titik kaki berada di (104,150). Kontur, panjang pedang dan lipatan jubah masih bervariasi di beberapa pose. Animasi berjalan diputar di tempat. Klip memakai pengulangan frame untuk menahan anticipation dan recovery. Belum ada hitbox boss. Periksa momentum pedang saat transisi dari windup ke ayunan, pergantian kaki, keterbacaan heavy slash dibandingkan slam, serta jatuhnya tubuh di akhir death.

dungeon/king.gd menyimpan urutan idle, jalan, antisipasi, tebas horizontal, tebas berat, hantaman tanah, pemanggilan, terluka, transisi fase dan kematian. dungeon/preview.gd mengatur waktu pemutaran. tests/king_controls.gd menguji kontrol dan sinkronisasi bayangan. tests/king_render.gd memeriksa setiap indeks klip pada kedua kecepatan, sekaligus merekam tampilan Godot. Video 2.053 frame pada 30 fps, 68,43 detik. Penilaian gerak tetap memerlukan review visual.

```bash
godot --headless --fixed-fps 60 --script tests/king_controls.gd
godot --fixed-fps 30 --write-movie /tmp/king.avi --script tests/king_render.gd
```

## Rencana sesudah persetujuan

State machine boss, arah lain, arena terkunci, intro, musik, hadiah unik dan retry khusus belum diimplementasikan. Rencana awal memakai ID king.throne, HP 1.200 dan damage 25–45. Fase pertama sampai 65% HP berfokus pada tebasan dan recovery. Fase kedua sampai 30% menambah slam, wave dan pemanggilan terbatas. Fase terakhir memperpanjang combo dengan kesempatan menghukum setelah recovery. Angka belum diuji. Status boss dan klaim hadiah memerlukan versi penyimpanan berikutnya.
