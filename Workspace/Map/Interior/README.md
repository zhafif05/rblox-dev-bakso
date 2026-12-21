# BAKSO: Shift Terakhir — Interior 1,5× R2

[Etalase R3 dan sistem stok](Etalase_R3/README.md) sudah terpasang di Studio versi 42. Catatan di bawah menjelaskan interior dasar R2.

[Buka file Blender](BAKSO_GANCOOKAN_1_5x_R2_Interior.blend) · [Denah](01_Denah.jpg) · [Pelayanan](02_Pelayanan.jpg) · [Dapur dan cuci](03_Produksi.jpg) · [Gudang dan pengiriman](04_Penerimaan.jpg)

![Ruang makan dilihat dari sisi jendela](Interior_R2.jpg)

## Meninjau di Blender

- Gunakan scene `Gancookan | Architecture`. Pilih kamera `Review | …` di `Studio | Presentation Only > Interior | Review`, tekan `Ctrl + Numpad 0`, lalu `F12` untuk melihat pencahayaan malam. Ada 16 sudut setinggi mata dan satu kamera denah.
- Pintu geser R2 tertutup pada frame 1 dan terbuka pada frame 32. Untuk melihat tata letak dari atas, gunakan scene `Gancookan | Open Plan`.
- Di bawah `Workspace > Map`, buka koleksi `Interior | Furnishings`. Objek induknya bernama `Interior`. Koleksi `Building > Interior` tetap berisi pelapis bangunan asli. `DiningPreview_1_5x` disembunyikan untuk mencegah duplikasi meja dan kursi.
- Pindahkan meja bersama barang di atasnya dengan memilih objek meja. Untuk mengubah bentuk satu salinan mesh yang dipakai bersama, klik angka jumlah pengguna di samping nama mesh terlebih dahulu.

## Isi

| Kelompok | Modul | Isi utama |
|---|---:|---|
| `CustomerFurniture` | 60 | 10 meja, 40 kursi, 10 set bumbu, tisu dan sendok |
| `CashierFurniture` | 18 | Kasir, printer, VOID, baki ambil, etalase, meja kerja, radio dan CCTV |
| `KitchenEquipment` | 19 | Penggiling, pembentukan, kompor dan panci, pengisap asap, rak dan meja saji |
| `CleaningEquipment` | 8 | Baki kotor, wastafel ganda, meja alat, rak bersih dan peniris |
| `StorageFurniture` | 14 | Rak bahan, freezer, kulkas, karantina, meja pemeriksaan dan meja kontrol |
| `DeliveryProps` | 12 | Zona bongkar, palet, paket, peti, surat jalan dan troli |
| `InteriorDecor` | 32 | Menu, poster, lampu gantung, kipas, tanaman, jam, OPEN, tempat sampah dan perlengkapan kontrol |

## Pemeriksaan lokal

Skala 0,28 m per stud. Lorong tengah 3,04 m. Jarak bebas antara meja pembentukan dan peralatan di sampingnya sekitar 1,36 m, ke counter 1,99 m. Jarak antara meja alat cuci dan wastafel 1,66 m.

Di Blender, 20 rute diperiksa setiap maksimum 5 cm dengan pintu terbuka. Empat susunan berisi empat ruang berdiri berdiameter 96 cm juga diuji pada frame 1 dan 32. Jalur pintu gudang, cuci, dan kontrol diperiksa sepanjang frame 8–32. Geometri, posisi, dan material yang terpasang pada 399 objek gedung dibandingkan dengan R2 pada frame 1, 32, dan 68.

`Anchored`, `CollisionIntent`, `BoxCenter` dan `BoxSize` adalah properti lokal untuk tahap integrasi. Ada 86 volume kotak untuk benda padat; 77 modul detail tidak memerlukan collision. Simulasi fisika avatar, antrean NPC dan performa perangkat belum diuji di Roblox. Harga menu, jam dan tampilan CCTV bersifat ilustratif.

## Ekspor ke Roblox Studio

- Berkas GLB: [BAKSO_GANCOOKAN_1_5x_R2_Interior_Furniture.glb](BAKSO_GANCOOKAN_1_5x_R2_Interior_Furniture.glb) (163 modul, 830 prim, 7.680.124 byte). Daftar modul dan palet untuk pembangunan ulang ada di [interior_plan.luau](interior_plan.luau).
- Diunggah sebagai aset Model baru **71436876350956** ("BAKSO GANCOOKAN - Interior 1.5x R2 Furniture"), lalu disusun di `Workspace.Map.Interior` pada place `76108371278371` (place version **28**).
- Hasil di Studio: 7 Folder kelompok, 163 Model, 830 `MeshPart` (`CanCollide=false`) dan 86 part collider tak terlihat (`Anchored=true`); total 916 part, semuanya anchored. Tidak ada script di dalam `Interior`.
- Skala hasil fit 3,57114 stud/m (target 25/7 ≈ 3,57143), rotasi selisih 0,007°, residu posisi maksimum 0,063 stud (modul `Package_Unverified`). Lantai interior berada di Y = 1,483–1,536, mengikuti lantai bangunan; dermaga belakang di Y = 1,493.
- Bounding box interior: X −97,27…−22,23, Y 1,48…13,73, Z −106,89…−17,10; seluruhnya di dalam `Building_1_5x` (X −100,14…−19,35, Y 0…21,80, Z −110,26…−10,13).
- `DiningPreview_1_5x` dipindahkan ke `ServerStorage` (tidak dihapus). `Building_1_5x` (661 part, script `SlidingDoors_1_5x_R2`) tidak diubah. File sumber R2 dan `.blend` interior tidak berubah saat ekspor.

## Integrasi dengan map malam · versi 39

Interior R2 dipasang kembali di `Workspace.Map.Interior` menggunakan aset `71436876350956` dan `interior_plan.luau`. Versi 39 memuat lingkungan malam, 163 model perabot, 830 mesh visual, dan 86 collider. Set meja pratinjau disimpan di `ServerStorage`. Ada 11 lampu tambahan di etalase, lampu gantung, dan pengisap asap. Intensitas tiga lampu depan di `Environment.Lighting.LightEmitters` dikurangi menjadi 48% dari nilai versi 37 untuk mengurangi silau di pintu.

Kedua daun kaca depan beserta gagang dan bingkainya berada dalam posisi tertutup saat Edit. [MainEntryAutomatic](../Building/Doors/MainEntryAutomatic.server.luau) adalah Script server di `Workspace.Map.Building_1_5x`. Atribut `OpenTravel` pada `Doors > Entry | Double sliding rail` menyimpan jarak geser tiap daun (4,879 stud). Tanda `OTOMATIS` ikut bergerak bersama kaca. Kontrol manual tiga pintu lain tetap ditangani `SlidingDoors_1_5x_R2`.

Playtest satu avatar: pintu membuka dari dua arah, tetap terbuka saat ambang ditempati, mulai menutup satu detik setelah area kosong, dan berbalik membuka saat avatar kembali. Lebar bukaan penuh sekitar 9,78 stud. Avatar berhasil mencapai kasir serta masuk melalui dok belakang di antara troli dan palet. Interaksi beberapa pemain secara bersamaan belum diuji.
