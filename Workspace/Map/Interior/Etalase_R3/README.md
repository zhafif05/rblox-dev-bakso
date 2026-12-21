# Etalase R3 · Bakso Urat Komplit

[Blender](BAKSO_GANCOOKAN_1_5x_R3_Etalase.blend) · [Sisi pelanggan](R3_Depan.png) · [Sisi petugas](R3_Petugas.png) · [Pentol](R3_Urat.png) · [Gorengan dan tahu](R3_Mekar.png) · [Wadah kosong](R3_Kosong.png)

**Roblox Studio · Team Create versi 42** · place `76108371278371`. Belum dipublikasikan ke pemain. Acuannya [foto etalase](../../../../reverensi-bakso/images.jpg), [susunan bahan](../../../../reverensi-bakso/images%20%281%29.jpg), dan [foto menu](../../../../reverensi-bakso/image.png). Rangka kaca `DisplayCase_Bakso`, lampu, meja `Counter_Cashier`, kasir, dan baki pengambilan tetap memakai R2.

## Mencoba di Play

Etalase penuh di Edit memperlihatkan kapasitas visual. Setiap server baru memulai stok sesuai [DisplayStockConfig](../../../../ReplicatedStorage/Warung/DisplayStockConfig.luau). Stok pentol matang awal **0**. Stok tidak disimpan lintas sesi.

1. Dekati freezer di gudang, tahan **E** untuk mengambil daging. Ikuti penanda ke penggiling, meja adonan, lalu panci bakso. Interaksi pada tiap alat memulai proses dengan waktu server. Tetap di dekat alat sampai selesai. Jika menjauh, bahan tetap pada tahap terakhir.
2. Di belakang etalase, pilih **Isi Etalase**. Satu batch menghasilkan 8 pentol. Untuk bahan lain, ambil satu paket di stasiun masing-masing, lalu isi etalase. Jumlah cadangan turun ketika paket diambil dan muncul sebagai bawaan hingga disetor. Tidak ada isi ulang otomatis.
3. Cetak tiket di printer kasir. Siapa pun dapat mengambil tiket berikutnya di sisi petugas etalase. Stok satu resep lengkap harus tersedia sebelum pemain mengambil mangkuk. Server mencadangkan kebutuhan tiket secara bersamaan dan mengurangi isi baki saat tiap langkah dijalankan.
4. Tahan **E** per langkah: mangkuk → soun → kuah → 4 pentol urat → gorengan mekar → tahu bakso → daun bawang dan bawang goreng. Serahkan di `Tray_Pickup`. Tiket dicetak manual; tanpa NPC dan pembayaran.
5. Tahan **F** di belakang etalase untuk membatalkan dan mengembalikan bahan. Tiket yang batal kembali ke antrean. Jika pemain keluar saat membawa adonan atau pentol, pemain lain dapat mengambil alih batch di freezer lewat **Lanjutkan batch**. Tahap terakhir dipertahankan.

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

[GLB](BAKSO_GANCOOKAN_1_5x_R3_Etalase.glb) · [Manifest](r3_manifest.json) · aset Model `80077039243123`. Semua 503 MeshPart revisi berhasil dimuat, di-anchored, tanpa collision. Studio menggunakan warna material polos. Posisi diselaraskan relatif ke `DisplayCase_Bakso [Gunmetal]` pada skala 25/7 stud per meter. Gunakan versi 42 untuk mendapatkan susunan siap main beserta skripnya.

Di `Workspace.Map.Interior.CashierFurniture.Counter_Cashier`, `EtalaseStock` menampung grup bahan. Satu `Unit_NN` mewakili satu buah atau satu porsi. `Shelf_DisplayBowls` berisi 31 unit mangkuk. Isi dua wadah garnish turun bersama; kuah dipantau lewat angka. Baki pengambilan menyembunyikan dua mangkuk dekorasi lama selama Play. Kemasan, baki batch, kuah dan taburan di mangkuk menggunakan bentuk sederhana.

- [Konfigurasi resep](../../../../ReplicatedStorage/Warung/RecipeConfig.luau) dan [konfigurasi stok](../../../../ReplicatedStorage/Warung/DisplayStockConfig.luau) ada di `ReplicatedStorage.Warung`. Kapasitas bahan yang ditampilkan satu per satu dibatasi oleh jumlah unit 3D.
- [Kode server](../../../../ServerScriptService/Warung/) di `ServerScriptService.Warung`: inventaris, pengolahan batch, tiket, visual, validasi stasiun, dan modul `StationReferences`. Hanya server yang memproses interaksi dan mengubah stok. [WarungHUD](../../../../StarterPlayer/StarterPlayerScripts/WarungHUD.client.luau) menampilkan data dan petunjuk interaksi.
- Playtest satu avatar memakai perpindahan posisi antarstasiun untuk menguji prompt. Teruji: enam jenis isi ulang, batch 8, pembatalan, dua penyerahan (8 → 4 → 0), dan penolakan tiket berikutnya tanpa mengambil mangkuk. Jumlah benda terlihat sesuai angka server. [Tes logika empat pekerja](../../../../Tests/Warung.spec.luau) mencakup persaingan stok, pembatalan, kunci penggiling, dan penyerahan ganda. Belum diuji dengan empat klien nyata atau perangkat seluler.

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
