# BAKSO GANCOOK AN · Lingkungan pukul 02:00

**Studio versi 39:** lingkungan versi 37 sudah digabung dengan [interior R2 dan pintu depan otomatis](../Interior/README.md#integrasi-dengan-map-malam--versi-39). Catatan versi 37 di bawah menjelaskan tahap impor awal.

[Buka map Blender](BAKSO_GANCOOKAN_1_5x_R2_Map_Malam.blend) · [Denah](01_Denah.jpg) · [Depan](02_Depan.jpg) · [Servis](03_Servis.jpg) · [Sekitar](04_Sekitar.jpg)

![Tampak dari jalan pada malam hari](Map_02.00.jpg)

## Meninjau map

File ini memuat salinan `BAKSO_GANCOOKAN_1_5x_R2_Interior.blend` dengan tambahan `Workspace > Map > Environment | 02.00`. Bangunan dan perabot asli tetap dalam koleksinya. Gunakan scene `Gancookan | Architecture` di Blender 5.3. Tekan `F12` untuk melihat cahaya malam, kabut jarak jauh, dan pantulan. Tampilan solid dipakai untuk penyuntingan.

Kamera berada di `Studio | Presentation Only > Tapak | Night review`. Pilih kamera `Site | …` dan tekan `Ctrl + Numpad 0`. `Warung`, `Back`, `Overview`, dan `Layout` memberi pandangan menyeluruh. Sepuluh kamera lainnya menguji pandangan dari tinggi mata sekitar 1,56 m. `Layout` merupakan kamera ortografis; lembar denah menggunakan eksposur lebih tinggi dan tanpa efek kabut.

| Koleksi | Fungsi |
|---|---|
| `ZoneA_Front` | Trotoar, bollard, tanaman rendah di bak yang sudah ada, dan ramp ke anak tangga depan. |
| `ZoneB_Parking` | Lima petak mobil, masing-masing 2,85 × 5,43 m, dengan pembatas roda. Kanopi motor dan lima petak motor di kiri. Ruang manuver sekitar 6,4 m sebelum saluran tepi jalan. |
| `ZoneC_DeliveryDropzone` | Lajur servis di kanan, halaman, pagar belakang, rak pemeriksaan, pelindung dok, marka kuning `ZONA C / DROPZONE / 02:00`. Kanopi dan dok tetap di `Building`, palet dan troli di `Interior`. |
| `ZoneD_GarbageArea` | Dua bak beroda, pagar kawat dengan bukaan menghadap halaman, kantong sampah, kardus pipih dan genangan. |
| `ZoneE_Surroundings` | Batas properti, petak sawah, pematang, saluran irigasi, saung, kelapa, pisang, lahan kosong di timur dan gudang tua dengan pintu gulung tertutup di barat. Latar di balik pagar berada di luar jalur bermain. |
| `RoadAndDrainage` | Jalan 300 m dengan dua lajur, bahu, marka, tutup drainase, patok dan pagar saluran. Jalan berlanjut secara visual sesudah barikade di ±69,7 m dari sumbu warung. |
| `Lighting` | Tiang, kabel, rumah lampu dan sumber cahaya Blender. |
| `NavigationMarkers` | Penyeberangan, panah servis dan papan petunjuk. |

## Skala dan pemeriksaan

- Satuan meter; 0,28 m per stud. Sumbu +Y menuju halaman belakang. Jalan pada Z −0,31 m, lantai warung Z 0. Tidak ada penyesuaian posisi gedung.
- 20 rute diperiksa pada frame 32 dengan langkah maksimal 5 cm, 13.900 sampel, radius 48 cm dan ruang kepala hingga 1,99 m. Tidak ditemukan halangan pada sampel. Perubahan tinggi permukaan terbesar antarsampel 15,2 cm.
- Pemeriksaan vertikal pada kisi 10 cm, 248.315 sampel di luar gedung dan area tertutup, tidak menemukan lubang. Enam objek daun dan perlengkapan pintu depan/servis diperiksa terhadap tambahan lingkungan pada frame 1–68. Tidak ada irisan terdeteksi.
- Perbandingan 399 objek bangunan dan 163 mesh interior pada frame 1, 32, dan 68 mencocokkan geometri dasar, transformasi dunia, induk, nama material dan indeks material per muka dengan file interior R2.
- 2.018 objek mesh lingkungan menggunakan 376 data mesh unik. `Anchored` dan `CollisionIntent` adalah metadata: 453 `Box` dengan `BoxCenter`/`BoxSize` lokal, satu `Wedge` untuk ramp, dan 1.564 `Detail`. Batas `Boundary` memakai tinggi 3,25 m untuk membatasi lompatan di sepanjang pagar atau palang. `TwoSidedLeaves` menandai vegetasi berdaun tipis.

## Roblox Studio · versi 37

Lingkungan disimpan di `Workspace.Map.Environment` pada place `76108371278371` melalui Team Create. Versi ini belum dipublikasikan ke pemain. Sesi awal melaporkan versi 24 dengan `Building_1_5x` dan sepuluh set meja `DiningPreview_1_5x`. Keduanya dipertahankan. **Interior lengkap `Map.Interior` yang [tercatat di versi 28](../Interior/README.md#ekspor-ke-roblox-studio) tidak ada di sesi tersebut dan tidak ikut disalin ke versi 37.**

| GLB sumber | ID aset Model |
|---|---|
| [Site](BAKSO_GANCOOKAN_1_5x_R2_Map_Site.glb) | `119436310673787` |
| [Fields](BAKSO_GANCOOKAN_1_5x_R2_Map_Fields.glb) | `97530036627122` |
| [Scrub](BAKSO_GANCOOKAN_1_5x_R2_Map_Scrub.glb) | `83558769763478` |
| [Trees](BAKSO_GANCOOKAN_1_5x_R2_Map_Trees.glb) | `71953209676833` |
| [Skyline](BAKSO_GANCOOKAN_1_5x_R2_Map_Skyline.glb) | `112877176258474` |

Enam percobaan unggah menghasilkan lima aset yang disetujui. Unggahan pertama Scrub gagal. Material memakai warna polos; tidak ditemukan ID tekstur gambar. Untuk menggunakan hasil yang sudah disusun, ambil `Environment` dari place versi 37. Memasukkan ulang aset mentah akan membawa kembali penanda `FIT_` dan mesh `COL_`. Skala, orientasi, warna, pivot, collision dan lampu telah disesuaikan pada salinan di Studio. Pengaturan `Lighting`, `SpawnLocation` dan `Baseplate` berada di luar folder tersebut.

| Folder | Model | Mesh visual | Collider |
|---|---:|---:|---:|
| ZoneA_Front | 96 | 236 | 29 |
| ZoneB_Parking | 33 | 58 | 10 |
| ZoneC_DeliveryDropzone | 80 | 133 | 57 |
| ZoneD_GarbageArea | 21 | 50 | 12 |
| ZoneE_Surroundings | 1.394 | 4.938 | 125 |
| RoadAndDrainage | 349 | 556 | 212 |
| Lighting | 29 | 86 | 9 |
| NavigationMarkers | 16 | 28 | 0 |
| **Total** | **2.018** | **6.085** | **454** |

- Ukuran keseluruhan visual termasuk latar, dalam urutan X × Y × Z: sekitar 1.416,1 × 97,1 × 1.386,6 stud. Masing-masing GLB dicocokkan ke bangunan melalui 12 penanda. Skala 25/7 stud per meter, galat maksimum penanda di bawah 0,001 stud.
- Semua part lingkungan di-anchored. Ada 453 collider kotak dan satu bidang miring `COL_Threshold_Ramp`. Sambungan collider jalan diberi tambahan 0,005 stud di setiap sisi horizontal. Daun dan rumput ditampilkan dua sisi. Pencahayaan pukul 02:00 menggunakan 22 `PointLight`, termasuk lima sumber cahaya warung pada part transparan. Tidak ada script gameplay baru.
- `SpawnLocation` berada di bawah permukaan jalur pejalan kaki di parkir depan agar pemain muncul di sisi dalam pagar. `Baseplate` diturunkan 3 stud supaya tidak menutupi sawah. Transformasi awal keduanya tersimpan di atribut `PreEnvironmentR2CFrame`.
- Uji di Studio: 20 rute dengan 13.897 sampel berjarak maksimal 5 cm, radius 48 cm, ruang kepala hingga 1,99 m. Tidak ditemukan halangan atau celah pada rute; perubahan tinggi maksimum 15,2 cm. Pemeriksaan terpisah pada kisi 10 cm mencakup 246.967 titik di luar persegi pembatas bangunan.
- Playtest avatar melewati pintu depan, lajur servis, dropzone, dok, tempat sampah dan jalan kembali ke parkir. Lompatan uji tertahan di pagar timur dan barikade kedua ujung jalan. Performa perangkat seluler dan semua kemungkinan lompatan belum diuji.
