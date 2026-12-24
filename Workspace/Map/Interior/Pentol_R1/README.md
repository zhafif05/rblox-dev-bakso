# Membentuk pentol R1

[Blender](Membentuk_Pentol_R1.blend) · [Pratinjau MP4](Membentuk_Pentol_R1.mp4) · [GIF](Pentol_R1.gif)

Satu siklus berdurasi 8,4 detik. Scene Blender berisi 252 frame pada 30 fps. Pratinjau MP4 memakai 20 fps. Dua pentol sudah ada di nampan saat adegan dimulai. Koki membentuk pentol ketiga dari satu takaran adonan.

| Frame | Gerakan |
|---|---|
| 1–32 | [Lengan kanan mengambil satu takaran](Pentol_030.png). |
| 33–67 | [Adonan berpindah ke lengan kiri](Pentol_052.png). Isi mangkuk berkurang. |
| 68–159 | Kedua lengan bergerak melingkar empat kali. [Gumpalan](Pentol_094.png) perlahan [menjadi bulat](Pentol_148.png). |
| 160–213 | [Pentol disangga lengan kiri](Pentol_174.png) dan [dibawa ke nampan](Pentol_206.png). |
| 214–252 | Pentol mendarat pada frame 218. [Tiga pentol di nampan](Pentol_225.png). Koki kembali ke posisi awal. |

Kamera `Utama` mengikuti adonan. Kamera `Alternatif` memperlihatkan meja dari posisi tetap. Objek `03 | Satu takaran` mengendalikan gerakan pentol. Shape key `Gumpalan` pada adonan dan urat mengubah permukaannya selama putaran.

Meja diambil dari `Station_Shaping` pada Interior R2 dan mangkuk dari Penggiling R2. Keduanya tersimpan dalam berkas Blender.

## Roblox Studio · Team Create versi 85

Place `76108371278371`. [GLB Pentol R1](Pentol_R1.glb) · aset Model `103458611167234` · tekstur `114864181796361`. Empat MeshPart di `ReplicatedStorage.Warung.Pentol_R1`: `Nampan`, `Gumpal`, `Padat`, dan `Bulat`. Salinan Studio sudah disesuaikan ke skala 0,28 m per stud, diputar 180° pada sumbu Y, diberi warna dan di-anchor. Saat interaksi, `ShapeView` menyembunyikan dekorasi lama dan menampilkan mangkuk serta nampan sesuai jumlah yang sudah dibentuk.

1. Bawa hasil gilingan ke depan meja adonan dan tahan **E**. Pilih **Ambil adonan**.
2. Buat empat putaran di lingkaran dengan mouse atau sentuhan. Alternatifnya, tekan **Putar 1×** setiap kali lengan siap.
3. Pilih **Taruh di nampan**. Ulangi sampai 8 pentol untuk satu bungkus atau 16 untuk dua bungkus. Pilih **Bawa ke panci**.

`WarungShape` mengirim tindakan operator. Server `ShapeStation` mengatur urutan dan jumlah putaran. `WarungBowl` menggerakkan lengan R15 memakai IK sesuai fase, tanpa mengubah animasi global. Setiap gerakan mengikuti durasi Blender dan berhenti saat menunggu pilihan pemain. `CookingService:complete` mengubah adonan menjadi `Mentah` setelah semua pentol ditaruh.

Saat dibatalkan, hitungan pentol yang sudah ditaruh tersimpan pada adonan. Jika pemain keluar, batch dapat dilanjutkan di freezer selama server yang sama masih aktif. Progres pentol yang masih di tangan diulang dari pengambilan adonan.

Revisi tersimpan di Team Create dan belum dipublikasikan sebagai revisi game. Play dan tes otomatis tidak dijalankan. Tangkapan layar Edit hanya menampilkan bidang putih, sehingga tampilan di Studio belum terkonfirmasi.
