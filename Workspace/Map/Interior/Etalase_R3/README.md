# Etalase R3 · Bakso Urat Komplit

[Blender](BAKSO_GANCOOKAN_1_5x_R3_Etalase.blend) · [Sisi pelanggan](R3_Depan.png) · [Sisi petugas](R3_Petugas.png) · [Pentol](R3_Urat.png) · [Gorengan dan tahu](R3_Mekar.png) · [Wadah kosong](R3_Kosong.png)

**Roblox Studio · Team Create versi 85** · place `76108371278371`. [Pembentukan pentol R1](../Pentol_R1/README.md) sudah tersimpan. Penggilingan di Studio masih mengikuti versi 80. Revisi place belum dipublikasikan dan belum diuji di Play. Acuannya [foto etalase](../../../../reverensi-bakso/images.jpg), [susunan bahan](../../../../reverensi-bakso/images%20%281%29.jpg), dan [foto menu](../../../../reverensi-bakso/image.png). Rangka kaca `DisplayCase_Bakso`, lampu, meja `Counter_Cashier`, kasir, dan baki pengambilan tetap memakai R2.

## Mencoba di Play

Etalase penuh di Edit memperlihatkan kapasitas visual. Setiap server baru memulai stok sesuai [DisplayStockConfig](../../../../ReplicatedStorage/Warung/DisplayStockConfig.luau). Stok pentol matang awal **0**. Stok tidak disimpan lintas sesi.

1. Dekati sisi depan freezer di gudang, tahan **E** dan pilih satu atau dua bungkus di rak. Bungkus pertama di tangan kiri, kedua di tangan kanan. Gunakan **Kembalikan 1** atau **Bawa & tutup**. Ikuti penanda ke [penggiling](#penggilingan-manual), meja adonan, lalu panci bakso. Dua bungkus diolah bersamaan dengan waktu dua kali lipat di tiap alat.
2. Di belakang etalase, pilih **Isi Etalase**. Satu bungkus menghasilkan 8 pentol, dua bungkus menghasilkan 16. Jika hanya 8 yang muat, sisanya tetap dibawa. Untuk bahan lain, ambil satu paket di stasiun masing-masing, lalu isi etalase.
3. Cetak tiket di printer kasir. Di sisi petugas etalase, tahan **E** sekali untuk mengambil mangkuk. Satu petugas memakai titik kerja ini. Mangkuk tetap di tangan kiri selama pengisian.
4. Klik atau ketuk baki di etalase untuk menjepit satu porsi. Klik mangkuk untuk memasukkannya atau **Kembalikan** untuk menaruhnya lagi di rak. Urutan bebas. Pilihan: pentol, mi/bihun (`Soun`), tahu, gorengan dan taburan. Angka empat pentol dan satu mi pada tiket menjadi panduan. **Selesai** aktif setelah ada isi dan menandai mangkuk `READY_FOR_BROTH`.
5. Ikuti penanda **Panci kuah**. Dari depan kompor, tahan **E** untuk **Siapkan kuah**. Ketuk tutup panci, pilih entong atau permukaan kuah, lalu ketuk mangkuk untuk menuang (`BROTH_ADDED`). Pilih **Tutup panci** untuk kembali berjalan. Setelah dituang, panci juga menutup sendiri jika dibiarkan selama 12 detik.
6. Ikuti penanda **Pengambilan** ke sisi petugas di samping kasir. Tahan **E** pada **Serahkan pesanan**. Baki mendekat, avatar meletakkan mangkuk, lalu baki bergeser ke sisi pelanggan. Di Studio, sistem pelanggan mengelola penyerahan lewat `KitchenBridge`.

Menutup panci sebelum menuang mempertahankan isi mangkuk dan melepas cadangan satu porsi kuah. Sebelum penyerahan, tahan **F** di belakang etalase untuk membatalkan seluruh tiket dan mengembalikan bahan. Tiket yang batal kembali ke antrean. Jika pemain keluar saat membawa adonan atau pentol, pemain lain dapat mengambil alih batch di freezer lewat **Lanjutkan batch**. Tahap terakhir dipertahankan.

| Isi | Awal | Kapasitas | Sekali isi | Sumber |
|---|---:|---:|---:|---|
| Pentol matang | 0 | 64 | 8 | Freezer → giling → bentuk → rebus |
| Gorengan mekar | 12 | 24 | 6 | Rak bahan |
| Tahu bakso | 8 | 16 | 4 | Kulkas |
| Soun | 6 | 9 | 3 | Rak kering |
| Kuah | 8 | 16 | 4 | Panci kuah |
| Garnish | 8 | 16 | 4 | Meja bumbu |
| Mangkuk | 16 | 31 | 5 | Rak bersih di ruang cuci |

## Integrasi

### Freezer daging

**Daging R2** · [Berkas Blender](../Daging_R2/Daging_Sapi_Vakum_R2.blend) · [GLB](../Daging_R2/Daging_Sapi_Vakum_R2.glb) · [Kemasan](../Daging_R2/Daging_R2.png) · [Pratinjau Kembalikan 1](../Daging_R2/Kembalikan_1.gif). Scene `01 | Daging sapi R2` memuat empat irisan dan kemasan. Scene `02 | Kembalikan 1` memperagakan gerak dengan tangan sederhana. `WarungBowl` mengatur gerakan avatar R15 di Studio.

Satu unggahan model `87228067367392` dengan tekstur `107580746247561`. Enam MeshPart tersimpan di `ReplicatedStorage.Warung.DagingSapi_R2`. Model sumber di Studio berukuran sekitar 1,31 × 0,23 × 1,03 stud (X, Y, Z). `MeatPacket` menyesuaikan lebarnya menjadi 1,25 stud untuk rak dan lengan. Salinan paket di place sudah diputar 180° pada sumbu Y, diperbesar dengan faktor 1/0,28, di-anchor, dan disesuaikan warna serta transparansinya. Pertahankan penyesuaian ini bila memperbarui paket dari Roblox.

[BlockArms](../../../../ServerScriptService/Warung/BlockArms.server.luau) menyembunyikan mesh `LeftHand` dan `RightHand` pemain saat karakter muncul atau penampilan dimuat ulang. Sendi R15 tetap terpasang. `WarungBowl` memakai titik pergelangan untuk mangkuk dan daging. Bahan baru yang dibawa lewat `DisplayVisuals:carry` otomatis memakai titik `CarryBottom` di bawah model. Paket pemasok, mangkuk kotor, dan kantong sampah memakai pose sesuai letak masing-masing.

Saat **Kembalikan 1** ditekan, server memilih bungkus terakhir dan mencadangkan petak asalnya. Jika petak itu sudah penuh atau tidak diketahui, server memilih petak dengan jumlah paling sedikit. Selama fase `RETURNING` (gerak 0,8 detik), bungkus masih tercatat di tangan. Setelah gerak selesai, server mengurangi bawaan satu bungkus dan menambah stok satu bungkus. Pilihan lain tersedia lagi setelah fase `OPEN`.

Stok awal permainan baru: **12 bungkus**. Selama permainan, kiriman `P01` menambah dua bungkus saat disetor lewat `Delivery.InventoryAdapter` dan `Warung.StockAccess`. Kiriman yang ditolak tidak menambah stok. Di Studio, `KitchenBridge.restock` melewati daging; `KitchenBridge.reset` tetap mengembalikan jumlah awal saat memulai permainan baru. Pengembalian daging mentah mengisi rak lagi. Hasil yang sudah diproses masuk ke antrean **Lanjutkan batch**.

[FreezerStation](../../../../ServerScriptService/Warung/FreezerStation.luau) mengatur akses satu pemain dan isi 12 petak berdasarkan `InventoryService.meat`. [WarungFreezer](../../../../StarterPlayer/StarterPlayerScripts/WarungFreezer.client.luau) menampilkan bagian dalam dan tutup berengsel selama interaksi. Setiap petak menampilkan hingga lima lapis dengan angka jumlah tumpukan. [MeatPacket](../../../../ReplicatedStorage/Warung/MeatPacket.luau) memakai [acuan kemasan](../../../../reverensi-bahan/images%20%282%29.jpg) dan dipakai juga oleh `WarungBowl` untuk pegangan tangan R15.

### Penggilingan manual

**[Penggiling R2 lokal](../Penggiling_R2/README.md)** · [Pratinjau animasi](../Penggiling_R2/Penggiling_R2.gif). Perubahan setelah Team Create versi 80 masih di Blender dan skrip lokal. Versi 80 di Studio masih menggunakan kontrol lama.

1. Bawa daging ke sisi tombol mesin lalu tahan **E**. Jika membawa dua bungkus, pilih **Sisihkan bungkus kedua**. Taruh bungkus pertama di talenan dan pilih **Buka plastik**.
2. Klik atau ketuk empat irisan satu per satu, dengan urutan bebas. Di layar kecil, tombol bernomor juga bisa dipakai. Ambil bungkus kedua bila ada, buka plastik dan masukkan semua isinya.
3. Pilih **Ambil mangkuk bersih**, lalu **Pasang di dudukan** di bawah lubang keluaran mesin. Mangkuk produksi terpisah dari stok mangkuk pelanggan.
4. Pada revisi lokal, tekan **tombol merah besar di dudukan kuning**. Lampu merah kecil menyala saat mesin bekerja. Satu bungkus mengisi setengah mangkuk dalam 2,5 detik; dua bungkus mengisi satu mangkuk dalam 5 detik. Saat lampu hijau menyala, pilih **Ambil hasil gilingan** dan bawa ke meja adonan.

[GrinderStation](../../../../ServerScriptService/Warung/GrinderStation.luau) mengatur satu operator, urutan tindakan, dan irisan yang sudah dimasukkan. Sebelum mesin menyala, **Batal** mempertahankan bawaan mentah. Saat penggilingan selesai, `CookingService` mengubah bahan yang sama menjadi `Adonan`. [GrinderView](../../../../ReplicatedStorage/Warung/GrinderView.luau) menampilkan plastik, potongan, aliran dan kamera. [GrindBowl](../../../../ReplicatedStorage/Warung/GrindBowl.luau) membuat isi mangkuk di dudukan dan di lengan avatar. [WarungGrinder](../../../../StarterPlayer/StarterPlayerScripts/WarungGrinder.client.luau) menampilkan kontrol hanya untuk operator.

### Etalase

[GLB](BAKSO_GANCOOKAN_1_5x_R3_Etalase.glb) · [Manifest](r3_manifest.json) · aset Model `80077039243123`. Semua 503 MeshPart revisi berhasil dimuat, di-anchored, tanpa collision. Studio menggunakan warna material polos. Posisi diselaraskan relatif ke `DisplayCase_Bakso [Gunmetal]` pada skala 25/7 stud per meter.

Di `Workspace.Map.Interior.CashierFurniture.Counter_Cashier`, `EtalaseStock` menampung grup bahan. Satu `Unit_NN` mewakili satu buah atau satu porsi. `Shelf_DisplayBowls` berisi 31 unit mangkuk. `ServingEdge` menyediakan posisi stok langsung dari rak. Server mencadangkan satu porsi saat dipilih, memotong stok saat dijepit dan mengembalikan stok jika dibatalkan. Setelah 120 detik tanpa pilihan, titik kerja dilepas dan bahan dikembalikan.

- [Konfigurasi resep](../../../../ReplicatedStorage/Warung/RecipeConfig.luau) dan [konfigurasi stok](../../../../ReplicatedStorage/Warung/DisplayStockConfig.luau) ada di `ReplicatedStorage.Warung`. Kapasitas bahan yang ditampilkan satu per satu dibatasi oleh jumlah unit 3D.
- [Kode server](../../../../ServerScriptService/Warung/) di `ServerScriptService.Warung`: inventaris, pengolahan batch, tiket, visual, validasi stasiun, dan modul `StationReferences`. Hanya server yang memproses interaksi dan mengubah stok. [WarungHUD](../../../../StarterPlayer/StarterPlayerScripts/WarungHUD.client.luau) menampilkan data dan petunjuk interaksi.
- [BowlConfig](../../../../ReplicatedStorage/Warung/BowlConfig.luau) mengatur durasi, posisi dan kapasitas setiap jenis bahan. [WarungBowl](../../../../StarterPlayer/StarterPlayerScripts/WarungBowl.client.luau) menghitung pose R15 dari `AnimationConstraint` dan membaca `TongState` dari server. [WarungServing](../../../../StarterPlayer/StarterPlayerScripts/WarungServing.client.luau) menempatkan tombol tepat di atas baki dan mengirim pilihan pemain. [ServingTongs](../../../../ReplicatedStorage/Warung/ServingTongs.luau) menggerakkan salinan `Capit_Saji_01` dan menyambungkan bahan ke `TongTips` sampai dilepas.
- [BrothStation](../../../../ServerScriptService/Warung/BrothStation.luau) mengunci panci untuk satu tiket, memvalidasi urutan tindakan dan mencatat satu porsi setelah penuangan. [ServingLadle](../../../../ReplicatedStorage/Warung/ServingLadle.luau) menggerakkan `Lid_Kuah` dan `Entong_Kuah`, menampilkan uap dan aliran, lalu menyambungkan permukaan kuah ke `PrepSocket` mangkuk. [BrothConfig](../../../../ReplicatedStorage/Warung/BrothConfig.luau) mengatur waktu dan posisi relatif terhadap `Pot_Kuah.Broth`.
- [PickupStation](../../../../ServerScriptService/Warung/PickupStation.luau) mengunci baki selama penyerahan dan menampilkan isi tiket melalui `Stock.PickupDish`. [OrderService](../../../../ServerScriptService/Warung/OrderService.luau) memerlukan tiket aktif milik pemain, satu mangkuk, setidaknya satu bahan dan satu porsi kuah. Jumlah pentol dan mi tetap mengikuti pilihan pemain. Setelah penyerahan, tiket berstatus `SERVED`, `Completed` bertambah satu, dan pemain kembali ke `EMPTY`. Stok yang sudah dipakai tidak dikembalikan atau dipotong ulang.

## Objek Blender

Di scene `Gancookan | Architecture`, pilih kamera `R3 | Depan` atau `R3 | Petugas` lalu render dengan `F12` untuk melihat isi di balik kaca. Isi terpisah dari wadah. Semua objek baru merupakan detail tanpa collider dan berinduk pada `Counter_Cashier`. Dua capit berada di sisi petugas.

| Bahan | Wadah atau lokasi | Objek isi | `StockKey` |
|---|---|---|---|
| Pentol urat matang | `Tray_Urat` | `Isi_Urat_01`–`08` | `Urat` |
| Gorengan mekar | `Tray_Pangsit` | `Isi_GorenganMekar_01`–`04` | `GorenganMekar` |
| Tahu bakso | `Tray_Tahu` | `Isi_TahuBakso_01`–`04` | `Tahu` |
| Soun | `Tray_Mi` | `Isi_Soun_01`–`03` | `Soun` |
| Daun bawang dan bawang goreng | `Wadah_DaunBawang`, `Wadah_BawangGoreng` | `Isi_DaunBawang`, `Isi_BawangGoreng` | `Garnish` |
| Mangkuk bersih | Kaca bawah, kiri dari sisi pelanggan | `Shelf_DisplayBowls` | `Mangkuk` |

`PreviewOnly` menandai isi pratinjau penuh. `FillLayer` menyatakan urutan tampil mulai dari 1. Delapan kelompok pentol masing-masing berisi delapan buah untuk memperlihatkan susunan penuh. Saat sistem stok diterapkan, pentol mulai dari **nol**. Angka inventaris, ukuran batch dan porsi harus berasal dari konfigurasi server. Kedua wadah garnish memakai satu kunci resep. Kuah tetap di panci dapur.

Enam baki bahan lama (termasuk `Tray_Halus` dan `Tray_Sawi`) beserta `Shelf_DisplayBowls` R2 disimpan di `ServerStorage.EtalaseR2_Backup`. Palet dan posisi di `interior_plan.luau` masih untuk R2.

## Pemeriksaan Blender

- Hasil perbandingan dengan R2 pada frame 1: 607 mesh di luar tujuh objek revisi mempertahankan geometri, transformasi, dan penugasan material.
- Ada 36 objek revisi, termasuk 22 kelompok isi yang dapat disembunyikan. Semua isi berada di dalam batas rak. Saat isi disembunyikan, baki, capit, label, dan wadah bumbu tetap ada. Pentol yang terlihat jauh di belakang baki kosong berada di meja pembentukan R2.
- Total 78.012 segitiga untuk 36 objek. [Eksportir R3](export_r3.py) memisahkan unit dan material untuk Studio pada salinan sementara, tanpa mengubah sumber Blender. Tekstur prosedural Blender tidak otomatis terbawa ke GLB.

## Objek yang sudah tersedia di Studio

[StationReferences.luau](StationReferences.luau) memetakan objek ke jalur relatif terhadap `Workspace.Map.Interior`. [Lihat posisi etalase di samping kasir](R3_Kasir.png).

Jalur yang sudah diperiksa di mode Edit:

| Fungsi | Jalur |
|---|---|
| Etalase dan baki | `CashierFurniture.Counter_Cashier.DisplayCase_Bakso` dan model pendamping di `Counter_Cashier` |
| Kasir, printer, pengambilan | `CashierFurniture.Counter_Cashier` → `Register_Cashier`, `Printer_Order`, `Tray_Pickup` |
| Cadangan | `StorageFurniture` → `Storage_Freezer`, `Fridge_Storage`, `Rack_Ingredients`, `Rack_Pantry` |
| Giling | `KitchenEquipment.Bench_Grinder.Station_Grinder` |
| Bentuk | `KitchenEquipment.Station_Shaping.Set_Shaping` |
| Rebus | `KitchenEquipment.Station_Boiling.Pot_Bakso` |
| Kuah | `KitchenEquipment.Stove_Broth.Pot_Kuah` |
| Perakitan | `KitchenEquipment.Station_Assembly.Set_Garnish` |

Sebelum integrasi R3, kasir dan printer hanya berupa model. `ServerScriptService`, `ReplicatedStorage`, dan `StarterGui` kosong. Dua skrip bangunan mengatur pintu. Layanan tiket, stok, dan proses masak ditambahkan pada R3.
