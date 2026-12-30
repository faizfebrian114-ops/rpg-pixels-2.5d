# Rowan • Tas dan perdagangan

Jalankan OpenWorld.tscn dengan Godot 4.8. Tekan **I** untuk menjeda permainan dan membuka tas. Klik satu slot untuk memilih, arahkan kursor untuk membaca rincian, lalu gunakan tombol aksi di kanan bawah. Klik kanan menjalankan aksi cepat. **Esc** membatalkan konfirmasi atau menutup menu. Menu memakai viewport 640 × 384 dengan skala bilangan bulat proyek.

- Seret ke slot lain untuk memindah, menukar atau mengisi tumpukan sejenis. Sisa barang tetap di sumber. Shift + klik atau Pisah memindahkan setengah tumpukan ke satu slot kosong. Urutkan menyusun berdasarkan ID.
- Buang meminta konfirmasi untuk satu unit. Berjalan menjauh setidaknya 29 piksel lalu kembali untuk memungutnya. Relik peti tidak bisa dibuang atau dijual. Tas penuh membuat kantong loot tetap tersedia, termasuk emas dalam paket yang sama. Peti emas tidak membutuhkan slot.
- **Q** memakai Health Potion ketika bergerak atau diam jika HP kurang. Pilih makanan, ramuan kecil dan ramuan stamina lewat tas. Pemulihan tidak melewati batas statistik.
- Dekati Bara di barat alun-alun (967, 1634) atau Sari di tenggara (1694, 1796), lalu tekan **E**. Kiri adalah stok toko, tengah isi tas. Klik kanan dan konfirmasi satu unit dengan Ya atau Enter. Keduanya membeli item yang memiliki nilai jual. Toko memiliki stok dan dana tak terbatas.
- **Simpan**, **Muat**, **Lanjut** dan **Baru** di tas dijelaskan di [SAVE_SYSTEM](SAVE_SYSTEM.md). Lihat [EQUIPMENT](EQUIPMENT.md) untuk bonus dan visual.

## Contoh perjalanan

Ikuti jalan ke timur menuju Rowan Outskirts. Slime memberi 2 emas dan satu Slime Gel. Kembali ke Bara, jual gel seharga 52 emas lalu beli Steel Sword dengan harga 52 emas. Pasang lewat tas bersama Leather Armor bawaan, kemudian berburu lagi. Harga gel sengaja tinggi untuk mempersingkat pengujian. Harga, hadiah dan perlengkapan awal belum diseimbangkan untuk kampanye.

[Rekaman](m6/gameplay.mp4) · [Toko](m6/merchant.png) · [Tas sebelum](m6/inventory.png) · [Sesudah](m6/equipment.png) · [Pengujian](M6_TESTS.md)

## Integrasi

- inventory/item.gd mendefinisikan Resource. Duplikasi .tres di inventory/items dengan ID unik, ikon transparan 28 × 28 dan harga integer. Semua definisi dibaca melalui ResourceLoader.list_directory. Tekstur dimuat saat diperlukan. Item baru yang memakai kategori dan efek yang ada tidak membutuhkan perubahan kode. Sertakan direktori item dan art saat ekspor menggunakan semua resource proyek.
- Pilihan rarity meliputi Common, Uncommon, Rare, Epic dan Legendary. Dua terakhir disediakan untuk konten mendatang. Gunakan limit 1 untuk equipment. Gunakan restore dengan hp atau sp untuk consumable. Isi vendor dengan Bara atau Sari agar muncul di toko, harga beli positif dan harga jual lebih kecil.
- inventory/bag.gd menjadi sumber data tunggal. grant menerima kamus ID ke kuantitas positif dan Gold. LOOT memetakan label lama dari enam spesies. Validasi kapasitas seluruh paket mendahului perubahan saldo dan pengiriman changed. Gunakan equip, unequip, move, split, buy dan sell untuk mutasi. Jangan mengubah cells saat UI terbuka. Dialog menyimpan ID dan memeriksa ulang pilihan.
- overworld/world.gd menyediakan ringkasan bag lama untuk skrip M5 dan menghubungkan changed ke pemain. inventory/menu.gd menggambar berdasarkan input dan sinyal. HUD lama tetap menangani jeda Esc di luar menu. Sistem hanya diaktifkan pada OpenWorld, sehingga scene arsip dapat diuji sendiri.
- Aset mencakup 25 ikon baru dari lembar pixel art orisinal yang dipotong, disesuaikan ke grid, ditajamkan dan diberi alpha biner. Lambang Rusa memakai kembali ikon tameng proyek. Tidak ada sistem crafting atau quest baru.
