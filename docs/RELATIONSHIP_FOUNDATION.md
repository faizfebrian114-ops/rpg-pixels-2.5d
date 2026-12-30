# Data pertemuan

`dialogue/bonds.gd` menyimpan satu record untuk tiap ID permanen, saat ini heroine_elysia, heroine_scarlett dan heroine_selene. Pada jawaban pertama, meet mencatat indeks jawaban, mengubah Stranger menjadi Acquaintance, menambah trust satu dan affection 1–3 sesuai pilihan. Menutup sebelum menjawab belum menyelesaikan perkenalan. Pengulangan tidak memberi poin kedua. Pilihan pertama Elysia dapat memulihkan hingga 20 HP satu kali.

| Field | Makna |
|---|---|
| met, stage | Status perkenalan. Friend, Close Friend, Love Interest dan Lover dicadangkan. |
| affection, trust, jealousy | Bilangan bulat 0–100 per tokoh. Jealousy belum aktif. |
| read, events | ID baris terbaca, penanda peristiwa dan first_choice. Teks riwayat sesi tidak disimpan. |
| personal, romance, acceptance, outfits | Kamus untuk cerita pribadi, percintaan, penerimaan dan kostum. Hanya default terbuka. |

`inventory/save.gd` menyalin records ke relationships dalam versi 2. Save v1 tanpa relationships diterima. Untuk save tanpa relationships, pemain di dalam empat bangunan yang diubah dipindahkan ke depan pintu agar tidak tersangkut. Restore mengisi ID yang hilang dari katalog tanpa menghapus ID lain. Jangan mendaur ulang ID lama. Pertahankan ID baris untuk skip dan beri ID baru ketika makna peristiwa berubah. Jika menambah field wajib, migrasikan sebelum validasi dan uji data rusak maupun cadangan.

Simpan manual lewat I → Simpan setelah keluar dialog. Perubahan percakapan berada di memori sampai save. Autosave saat kembali dari dungeon tetap berlaku. Cadangkan file sebelum beralih ke versi game lama. Versi lama mungkin menolak format baru.
