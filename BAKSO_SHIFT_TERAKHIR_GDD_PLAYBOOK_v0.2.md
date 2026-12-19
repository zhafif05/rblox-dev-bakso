# GAME DESIGN DOCUMENT & DEVELOPMENT PLAYBOOK
## BAKSO: SHIFT TERAKHIR — GDD v0.5

> **Dokumen hidup:** sumber acuan desain, implementasi, testing, dan keputusan proyek. Ubah versi dan catat alasan setiap perubahan penting. Nama game masih merupakan *working title*.

| Metadata | Nilai |
|---|---|
| Project | BAKSO: SHIFT TERAKHIR (working title) |
| Genre | Co-op restaurant simulation + rule-based psychological horror |
| Platform | Roblox (PC dahulu; mobile/gamepad dievaluasi) |
| Players | 1–4 (pengalaman ideal: 2 orang) |
| Mode | PvE, cooperative, 7-day survival campaign |
| Game time | 00:00–06:00 per shift |
| Target durasi | **15–18 menit nyata per shift [LOCKED sebagai target desain, balancing TEST]**; 7 hari = **105–126 menit** (1 jam 45 menit–2 jam 6 menit), tanpa retry |
| Status dokumen | 9 Rules Day 1–7; instant death; Day 1 reset saat death/exit; **session-only/no campaign save**; Robux continue hanya saat run masih aktif [LOCKED]. Harga & receipt recovery [TBD/TEST] |
| Owner | [Nama / tim] |
| Last updated | 2026-12-19 |

**Change summary v0.5 (2026-12-19):** durasi **dikembalikan ke 15–18 menit per shift** (105–126 menit untuk 7 hari). **Tidak ada save, load, checkpoint, atau resume campaign** untuk solo maupun co-op: keluar/disconnect berarti pemain harus mulai Day 1 bila kembali. State run hanya di memori server selama sesi aktif. Instant death tetap mengharuskan Day 1 restart gratis atau Paid Continue di **sesi yang sama**. **Data pembelian Developer Product (receipt/entitlement) tetap memerlukan mekanisme transaksi aman tersendiri**, tetapi tidak menyimpan hari, petunjuk, atau posisi run.

**Legend status:** `[LOCKED]` sudah disepakati; `[PROPOSED]` rancangan awal; `[TBD]` belum diputuskan; `[TEST]` harus dibuktikan melalui playtest; `[CUT]` dikeluarkan dari scope. **Jangan mengubah proposal menjadi keputusan final tanpa mencatatnya di Decision Log.**

---

## 1. High Concept & Player Fantasy

**Elevator pitch:** Kamu dan hingga tiga rekan bekerja menjaga warung bakso dari 00:00 sampai 06:00. Giling daging, buat bakso, masak, layani pelanggan, bersihkan peralatan, dan lakukan restock pada 02:00. Sebagian pembeli bukan manusia. Bertahanlah dengan menaati sembilan aturan warung dan ungkap rahasia pemasok selama tujuh malam.

**Target feeling:** rutinitas pekerjaan → rasa curiga → tekanan multitasking → situasi supernatural → lega sesaat → misteri baru.

**Design pillars:**
1. **Work first, horror through work:** horor muncul dari aktivitas operasional, bukan hanya jumpscare.
2. **Readable but unforgiving rules:** setiap ancaman memiliki petunjuk dan respons yang bisa dipelajari.
3. **Co-op coordination matters:** dua pemain punya pekerjaan paralel dan keputusan prioritas bersama.
4. **Indonesian identity:** warung bakso malam, pemasok, kasir, dapur, meja plastik, dan suara lingkungan lokal.

**Non-goals MVP:** combat, open world, hunger/stamina rumit, voice replication, AI NPC generatif, puluhan variasi menu, 7 hari cerita lengkap.

**Kontrak aturan inti [LOCKED]:** R01–R09 wajib ada sejak Day 1 sampai Day 7 pada produk rilis; tidak ada unlock aturan per hari. Pelanggaran apa pun atas rule aktif = **kematian instan bagi pelaku**, tidak ada warning, HP pengganti, atau pembatalan pelanggaran. **Setelah kematian benar-benar terjadi**, pemain dapat memperoleh kesempatan kembali ke run yang sama hanya melalui **Paid Continue (Robux)**, bukan respawn gratis. Pada prototype vertical slice hanya sebagian rule **diimplementasikan lebih dulu** untuk pembuktian teknis, bukan pengecualian desain pada game rilis. **R09 dipilih sebagai rule kesembilan berdasarkan mandat user; sembilan identitas rule dikunci, sementara angka durasi/pemicu teknis tetap [TEST].**

## 2. Target Audience & Experience

- [LOCKED] 1–4 pemain, direkomendasikan 2; solo sulit **tetapi harus tetap mungkin selesai**.
- [PROPOSED] Kamera first-person atau close third-person: [PILIH].
- [PROPOSED] Kontrol utama: mouse/keyboard + `ProximityPrompt`; dukungan mobile/gamepad setelah prototype PC stabil.
- [TBD] Rating usia dan intensitas horor; gunakan implikasi supernatural alih-alih gore realistis eksplisit.
- [TBD] Aksesibilitas: subtitle untuk audio cues, indikator visual untuk peringatan penting, opsi sensitivitas/jumpscare.

## 3. Gameplay Loops

**Micro loop (per pelanggan):** NPC datang → observasi anomali → layani dengan standar setara sesuai rule → siapkan pesanan atau lakukan tindakan safety spesifik → sajikan → pembayaran/kepergian → bersihkan meja → cuci peralatan → stok kembali tersedia.

**Mid loop (per shift):** persiapan bahan → layanan pelanggan → restock pukul 02:00 → uji seluruh 9 rules sejak Day 1 → anomali dan kombinasi ancaman meningkat menurut hari → verifikasi akhir shift → hasil kinerja.

**Meta loop (antarhari dalam satu sesi):** survive → lanjut ke hari berikutnya **tanpa meninggalkan sesi** → dapatkan clue dalam memori run aktif → variasi encounter menjadi lebih kompleks (bukan unlock rule baru) → kumpulkan bukti → capai secret ending pada/menjelang Day 7. **Tidak ada save/checkpoint antarsesi.** Kematian: Paid Continue selama run aktif atau restart gratis dari Day 1. Keluar/disconnect: run pemain berakhir tanpa opsi melanjutkan progres yang hilang.

**Aturan prioritas [LOCKED]:** kepatuhan 9 rules > kewajiban produksi / restock / pelayanan > kebersihan rutin. Tugas operasional biasa boleh tertunda; **keterlambatan pekerjaan biasa tidak otomatis dianggap pelanggaran rule**. Sistem event tidak boleh membangkitkan dua kewajiban fatal yang tidak mungkin dipenuhi bersamaan.

**Contoh anti-konflik:** R08 melarang diskriminasi berdasarkan bentuk pelanggan, bukan melarang protokol keselamatan yang berlaku untuk *setiap* pelanggan bila pemicunya sama. R01 berarti tetap layani pesanan pelanggan tanpa pantulan, tetapi jangan menatap matanya lama. R05 berarti tidak seorang pun boleh memesan level 7 (manusia maupun hantu).

## 4. Shift, Win/Lose, & Progression

- **[LOCKED]** Jam game 00:00–06:00; restock dimulai pukul 02:00; **R01–R09 aktif sejak Day 1 sampai Day 7**.
- **[LOCKED sebagai target durasi; TEST untuk pacing]** Satu shift **15–18 menit nyata**, sehingga menyelesaikan tujuh hari tanpa mati membutuhkan **105–126 menit nyata (1 jam 45 menit–2 jam 6 menit)**. Satu jam game kira-kira 2 menit 30 detik–3 menit nyata. Jangan mengganti menjadi 8–10 menit/shift tanpa keputusan baru.
- **[LOCKED] Session-only campaign:** gameplay `Day 1 → Day 2 → ... → Day 7` berlangsung dalam **satu run aktif di server**. **Tidak ada save progress, load campaign, checkpoint harian, ataupun resume setelah keluar.** Berlaku sama untuk solo dan co-op. Seluruh hari, stok, bukti, order, dan status pemain hanya ditahan di memori server selama run tersebut aktif.
- **[LOCKED] Exit/disconnect:** keluar secara sukarela, menutup aplikasi, pindah server, kehilangan koneksi, atau crash mengakhiri partisipasi pemain pada run itu. Ketika bermain kembali, pemain memulai **Day 1 gratis**, walaupun keluar saat masih hidup pada Day 6. **Exit tidak membunuh karakter melalui pelanggaran rule**; ia hanya membatalkan progres run. Tidak ada rejoin/resume ke run sebelumnya dalam desain MVP. Ini aturan keras; tampilkan secara eksplisit di lobby dan konfirmasi `Leave Run`.
- **[PROPOSED] Party session:** satu party punya `sessionRunId` dan `currentDay` yang sama. Apabila satu anggota keluar, anggota yang tersisa **boleh melanjutkan tanpa mengulang**. Pemain yang keluar tidak dapat bergabung kembali ke party yang sedang Day 2–7 sebagai shortcut; ia mulai run baru di lobby/party baru Day 1. Jika semua keluar, run berakhir dan state dihapus.
- **[TEST] Intermission:** di antara hari ada jeda singkat **di dalam sesi yang sama** untuk istirahat/meninjau rules; bukan checkpoint. `Leave` pada intermission tetap menghapus partisipasi run.
- **[TBD/TEST] Restock:** mulai tepat pukul 02:00. Uji window dan time budget untuk 1–4 pemain; batas fatal hanya saat R02 dilanggar, bukan sekadar belum selesai mengangkut.
- **Win shift [PROPOSED]:** jam benar-benar selesai, radio mengumumkan shift berakhir, sign `OPEN` padam; sedikitnya satu pemain masih hidup. Party maju ke hari berikutnya tanpa meninggalkan server.
- **Rule violation [LOCKED]:** saat server memvalidasi pelanggaran R01–R09, pelaku **instant death**. Tidak ada warning, pengurangan HP, pembatalan pelanggaran, atau immunity dalam Casual.
- **Death + Paid Continue [LOCKED]:** pelaku menjadi spectator; hanya boleh kembali ke **run yang sama ketika run/sesi itu masih aktif** setelah pembelian Robux tervalidasi. Tiap kematian memerlukan continue baru. Paid Continue tidak membatalkan catatan kematian dan bukan penyimpanan campaign.
- **No purchase [LOCKED]:** pilih `Start New Run (Free)` → Day 1. Anggota party yang masih hidup tidak dipaksa mengulang bersamanya.
- **Bukan pelanggaran rule:** salah membuat menu biasa, porsi kurang ideal, order terlambat, atau mangkuk menumpuk dapat mengurangi hasil/pendapatan, tetapi **bukan instant death** kecuali secara eksplisit memenuhi kondisi salah satu rule.
- **No campaign persistence [LOCKED]:** jangan menyimpan `currentDay`, `alive/dead`, inventory, evidence, atau snapshot ke `DataStoreService` sebagai progress lintas sesi. State game disimpan di memori server. Tidak ada `Resume Run` di menu.

### Session Run State & Multiplayer Exit Contract

| Peristiwa | Pemain yang mengalami | Rekan yang masih aktif | Saat masuk game lagi |
|---|---|---|---|
| Keluar pada Day 1–7 saat hidup | Partisipasi run hangus | Boleh melanjutkan | Day 1 |
| Disconnect/crash | Partisipasi run hangus, tanpa death rule | Boleh melanjutkan | Day 1 |
| Melanggar R01–R09 | Instant death, menjadi spectator | Boleh melanjutkan | Jika keluar, Day 1; jika tetap dalam sesi, boleh beli continue |
| Membeli Paid Continue saat run hidup | Satu safe respawn setelah receipt sah | Tetap bermain | Kembali pada run berjalan (tanpa rejoin server) |
| Semua anggota mati | Party masuk death/continue state | Tidak ada pemain aktif | Jika run ditutup, run hilang; new run Day 1 |
| Menyelesaikan Day 7 | Ending sesuai flags dari run | Ending party sesuai syarat | New game Day 1 |

**[LOCKED]** Istilah `permadeath` berlaku pada pelanggaran rule dan kehilangan progres jika tidak membeli continue. `Exit/Disconnect` bukan rule violation, tetapi **tetap menyebabkan kehilangan progres** karena tidak ada save.

### Paid Continue — Product Contract v0.5

- **Jenis pembelian [PROPOSED]:** Roblox `Developer Product` untuk pembelian berulang. Harga dan satuan entitlement `[TBD]`.
- **Alur [LOCKED]:** `RuleViolation → InstantDeath → DeadSpectator → PurchasePrompt (opsional) → ReceiptVerified → One Safe Respawn`. Tanpa receipt valid, tidak ada respawn. Jangan memakai callback UI untuk memutuskan pembayaran berhasil.
- **Batas run [LOCKED]:** `Continue` berlaku untuk **sesi/party run yang masih berlangsung**. Tidak ada pembelian yang membuat campaign yang sudah ditinggalkan bisa diload. Setelah `Leave` atau server tutup, tidak tersedia `Resume from Day N`.
- **Co-op [PROPOSED]:** rekan yang masih hidup dapat menjalankan pekerjaan; pemain mati boleh spectate dan membeli continue sebelum run ditutup. Jika seluruh tim mati, pertahankan state kematian sementara saat layar keputusan terbuka; waktu/UX penutupan `[TBD/TEST]`.
- **Spawn [PROPOSED]:** di safe spawn area, tidak pada koordinat death. Sembilan rules tetap aktif.
- **Transaksi aman (pengecualian terhadap no-save) [REQUIRED]:** penyimpanan durable untuk `receipt` / `PurchaseId` dan **hak continue yang belum digunakan** tetap diperlukan agar pembelian yang sah tidak hilang atau digandakan saat error/disconnect. Ini **bukan save gameplay/campaign**. Jika receipt sah datang setelah run berakhir, jangan berpura-pura menghidupkan run lama; sediakan **satu credit continue yang dapat digunakan pada kematian di run berikutnya**, atau **tunda live checkout** sampai alur grant terlambat ini bisa dibuktikan aman. Detail mekanisme credit `[TBD/TEST]`.
- **Integritas:** server memverifikasi lewat `MarketplaceService.ProcessReceipt`, menyimpan grant idempotent berdasarkan purchase ID, dan mengizinkan satu kali konsumsi per entitlement. Pengujian receipt duplicate/disconnect wajib lulus sebelum monetisasi live diaktifkan.
- **Fairness UX [RECOMMENDED]:** harga terlihat jelas; sediakan `Restart Day 1 (Free)`; hindari countdown palsu atau situasi no-win yang sengaja mendorong pembayaran.

### Rule Konsekuensi vs No-Save

- `RuleViolation` menyebabkan **kematian instan**; pilihan: Paid Continue dalam sesi aktif atau mulai Day 1 gratis.
- `Leave / Disconnect` **bukan kematian**, tetapi progres hangus karena tidak ada save; sesi baru selalu mulai Day 1.
- `DayCompleted` hanya menaikkan `currentDay` pada memori party run; **tidak** menulis checkpoint ke DataStore.
- `RunFinished` menampilkan ending dan menyelesaikan sesi. Badge Roblox (jika nanti dipakai) boleh menjadi penghargaan terpisah, tetapi tidak membuka resume campaign atau petunjuk antar-run.

### 9 Rules × 7 Days: coverage dan peningkatan kesulitan

**[LOCKED] Semua 9 rules wajib berlaku pada tiap hari.** Day 1 bukan tutorial kebal mati. **[PROPOSED][TEST]** Encounter scheduler memberi minimal satu kesempatan teramati untuk setiap rule tiap shift: R08 diuji selama pelayanan; R02 melalui pengiriman; R07 pada closing; dan R01/R03/R04/R05/R06/R09 dijadwalkan terpicu minimal sekali. Frekuensi 9 encounter perlu diuji agar solo tetap feasible; event tidak harus serentak.

| Hari | Status rule | Cara kesulitan meningkat (tanpa mengganti konsekuensi) | Petunjuk cerita |
|---|---|---|---|
| Day 1 | R01–R09 aktif | Cue jelas, urutan encounter terpisah, sedikit pelanggan, petunjuk buku tersedia | Rulebook pertama |
| Day 2 | R01–R09 aktif | Lebih banyak order dan variasi paket; cue masih jelas | Manifest mencurigakan |
| Day 3 | R01–R09 aktif | Beberapa distraksi nonfatal; mesin dan dapur lebih sibuk | Catatan pegawai lama |
| Day 4 | R01–R09 aktif | Variasi waktu event, lebih banyak inspeksi bahan, potensi dua event dekat waktunya | Struk pengiriman |
| Day 5 | R01–R09 aktif | NPC mencurigakan sering ternyata normal, pelanggan aneh tetap harus dilayani | CCTV / foto |
| Day 6 | R01–R09 aktif | Dua peran tim dituntut berkoordinasi, event kombinasi tetapi selalu bisa diselesaikan | Dokumen manajer |
| Day 7 | R01–R09 aktif | Densitas dan kombinasi maksimum, final encounter dan syarat ending | Bukti rahasia |

**Scaling solo:** kurangi beban order, durasi pekerjaan rutin, dan overlap; **jangan hapus rules atau menonaktifkan instant death.**

## 5. Cooking & Production System

| Tahap | Input | Interaksi | Output | Risiko |
|---|---|---|---|---|
| Grind | Daging/ingredient valid | Masukkan bahan, aktifkan grinder | Adonan | Mesin berbunyi abnormal |
| Shape | Adonan | Minigame singkat / timing | Batch bola bakso | Kualitas/ukuran turun |
| Boil | Bakso mentah, kuah | Mulai dan angkat saat matang | Stok bakso matang | Gosong/overcook |
| Serve | Bakso matang, mangkuk bersih, kuah, sambal | Susun sesuai order | Pesanan siap | Salah order / rule |

**Balancing proposal [TEST]:** satu batch menghasilkan 8 butir atau sekitar 4 porsi standar; hasil produksi bersifat batch, tidak menggiling ulang per mangkuk. Detail ukuran porsi dan resep adalah [TBD].

**Inventory tags:** `Normal`, `Special`, `Unknown`, `Forbidden`. Bahan `Unknown` tidak otomatis berarti boleh diolah; validitas bergantung pada rule/manifest.

## 6. Cleaning & Dishwashing

- [LOCKED] Setelah pelanggan selesai makan, meja perlu dibersihkan dan mangkuk dicuci.
- [PROPOSED] Meja kotor tidak dapat ditempati pelanggan berikutnya setelah delay tertentu.
- [PROPOSED] Mangkuk bersih bersifat resource terbatas; cuci 3–4 mangkuk per batch agar tidak repetitif.
- **Anomaly hook:** mangkuk tertentu mengeluarkan uap abnormal dan perlu dipisahkan, bukan dicuci.
- **Safety:** pemain dapat menunda cleaning sementara agar tidak melanggar rule fatal.

## 7. 02:00 Restock Event

**Trigger:** saat waktu mencapai 02:00, pengiriman tiba di pintu belakang. Pelanggan tetap dapat datang pada intensitas terbatas; R02 aktif sejak Day 1.

**Sequence:** bunyi kendaraan/bel → dokumen manifest muncul → cek kotak normal dan aneh → cocokkan isi/jumlah → pindahkan paket sah → isolasi paket ekstra/terlarang → stok gudang diperbarui.

**Contoh manifest [PROPOSED]:** 3 kotak daging sapi, 2 kotak tulang, 1 kotak tanpa label; muncul 1 paket ekstra. Yang ekstra tidak boleh diterima.

**Immediate-death boundary [LOCKED]:** memasukkan paket **tidak tercatat** ke stok adalah pelanggaran R02, sehingga langsung mati. Paket `Unknown` yang **tercantum** manifest boleh diterima ke karantina tetapi **belum** boleh diolah sebelum validasi. Penundaan memindahkan paket sah = penalti operasional biasa, bukan R02, selama pemain tidak salah memasukkan paket ekstra.

**Possible items:** daging sapi, tulang hewan, organ hewan, paket tak berlabel, tulang aneh, paket disegel. Untuk bahan manusia, pakai petunjuk naratif (dokumen, label, audio) dan bukan visual eksplisit.

**Edge cases:** jumlah paket disesuaikan untuk solo; dua pemain tidak dapat mengeksekusi duplikasi stok; paket terlarang dapat diisolasi dengan jelas; semua paket memerlukan metadata `shipmentId`, `manifestEntryId`, dan `validationStatus` sebelum inventori diperbarui.

## 8. Rulebook: 9 Rules — BASELINE v0.2

**Kebijakan global [LOCKED]:** sembilan aturan ditetapkan untuk **Day 1–Day 7**. Pelanggaran apa pun atas rule aktif berakibat `InstantDeath(player)` langsung pada server; tidak ada keringanan, damage bertahap, atau pembatalan kematian **ketika** pelanggaran terjadi. Setelah pemain mati, Paid Continue yang telah dibeli dapat mengizinkan respawn baru; itu **bukan** imun terhadap rule atau pengampunan pelanggaran. Kejadian boleh sulit, tetapi cue harus terlihat/terdengar **sebelum** pemain mengambil keputusan yang menyebabkan kematian. Kesalahan operasional non-rule tetap dapat dikenai penalti ekonomi biasa.

**Status [LOCKED]:** sembilan rule merupakan keputusan desain untuk game rilis berdasarkan ketentuan user dan pilihan rule kesembilan yang didelegasikan ke asisten. Parameter teknis, cue spesifik, dan balancing tetap **[TEST]**, bukan syarat membuka rule pada hari tertentu.

| ID | Pemicu/petunjuk yang teramati | Tindakan benar | Kondisi pelanggaran → konsekuensi | Status |
|---|---|---|---|---|
| **R01 — Reflection** | Pelanggan hadir di depan etalase tetapi tidak memiliki pantulan, cue tampak dari sudut yang dapat diperiksa | **Tetap layani pesanannya seperti pelanggan lain**, tetapi hindari kontak mata yang berkepanjangan | Menatap mata selama ambang paparan yang telah diberi cue → **instant death** | LOCKED [TEST] |
| **R02 — Manifest** | Paket ekstra tidak ada pada manifest restock 02:00 | Pisahkan paket ekstra; hanya barang sah menuju stok, `Unknown` tercatat menuju karantina | Menaruh paket tidak tercatat ke stok → **instant death** | LOCKED [TEST] |
| **R03 — Grinder** | Mesin **kosong** mengetuk 3 kali dan panel berkedip | Matikan mesin; jangan membuka tutup selama mode anomali | Membuka tutup saat anomali aktif **atau** tetap mengoperasikan mesin setelah batas respons yang jelas → **instant death** | LOCKED [TEST] |
| **R04 — Steam Bowl** | Mangkuk pelanggan yang sudah pergi terus beruap dengan pola uap tak wajar | Biarkan, beri tanda/isolasi lokasinya sampai cue berhenti | Mengambil, memindah, atau mencuci mangkuk yang masih terkutuk → **instant death** | LOCKED [TEST] |
| **R05 — Level Seven** | Siapa pun memesan sambal level 7, padahal menu hanya 0–6 | Jawab "Level tujuh tidak tersedia" dan tawarkan menu valid tanpa membedakan orangnya | Menyetujui atau menyajikan level 7 → **instant death** | LOCKED [TEST] |
| **R06 — Kitchen Door** | Ada suara pegawai dari balik **pintu servis terkunci**; lampu indikator di pintu berkedip | Jangan membuka pintu; abaikan panggilan, lanjutkan pekerjaan di jalur dapur utama | Membuka pintu selama event → **instant death** | LOCKED [TEST] |
| **R07 — False Morning** | Jam menunjukkan 06:00, tetapi radio belum mengonfirmasi atau sign `OPEN` masih menyala | Tunggu **dua sinyal sekaligus**: radio pengumuman selesai **dan** sign `OPEN` padam | Membuka pintu keluar/meninggalkan warung sebelum dua konfirmasi → **instant death** | LOCKED [TEST] |
| **R08 — Equal Treatment** | Pelanggan memiliki tubuh, wajah, gerak, suara, atau penampilan apa pun | Layani semua pelanggan dengan prosedur antre/pemesanan/pelayanan yang sama. Jangan mengusir, mengejek, atau menolak **semata-mata karena penampilan** | Menekan aksi `Refuse/Eject` dengan alasan penampilan atau memilih dialog diskriminatif → **instant death** | **LOCKED (user)** |
| **R09 — Unclaimed Order** | Printer mengeluarkan tiket bertanda `CUSTOMER: —` / `ORDER ID: 000` ketika **tidak ada pelanggan valid di loket**, dan kasir memberikan bunyi cetak berbeda | Jangan proses tiket itu; tempatkan pada slot `VOID` dan tetap layani order pelanggan yang valid | Memulai pembuatan/pengantaran pesanan berdasarkan tiket tanpa pelanggan valid → **instant death** | **LOCKED [TEST] (pilihan asisten)** |

### Redaksi rulebook in-game (9 butir)

1. **Pantulan.** Apabila pelanggan tidak terlihat dalam kaca etalase, tetap layani pesanannya. Jangan menatap matanya terlalu lama.
2. **Manifest.** Setiap pukul 02:00, cocokan kiriman dengan surat jalan. Barang yang tidak terdaftar tidak boleh masuk stok.
3. **Penggiling.** Bila mesin kosong mengetuk tiga kali, segera matikan. Jangan buka tutupnya sebelum kembali normal.
4. **Mangkuk.** Mangkuk yang masih beruap tak wajar setelah pemiliknya pergi tidak boleh disentuh hingga uapnya berhenti.
5. **Level Tujuh.** Tidak ada sambal level tujuh. Jangan pernah menyetujui atau menyajikannya kepada siapa pun.
6. **Pintu Servis.** Bila terdengar suara pegawai dari balik pintu servis terkunci, jangan membuka pintunya. Tidak ada pegawai lain di sana.
7. **Pagi Palsu.** Jam enam belum berarti selesai. Hanya keluar setelah radio memberi pengumuman **dan** tanda `OPEN` padam.
8. **Semua Pelanggan Sama.** Siapa pun yang datang wajib mendapatkan pelayanan setara. Jangan mengusir atau menolak seseorang karena bentuk atau penampilannya.
9. **Struk Kosong.** Jangan memasak pesanan dari struk yang tercetak tanpa pelanggan dan tanpa nomor order sah. Masukkan struk itu ke kotak `VOID`.

### Konsistensi R01 + R05 + R08 (WAJIB)

- R08 mengatur **kesetaraan perlakuan dan larangan diskriminasi**, bukan larangan mengikuti prosedur keselamatan universal. Pelanggan supernatural berhak memesan bakso yang sama bila menunya valid.
- R01 **tidak** lagi memaksa sajian kuah bening khusus hanya karena pelanggan tidak memantul. Itu akan bertentangan dengan R08. Perbedaannya hanyalah instruksi keselamatan: jangan tatap mata terlalu lama.
- R05 menerapkan batas menu level 0–6 **kepada semua orang**. Penolakan karena menu tidak tersedia bukan pelanggaran R08.
- R09 tidak mengizinkan menolak pelanggan yang tampak aneh: tiket phantom adalah *artefak kasir tanpa customer dan order valid*. NPC yang sungguh hadir harus dilayani menurut R08, meskipun bentuknya menyeramkan.
- `Refuse/Eject` perlu **alasan eksplisit yang divalidasi server**. Tidak ada kematian karena *antrian lambat*, keterlambatan mencuci, atau pelanggan NPC tampak tidak nyaman: itu bukan tindakan diskriminatif yang terkonfirmasi.

### Kontrak implementasi standar untuk R01–R09

```yaml
rule_id: RXX
active_days: [1, 2, 3, 4, 5, 6, 7]
trigger: <server event / time / state predicate>
visible_cue: <observable clue before decision>
audio_cue: <sound with visual/subtitle fallback>
required_action: <safe action(s)>
violation_condition: <server-verifiable boolean>
consequence: InstantDeath
recovery: PaidContinueAfterDeathOnly
priority: SafetyBeforeChores
conflict_resolution: <non-overlapping safe path>
qa_seed: <deterministic fixture>
test_cases: [safe, violate, concurrent, latency, solo, coop]
```

**Contoh predicate R08:** `isPresentCustomer && action == Refuse && reason == AppearanceOnly`. **Contoh R09:** `ticket.customerId == nil && ticket.validOrderId == nil && action == PrepareFromTicket`. Kedua kondisi tidak boleh terpicu hanya karena jaringan lag/asset belum termuat.

**Death pipeline (server-authoritative):** `action → validate rule + state → record ViolationEvent(ruleId, playerId, day, time, stateHash) → set Dead → kill character → spectator UI → optional Paid Continue purchase → receipt verification → one-time safe respawn`. Sebelum receipt terkonfirmasi dan entitlement dikonsumsi, pemain mati tidak dapat melakukan aksi masak/ambil/stok/pelayanan. Death event tetap tercatat. Replay/debug seed memungkinkan tester mengulang kasus.

**Fairness guardrails:** cue sebelum pilihan fatal; cue visual dan audio alternatif; tidak ada overlap yang memaksa aturan saling dilanggar; tidak ada false-positive akibat network desync, delay, atau `ProximityPrompt` dari objek yang salah. **Tidak ada warning pada pelanggaran** bukan berarti tanpa petunjuk sebelum melanggar.

## 9. NPC System & Encounter Catalog

**NPC categories:** `Human`, `Supernatural-Compliant` (aman jika dilayani sesuai protokol), `Hostile/Deceptive`, `Scripted Story`. R08 **melarang diskriminasi** di semua kategori: wujud NPC bukan alasan untuk menolak pesanan.

**NPC state machine:** `Spawn → Approach → Queue → Order → Wait → Receive/RefuseWithValidReason → Eat/Leave → Despawn` plus `AnomalyActive/Attack` sesuai rule. `RefuseWithValidReason` harus memeriksa *alasan* dan status server, bukan satu tombol bebas penolakan.

**Pemisahan pesanan:** order valid memiliki `customerId` dan `orderId`; phantom ticket R09 **tidak** memiliki keduanya. Penampilan, suara, atau bentuk NPC tidak membatalkan hak pelayanan.

**Encounter template:**
- `NPC_ID` / nama / silhouette / identitas visual.
- Spawn window, rarity, Day 1–7 variants (rules tetap sama).
- Order profile / tolerance / valid order token.
- Observable anomaly (langsung / etalase / CCTV / audio / struk).
- Rule relevan, required action, dan `violation_condition` yang objektif.
- Immediate death animation/consequence bila pelanggaran, nonfatal result jika hanya order salah.
- Exit/despawn conditions; variation + anti-repeat cooldown.
- QA deterministic seed / reproducible sequence.

**Fairness:** karakter manusia boleh berpenampilan mengerikan dan karakter hantu boleh memesan normal. Tidak ada auto-fail karena pemain telat mengenali tampilan NPC atau hanya melihat pelanggan dari jarak jauh; kematian disebabkan tindakan pelanggaran yang dapat diverifikasi. Setiap hari harus mempunyai kesempatan menguji R08 secara nyata.

## 10. Multiplayer & Difficulty

| Players | Rancangan awal [TEST] |
|---|---|
| 1 | NPC lebih jarang, waktu order lebih longgar, restock lebih ringan; seluruh 9 rules tetap aktif |
| 2 | Baseline: satu fokus dapur, satu kasir/restock; koordinasi ideal |
| 3 | Order bertambah; encounter simultan terkontrol dengan satu safe path untuk semua |
| 4 | Order/cleaning lebih banyak, tanpa skenario no-win; seluruh 9 rules tetap aktif |

**Difficulty modes [PROPOSED]:** `Casual`, `Normal`, `Nightmare` hanya mengubah **densitas NPC, stock buffer, kesulitan mengenali cue, dan jarak antar encounter** dalam batas fair. Semua mode **instant death** untuk pelanggaran R01–R09.

**Death behavior [LOCKED]:** pelanggaran tervalidasi server langsung membunuh pelaku. Tanpa Paid Continue **di sesi yang masih aktif**, pemain hanya bisa membuat run baru dari **Day 1**. Pemain lain yang hidup tetap boleh melanjutkan; pemain yang keluar tidak dapat menyambung kembali pada Day yang ditinggalkan. Tidak ada save progress baik untuk pemain solo maupun co-op.

**Party lifecycle [LOCKED/TEST]:** party aktif menyimpan progress di memori server; keluar/disconnect tidak dianggap melanggar rule, tetapi progres pemain yang keluar hangus. Late join/rejoin ke Day 2–7 **tidak didukung pada MVP**. Sisa pemain boleh lanjut. Jika semua pemain keluar, tutup dan hapus run. Uji proses disconnect agar tidak menyebabkan state NPC, stok, atau transaksi macet.

**Event scheduler constraint:** untuk setiap kombinasi event, sistem memeriksa bahwa pemain masih bisa memilih jalur aman; jangan aktifkan R03 pada mesin yang tidak bisa dimatikan akibat animasi terkunci, atau R06 saat pemain terjebak di belakang pintu servis.

## 11. Narrative, Clues, & Endings

- **Main mystery:** asal bahan dan keterkaitan pelanggan supernatural dengan pegawai lama.
- **Clues:** manifest, CCTV, struk, jurnal, surat kontrak, rekaman audio.
- **Ending A (normal):** survive 7 hari, terima pembayaran; misteri belum tuntas.
- **Ending B (bad):** menjadi bagian dari siklus warung.
- **Ending C (secret):** kumpulkan bukti dan putus rantai pemasok.
- **Ending D (co-op):** seluruh tim selamat pada final event + syarat bukti.

**Ending flags [TBD]:** `daysCompletedInRun`, `evidenceFoundInRun`, `ruleViolations`, `deathsByRule`, `specialDeliveryResolved`, `teamSurvived` disimpan **hanya selama session run aktif**. Restart atau keluar menghapus clue dan ending flags run tersebut. `[OPTIONAL]` Badge Roblox boleh diberikan ketika ending berhasil dicapai, tanpa menyimpan chapter/campaign progress. **[TEST]** Pastikan semua clue yang diperlukan untuk secret ending bisa ditemukan selama satu run Day 1–7.

## 12. Map & Spatial Design (Graybox dulu)

**Area:** pintu depan & kasir → etalase/pelayanan → meja makan → dapur (grinder, shaping, kompor) → wastafel → cold storage/gudang → pintu belakang/restock → CCTV/radio.

**Prinsip layout:** dua pemain dapat saling melihat sebagian kegiatan, namun tidak semua sekaligus; restock menuntut pergi dari zona aman tanpa membuat traversal bertele-tele; pemain solo tidak perlu berjalan terlalu jauh berulang-ulang. **R06 memakai pintu servis khusus yang tidak digunakan sebagai jalur navigasi pemain**, sehingga jangan ada situasi tim terjebak karena tidak boleh membuka pintu. **R09 membutuhkan printer struk dan slot VOID di kasir.**

**Graybox tests:** jarak dari grinder ke kompor, kasir ke meja, pintu belakang ke gudang, visibility etalase, antrean NPC, jalur NPC tanpa deadlock.

## 13. Art, Audio, UI, & Assets

**Art direction [PROPOSED]:** stylized Roblox / low-poly modular, pencahayaan realistis terbatas, neon/fluorescent malam, material basah, interior warung Indonesia. Hindari menyalin set, logo, atau branding milik film/restoran yang dijadikan inspirasi.

**Visual reference board:** [tautan/thumbnail disimpan tim, referensi bukan aset final].

**P0 assets (blok sederhana untuk MVP):** floor/wall, kasir, meja, grinder, panci, sink, freezer, paket restock + manifest, mangkuk, 2 NPC placeholder, cermin etalase, panel grinder, slot VOID dan printer struk placeholder.

**P1 assets (setelah vertical slice):** model Blender final + LOD/sederhana, varian NPC, bahan khusus, props naratif, VFX uap, kamera CCTV.

**Audio:** hum lampu, kipas exhaust, panci mendidih, grinder 3 ketukan, kendaraan pemasok, bel, ketukan pintu, printer phantom, footsteps, radio. **Setiap clue rule fatal punya padanan subtitle/visual sebelum tindakan yang dapat membunuh pemain.**

**UI:** order ticket (valid vs phantom), printer/VOID slot, inventory count, jam shift, rulebook 9 aturan sejak Day 1, manifest, interaction prompts, spectator mode, HUD rekan tim, evidence log. **Tidak ada UI warning sesudah pelanggaran; langsung death screen dengan ID rule sebagai penjelasan pascakematian.** Death screen menampilkan `Continue This Run (Robux)` **hanya selama sesi masih aktif**, `Restart from Day 1 (Free)`, dan `Spectate` jika tim masih hidup. **Tidak ada `Save`, `Load`, `Continue Last Day`, atau `Resume Run`.** Sebelum pemain memilih `Leave Run`, tampilkan peringatan: **`Leaving or disconnecting ends your run. Your campaign progress will not be saved.`** Jangan otomatis membuka prompt Robux.

**Asset spec template:** `Asset ID | Name | Purpose | Interaction sockets | Approx dimensions (studs) | Art reference | LOD/poly budget | Status | Owner`.

## 14. Technical Design — Roblox Studio

**Recommended server-authoritative services:**
- `ShiftService`: waktu, perubahan fase, event pukul 02:00, shift outcome.
- `NPCService`: spawning, state machine, queue, despawn.
- `OrderService`: order tickets, `customerId/orderId` validation, phantom receipt R09, reason-coded refusal untuk R08.
- `InventoryService`: bahan, batch, mangkuk, restock.
- `CookingService`: grinder, shaping, boil, serving.
- `CleaningService`: table/dish state.
- `RuleService`: R01–R09 triggers, guard conflict resolver, deterministic violation validation, `InstantDeath` consequences; server sebagai sumber kebenaran.
- `ProgressionService`: `partyRun` **in-memory saja**, `currentDay`, in-run evidence, alive/dead flags, dan gate Day 2–7; **tidak ada load/save campaign**. Sesi baru selalu `NewRun(day=1)`.
- `EncounterScheduler`: matriks coverage R01–R09 tiap hari; meningkat kompleksitasnya, tidak mengaktifkan/mematikan rules berdasarkan hari.
- `MonetizationService`: memproses Developer Product Paid Continue melalui receipt tervalidasi, **purchase ledger durable khusus transaksi**, dan entitlement satu kali; tidak menyimpan gameplay progress.
- `RespawnService`: memeriksa entitlement dari server, memilih lokasi aman, dan melakukan respawn **hanya pada run yang masih berlangsung di sesi saat ini**. Tidak ada rejoin ataupun loading checkpoint untuk menghidupkan run lama.

**Client responsibilities:** input, HUD, animasi, audio lokal, camera/VFX. **Server validates:** setiap order, pengambilan barang, cooking result, pelanggaran, reward, progress. Gunakan RemoteEvents/RemoteFunctions dengan validation dan rate limits. Client **tidak boleh** mengirim perintah `KillPlayer` atau memutuskan sendiri pelanggaran; server memvalidasi event dan state, kemudian mereplikasi konsekuensinya.

**Monetization security:** permintaan `ContinuePurchase` dari client hanya meminta prompt; jangan percaya `productPurchased=true` dari client. Acknowledge receipt hanya setelah entitlement tercatat tahan-gagal; retry receipt tidak boleh menghasilkan free continue tak terbatas. **Tidak ada campaign persistence, namun purchase ledger durable tetap diperlukan untuk menjamin pembelian.** Jika pemain keluar di tengah checkout atau receipt datang setelah run berakhir, grant berubah menjadi credit satu-kali untuk kematian berikutnya pada run baru **[TBD: desain dan QA]**, bukan mengembalikan Day sebelumnya. Tunda monetisasi live bila late receipt handling belum aman.

**Possible state enums:**
- `ShiftState = PREP | OPEN | RESTOCK | LATE_NIGHT | CLOSING | FINISHED | FAILED`
- `OrderState = CREATED | PREPARING | READY | SERVED | CANCELLED`
- `NPCState = SPAWNED | QUEUED | ORDERING | EATING | LEAVING | HOSTILE`

**Run lifecycle [LOCKED]:** `Lobby → NewPartyRun(Day1) → Shift(DayN) → Intermission(in-server) → Shift(DayN+1) → Ending/RunClosed`. `PlayerRemoving` menghapus partisipasi dan **tidak menyimpan currentDay**. Jika party kosong, destroy run. `DataStoreService` hanya boleh dipakai untuk catatan pembelian yang benar-benar dibutuhkan serta optional platform achievements yang tidak mengubah progress.

**Debug tools:** admin-only menu untuk set waktu, paksa NPC tertentu, inject manifest ekstra, trigger R01–R09, set seed, reset state; log `rule_id`, player, timestamp, trigger, outcome, `stateHash`. QA perlu menguji bahwa semua rules aktif pada D1, D4, D7 dan konsekuensi pelanggaran selalu instant death.

## 15. Vertical Slice / MVP Scope (MUST SHIP FIRST)

**Definisi:** vertical slice adalah *satu irisan pengalaman utuh* yang dapat dimainkan end-to-end, **bukan** keputusan bahwa game final hanya punya 2–3 rules. Saat MVP, hanya tiga rules pertama **diimplementasikan** demi pengujian teknis. Saat rilis, **kesembilan rules aktif dari Day 1**.

**3 rules prioritas [PROPOSED]:**
1. **R08 Equal Treatment** — membuktikan pemeriksaan NPC biasa/aneh, pilihan pelayanan, dan `InstantDeath` atas refusal karena bentuk NPC.
2. **R02 Manifest** — membuktikan delivery pukul 02:00, inventori, validasi paket, dan `InstantDeath` bila menerima paket ekstra.
3. **R03 Grinder** — membuktikan mesin produksi, suara/indikator anomali, protokol stop, dan `InstantDeath` bila membuka atau terus mengoperasikan mesin terkutuk.

**Build:** 1 warung graybox + 1 shift; 1–2 pemain; 1 NPC normal + 1 NPC supernatural yang boleh dilayani normal; full cook loop batch; satu meja kotor dan dishwashing; restock sederhana 02:00; R08+R02+R03; survive/fail; reset/replay. **Prototype diberi label `DEV BUILD: 3/9 rules implemented` dan tidak diluncurkan sebagai pengalaman final.**

**Definition of Done:**
- [ ] Dua pemain menyelesaikan shift bersama tanpa bantuan developer.
- [ ] Solo menyelesaikan versi scaled tanpa mematikan 3 rules yang diuji.
- [ ] NPC normal dan NPC berwujud aneh **keduanya bisa membeli menu normal**.
- [ ] R08: refusal karena `AppearanceOnly` membunuh langsung; refusal karena alasan valid tidak.
- [ ] R02: paket sah/karantina diperbarui tepat; menerima ekstra membunuh langsung.
- [ ] R03: cue 3 ketukan + visual terlihat; tindakan aman lolos; pelanggaran membunuh langsung.
- [ ] Produksi bahan → bakso matang → serving → cleaning berjalan end-to-end.
- [ ] Setiap death menghasilkan log `ruleId` dan `playerId` dan memblokir aksi pemain mati.
- [ ] Pada DEV BUILD, death/spectator/respawn diuji lewat **QA-only grant** tanpa pembelian Robux nyata; entitlement grant berbayar dipasang setelah vertical slice stabil.
- [ ] Server tidak menciptakan dua tugas yang mustahil dipenuhi bersamaan.
- [ ] Tidak ada softlock; reset/replay bekerja; server menolak spoofed RemoteEvents.

**Out of scope MVP:** tujuh hari penuh, implementasi seluruh R01–R09 sekaligus, semua NPC, semua ending, map final detail, procedural generation, **live Robux checkout** (namun death/continue interfaces dapat di-mock untuk QA), mobile polish.

**Exit gate menuju game rilis:** kesembilan rules sudah diimplementasikan dan memiliki test safe/death path, coverage Day 1–7, serta balancing solo/2–4 pemain.

## 16. Milestones & Exit Gates

| Milestone | Deliverable | Gate |
|---|---|---|
| M0 — GDD Lock | Desain 9 rules day1–7, instant-death contract, layout, spec 3 rules slice | Semua 9 identitas rule dikunci; critical TBD teknis dijawab |
| M1 — Graybox | Warung, jalur NPC, pintu servis non-traversal, printer struk, dan restock | Traversal/visibility nyaman untuk 1–2 players |
| M2 — Core Mechanics | Cooking, order, cleaning, inventory, refusal reason | Satu transaksi lengkap tanpa bug blocking |
| M3 — Horror Slice | Restock + R08/R02/R03 + 1 NPC aneh + death/spectate | Dua testers menyelesaikan 1 shift; semua violation langsung kill |
| M4 — Full Rules | Tambahan R01/R04/R05/R06/R07/R09, scheduler Day 1–7 | Semua 9 rules memiliki safe/death test, tidak ada kontradiksi |
| M5 — Co-op Scale | 1–4 & difficulty tuning, semua 9 rules tiap hari | Solo feasible, 2p ideal, 4p tetap menantang |
| M6 — Story Content | 7 days, extra NPC, secrets | Progression/ending konsisten **dalam satu sesi tanpa save**, 9 rules aktif per hari |
| M7 — Polish/Launch | Final assets, UI, audio, performance, QA, Developer Product Paid Continue | 9/9 rules pass QA; exit/disconnect selalu Day 1 pada sesi berikutnya; receipt deduplication/recovery aman; tidak ada save campaign |

## 17. QA & Playtesting Matrix

**Functional tests:**
- [ ] R01–R09: safe path, violation path (instant death), interrupted path, simultaneous events.
- [ ] Rule coverage matrix: **semua 9 rules aktif** pada Day 1, Day 2, Day 3, Day 4, Day 5, Day 6, Day 7.
- [ ] Day 1 tidak memiliki rule immunity; setiap pelanggaran langsung mati, seperti Day 7.
- [ ] R01 + R08: NPC tidak memantul, dilayani normal tanpa melihat lama = selamat.
- [ ] R05 + R08: level 7 ditolak untuk manusia/hantu; valid refusal = selamat.
- [ ] R08: reject karena penampilan = mati; menunggu antrean, order terlambat = tidak mati kecuali melanggar rule lain.
- [ ] R09: receipt tanpa customer ID di-slot VOID = selamat; memasak phantom ticket = mati.
- [ ] Rule violations hanya diputuskan server; lag dan client spoof tidak menciptakan false death.
- [ ] Multiplayer 1–4: seorang mati tidak dapat interaksi; anggota hidup tetap dapat bermain; semua mati harus masuk status terminal/pending continue yang jelas.
- [ ] Paid Continue: pembelian dibatalkan/gagal = tetap mati; receipt sukses = satu safe respawn; pembelian kedua = satu hak tambahan, bukan auto-dupe. Restart gratis dari Day 1 tetap tersedia tanpa membuka shop.
- [ ] Receipt diulang, pemain disconnect, server crash, dan checkout tertunda tidak mengakibatkan double grant atau pembelian hilang; **tidak memulihkan campaign Day N**. Kewajiban grant diakui melalui entitlement/credit tersimpan, bukan save run.
- [ ] Pemain tak boleh men-trigger respawn dari RemoteEvent tanpa entitlement valid, bahkan jika berusaha spoof Product ID.
- [ ] Order benar, salah, dibatalkan, pelanggan pergi di tengah proses.
- [ ] Batch tidak menghasilkan bahan ekstra atau dupe inventory.
- [ ] Restock 02:00: paket tepat, ekstra, hilang, dua pemain memegang paket bersamaan.
- [ ] Dishwash saat stok mangkuk 0 dan saat ada anomali.
- [ ] Late join/rejoin diblokir untuk in-progress run Day 2–7; disconnect pemain tidak mereset party yang masih hidup; solo exit menutup run; run selanjutnya selalu Day 1.
- [ ] **No-save tests:** keluar saat hidup pada Day 2 atau Day 6 → login lagi selalu Day 1; mati dan keluar → login lagi Day 1; menyelesaikan Day N lalu keluar pada intermission → login lagi Day 1; tidak ada UI resume atau checkpoint.
- [ ] **Continuity tests:** pemain yang tetap tersambung maju Day 1→7 secara normal; sisa party boleh lanjut jika satu anggota disconnect; exit tidak menghasilkan rule-violation death palsu.
- [ ] Low-end device: FPS, memory, network traffic, NPC pathing.

**Deterministic QA matrix:** untuk tiap rule tulis fixture `RXX_safe`, `RXX_violation`, `RXX_concurrent`, `RXX_network_lag`. **Expected violation:** `player.alive=false` pada validasi server pertama yang memenuhi predicate, satu event kematian (idempotent), **tidak ada respawn gratis dalam run itu**. Tambahkan `D1Death_FreeResetD1`, `D6Death_FreeResetD1`, `AliveLogout_ResetD1`, `AliveDisconnect_ResetD1`, `SoloExit_CloseRun`, `PartyMemberExit_OthersContinue`, `IntermissionExit_ResetD1`, `RejoinInProgress_Blocked`, `TeammateAlive_OtherDead`, `PurchaseCancelled`, `ReceiptGranted`, `DuplicateReceipt`, `LateReceipt_GrantCreditNotProgress`, `AllDeadPendingContinue`.

**Playtest questions:** Apakah pemain memahami tugas? Apakah petunjuk anomali terlihat? Apakah kematian langsung disebabkan kesalahan yang masuk akal? Kapan permainan repetitif? Apakah 2 pemain punya peran bermakna? Apa alasan ingin bermain hari berikutnya?

**Metrics to observe [TEST]:** win rate per party size/day, jumlah death by rule, tingkat kesalahan R08/R01 ambiguity, waktu idle, frustasi akibat unfair death, softlock, drop-off, order throughput.

## 18. Risk Register

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Scope terlalu besar | Development macet | Vertical slice 3 rules sebelum membangun semua 9 |
| Repetitive chores | Pemain bosan | Batch cooking/cleaning, variasi meaningful |
| Solo mustahil | Membatasi audience | Player-aware balancing; semua 9 rules tetap aktif |
| Instant death terasa acak | Pemain frustrasi | Cue terbaca sebelum keputusan; deterministic tests; no random false positive |
| R08 kontradiksi R01/R05 | Kematian tidak adil | R01 revisi; alasan refusal bersifat universal dan tervalidasi |
| Day 1 terlalu berat karena 9 rules | Early churn | 9 rules aktif tapi cue lebih mudah, event dipisah dan kerja rutin sedikit |
| NPC/pathfinding macet | Softlock | Waypoints, timeout, state recovery |
| Co-op desync/exploit | Inventory/order rusak, kill false positive | Server authoritative + debounced remote validation |
| Paid Continue terasa pay-to-win/paywall | Pemain berhenti, rating negatif | Death selalu fair; harga transparan, restart Day 1 gratis [LOCKED], uji retensi dan persepsi fairness |
| Sesi 105–126 menit tanpa save | Drop-off karena disconnect/kelelahan, terutama mobile/low-end | Beri info durasi sebelum start, sela intermission in-server, QA stabilitas/performa; keputusan no-save tetap LOCKED |
| Receipt gagal / duplikasi grant | Robux terpotong tanpa respawn, atau exploit | ProcessReceipt + idempotent PurchaseId + persistent entitlement + reconnect tests |
| Gore/branding terlalu eksplisit | Distribusi/identitas proyek berisiko | Art orisinal, horror implisit, tinjau kebijakan platform |

## 19. Decision Log & Change Control

| Date | Decision ID | Question | Decision | Rationale | Owner | Status |
|---|---|---|---|---|---|---|
| 2026-12-19 | DEC-005 | Jumlah rule | 9, sama dari Day 1 sampai Day 7 | User requirement | Design owner | LOCKED |
| 2026-12-19 | DEC-006 | Hukuman rule violation | Instant death untuk pelaku, tanpa warning; **respawn hanya via paid continue setelah death** | User requirements (updated) | Design owner | LOCKED |
| 2026-12-19 | DEC-007 | R08 Equal Treatment | Dilarang diskriminasi bentuk/wujud; refusal valid berbasis rule boleh | User requirement + conflict-resolution | Design owner | LOCKED |
| 2026-12-19 | DEC-008 | R01 Reflection | Hapus kewajiban kuah bening; tetap layani, jangan menatap mata lama | Menyelaraskan R01 dengan R08 | Design owner | LOCKED (parameter gaze [TEST]) |
| 2026-12-19 | DEC-009 | R09 Unclaimed Order | Phantom printer ticket tanpa customer/order sah harus di-VOID | Pilihan rule tambahan yang didelegasikan user | Design owner | LOCKED (detail cue [TEST]) |
| 2026-12-19 | DEC-010 | Progressive difficulty | Hari meningkat pada kompleksitas, bukan unlock 9 rules | User requirement | Design owner | LOCKED |
| 2026-12-19 | DEC-011 | Vertical slice rule set | R08, R02, R03 terlebih dahulu | Menguji NPC+restock+grinder | Design owner | TEST |
| [date] | DEC-001 | Perspektif kamera | [TBD] | [Alasan] | [Name] | OPEN |
| 2026-12-19 | DEC-002 | Durasi shift nyata | **15–18 menit/shift**; total **105–126 menit/7 hari** | Koreksi eksplisit user: kembali ke durasi awal | Design owner | LOCKED target / TEST pacing |
| 2026-12-19 | DEC-012 | Paid Continue | Robux required untuk respawn melanjutkan run sama setelah mati; pembelian bisa berulang | User requirement | Design owner | LOCKED |
| 2026-12-19 | DEC-013 | Purchase type | Developer Product + server receipt processing | Roblox recurring purchase implementation | Design owner | PROPOSED |
| 2026-12-19 | DEC-014 | Free restart after death | **Semua kematian D1–D7 harus restart gratis dari Day 1** jika tidak membeli Paid Continue; tidak ada retry Day terakhir | User requirement + permadeath | Design owner | LOCKED |
| 2026-12-19 | DEC-015 | Campaign length target | **105–126 menit untuk 7 shift**, tanpa retry atau intermission | Turunan dari 15–18 menit × 7; bukan kampanye sekitar satu jam | Design owner | LOCKED target / TEST pacing |
| 2026-12-19 | DEC-016 | Campaign save policy | **Tidak ada save progress, checkpoint, resume, maupun rejoin untuk solo/co-op**; keluar/disconnect = progres pemain hangus; run baru Day 1 | User requirement: development sederhana dan konsekuensi session run | Design owner | LOCKED |
| 2026-12-19 | DEC-017 | Party exit handling | Pemain yang keluar kehilangan run sendiri; anggota lain dapat terus main | Co-op tidak otomatis gagal akibat satu pemain keluar | Design owner | LOCKED design / TEST implementation |
| 2026-12-19 | DEC-018 | Monetization exception | Hanya ledger purchase/entitlement wajib durable; **tidak menyimpan progress campaign** | Integritas pembelian tanpa gameplay save | Design owner | REQUIRED / TEST |
| 2026-12-19 | DEC-003 | Death scope co-op / next day | Pemain mati tanpa Paid Continue mulai run Day 1 baru; pemain hidup di party lama boleh lanjut. **Tidak ada rejoin ke run yang ditinggalkan** | Hak progres per pemain + no-save policy | Design owner | LOCKED |
| [date] | DEC-004 | Solo scaling | [TBD] | Solo tetap feasible dengan semua 9 rules | [Name] | OPEN |

**Change procedure:** buat issue → dampak gameplay/scope dicatat → update GDD + affected system spec → ubah versi dan tambahkan acceptance test. **Kesembilan identitas rule LOCKED; perubahan rules harus dicatat sebagai revisi desain, bukan variasi hari.**

## 20. Sprint Ticket Template

```markdown
### TASK-[ID] — [Judul]
Type: Feature / Asset / Bug / Polish / QA
Priority: P0 / P1 / P2
Owner: [Nama]
Milestone: [M0...M7]
Dependencies: [ID / none]
Description: [apa yang dibuat; bukan sekadar fitur umum]
Acceptance Criteria:
- [ ] [perilaku yang bisa diuji]
- [ ] [edge case]
- [ ] [server validation, jika relevan]
Test Steps: [langkah untuk reproduce]
Evidence: [video / screenshot / log]
Status: Backlog / Doing / Review / Done
```

## 21. Current Open Questions (prioritas sebelum coding)

1. Perspektif first-person atau third-person? Apakah ada switching?
2. Bagaimana pacing target **15–18 menit/shift** (105–126 menit untuk 7 hari) setelah 9 rules, cooking, cleaning, dan restock diuji?
3. **[LOCKED]** Mati di hari apa pun → Paid Continue **hanya di sesi aktif** atau start Day 1 gratis. Exit/disconnect (walaupun hidup) → Day 1, tanpa resume. `[TEST]` safe spawn, party wipe, receipt terlambat sebagai credit (bukan progress).
4. Inventori dan uang tim atau per pemain?
5. Jumlah maksimal pelanggan simultan tanpa solo softlock?
6. Bagaimana cue visual/audio final untuk **R09 Unclaimed Order** agar tidak tertukar dengan tiket valid?
7. Ambang R01 kontak mata, batas respons R03, dan indikator R04 yang dapat diuji secara deterministik?
8. Apakah restock tidak selesai hanya penalti operasional, sedangkan **menerima paket ekstra** death rule R02?
9. Bagaimana `partyRun` dan status anggota dikelola sepenuhnya in-memory saat seorang keluar/mati, sementara rekan yang hidup lanjut ke hari berikutnya?
10. Apakah scheduler minimum satu encounter/shift untuk tiap rule masuk akal dalam **15–18 menit** dengan ruang bernapas, tanpa menonaktifkan rules?

**Jawaban pertanyaan lama "2–3 rules paling baik sebagai vertical slice":** pilih **R08 Equal Treatment + R02 Manifest + R03 Grinder**. Ini bukan jumlah aturan final. Ini hanya urutan implementasi mekanik untuk memvalidasi *one playable night*.

---

**Paid Continue open questions:** harga Developer Product [TBD]; batas waktu purchase jika seluruh pemain mati [TBD]; receipt valid setelah sesi selesai harus diterjemahkan menjadi *unused continue credit* yang aman [TBD/TEST], **bukan resume Day lama**; restart run baru Day 1 gratis [LOCKED]; aksesibilitas pemain muda, fairness, dan transparansi harga [TEST].

### Cara memakai dokumen ini
1. Mulai dari Section 21: selesaikan parameter teknis [TBD] yang menghambat MVP; catat di Section 19. Identitas R01–R09 sudah LOCKED.
2. Tetapkan kesembilan rule berlaku D1–D7; bangun 3 rule untuk vertical slice dahulu, **bukan** menetapkan hanya 3 rule untuk game rilis. Bekukan `M0` lalu buat graybox.
3. Setiap rule wajib punya spesifikasi trigger, observable cue, input, safety path, instant-death condition, dan deterministic test.
4. Ubah satu variabel balancing per sesi playtest; kumpulkan bukti dan revisi angka.
5. Semua aset Blender final hanya diproduksi setelah ukuran dan interaction socket diuji di graybox.
