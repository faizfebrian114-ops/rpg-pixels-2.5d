# Rowan · Milestone 8.1

**Menunggu persetujuan visual pertama.** [Lineup](m8/lineup.png) · [Profil](HEROINE_PROFILES.md) · [Panduan visual](CHARACTER_ART_DIRECTION.md)

![Ketiga heroine dalam kostum utama](m8/lineup.png)

| Lembar referensi | Siluet utama | Isyarat ekspresi |
|---|---|---|
| [01 · Elysia](m8/elysia.png) | Lengan lonceng, rambut bergelombang, panel gaun panjang | Pipinya memerah, tetapi kedua tangan memegang ramuan dengan mantap |
| [02 · Scarlett](m8/scarlett.png) | Ekor kuda tinggi, satu pelindung bahu, jubah pendek dan sepatu zirah | Dagu terangkat, alis mengerut saat tersipu |
| [03 · Selene](m8/selene.png) | Topi bertepi lebar, pinggang ramping, ekor gaun bertingkat | Mata menyipit geli sebelum perhatiannya beralih ke relik |

Tinjau wajah, kostum utama, perbedaan siluet, dan kelayakan proporsi masing-masing. Perubahan pada lembar ini didahulukan sebelum masuk 8.2. Tidak ada perubahan pada permainan atau file save. Semua tokoh tetap warga Rowan dan protagonis tetap bertarung sendiri.

## Audit awal

- OpenWorld.tscn merupakan scene F5. Village memakai aset dunia V2. Acuan saat ini ada di village/art/walk.png dan combat/pose.gd. Viewport 640 × 384, grid 32 piksel dan tinggi dewasa sekitar 41 piksel. Interaksi Rowan memakai E. Bara dan Sari tetap merchant.
- Gerbang dungeon, penyelesaian, klaim dan portal berasal dari 53cb113. Saat merancang respons Selene kelak, bedakan kemenangan di crypt.flags, klaim peti dan kepemilikan undead_heart di tas atau slot kalung.
- Regresi Godot 4.8 stable Linux pada salinan bersih 53cb113 lulus sebelum fast-forward main dan tag checkpoint-m7.1. Pemeriksaan mencakup validate_assets, move, village, combat, fluidity, equipment, forest, seamless, inventory, economy, save, journey, market_movie, crypt, crypt_movie, king_controls, check71, royal, royal_paths, coronation dan restart tulis/baca. Render v2, fluid_render, combat_render, village_render, forest_render, world_render, menus, crypt_render dan king_render selesai tanpa error.
- coronation menjalankan rute penuh dengan input sintetis. Raja kalah, peti diklaim, portal terbuka, pemain kembali ke (1456, 1518) dan file autosave dibaca ulang dengan satu kantong tertinggal. Ini memeriksa versi 7.1. Karakter 8.1 hanya ada pada lembar desain.
