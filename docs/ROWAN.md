# Rowan · Playable Village V1

Godot 4.8 Stable, GL Compatibility. Impor project.godot dan tekan F5. Scene utama adalah PlayableVillage.tscn. Peta 100 × 100 tile (3200 × 3200 px) dibuat saat runtime. Panel 2D editor hanya menampilkan kerangka scene. Buka AssetPreviewV2.tscn atau AssetPreview.tscn dengan F6 untuk membandingkan arsip. Checkpoint V2 berada di commit adb3fd1.

## Menjelajah

WASD atau panah untuk bergerak, tahan Shift untuk sprint. Dekati objek sampai indikator muncul dan tekan E. Setelah membuka pintu, berjalan ke utara. Untuk keluar, berjalan ke selatan dan tekan E setelah menjauh sedikit dari ambang. Pintu dan peti mempertahankan status selama sesi. Peti memberi pesan tanpa menambah item.

| Tujuan | Petunjuk dari alun-alun |
| --- | --- |
| Guild | Panji rusa biru di utara, dekat penjaga |
| Pandai besi dan toko senjata | Ikuti jalan ke barat daya sampai terlihat tungku |
| Tavern | Ke timur laut melewati sumur, belok ke utara |
| Toko kebutuhan umum | Lewati kios hijau di selatan alun-alun, cari pintu di sisi selatan |
| Ladang dan kebun | Lanjutkan ke barat daya lalu ke selatan dari pandai besi |
| Hutan | Ikuti jalan ke timur sampai gerbang batu. Ada celah tersembunyi di utara gerbang |
| Perbatasan berikutnya | Dari ladang ikuti jalan ke tenggara lalu ke selatan sampai papan pesisir. Wilayah lanjutan belum dimuat |

![Alun-alun](m3/square.png)
![Berjalan di depan bengkel](m3/walk.png)
![Ruang pertemuan guild](m3/guild.png)
![Gerbang hutan](m3/forest.png)
![Kebun](m3/farm.png)
![Indikator E](m3/board.png)

## Panduan pengembangan dan serah terima Antigravity

- **Dunia** — village/world/village.gd membuat LOTS, landmark, ladang dan persebaran flora. LOTS berisi kolom, baris, tipe, nama. Titik kaki pintu berada di (kolom × 32 + 16, baris × 32). Letakkan cabang jalan pada baris pintu atau selatan pintu. Daftarkan area bebas vegetasi pada reserved sebelum scatter. Gunakan RNG lokal agar penempatan dapat diulang.
- **Terrain** — village/world/terrain.gd menggunakan dua TileMapLayer dan v2/roads.tres. trail menerima daftar pasangan koordinat tile, radius dan pilihan paving. Lapisan batu di atas tanah. Meadow di z -6, jalan -5/-4, tanah kebun -3, lantai -2, bayangan -1, aktor dan properti 0, peneduh 3. Semua posisi objek selain koordinat LOTS dan trail berupa piksel.
- **Karakter** — Player.tscn bergerak dalam mode floating dengan collision radius 7 di kaki. Kecepatan 121 dan 205 px/detik. walk.png memakai arah V2 dari selatan menuju tenggara searah urutan frame V2. Dua baris idle dan empat baris langkah berasal dari pose V2 yang diolah ulang. Sprite dan bayangan memakai indeks frame sama. Sesuaikan batas Camera2D dan dinding luar bersama saat ukuran peta berubah.
- **Bangunan** — tambahkan House.tscn di Depth, lalu panggil build sekali. Origin di ambang. Pilih guild, inn, shop, smith atau home. Gunakan furniture untuk properti berkolisi. Interior berada pada map yang sama. Jangan menggandakan collider properti yang sudah tergambar pada interior V2. Pintu 32 px, atap memudar selama kira-kira 0,14 detik. Tambahkan jenis baru lewat match di house.gd, lalu uji koridor tengah dan garis pandang.
- **Interaksi** — tambahkan Interactive.tscn lalu panggil setup dengan kunci tekstur, label, respons dan ukuran collision. Implementasikan prompt dan use untuk perilaku khusus seperti Door. Chest siap saat masuk scene. Focus memilih objek grup usable dalam 48 px dengan raycast yang mengabaikan pemain dan collider target. Callback use mengembalikan teks. Pertahankan grup player dan nama node yang dirujuk oleh skrip. NPC saat ini diam dan hanya memiliki satu respons.
- **Lingkungan** — VillageArt menyelesaikan kunci flora/, buildings/ dan ground/ ke v2, legacy/ ke assets/environment, lainnya ke village/art. Semua properti memakai jangkar kaki. Tree.tscn diinisialisasi lewat plant setelah ditambahkan ke Depth. VisibleOnScreenNotifier2D mengaktifkan pemeriksaan transparansi pohon dalam layar. Shader wind.tres digunakan bersama untuk gerak 1–2 px. Bayangan proyeksi berarah tetap dan lampu PointLight2D lokal. Belum ada siklus waktu atau streaming sektor.
- **Kontrol perubahan** — simpan sumber baru di village. Jangan ubah arsip aset V1/V2 untuk membuat variasi. Sertakan .uid dan .png.import saat memindahkan resource. Abaikan cache .godot. Jangan jalankan builder TileSet V2 kecuali memang memperbarui atlas. Periksa diff dan gambar di bawah docs/m3 sebelum menggabungkan perubahan.

## Pengujian

Jalankan dari akar repositori dengan Godot 4.8 di PATH. Uji render memerlukan display. Folder docs diabaikan oleh importer melalui docs/.gdignore. Jalankan skrip render dari checkout yang menyertakan docs/m3.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/village.gd
godot --audio-driver Dummy --fixed-fps 60 --script tests/village_render.gd
godot --headless --fixed-fps 60 --script tests/move.gd
python tests/validate_assets.py
```

Tes pertama untuk desa memakai 138 pemeriksaan termasuk AStarGrid2D sementara beresolusi 8 px dengan probe lingkaran sesuai kaki. Ini menguji keterhubungan lokasi, bukan simulasi perjalanan penuh. Uji interaksi menempatkan pemain dekat target lalu mengirim E. Uji render menempatkan pemain di titik pengambilan, memasuki guild lewat E dan input arah, merekam gerakan di depan bengkel, membandingkan piksel karakter di belakang dan depan sumur, serta mengukur lag dan pemusatan kamera. Enam PNG akan ditimpa. Dua perintah terakhir memeriksa arsip V2 dan V1. Python memerlukan Pillow.

Daftar lengkap perubahan ada di [M3_FILES.txt](M3_FILES.txt).
