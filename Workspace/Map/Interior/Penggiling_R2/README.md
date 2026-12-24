# Penggiling daging R2

[Animasi Blender](Penggiling_Daging_R2.blend) · [GIF ringkas](Penggiling_R2.gif) · [Sumber pembuatan scene](build_grinder.py)

Revisi lokal setelah Team Create versi 80. Belum diekspor atau diterapkan ke Roblox Studio. GIF meringkas bagian persiapan dua bungkus. Berkas Blender memuat seluruh gerakan dalam 380 frame pada 24 fps.

| Frame | Gerakan |
|---|---|
| 1–93 | Buka plastik dan masukkan [irisan dari talenan](R2_036.png) satu per satu. |
| 94–195 | Pindahkan bungkus kedua, buka plastiknya, kemudian masukkan empat irisan lagi ke [corong](R2_190.png). |
| 196–216 | Pindahkan mangkuk produksi ke dudukan. |
| 217–231 | [Tekan tombol merah](R2_220.png) di dudukan kuning dan lepaskan. |
| 232–351 | [Lampu merah](R2_233.png) menyala. Irisan [berputar dan turun](R2_257.png), lalu [serat daging](R2_308.png) keluar dari 21 lubang. |
| 352–380 | Mesin berhenti. [Lampu hijau menyala dan mangkuk penuh](R2_365.png). |

## Aset dan skrip

Blender menggunakan mesin dan meja dari [Interior R2](../BAKSO_GANCOOKAN_1_5x_R2_Interior.blend) serta empat irisan, urat dan plastik dari [Daging R2](../Daging_R2/Daging_Sapi_Vakum_R2.blend). Setiap irisan dan uratnya mengikuti satu objek induk. Gerakan lengan kotak di Blender memperagakan posisi kontak. Di Roblox, `WarungBowl` menggunakan sendi avatar R15.

Skrip lokal memakai bentuk irisan yang dibuat oleh `GrinderView` selama aset kemasan di Studio masih menggabungkan keempat irisan. Setiap potong menggunakan objek yang sama dari talenan sampai masuk mesin. `GrinderStation` menyimpan urutan pilihan yang sudah disahkan server. `GrinderView` membedakan potongan dari bungkus pertama dan kedua berdasarkan urutan tersebut. `GrinderConfig` menyimpan posisi tombol dan kedua lampu. `WarungGrinder` menempatkan penanda pada permukaan tombol.

Lampu merah menyala selama `RUN`. Sesudah `CookingService:complete` berhasil, lampu hijau menyala selama `READY` dan `LIFT`. Kedua lampu padam setelah mangkuk diambil. [Alur manual dan kapasitas](../Etalase_R3/README.md#penggilingan-manual).
