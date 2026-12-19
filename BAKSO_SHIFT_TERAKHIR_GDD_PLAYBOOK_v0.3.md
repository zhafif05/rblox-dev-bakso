# GAME DESIGN DOCUMENT & DEVELOPMENT PLAYBOOK
## BAKSO: SHIFT TERAKHIR — GDD v0.3

> **Master design reference — 2026-12-19.** Versi ini melanjutkan dokumen yang oleh pemilik proyek dinamai **GDD v0.2** (isi sebelumnya berjudul v0.5). Keputusan pada pembahasan Q1–Q10 menjadi basis **v0.3**. Nama game masih *working title*.

| Metadata | Nilai |
|---|---|
| Project | BAKSO: SHIFT TERAKHIR |
| Genre | Co-op restaurant simulation + rule-based psychological horror |
| Platform | Roblox; PC sebagai target MVP |
| Camera | **First-person [LOCKED]**; tidak perlu third-person switching pada MVP |
| Players | **1–4 [LOCKED]**, rekomendasi 2 |
| Campaign | **7 hari dalam 1 sesi**, Day 1–7, 00:00–06:00 per hari |
| Durasi | **15–18 menit nyata/hari [LOCKED target; TEST pacing]** = 105–126 menit/7 hari tanpa retry |
| Rules | **9 rules berlaku setiap hari [LOCKED]**; event tidak harus semua muncul setiap hari |
| Death | **Instant death per pelanggaran [LOCKED]**; restart Day 1 gratis, atau Paid Continue |
| Paid Continue | **20 Robux/sekali respawn [LOCKED harga desain]**; product pricing harus dikonfigurasi di Roblox |
| Save policy | **No campaign save/checkpoint/rejoin [LOCKED]**; hanya ledger pembelian wajib persisten |
| Doc version | **v0.3** |
| Updated | 2026-12-19 |

**Legend:** `[LOCKED]` keputusan disepakati; `[PROPOSED]` rancangan yang direkomendasikan; `[TEST]` angka/perilaku perlu uji; `[TBD]` keputusan belum final; `[CUT]` bukan scope sekarang.

### Perubahan utama v0.2 → v0.3

1. Perspektif first-person dikunci.
2. Pacing 15–18 menit/shift: sedikit NPC dan tugas lebih ringan di awal, restock 02:00, ancaman meningkat setelah 03:00; ritme naik-turun alami.
3. Safe respawn di **ruang staf**; seluruh party mati masuk layar keputusan akhir run; receipt terlambat tidak memulihkan run lama atau menggandakan credit.
4. Inventory, mangkuk, dan uang operasional **shared team resources**; barang yang sedang dipegang punya `holderPlayerId`.
5. Kapasitas NPC aktif berdasarkan jumlah pemain: solo **1–2**, duo **2–4**, trio **4–6 [PROPOSED interpolasi]**, empat pemain **6–9**.
6. **R09 DIGANTI:** dari `Unclaimed Order/Struk Kosong` menjadi **The Overflow / Sampah Menumpuk**. Setiap NPC datang menambah sampah; ketika penuh muncul entitas, terdapat **60 detik waktu nyata** untuk membuang; gagal = instant death. Kebijakan siapa yang mati pada kegagalan bersama ditetapkan sebagai rekomendasi eksplisit di bawah.
7. Variasi NPC baru **D5–D7**: normal secara langsung/pesanan, wujud anomali hanya terlihat melalui CCTV. Ini variasi encounter, bukan rule kesepuluh dan bukan pengecualian R08.
8. R01: **tidak boleh eye contact sepanjang proses menyiapkan pesanan** untuk NPC tanpa pantulan; kontak mata diizinkan **setelah pesanan siap untuk diserahkan**.
9. R03: grinder dimatikan dalam **maksimal 5 detik setelah cue lengkap**. R04: mangkuk tidak boleh disentuh hingga cue uap berakhir.
10. Restock biasa terlambat = penalti operasional. Jika keterlambatan membuat **pesanan khusus anomali yang valid** melewati deadline, pelanggaran fatal ditangani **R08**, dengan syarat order dapat diselesaikan secara fair.
11. `partyRun` in-memory; keluar/disconnect menghanguskan progres individu; anggota tersisa lanjut. 9 rules tetap aktif D1–D7; encounter coverage dan intensitas berubah menurut hari.
12. Paid Continue ditetapkan **20 Robux**. Alur all-dead dan late-purchase dirapikan tanpa countdown pembayaran paksa.

---

## 1. High Concept & Player Fantasy

**Elevator pitch:** Satu sampai empat pegawai menjaga warung bakso dari tengah malam hingga pukul enam pagi. Mereka menggiling daging, membentuk dan merebus bakso, melayani manusia maupun hantu tanpa diskriminasi, mengangkut pasokan pukul 02:00, mencuci mangkuk, dan membuang sampah. Sembilan peraturan tidak memberi ampun atas pelanggaran. Bertahan selama tujuh malam untuk menyelesaikan kisah asal-usul bahan dan pekerja yang hilang.

**Design pillars:**
1. **Work-first horror:** ancaman muncul melalui rutinitas bekerja, bukan jumpscare terus-menerus.
2. **Nine consistent rules:** sembilan aturan selalu berlaku; semua kematian akibat aturan mesti dapat ditelusuri ke pelanggaran yang objektif.
3. **Meaningful co-op:** satu orang bisa menang dengan sulit; dua orang ideal; tiga–empat menambah kepadatan kerja dan koordinasi.
4. **Indonesian identity:** warung bakso, etalase, ruang kasir, mesin produksi, gudang, pemasok, dan suasana malam lokal.
5. **Unforgiving but readable:** tidak ada toleransi **setelah pelanggaran tervalidasi**, tetapi petunjuk dan peluang memilih tindakan aman harus tersedia **sebelum** pelanggaran.

**Non-goals MVP:** combat, open world, hunger/stamina rumit, generative NPC AI, voice imitation otomatis dari pemain, konten cerita tujuh hari lengkap, seluruh aset final Blender sebelum layout diuji.

## 2. Target Audience, Camera & Experience

- **[LOCKED]** 1–4 pemain, target pengalaman dua orang; solo harus tetap secara sistemik mungkin diselesaikan.
- **[LOCKED]** First-person sebagai kamera gameplay utama. Cocok untuk memeriksa kaca etalase, CCTV, mangkuk, mesin, dan petunjuk kecil.
- **[PROPOSED]** PC keyboard/mouse + `ProximityPrompt` untuk MVP; evaluasi mobile/gamepad setelah interaksi dan performa stabil.
- **[PROPOSED]** Kamera tidak terkunci ke cutscene lama saat rule memiliki deadline; pemain tidak boleh mati akibat input yang ditahan animasi.
- **[TBD]** Target batas usia, intensitas visual gore, accessibility preferences. Horor bahan misterius memakai implikasi audiovisual; hindari tampilan gore eksplisit berlebihan.
- **[REQUIRED]** Petunjuk fatal tidak bergantung *hanya* pada suara atau *hanya* warna. Sediakan kombinasi audiovisual/subtitle.

## 3. Gameplay Loops & Prioritas Tugas

**Micro loop:** NPC datang → periksa wujud/pesanan/kaca (dan CCTV bila relevan) → terima pesanan valid → ambil stok → siapkan → serahkan → pembayaran/kepergian → bersihkan meja/mangkuk. **Kedatangan NPC sekaligus menambah beban sampah R09**.

**Mid loop per shift:** persiapan stok → pelayanan & produksi → restock 02:00 → ancaman dan gangguan kerja meningkat terutama sesudah 03:00 → check closing (R07).

**Meta loop:** Day 1 → ... → Day 7 selama **server session yang sama** → ending ditentukan bukti dan pilihan run. Tidak ada save/load/checkpoint lintas sesi.

**Prioritas operasional [LOCKED design intent]:** tidak melanggar R01–R09 > deadline khusus yang sudah aktif (R03, R08 special order, R09, dsb.) > pelayanan normal/restock non-kritis > cleaning rutin. **R09 adalah cleaning yang meningkat menjadi kewajiban fatal setelah threshold**, bukan sekadar kosmetik.

**Scheduler safety constraint:** tidak boleh mengaktifkan deadline fatal yang mustahil dipenuhi secara simultan untuk jumlah pemain saat ini. Seluruh state/target harus dapat dicapai tanpa menyeberang pintu berbahaya atau menjalankan animasi tak dapat dibatalkan.

## 4. Shift, Pacing, Win/Lose, Session & Monetization

### 4.1 Durasi dan kurva intensitas

- **[LOCKED]** Jam game 00:00–06:00, setara **15–18 menit nyata** per shift sebagai target desain; 7 hari = **105–126 menit**, belum termasuk intermission/retry.
- **[LOCKED]** Restock dimulai pukul 02:00 waktu game.
- **[LOCKED]** Awal malam lebih tenang; sesudah 03:00 jumlah ancaman meningkat. Intensitas dapat turun singkat agar pemain punya ruang bernapas.

| Waktu game | Arah pacing | Gameplay dominan |
|---|---|---|
| 00:00–01:00 | Low | Persiapan, pelanggan biasa, anomali ringan/terpisah |
| 01:00–02:00 | Low → Medium | Produksi, cleaning, pelanggan berbeda, mulai cue rules |
| 02:00–03:00 | Medium / event terjadwal | Restock, verifikasi manifest, pelayanan terkontrol |
| 03:00–04:30 | Medium → High | Encounter lebih kompleks; tekanan kerja meningkat |
| 04:30–05:30 | Gelombang High + jeda | Kombinasi aturan dengan safe path, tanpa spam fatal |
| 05:30–06:00 | Climax | Penutupan; R07 False Morning; transisi ke day/ending |

*Pacing di atas usulan urutan, bukan jumlah encounter final. Saat dua event fatal aktif, scheduler harus membuktikan bahwa keduanya bisa ditangani.*

### 4.2 Win/Lose

- **Win shift:** waktu sesungguhnya mencapai akhir shift; radio mengumumkan selesai **dan** tanda `OPEN` padam; setidaknya satu pemain aktif hidup, lalu lanjut Day berikutnya di sesi yang sama.
- **Pelanggaran rule:** server mengonfirmasi kondisi pelanggaran R01–R09 → **instant death** terhadap subjek pelanggaran; tidak ada HP, revive gratis, atau pembatalan kematian.
- **Pekerjaan rutin terlambat:** gagal masak pesanan manusia biasa, keterlambatan restock umum, meja kotor yang belum melampaui R09 → penalti operasional, **bukan** mati otomatis.
- **Pelanggaran kolektif R09 [PROPOSED untuk dikunci]:** satu tempat sampah bersama dibiarkan penuh selama 60 detik setelah trigger; **semua anggota party yang masih hidup di run tersebut langsung mati**. Ini sengaja dirancang sebagai *team-wide failure* karena kewajibannya kolektif. Alternatif yang lebih ringan (hanya penanggung jawab yang mati) dapat diuji bila playtesting menunjukkan terlalu menghukum. Aturan ini harus diumumkan eksplisit di rulebook.

### 4.3 No-save session & co-op party

- **[LOCKED]** Tidak ada `Save Campaign`, checkpoint hari, resume, atau rejoin Day N. Keluar, crash, disconnect, atau pindah server menghapus hak progres pemain itu; ia mulai Day 1 gratis pada run berikutnya.
- Satu `partyRun` in-memory menyimpan `sessionRunId`, `currentDay`, `ruleStates`, `activeOrders`, `inventory`, `revenue`, `evidence`, dan daftar anggota.
- Status individu: `ALIVE`, `DEAD`, `LEFT` (opsional `SPECTATING` sebagai substatus dead).
- Jika Player A keluar saat tim di Day 4, A memulai Day 1 ketika masuk lagi; pemain B–D tetap bisa melanjutkan Day 4. Anggota baru tidak boleh masuk ke run berjalan sebagai bypass.
- Jika seluruh peserta keluar, `partyRun` ditutup dan state gameplay dihancurkan. Jangan simpan progress gameplay lintas server.
- **[TEST]** Day intermission pendek tetap berlangsung di server yang sama; pemain keluar pada jeda tersebut juga kehilangan progres.

### 4.4 Paid Continue 20 Robux [LOCKED harga desain]

**Flow individu:** `Rule Violation → Instant Death → Spectator → [Continue 20 Robux OR New Run Day 1 Free OR Stay Spectator] → ProcessReceipt validated → Safe Respawn (staff room)`.

- **[LOCKED]** Harga **20 Robux per penggunaan**. Implementasi transaksi berulang = Roblox **Developer Product**, bukan Game Pass.
- **[LOCKED]** Paid Continue hanya dapat menghidupkan pemain di run yang **masih aktif dalam sesi yang sama**. Respawn tidak mengembalikan waktu/day sebelumnya, tidak menghapus histori kematian, dan tidak memberikan immunity.
- **[LOCKED]** Tidak ada save campaign, tetapi data grant/`PurchaseId` harus disimpan tahan-gagal untuk menghindari double grant atau hilangnya pembelian.
- **[PROPOSED]** Jika satu anggota mati dan masih ada anggota hidup, dunia tetap bergerak; anggota mati dapat spectate atau membeli continue.
- **[PROPOSED rekomendasi all-dead]** Saat **semua anggota mati**, jadikan `partyRun.state=ALL_DEAD_PENDING_DECISION`, **pause** time, NPC, timers, dan order. Tampilkan `Continue (20 Robux)`, `New Run Day 1 (Free)`, `Leave`. **Tidak ada countdown pembayaran paksa.** Run masih dapat dilanjutkan selama setidaknya satu anggota yang mati tetap berada di sesi aktif dan membeli continue secara sah; jika semua meninggalkan game, tutup run. Pemain yang ingin restart tanpa pembelian dapat kembali ke lobby untuk membentuk run baru, tanpa memaksa keputusan rekan lain.
- **[PROPOSED]** Safe respawn di **staff room** yang tidak mengandung event fatal aktif; berikan waktu animasi masuk yang tidak memakan deadline fatal. Setelah respawn, rule berlaku normal kembali.
- **[LOCKED policy intent]** Jika receipt terkonfirmasi setelah run pembeli berakhir, **jangan** resume Day lama. Catat satu `UnusedContinueCredit` yang dapat dikonsumsi satu kali pada kematian di run baru. Pastikan grant idempotent berdasarkan `PurchaseId`; beli/cancel tidak pernah menjadi death-prevention.
- **[REQUIRED]** Server menangani `MarketplaceService.ProcessReceipt`; *jangan* menganggap UI purchase finished sebagai bukti pembayaran. Produk sebaiknya hanya menawarkan hak continue saat pemain sudah mati, bukan memancing pembelian melalui kematian tak adil.
- **[REQUIRED sebelum live]** Konfigurasi harga Developer Product di Creator Hub sebagai 20 Robux dan verifikasi harga yang ditampilkan. Bila menerapkan pricing optimization yang mengubah harga, revisi keputusan harga/UX agar tidak menampilkan angka palsu.

**Catatan bisnis:** pembayaran respawn via Robux adalah monetisasi Roblox, bukan Google AdSense. Monetisasi lain (misalnya iklan Roblox yang memenuhi syarat) adalah pekerjaan terpisah, bukan syarat menyelesaikan MVP.

### 4.5 Rule coverage selama 7 hari

- **[LOCKED]** Semua **sembilan aturan aktif** dan berlaku dari Day 1 sampai Day 7. Day 1 bukan zona kebal mati.
- **[LOCKED]** Tidak harus ada sembilan encounter per malam. Day 1 dapat *menguji* sekitar **3–5 rule [PROPOSED]**, Day 7 bisa lebih banyak dengan kombinasi lebih sulit. Ketika rule apa pun terpicu, konsekuensinya sama.
- **[LOCKED]** Variasi NPC yang hanya mengungkap wujud asli melalui CCTV tersedia **mulai Day 5 sampai Day 7**; ini varian encounter baru, **bukan unlock rule baru**.

| Day | Kompleksitas encounter [DESIGN INTENT] | Narasi / petunjuk |
|---|---|---|
| D1 | 3–5 rules mendapat encounter nyata, cue jelas, NPC sedikit | Rulebook / orientasi kerja, tidak ada imun kematian |
| D2 | Lebih banyak kombinasi order/restock, interupsi ringan | Manifest pengiriman |
| D3 | Gangguan grinder / pintu / cleaning lebih intens | Catatan pegawai lama |
| D4 | Kompleksitas transaksi dan pengiriman meningkat | Bukti gudang / struk |
| D5 | Varian **CCTV-only true-form** mulai hadir | Kamera merekam yang tidak terlihat langsung |
| D6 | Kombinasi kerja simultan, CCTV + tugas tim | Dokumen manajer |
| D7 | Encounter terpadat, pemeriksaan CCTV penting, final event/secret flags | Kebenaran pemasok/ending |

## 5. Cooking & Production System

| Tahap | Input | Interaksi | Output | Risiko |
|---|---|---|---|---|
| Grind | Daging/ingredient yang valid dan siap diproses | Masukkan bahan, nyalakan/stop mesin | Adonan | R03 grinder 3 ketukan saat **kosong** |
| Shape | Adonan | Minigame singkat / timing | Butir bakso per batch | Kualitas/ukuran nonfatal |
| Boil | Bakso mentah + kuah | Rebus dan angkat | Bakso matang ready-to-serve | Overcook nonfatal |
| Serve | Bakso matang, mangkuk bersih, bahan tambahan | Susun pesanan valid | Order fulfilled | R01/R05/R08 bergantung konteks |

- **[TEST]** Contoh satu batch menghasilkan **8 butir / 4 porsi standar**, bukan menggiling setiap mangkuk. Porsi sebenarnya `[TBD/TEST]`.
- Bahan bertag `Normal`, `Special`, `Unknown`, `Forbidden`, ditambah status operasional `PENDING_INSPECTION`, `ACCEPTED`, `QUARANTINED`, `REJECTED`, `CONSUMED`.
- **[LOCKED]** Semua stok dan uang operasional adalah **shared team resources**, tetapi barang yang sedang dipegang dicatat sebagai `holderPlayerId` agar tidak bisa dipegang dua pemain sekaligus.
- **[REQUIRED]** Material `Unknown` yang tercatat pada manifest boleh masuk karantina, **belum** dapat diproses sampai identitas disahkan server.

## 6. Cleaning, Dishwashing & Waste Management (R09)

### 6.1 Routine cleaning

- **[LOCKED]** Setelah pelanggan selesai, meja perlu dibersihkan dan mangkuk dicuci.
- **[LOCKED]** Mangkuk bersih merupakan **shared team inventory**; barang yang dipegang adalah milik holder sementara.
- **[PROPOSED]** Cuci 3–4 mangkuk per interaksi batch agar aktivitas tidak repetitif.
- **R04 exception:** mangkuk yang mengeluarkan uap anomali tidak boleh disentuh, dipindah, atau dicuci hingga event selesai.

### 6.2 R09 — The Overflow / Sampah Menumpuk [LOCKED intent]

**Konsep:** setiap kali NPC pelanggan masuk/tercatat sebagai arrival valid, tempat sampah area penjualan otomatis mendapatkan tambahan isi. Sampah wajib dibuang secara berkala. Ini tugas operasional yang berubah menjadi **ancaman fatal ketika penumpukan mencapai batas maksimum**.

**State machine yang direkomendasikan:**

```text
BIN_NORMAL
    -- valid NPC arrival increments fill --> BIN_NORMAL
    -- fill reaches capacity --> BIN_OVERFLOW (anomaly appears; start real-time 60 s)
BIN_OVERFLOW
    -- trash bag carried to approved dumpster / disposal committed --> BIN_NORMAL (timer cancelled; fill reset)
    -- 60 s expires before valid disposal --> R09_VIOLATION -> InstantDeath(all living party members)
```

**Detail:**
- **[LOCKED]** Setiap kedatangan NPC menambah sampah secara otomatis. `NPC arrival` harus idempotent (satu NPC dihitung sekali; respawn/repath tidak mengisi sampah dua kali).
- **[LOCKED]** Pada **penuh/overflow**, anomali mengerikan muncul dan **timer 1 menit (60 detik waktu nyata)** dimulai. Jika tidak berhasil membuang sampah sebelum berakhir, terjadi pelanggaran R09 dengan kematian instan.
- **[PROPOSED]** Aksi aman: ambil kantong sampah pada bin, bawa ke tempat pembuangan terdaftar melalui pintu akses aman, letakkan, lalu `disposalConfirmed=true` di server; hanya mengklik tombol `Clean` tanpa pengantaran tidak cukup.
- **[PROPOSED]** `Overflow` adalah satu event sampai selesai: arrival baru tidak me-reset deadline dan anomali tidak menggandakan timer.
- **[PROPOSED]** Team-wide consequence: semua anggota yang masih hidup langsung mati jika 60 s habis (sesuai kewajiban kebersihan bersama). Kunci final setelah playtest jika dianggap terlalu berat.
- **[REQUIRED]** UI dan audio memperlihatkan penumpukan, entitas muncul, dan waktu tersisa **sebelum** violation. Ini bukan warning setelah pelanggaran; countdown adalah bagian eksplisit dari R09.
- **[TEST]** Jumlah arrival per kapasitas bin dan skala per party size. Dengan maksimal 9 NPC aktif pada 4 pemain, kapasitas/timing harus diuji agar pembuangan realistis dan tidak menjadi spam.
- **[REQUIRED]** Area disposal jangan sama dengan pintu servis R06 yang tidak boleh dibuka. Karakter yang membawa sampah harus bisa menyelesaikan tugas selama event lain aktif.

## 7. Restock 02:00 & Pesanan Khusus

### 7.1 Delivery protocol (R02)

**Trigger:** pada **02:00 waktu game**, pemasok meninggalkan bahan di belakang warung. Pemain memeriksa manifest, menyortir paket sah/tidak sah, dan memindahkan barang ke ruang penyimpanan.

- Paket terdaftar dapat diproses sesuai klasifikasi; `Unknown` yang **terdaftar** dikarantina.
- Paket **tidak terdaftar** wajib ditolak/dipisahkan. Memasukkannya ke stok menyebabkan **instant death R02**.
- **[LOCKED]** Terlambat membawa stok biasa hanya menurunkan performa/pendapatan; belum otomatis menjadi pelanggaran R02.
- **[REQUIRED]** Server membedakan `shipmentId`, `manifestEntryId`, dan `validationStatus`. Dua pemain tidak boleh menggandakan paket yang sama.

### 7.2 Special order deadline sebagai perluasan R08

**[LOCKED design intent dari Q8]** Jika ada **pesanan khusus yang valid dari pelanggan anomali**, layanan itu menjadi kewajiban waktu. Kegagalan menyajikan sebelum deadline **melanggar R08** dan berakibat instant death bagi pemain yang ditetapkan sebagai pelaksana order tersebut. Keterlambatan restock yang membuat pemain gagal menyiapkan bahan khusus bisa menjadi penyebab kegagalan itu.

**Kontrak fairness [REQUIRED]:**
1. Status `SPECIAL_ORDER` ditandai melalui order ticket, dialog, dan indikator waktu **sebelum** pemain menerima kewajiban fatal.
2. Resep/bahan valid yang diperlukan harus telah tersedia atau dapat diperoleh melalui jalur aman **dalam rentang deadline**. Jangan spawn special order tak mungkin diselesaikan ketika pasokan belum tersedia secara sistemik.
3. Server memilih `assignedPlayerId` atau menerapkan mekanisme *claim order* supaya jelas **siapa** yang bertanggung jawab. **[PROPOSED]** Bila tidak ada claim, tanggung jawab berada pada kasir penerima order; jangan membunuh semua pemain karena order yang tidak pernah diterima siapa pun.
4. `deadlineExceeded && specialOrderValid && notServed && assignedPlayerId != nil` = **R08 violation**. Untuk pesanan biasa, terlambat hanya menurunkan pendapatan.
5. Tidak boleh ada kontradiksi antara R05 (larangan sambal level 7) dan special order: permintaan level 7 **bukan** special order valid dan wajib ditolak sesuai R05.

**Interpretasi penting:** R08 tetap berlandaskan *setiap pelanggan wajib dilayani secara setara tanpa diskriminasi*. *Special order* mendapat deadline objektif karena jenis layanan yang sah, **bukan karena wujud pelanggan berbeda**. Seluruh pelanggan dengan tipe layanan khusus yang sama diproses dengan aturan sama.

## 8. Rulebook — Nine Rules Permanen (D1–D7)

**[LOCKED]** Kesembilan rules selalu berlaku sejak D1 sampai D7. Pelanggaran terkonfirmasi server = instant death. Tidak ada pengecualian difficulty atau warning setelah pelanggaran.

| ID | Observable trigger | Tindakan aman | Violation → hasil |
|---|---|---|---|
| **R01 — Reflection** | NPC tidak memantul di etalase; order mulai dipersiapkan | Tetap layani; **jangan kontak mata selama status `PREPARING`**, tetapi boleh kontak mata **sesudah `READY` untuk menyerahkan** | Eye contact terkonfirmasi saat `PREPARING` → instant death pelaku |
| **R02 — Manifest** | Paket tak tercatat saat pengiriman 02:00 | Pisahkan paket ekstra; yang `Unknown` tercatat dikarantina | Memasukkan paket tak tercatat ke stok → instant death pelaku |
| **R03 — Grinder** | Mesin kosong mengetuk **3 kali** dan indikator abnormal lengkap | **Matikan mesin maksimal 5 detik setelah cue lengkap**; jangan buka tutup selama event | Mesin masih aktif setelah deadline atau tutup dibuka saat event → instant death pelaku |
| **R04 — Steam Bowl** | Mangkuk pada meja yang sudah ditinggalkan pelanggan mengeluarkan uap abnormal | Jangan sentuh/ambil/pindahkan/cuci hingga **uap/event selesai** | Interaksi terlarang saat masih beruap → instant death pelaku |
| **R05 — Level Seven** | Siapa pun meminta sambal level 7 di luar menu 0–6 | Tolak **item level 7**, tawarkan level legal tanpa menolak orangnya | Menyetujui/menyajikan level 7 → instant death pelaku |
| **R06 — Kitchen Door** | Suara mengaku pegawai dari balik pintu servis terkunci | Jangan buka; abaikan suara, gunakan jalur dapur utama | Membuka pintu saat event → instant death pelaku |
| **R07 — False Morning** | Jam menunjukkan 06:00 lebih awal atau penutupan belum tervalidasi | Keluar **hanya** setelah radio penutup **dan** sign `OPEN` padam | Mencoba meninggalkan warung sebelum dua konfirmasi → instant death pelaku |
| **R08 — Equal Treatment & Special Orders** | Semua pelanggan wajib diperlakukan setara; beberapa pesanan **valid** ditandai `SPECIAL_ORDER` + deadline | Jangan menolak/mengusir berdasarkan wujud; layani menu valid; **special order valid harus tepat waktu** | Diskriminasi berdasarkan penampilan **atau** melampaui deadline special order yang diterima → instant death pelaku/assigned player |
| **R09 — The Overflow** | Setiap arrival mengisi bin; saat **penuh**, anomali muncul dan timer **60s waktu nyata** berjalan | Bawa sampah ke disposal resmi sebelum timer habis | Deadline berakhir sebelum pembuangan sah → **instant death semua anggota hidup [PROPOSED team-wide scope]** |

### Rulebook in-game (redaksi untuk pemain)

1. **Pantulan:** Bila pelanggan tidak memiliki pantulan di kaca etalase, tetap layani pesanan. **Jangan menatap matanya selama makanan disiapkan.** Setelah pesanan siap, kamu boleh menatapnya saat menyerahkan.
2. **Manifest:** Pada pukul 02:00, cocokkan semua kiriman dengan surat jalan. **Jangan memasukkan paket tak terdaftar ke stok.**
3. **Penggiling:** Jika mesin **kosong** mengetuk tiga kali, **matikan dalam lima detik** setelah ketukan terakhir. Jangan membuka mesin sebelum normal.
4. **Mangkuk:** Jangan menyentuh mangkuk yang masih mengeluarkan uap abnormal setelah pemiliknya pergi. Tunggu sampai uap berhenti.
5. **Level Tujuh:** Tidak ada sambal level tujuh. **Jangan menyetujui atau menyajikannya kepada siapa pun.**
6. **Pintu Servis:** Jangan membuka pintu servis ketika terdengar suara pegawai dari baliknya. Tidak ada pegawai yang bertugas di sana.
7. **Pagi Palsu:** Jangan keluar hanya karena jam menunjukkan enam. Tunggu **radio pengumuman selesai** dan tanda **`OPEN` padam**.
8. **Semua Pelanggan Sama:** Siapa pun bentuknya, **jangan membeda-bedakan atau menolak pelanggan karena penampilan**. Pesanan khusus yang valid dan memiliki batas waktu **wajib selesai sebelum tenggatnya**.
9. **Sampah:** Setiap pelanggan menambah sampah. **Jika tong sampah sudah penuh, buang ke tempat pembuangan dalam 60 detik sebelum anomali memakan seluruh pegawai yang masih hidup.**

### Implementasi rule: kontrak minimum

```yaml
rule_id: RXX
active_days: [1, 2, 3, 4, 5, 6, 7]
server_trigger: <state/event>
observable_cue: <visible/audible BEFORE action or deadline>
required_action: <deterministic safe action>
deadline: <server authoritative, if applicable>
violation_condition: <validated boolean>
violator_scope: <actor / assignedPlayerId / allAlivePartyMembers>
consequence: InstantDeath
recovery: PaidContinueOnlyAfterDeath
conflict_guard: <safe path must exist for current party size>
tests: [safe, violate, overlap, lag, solo, coop]
```

**Prioritas implementasi yang tidak boleh ambigu:**
- R01 berlaku bagi NPC tanpa pantulan **hanya saat status order `PREPARING`**, bukan saat menyerahkan pesanan (`READY`). Definisi teknis *eye contact* harus berbasis arah kamera/LOS tervalidasi agar tidak menghukum animasi, lag, atau glitch `[TEST]`.
- R03 timer dimulai setelah cue ketukan ketiga selesai teramati dan mesin benar-benar bisa dikendalikan; 5 detik waktu nyata `[LOCKED]`.
- R04 status cursed dish dihapus ketika event uap abnormal berakhir; visual harus sama dengan state server.
- R08 tidak boleh menghukum refusal atas menu yang tidak sah (seperti level 7). Pesanan khusus yang deadline-nya gagal harus punya `assignedPlayerId` dan selalu feasible.
- R09 menghukum setelah **60 detik sejak bin penuh**, bukan begitu bin penuh. Tidak ada grace *setelah* 60 detik. Sampah tetap tidak boleh diabaikan selama 60 detik.

## 9. NPC System, Customer Types & CCTV Variants

**NPC categories:** `Human`, `Supernatural-Compliant`, `Hostile/Deceptive`, `Scripted Story`. **Wujud aneh tidak berarti boleh ditolak**; R08 berlaku tanpa kecuali.

**Lifecycle:** `Spawn → Approach → Queue → Order → Wait/Prepare → Receive → Eat/Leave → Despawn`, dengan cabang `SpecialOrder`, `CCTVReveal`, `AnomalyActive`, `Attack`.

**Petunjuk klasifikasi:**
1. **Wujud langsung:** sebagian NPC memang tampak abnormal/aneh.
2. **Pesanan:** jenis pesanan yang tidak valid atau memiliki karakter khusus bisa menjadi petunjuk rule.
3. **CCTV:** sebagian NPC tampak **normal** dalam tatapan langsung dan pesanannya, tetapi wujud aslinya abnormal **ketika dilihat lewat CCTV**.

**[LOCKED] CCTV-only true-form mulai tersedia pada D5–D7 saja.** Varian ini tidak muncul D1–D4. Semua rule tetap berlaku sejak D1, termasuk R08. CCTV tidak memberi izin mengusir NPC; pemain tetap harus melayaninya sesuai order valid dan prosedur keselamatan yang relevan.

**[PROPOSED] Peran CCTV:** mengungkap bukti untuk secret ending dan membantu pemain membaca ancaman tersembunyi, tanpa memaksa setiap pelanggan normal untuk diperiksa. Kamera ditempatkan dekat kasir agar solo masih bisa memeriksanya, dan tersedia view dari ruang staf/monitor sekunder bila perlu co-op.

**Per-encounter specification:** `npcId`, `dayWindow`, `silhouette`, `orderType`, `specialOrderDeadline?`, `isCctvTrueForm?`, `ruleAssociations`, `cues`, `safePath`, `violationPredicate`, `arrivalTrashContribution`, `cooldown`, `QA seed`.

**Anti-unfairness:** entitas yang hanya mengubah penampilan melalui CCTV tidak boleh otomatis membunuh hanya karena pemain belum sempat melihat CCTV. Kematian selalu harus berasal dari tindakan atau deadline yang jelas pada salah satu R01–R09. Saat event CCTV mengharuskan perhatian pemain, pastikan tersedia waktu dari pekerjaan lain.

## 10. Multiplayer, NPC Caps & Difficulty

| Anggota aktif di party | Max NPC aktif bersamaan | Karakter beban kerja |
|---|---:|---|
| **1** | **1–2** [LOCKED] | Solo tetap sulit tapi feasible; order lebih jarang, deadline khusus tidak overlap tanpa solusi |
| **2** | **2–4** [LOCKED] | Baseline: dapur vs kasir/cleaning/restock |
| **3** | **4–6** [PROPOSED dari pola skala] | Lebih banyak pekerjaan paralel, event simultan terbatas |
| **4** | **6–9** [LOCKED] | Restoran ramai, komunikasi penting, 6–9 pelanggan aktif |

**Definisi NPC aktif [PROPOSED]:** NPC yang sedang berada di antrean, menerima pelayanan, atau makan; NPC yang sudah meninggalkan warung tidak dihitung. Peningkatan **maksimum simultan** bukan berarti harus ada sebanyak itu setiap saat. Spawn rate tumbuh secara bertahap sepanjang shift/hari.

**[PROPOSED] Difficulty:** `Casual`, `Normal`, `Nightmare` mengubah kepadatan, kesabaran pesanan biasa, stock buffer, kompleksitas cue, dan interval event. **Tidak** mengubah sembilan rules, 5 detik R03, 60 detik R09, atau instant death; perubahan fatal deadline memerlukan keputusan eksplisit baru.

**[REQUIRED] Scaling sampah R09:** karena setiap NPC arrival mengisi tong, dengan 6–9 NPC aktif pada 4 player bisa cepat overflow. Ukuran tong/jumlah fill per kedatangan harus diskalakan terhadap spawn tempo, bukan sekadar menetapkan kapasitas sama untuk seluruh party. Nilai `[TEST]`.

**Disconnect scaling:** saat party yang awalnya empat orang menyusut menjadi satu, scheduler wajib menurunkan spawn target di event berikutnya dan tidak menciptakan special order/deadline baru yang didesain untuk empat orang. Jangan membatalkan rule aktif, tetapi sediakan safe path.

## 11. Narrative, Clues & Endings

- **Main mystery:** asal bahan tak biasa, hubungan pengiriman dengan pegawai lama, dan motivasi pemilik warung.
- **Clues:** manifest, foto, rekaman CCTV, surat kontrak, jurnal, barang aneh, dokumen manajer.
- **Ending A — Survivor:** seluruh tujuh hari diselesaikan; memperoleh gaji tetapi misteri belum tuntas.
- **Ending B — Part of the Cycle:** pemain gagal mengungkap kebenaran atau memilih opsi naratif tertentu; menjadi bagian dari siklus warung. Kematian biasa tidak wajib selalu membuka cutscene ending ini.
- **Ending C — Secret:** bukti lengkap dan prosedur final benar; rantai pemasok terputus.
- **Ending D — Co-op Secret:** seluruh pemain pada final event selamat, bukti dan keputusan tim terpenuhi.
- **[LOCKED]** `evidenceFound`, `day`, dan flags ending hanya di memori `partyRun`; tidak disimpan lintas sesi. Badge platform bisa digunakan sebagai penghargaan terpisah tanpa menyimpan progress campaign `[OPTIONAL]`.
- **[TEST]** Semua evidence wajib untuk secret ending tersedia dalam satu sesi D1–D7, tanpa ketergantungan pada run sebelumnya.

## 12. Map & Spatial Design (Graybox First)

**Zona:** pintu depan, kasir, etalase kaca, printer order normal (bukan phantom ticket), meja makan, grinder, prep station, kompor, wastafel, rak mangkuk, freezer, gudang, pintu belakang restock, pintu servis terlarang R06, ruang staf (safe respawn), CCTV station, tong sampah area jualan, jalur **pembuangan sampah terdaftar**.

**Layout requirements:**
- Jarak kasir ↔ dapur ↔ meja ↔ gudang dapat ditempuh solo tanpa berjalan bolak-balik terlalu lama.
- CCTV bisa diakses tanpa memaksa pemain membuka pintu R06.
- Jalur pengiriman 02:00 dan jalur buang sampah R09 **tidak** mengharuskan membuka pintu servis R06.
- Ruang staf aman dari titik spawn musuh dan tidak berada di tengah event deadline saat respawn.
- Buat ruang cukup untuk 6–9 NPC aktif pada empat pemain tanpa macet.
- Tempat sampah mudah dipantau secara visual; posisi dumpster cukup dekat agar durasi 60 detik masih feasible untuk solo meskipun ada order aktif.
- Area kasir/dapur punya perangkat display kerja yang konsisten dengan first-person.

**Graybox tests:** rute garbage disposal dari tong dalam 60 detik, shift/2am restock route, NPC queue congestion pada 9 aktif, R01 etalase visibility, CCTV angle, safe respawn, player obstruction, low-end FPS.

## 13. Art, Audio, UI & Blender Asset Inventory

**Art direction [PROPOSED]:** stylized Roblox / low-poly modular, detail Indonesia, malam basah, fluorescent/neon, area dapur sempit, atmosfer horor implisit. Jangan menyalin branding restoran atau set film secara langsung.

**P0 placeholder assets:** modul bangunan, kasir, etalase reflektif, meja, kursi, grinder + panel, kompor, panci, wastafel, rak mangkuk, freezer, peti pengiriman & manifest, **tong sampah & kantong & dumpster**, ruang staf, monitor **CCTV**, penanda `OPEN`, radio, pintu servis, 2 NPC placeholder (normal/abnormal).

**P1 final assets (sesudah vertical slice):** Blender environment/furniture final, NPC variants, NPC true-form model khusus CCTV D5–7, VFX entitas sampah, animasi pembuangan kantong, efek uap R04, night ambient details, evidence props.

**Audio:** sound booth ambience, panci, grinder, 3 ketukan & 5s cue, motor pemasok, kasir, alarm sampah penuh, suara entitas R09, radio closing, anomali CCTV (visual menjadi sinyal utama), footsteps.

**UI:** `OrderTicket`, `SpecialOrderDeadline`, `Rulebook (R01–R09)`, `Inventory`, `Manifest`, `TrashFillGauge`, `OverflowCountdown (60s)`, `CCTVControl`, `Clock`, `PartyStatus`, `Spectator`, `PaidContinue 20 Robux`, `Restart Day1 Free`, `LeaveWarning`; tidak ada tombol save/load run.

**Asset spec format:** `Asset ID | Name | Functional purpose | Interaction sockets | Approx size (studs) | Visibility/CCTV variant | Audio/VFX | QA status`.

## 14. Technical Design — Roblox Studio

**Server-authoritative modules:**

| Service | Responsibility |
|---|---|
| `PartyRunService` | `sessionRunId`, membership, `currentDay`, `ALIVE/DEAD/LEFT`, run ending, in-memory state |
| `ShiftService` | 00:00–06:00, pace phases, radio/OPEN, 02:00 event, all-dead pause |
| `NPCService` | Spawn caps 1–4, queues, order lifecycle, unique arrival events, D5–7 CCTV variant |
| `OrderService` | Valid orders, special order assignment + deadline, R05/R08 logic |
| `InventoryService` | Shared materials, holder tracking, manifests, trash pickup items |
| `CookingService` | Batch grinder/shaping/boil, R03 state and 5s deadline |
| `CleaningService` | Table/dish inventory, R04 cursed bowl, R09 bin fill/timer/disposal |
| `CCTVService` | Client-specific visual true-form D5–7 coordinated by validated NPC data |
| `RuleService` | R01–R09 trigger/validation, prevent rule conflicts, kill actors or party scope |
| `EncounterScheduler` | Day/phase/difficulty/party-size scheduling, feasible deadline planning |
| `MonetizationService` | `MarketplaceService.ProcessReceipt`, durable purchase ID ledger + unused continue credit |
| `RespawnService` | Consume entitlement once, respawn safely to staff room, no campaign resume |
| `NarrativeService` | Evidence and endings within current in-memory run |

**Important event contracts:**

```text
CustomerArrived(npcId, runId)         -> increment R09 trash exactly once
TrashOverflowStarted(runId, t0)      -> spawn anomaly, deadline=t0+60 real seconds
TrashDisposed(runId, bagId, playerId)-> server validate disposal, clear overflow
TrashDeadlineExceeded(runId)         -> R09 violation, kill living party members [proposed scope]
SpecialOrderAccepted(orderId, owner) -> ensure ingredient route + deadline feasible
SpecialOrderDeadlineExceeded        -> R08 violation for assigned owner
GrinderCueCompleted(t0)             -> deadline=t0+5 real seconds
RuleViolation(ruleId, actorOrParty)  -> server state transition and instant death
AllPlayersDead(runId)               -> pause and show decision screen, not auto-shop
ReceiptProcessed(purchaseId)        -> grant exactly one entitlement (idempotent)
```

**Key state objects (illustrative):**

```lua
partyRun = {
    sessionRunId = "...",
    currentDay = 1,
    state = "RUNNING", -- RUNNING | ALL_DEAD_PENDING_DECISION | CLOSED
    members = { -- [userId] = { status="ALIVE"|"DEAD"|"LEFT" }
    },
    inventory = { shared = true },
    trash = { fill = 0, capacity = 0, state = "NORMAL", deadline = nil },
    specialOrders = {},
    evidence = {},
}
```

**Purchase safety:** `ProcessReceipt` handler hanya satu per server, cek `ProductId`, `PlayerId`, `PurchaseId`, tulis purchase ledger dan grant idempotent, baru acknowledge `PurchaseGranted`. Jangan hidupkan pemain ketika UI purchase selesai sebelum receipt valid. Jika run sudah hilang, simpan `UnusedContinueCredit` (satu credit per transaksi), bukan progress. Gunakan ledger tahan-gagal (misalnya DataStore) walaupun campaign no-save.

**Anti-cheat/anti-false-positive:** seluruh inventory transfers, order validation, special deadlines, disposal, dan rule outcomes harus diverifikasi server. Jangan percaya client mengirim `isDead`, `isCCTVMonster`, `binDisposed`, atau `paymentSuccess`. Network lag dan animasi tidak boleh menyebabkan death salah akibat desync. `R01` eye-contact detector perlu QA rinci dan toleransi sampling **hanya untuk mendefinisikan deteksi yang valid**, bukan toleransi setelah rule dilanggar.

## 15. Vertical Slice / MVP Scope (MUST SHIP FIRST)

**Vertical slice ≠ aturan final lebih sedikit.** Ini satu potongan gameplay yang dapat dimainkan end-to-end sebagai pembuktian arsitektur, sebelum membuat tujuh hari dan seluruh sembilan rule. **Game final: 9/9 rules berlaku D1–D7.**

**Rekomendasi slice tahap pertama:**
1. **R08 — Equal Treatment:** NPC human + NPC abnormal yang tetap boleh memesan; refusal by appearance → instant death.
2. **R02 — Manifest:** restock 02:00, paket sah + ekstra, penyortiran stok, violation fatal.
3. **R03 — Grinder:** 3 ketukan, 5 detik untuk mematikan, failure fatal.

**Tambahan prototype R09:** walaupun bukan tiga rule pertama, **tempat sampah dapat dibangun sebagai sistem meter sederhana dari hari pertama prototype**, lalu event anomali 60s + team wipe diintegrasikan setelah tiga rule di atas stabil.

**Build:** 1 graybox warung + 1 shift; 1–2 pemain; 2 jenis NPC; cook batch loop; cleaning + basic bin; restock 02:00; death/spectate; tanpa Robux live checkout; reset/replay.

**Exit criteria:**
- [ ] 2 pemain dapat menyelesaikan 1 shift tanpa developer membantu.
- [ ] Solo dapat menyelesaikan dengan spawn cap 1–2 dan safe-path valid.
- [ ] Batch cooking → serving → cleaning → restock berjalan end-to-end.
- [ ] R02/R03/R08 memiliki `safe`, `violation`, `lag`, `overlap`, dan multiplayer tests.
- [ ] NPC abnormal tidak otomatis ditolak; R08 bekerja dan tidak saling bertentangan dengan R05.
- [ ] Server menolak inventory dupe, transaksi/order palsu, dan client-triggered free respawn.
- [ ] `ALL_DEAD_PENDING_DECISION` bisa disimulasikan dengan QA credits tanpa Robux.
- [ ] Prototype jelas diberi label `DEV BUILD — not all nine rules implemented` dan tidak diperlakukan sebagai release final.

## 16. Milestones & Exit Gates

| Milestone | Deliverable | Exit gate |
|---|---|---|
| M0 — GDD v0.3 Lock | Q1–Q10 + 9 rules + party/time/paid contracts | Critical conflict resolved; open tuning documented |
| M1 — Graybox | First-person warung, staff room, CCTV, trash path, delivery area | 1–4 player movement, 9 NPC congestion, trash disposal route feasible |
| M2 — Restaurant Systems | Shared inventory, NPC order, cook, clean, restock, bin fill | Satu transaksi dan cleaning/garbage loop tanpa softlock |
| M3 — Horror Slice | R08/R02/R03 + death/spectator + 1 anomaly | Solo dan duo pass deterministic safe/death tests |
| M4 — Full Rules | R01/R04/R05/R06/R07/R09 + special order extension | 9/9 implementasi, termasuk R09 60s dan D5–D7 CCTV behavior |
| M5 — Co-op & Difficulty | NPC cap scaling 1–4, scheduler anti-overlap, pacing | Playtest semua party sizes dan difficulty modes |
| M6 — Story & Endings | D1–D7, evidence, ending paths | Seluruh secret ending attainable tanpa save |
| M7 — Polish & Monetization | Blender assets, audio/UI, receipt ledger, Developer Product 20 Robux | No false death, purchase QA pass, performance/Roblox review ready |

## 17. QA & Playtesting Matrix

**Nine rules:**
- [ ] R01 eye-contact selama `PREPARING` = instant death; setelah `READY` diperbolehkan.
- [ ] R02 paket tak tercatat masuk stok = instant death; `Unknown` tercatat boleh karantina.
- [ ] R03 cue ketukan ketiga → 5 detik; stop tepat sebelum batas aman; lewat batas = death.
- [ ] R04 mangkuk steam abnormal tak disentuh; selesai event baru dapat dicuci.
- [ ] R05 level 7 ditolak untuk manusia maupun hantu; tidak melanggar R08.
- [ ] R06 membuka pintu servis saat event = death; tidak ada jalur wajib yang melintasinya.
- [ ] R07 radio+`OPEN off` dua kondisi wajib; false morning tidak mengizinkan exit.
- [ ] R08 penolakan berdasar appearance = death; `SPECIAL_ORDER` valid diterima/assigned/deadline jelas; deadline lewat = death owner; order biasa terlambat = penalti nonfatal.
- [ ] R09 tiap arrival mengisi bin **sekali**; full memulai 60s; disposal valid membatalkan; habis deadline = instant death sesuai scope; arrival selama overflow tidak memperbarui timer.
- [ ] Semua 9 rules valid D1–D7, tetapi tidak diwajibkan semua encounter pada tiap malam.

**CCTV:**
- [ ] NPC CCTV-only true-form **tidak** spawn D1–D4; **bisa** spawn D5–D7.
- [ ] NPC berwujud normal di dunia dan pesanan normal; wujud berbeda hanya pada monitor CCTV.
- [ ] CCTV tidak mengizinkan refusal by appearance; R08 tetap berlaku.
- [ ] Streaming/low FPS tidak mengubah server rule validation berdasarkan visual client belum loaded.

**Multiplayer & balancing:**
- [ ] NPC aktif solo 1–2, duo 2–4, trio 4–6 (proposed), 4p 6–9 maksimum.
- [ ] Satu pemain keluar → lainnya tetap Day N; player keluar kembali ke Day 1 pada run baru.
- [ ] Semua mati → `ALL_DEAD_PENDING_DECISION`, timer dunia pause, tanpa countdown shop, satu successful continue dapat melanjutkan run.
- [ ] 20 Robux purchase berhasil → satu continue; batal/gagal → tetap mati; duplicate receipt → tidak ada credit ekstra.
- [ ] Late receipt setelah run ditutup → satu `UnusedContinueCredit` di run baru, **tidak restore Day N**.
- [ ] Staff room safe respawn tidak membunuh langsung oleh active anomaly/deadline.
- [ ] Tanpa save: alive quit, dead quit, disconnect Day 6, intermission leave → kembali Day 1.
- [ ] Solo 60s garbage disposal masih mungkin dilakukan saat satu pesanan valid dan satu anomaly lain aktif.

**Metrics [TEST]:** survival rate per hari/difficulty/party size, rule-specific death, average R09 full frequency, trash-clear time, rate of failed special order, idle/wait time, first-person readability, FPS/pathing up to 9 active NPC, percent leaving early.

## 18. Risk Register

| Risiko | Dampak | Mitigasi |
|---|---|---|
| 105–126 menit tanpa save + disconnect | Drop-off / frustrasi | Warning lobby, intermission in-server, optimasi server, jangan menjanjikan resume |
| Instant death + paid continue | Dianggap monetisasi memaksa | Cue jelas, free Day1 restart, tidak sengaja menciptakan skenario mustahil/false-positive, harga transparan |
| R09 team wipe terasa terlalu keras | Satu pemain AFK menghukum semua | Rulebook menekankan konsekuensi bersama, UI 60s jelas; uji alternatif pelaku-spesifik bila perlu |
| Sampah cepat penuh dengan 6–9 NPC | Overwhelming / sulit solo | Bin capacity scale + arrival tuning, expiry 60s tetap konstan |
| Special order R08 butuh bahan restock terlambat | No-win situation | Scheduler cek stock feasibility dan order assignment sebelum mengaktifkan fatal timer |
| R01 gaze first-person false positive | Kematian tidak adil | State-based eye-contact detection, LOS & QA lag testing |
| CCTV-only NPC membingungkan konsep R08 | Pemain mengira harus mengusir hantu | Jelaskan CCTV sebagai reveal, bukan izin menolak; kaitkan dengan clues/known rules |
| All-dead pending server idle | Biaya dan resource server | Cleanup jika seluruh pemain meninggalkan server; tanpa checkout timer memaksa |
| Duplicate purchases / lost receipts | Trust & revenue risk | Durable purchase ledger, idempotency, late credit, concurrency tests |
| Dunia terhambat NPC 9 orang | FPS/pathfinding buruk | Waypoint lanes, queue slots, spawn throttling, caps dipantau |
| Asset scope terlalu besar | Development molor | Graybox/vertical slice sebelum final Blender |
| Gore/brand infringement | Risiko moderasi Roblox | Visual horor implisit, branding orisinal, review content rating |

## 19. Decision Log & Change Control

| ID | Decision | Status |
|---|---|---|
| DEC-001 | First-person adalah kamera utama; switching bukan prioritas MVP | LOCKED |
| DEC-002 | 15–18 menit/shift, gelombang intensitas low → higher after 03:00 | LOCKED target / TEST rhythm |
| DEC-003 | Safe respawn di ruang staf; all-dead masuk layar akhir run (state pending) | LOCKED respawn location / PROPOSED all-dead UX |
| DEC-004 | Shared inventory, bowls, revenue; holder tracking individual | LOCKED |
| DEC-005 | Max NPC: 1p 1–2, 2p 2–4, 4p 6–9; 3p 4–6 interpolated | LOCKED provided values / PROPOSED 3p |
| DEC-006 | R09 diubah dari Phantom Ticket menjadi The Overflow / sampah; arrival fill, anomali saat penuh, 60s | LOCKED |
| DEC-007 | CCTV-only true-form encounters hanya D5–D7 | LOCKED |
| DEC-008 | R01 no eye contact during prep, permitted on handoff | LOCKED intent / TEST detection |
| DEC-009 | R03 deadline stop = 5 detik setelah cue ketiga | LOCKED |
| DEC-010 | R04 tunggu uap event berhenti sebelum interaksi | LOCKED |
| DEC-011 | Restock normal terlambat nonfatal; special anomaly order deadline = fatal R08 | LOCKED intent / TEST feasibility |
| DEC-012 | Party run in-memory, exit/disconnect hilang progres sendiri | LOCKED |
| DEC-013 | Semua 9 rules aktif D1–D7; encounter count/combination bertahap | LOCKED |
| DEC-014 | Respawn 20 Robux per death (Developer Product recurring) | LOCKED harga / TEST payment flow |
| DEC-015 | No campaign save/checkpoint/rejoin; Day1 free restart | LOCKED |
| DEC-016 | R09 timeout team-wide instant death | PROPOSED (scope pelaku final lewat playtest) |
| DEC-017 | All-dead state pause, no sales countdown; late receipt → credit one-time | PROPOSED UX / REQUIRED transaction safety |
| DEC-018 | Vertical slice awal R08 + R02 + R03 | PROPOSED |

**Change procedure:** keputusan kritis baru dicatat di sini; setiap perubahan rule harus menyentuh rulebook, NPC design, QA, UI, dan technical spec, lalu increment document version.

## 20. Sprint Ticket Template

```markdown
### TASK-[ID] — [Title]
Type: Feature / Asset / Bug / Polish / QA
Priority: P0 / P1 / P2
Owner: [Developer]
Milestone: M0...M7
Dependencies: [IDs / none]
Description: [precise work]
Acceptance Criteria:
- [ ] [expected behavior]
- [ ] [edge case]
- [ ] [server validation]
Test Steps: [deterministic reproduction]
Evidence: [video / screenshot / test log]
Status: Backlog / Doing / Review / Done
```

## 21. Remaining Open Questions — setelah jawaban Q1–Q10

**Keputusan pengguna Q1–Q10 sudah tercatat.** Berikut hanya hal yang belum dikunci karena membutuhkan angka playtest, kontrak implementasi, atau persetujuan berikutnya:

1. **[TEST]** Apakah jumlah *3 pemain = 4–6 NPC aktif* terasa tepat, serta berapa interval spawn tiap difficulty/hari? Tidak mengubah angka yang diberikan user untuk 1, 2, 4 pemain.
2. **[TEST]** Berapa banyak NPC arrival hingga sampah penuh untuk party size 1–4, dan berapa lama jalur dumpster? Deadline setelah penuh tetap 60 detik.
3. **[PROPOSED → REVIEW]** Saat 60 detik R09 habis, semua anggota hidup mati bersamaan atau hanya seorang petugas yang terdaftar? Proposal dokumen: **team-wide** sesuai konsep sampah sebagai kewajiban party.
4. **[TEST]** Bentuk visual yang membedakan uap R04, eye-contact valid R01, dan tampilan monster CCTV D5–D7 agar jelas di perangkat performa rendah.
5. **[TEST]** Berapa waktu dan resource minimum untuk `SPECIAL_ORDER` R08? Tetapkan aturan `assignedPlayerId` yang mencegah kematian tim akibat NPC order yang tidak sempat diklaim.
6. **[IMPLEMENTATION]** DataStore ledger untuk purchase/credit, QA late receipt, callback satu-satunya, serta pemberian hak revive tanpa campaign save.
7. **[TBD]** Content maturity/rating target, subtitle accessibility, final art direction aset Blender.
8. **[TEST]** Intermission duration dan target win rate tiap difficulty/per party size, tanpa mengubah durasi shift target 15–18 menit.

### Urutan kerja berikutnya

1. **M0:** review kontrak R08 special order dan scope kematian R09; sisanya sudah cukup untuk memulai prototyping.
2. **M1:** graybox denah warung, kasir, jalur restock, staf room, CCTV, dumpster, meja, dan dapur.
3. **M2/M3:** core gameplay plus R08/R02/R03; kemudian R09 60s diintegrasikan.
4. **M4+:** implementasi sembilan rules penuh, variasi CCTV D5–D7, pacing 1–4, tujuh hari, ending, dan monetisasi live hanya setelah QA aman.

---

### Technical references

- Roblox Creator Hub — Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
- Roblox Creator Hub — MarketplaceService: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Roblox Creator Hub — Implement player data and purchasing systems: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

**Document status: GDD v0.3 — ready for design review and graybox planning.**
