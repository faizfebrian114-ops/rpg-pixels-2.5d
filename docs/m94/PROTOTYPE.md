# Rowan 9.4 · Pertemuan di alun-alun

Basis 84fde02, Godot 4.8. [Rekaman](lunch.mp4) · [Pendekatan](preview50.png) · [Elysia](preview104.png) · [Scarlett](preview165.png) · [Selene](preview228.png).

Di RowanV3, ketiga heroine sebelumnya hanya berjalan di tempat kerja. Warga lain mempunyai titik tetap dan tujuh respons gerak pendek ketika hujan. Jam dan cuaca sudah dipulihkan saat memuat save. Grid desa menyediakan jalur jalan antarbangunan. Merchant memakai metadata pada aktor dan menu terpisah.

Prototipe menguji satu adegan melalui tests/daily_preview.gd. Kamera dan posisi awal diatur sebelum rekaman. Dua heroine mengikuti rute di jalan ke arah Selene, kemudian ketiganya memakai gestur dan bergantian bicara. Percakapan di daily/lunch.json dan tampilannya di daily/remark.gd. Pemain tidak memulai percakapan. Tidak ada hadiah atau perubahan affection. Skenario dipicu skrip, belum dijadwalkan di F5.

## Usulan setelah tinjauan

- Gunakan ID stabil, tujuan berdasarkan registry lokasi, jadwal bersama berbasis data dengan variasi hari, kondisi dunia, cuaca dan prioritas acara. Clock menjadi satu-satunya acuan waktu.
- Pertahankan sprite dan portrait. Saat dekat, berjalan mengikuti jalur dan berhenti bila pemain menghalangi. Kurangi pembaruan di jarak menengah dan simulasikan tujuan di luar pandangan. Jangan memindahkan aktor langsung di layar.
- Pisahkan jam layanan dari lokasi pemilik. Tampilkan jam buka ketika tutup dan pertahankan jalan keluar untuk pemain di dalam. Toko umum dan pandai besi tetap menyediakan perdagangan di jam buka.
- Pertahankan percakapan sosial singkat di dunia, cukup satu per kelompok dengan jeda dan prioritas untuk interaksi pemain. Dialog visual novel tetap lewat E.
- Uji perubahan waktu, jadwal malam, hujan, antrean, pemulihan rute, save/load, interaksi, belanja, dan performa sebelum publikasi 9.4.

Uji Linux Godot 4.8 stable. Baseline weather.gd lulus 130 pemeriksaan. rowan_links.gd lulus 27 rute dengan collision dalam 44,66 ms total, dua jembatan serta layanan. Ini hasil dunia sebelum integrasi jadwal. Prototipe grafis 640 × 384 pada 24 fps menggunakan Movie Maker. Tiga giliran tampil, rekaman MP4 berhasil didekode. Posisi awal diperbaiki setelah balon Scarlett menutupi Selene pada uji pertama. VSync tidak didukung driver llvmpipe. Belum mengukur performa populasi terjadwal.

Untuk merekam ulang dari direktori proyek, gunakan Godot 4.8 dengan tampilan grafis. Perintah ini menulis ulang empat PNG di docs/m94.

```powershell
godot --fixed-fps 24 --write-movie "$env:TEMP/rowan_lunch.avi" --script tests/daily_preview.gd
```
