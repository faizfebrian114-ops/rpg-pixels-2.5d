# Penyelesaian Crypt of the Fallen King

**Status 7.1 tahap D**. [Review portal dan takhta](m71/README.md). Dalam CryptReview.tscn, tombol 5 lalu E hanya menguji kondisi visual. Di OpenWorld M7 pemain masih keluar melalui Entrance. Tidak ada perubahan skema save atau hadiah.

## Rencana setelah persetujuan

- Tahap E menghubungkan ulang set dengan peta dunia dan jalur keluar fisik. Tahap F menghubungkan pengenalan, kontrol arena, tiga fase dan kematian boss. Uji ulang checkpoint aman dan retry dengan keadaan pemain yang sebenarnya.
- Tahap G memisahkan status kemenangan dan pengambilan hadiah. Setelah kemenangan, buka jalan keluar, aktifkan peti dan portal. Bila tas penuh, sisakan hadiah yang belum diterima. Interaksi berulang tidak boleh menggandakan hadiah.
- Portal menunggu input E yang disengaja. Siapkan chunk Rowan, validasi posisi bebas hambatan dan pulihkan kamera. Bila tujuan belum aman, pertahankan pemain di dungeon.
- Tahap H menguji penyimpanan dan pemuatan sebelum pertarungan, selama pertarungan, setelah menang, sebelum dan sesudah membuka peti serta setelah perjalanan pulang. Uji juga save lama dan keluarnya pemain melalui Entrance.

Semua perilaku di atas masih memerlukan implementasi dan pengujian. Rekaman kontinu Rowan hingga kemenangan dan perjalanan pulang baru dapat dibuat sesudah integrasi.
