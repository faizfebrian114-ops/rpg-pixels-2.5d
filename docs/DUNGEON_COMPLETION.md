# Crypt of the Fallen King · Penyelesaian 7.1

[F5 dan rute](DUNGEON.md) · [AI dan batas animasi](BOSS_AI.md) · [Rekaman](royal/expedition.mp4)

## Checkpoint dan retry

Aktifkan Sanctuary dengan E sebelum membuka pintu mahkota. Saat intro dimulai, pintu arena menutup dan posisi di save menunjuk Sanctuary. Menyimpan manual saat arena terkunci juga memulihkan sesi di Sanctuary, dengan HP dan stamina saat disimpan serta boss baru. Jika pemain gugur di arena, klik Retry atau tekan R. Pemain pulih di Sanctuary. Raja kembali duduk dengan 1.200 HP, summon hilang dan pintu terbuka. Tas, gear dan emas dipertahankan. Ramuan yang telah dipakai tetap terpakai. Di luar arena respawn lama tetap otomatis.

## Kemenangan

Pada HP nol, hitbox raja dinonaktifkan dan summon memudar tanpa loot. Setelah animasi kematian 1,8 detik, pintu terbuka, musik kemenangan diputar, pesan DUNGEON COMPLETED muncul, portal menyala, dan peti di kiri dapat digunakan. Pemain tetap di arena.

| ID | Hadiah | Efek |
|---|---|---|
| fallen_blade | Fallen King's Blade · Legendary | +30 serang |
| royal_shield | Royal Guardian Shield · Epic | +6 pertahanan dan biaya blok turun 12 |
| fallen_crown | Crown of the Fallen · Epic | +25 HP maksimum |
| undead_heart | Undead King's Heart · Epic | +20 stamina maksimum, slot kalung |

Peti juga berisi 350 emas. Sediakan empat slot kosong. Bag.grant menguji seluruh transaksi pada salinan tas sebelum memberikan hadiah. Jika gagal, seluruh isi termasuk emas tetap di peti. Klaim tidak diulang saat kembali, bahkan jika barang kemudian dibuang. Pedang dan perisai memakai titik genggaman M4 dengan tekstur held khusus. Mahkota dan jantung memberi statistik dan ikon tas.

## Perjalanan pulang dan save

Portal di kanan hanya merespons E setelah kemenangan. Pemain boleh mengabaikannya atau keluar lewat Entrance. Sebelum perjalanan, stream memilih Rowan, menyiapkan sektor dan memeriksa titik (1456, 1518) dengan bentuk kaki pemain. Jika terhalang, pemain tetap di dungeon. Perjalanan sukses mengembalikan kamera, tas, statistik dan simulasi luar.

Slot lokal dan .bak mengikuti [save system](SAVE_SYSTEM.md). Format 2 tetap membaca M7 tanpa crypt.id. M6 versi 1 dimigrasikan saat dibaca. Penanda boolean yang tidak hadir dianggap belum tercapai.

- crypt.id bernilai fallen_king. crypt.flags memuat gerbang, key, elite, sanctuary dan ID peti serta musuh yang sudah kalah.
- king.throne, completed dan portal disetel bersamaan setelah kematian. Ketiganya harus konsisten saat dibaca. claimed hanya sah setelah selesai. Isi yang belum diambil berasal dari konstanta PRIZE selama completed ada tetapi claimed belum ada.
- Autosave menggunakan slot yang sama dengan Simpan di tas. Pemicu meliputi Sanctuary, awal intro, kemenangan, klaim dan perjalanan portal. Jika penyimpanan gagal, pesan muncul dan progres masih di memori. Gunakan Simpan sebelum menutup game. Di luar pemicu tersebut progres setelah save terakhir bisa hilang saat keluar. Tidak ada autosave berkala.
