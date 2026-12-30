# Crypt of the Fallen King • Milestone 7.1

**F5** menjalankan dungeon terintegrasi. [CryptReview](m71/README.md) tetap tersedia sebagai studi F6. [Gerbang saat ini](royal/Ruins.png) · [Gerbang M7](m71/A_before_1.png)

Buka OpenWorld.tscn lewat F5. Dari Rowan ikuti jalan timur, lintasi jembatan utara, lalu ikuti petunjuk ke Ancient Ruins. Gerbang ada di ujung timur laut dekat tile (372, 30). Berdiri di sisi selatan dan tekan **E**. Tekan **M** untuk melihat peta. Untuk keluar, kembali ke pintu paling selatan Entrance dan tekan E.

[Peta](royal/map.png) · [Perjalanan kontinu dari Rowan](royal/expedition.mp4) · [Pola boss](BOSS_AI.md)

## Rute dan petunjuk

1. [Entrance](royal/Entrance.png) memiliki peti perbekalan di barat laut. Ambil ramuan, lalu ke utara. Pelat merah memberi peringatan selama 0,8 detik sebelum paku aktif 0,4 detik. Sisakan stamina untuk mengelak.
2. Di [Forgotten Hall](royal/Forgotten_Hall.png), pintu timur memerlukan kunci. Palang utara hanya dapat dibuka dari Sanctuary. Pergi ke barat.
3. [Royal Crypt](royal/Royal_Crypt.png) memiliki dua jalur menuju [Chapel of Keys](royal/Chapel_of_Keys.png). Cari peti dekat mosaik matahari. Kunci disimpan sebagai status dungeon. Ada retakan di selatan menuju [Vault of Ash](royal/Vault_of_Ash.png).
4. Kembali ke aula dan buka pintu besi timur. Kalahkan penjaga berzirah emas di [Guardian Chamber](royal/Guardian_Chamber.png). Jalur utara dan sisi timur bertemu di [Watch Gallery](royal/Watch_Gallery.png). Pintu sumpah hanya terbuka setelah penjaga gugur.
5. Di [Sanctuary](royal/Sanctuary.png), tekan E dekat mata air biru untuk memulihkan HP, stamina, dan menetapkan titik respawn. Buka pintasan di selatan. Simpan manual lewat I. Sanctuary juga menyimpan otomatis.
6. Gerbang utara membuka [Throne Room](royal/Throne_Room.png). Dekati takhta. Enter melewati intro. Setelah menang, periksa peti kiri lalu portal kanan. [Hadiah, retry dan penyimpanan](DUNGEON_COMPLETION.md).

## Integrasi dan katalog

- `overworld/atlas.gd`, `sector.gd` dan `dungeon/ruins.gd` memasang fasad, patung, tangga dan transisi tanah di sektor asli. Gerbang dapat dicapai dengan berjalan normal. Satu pemain, kamera, tas dan perlengkapan yang sama berpindah parent ketika E ditekan.
- `dungeon/crypt.gd` menyimpan sembilan ruang dan ID tetap. Denah dasar dan posisi peti lama dipertahankan agar save M7 tetap sesuai. Dua jalur menghubungkan makam dan kapel. Jalur samping menuju Vault of Ash dan Watch Gallery serta pintasan Sanctuary tetap tersedia.
- `dungeon/masonry.gd` menggambar batu, marmer, lumut dan puing per blok 16 × 16 petak. `architecture.gd` menata kaca, pilar, lambang, takhta dan pencahayaan. Dinding luar memakai tekstur gelap, tiang di depan pemain memudar. Segmen collision lurus digabung. Navigasi memakai sel 16 px dan diperbarui saat gerbang berubah.
- `interior.gd` mengelola 11 penjaga, delapan jebakan, lima gerbang, lima peti lama, peti akhir, portal dan pintu arena. Guardian berzirah emas menggunakan rig skeleton dengan skala, jangkauan, laju terjang, timing dan ketahanan berbeda. Peti upeti menunggu kematiannya.
- [Katalog aset visual](m71/README.md) · [Atlas M7](../dungeon/art/) · [Aset 7.1](../review71/art/) · [Ikon dan perlengkapan](../inventory/art/). Ambience, aktivasi dan kebangkitan berada di review71. Musik pertarungan dan kemenangan orisinal ada di dungeon/oath.ogg dan dungeon/dawn.ogg.
- [Bukti dan batas pengujian](royal/README.md). Gunakan profil uji karena interaksi Sanctuary menyimpan otomatis.
