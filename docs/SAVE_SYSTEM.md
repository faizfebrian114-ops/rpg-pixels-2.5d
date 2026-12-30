# Simpanan lokal Rowan

Tekan I dalam OpenWorld. **Simpan** menulis satu slot manual. **Lanjut** membaca slot terakhir dengan pemulihan otomatis. **Muat** juga menawarkan Cadangan untuk kembali satu penyimpanan. **Baru** meminta konfirmasi dan memulai sesi awal tanpa menghapus berkas. Simpan secara manual untuk menggantinya. Saat membuka proyek lagi, tekan I lalu Lanjut. Dungeon 7.1 menulis slot yang sama saat memakai Sanctuary, memicu intro, mengalahkan raja, membuka peti kerajaan dan menggunakan portal. Di luar momen tersebut gunakan Simpan. Lihat [aturan pemulihan](DUNGEON_COMPLETION.md).

## Format dasar versi 1 dan ekstensi versi 2

inventory/save.gd menyimpan user://rowan.sav, berkas sementara .tmp dan cadangan .bak. Pada Windows, buka folder data pengguna lewat menu Project di Godot. Lokasi default adalah %APPDATA%/Godot/app_userdata/rpg_pixels. Salin .sav beserta .bak jika berpindah komputer.

- Data memakai var_to_bytes dan bytes_to_var tanpa deserialisasi objek. Awalan 32 byte adalah checksum SHA-256 untuk mendeteksi kerusakan. Berkas dibatasi 16 MiB. Ini penyimpanan lokal tanpa proteksi manipulasi.
- Sebelum rotasi, baca ulang dan validasi berkas sementara. Hanya simpanan lama yang valid yang dapat menggantikan cadangan. Bila keduanya rusak atau versi tidak dikenal, tampilkan pesan dan pertahankan sesi berjalan.
- Snapshot memuat posisi, HP, stamina, jeda regenerasi, kelelahan, pengaturan getaran dan debug, emas, 30 slot, ID gear, posisi pintu dan peti terbuka, kantong di tanah, pengunci drop, posisi sarang, posisi dan HP monster serta waktu respawn tersisa. Kematian yang sudah menghasilkan loot langsung dicatat sebagai waktu tunggu.
- Load memvalidasi data, membangun ulang scene dan menyiapkan sektor di dekat pemain sebelum melanjutkan permainan. Perjalanan normal tetap memakai streaming M5.1. Waktu di luar game tidak mengurangi respawn. Proyektil, animasi, combo, state AI sesaat dan aggro tidak disimpan. Monster aktif kembali dengan posisi dan HP tersimpan. Pemain kembali ke state gerak.
- ID item, koordinat objek dan urutan sarang merupakan bagian format. Untuk perubahan tata dunia, ID atau jenis data, tambahkan migrasi sebelum validasi dan naikkan VERSION. Jangan menyimpan Node, Resource runtime atau referensi ke instance. Pengujian memakai nama berkas terpisah.
