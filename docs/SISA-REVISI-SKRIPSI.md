# Sisa Revisi Skripsi Bab 1–3

Disusun 16 November 2026, diperbarui 28 Desember 2026.

**File terbaru: `SportSpace_Bab 1-5 Highlight hijau_7.docx` (4 Desember 2026).** Mulai sekarang, sunting file ini.

**Masukan dosen pembimbing 7 Desember 2026** (UML sinkron sesuai Dennis, benang merah masalah sampai saran, dan proofreading bergiliran) beserta rencana kerjanya ada di **`docs/MASUKAN-DOSEN-7-DES-2026.md`**. Mulai dari sana.
- `_7` dibuat dari `_6` (tangkapan layar Gambar 4.3 dan 4.4 diambil ulang, lihat 1e). `_6` dibuat dari `_5` (rancangan UI dipangkas ke modul utama, lihat 1d). `_5` dibuat dari `_4` (23 November 2026, Bab 1–5). `_4` dibuat dari `_3` ditambah Bab 4 dari teman.
- `_3` dibuat dari `_2`. `_2` sendiri dibuat dari file revisi Martin (`SportSpace_Revisi Bab 1-3 Highlight hijau.docx`, 11 November 2026).
- File-file lama tidak diubah, jadi semuanya bisa dipakai sebagai pembanding.
- Semua perubahan baru distabilo hijau.

**Keputusan 21 November 2026: Forum masuk skripsi (jalur a)**, sudah disetujui Pak Gintoro.

**Status:** semua teks Bab 1–3 sudah dicocokkan dengan kode aplikasi (bagian 1). Sejak masukan dosen 7 Desember, sisa kerjanya dirangkum di bagian **"Sisa kerja per 21 Desember 2026"** tepat di bawah ini. Nomor dalam kurung merujuk ke `PRD.md` §14.

---

## Sisa kerja per 21 Desember 2026 (mulai dari sini)

Ini ringkasan untuk seluruh tim. Rincian setiap butir ada di `docs/MASUKAN-DOSEN-7-DES-2026.md` bagian 6 ("Langkah kerja"). Kalau ada butir yang selesai, centang di sini **dan** di sana.

### A. Letak gambar acuan diagram (untuk dibagikan)

Ke-14 diagram sudah dibuat sebagai **gambar acuan** dan sudah dicocokkan dengan spesifikasi, kode, dan Tabel 3.15. Gambar acuan **bukan gambar final**: semuanya tetap digambar ulang di Visual Paradigm (langkah 3), lalu hasil ekspor VP itulah yang ditempel ke skripsi.

- **Folder:** `docs/uml/png/` di repo SportSpace. Di laptop Galih: `C:\Users\galih\SportSpace\docs\uml\png\`.
- **Cabang git:** `dokumen/diagram-acuan-uml`. Kalau di GitHub belum terlihat, berarti cabangnya belum di-push.
- **Isi setiap kotak dan aturan notasi:** `docs/SPESIFIKASI-UML.md`. Gambar acuan dibaca berdampingan dengan spesifikasi ini.
- **Sumber teks gambar:** `docs/uml/*.puml` dan `docs/uml/*.dot`. Kalau ada yang diubah, buat ulang gambarnya dengan `bash docs/uml/render.sh`.

| Berkas di `docs/uml/png/` | Gambar di skripsi (nomor di `_7`) | Keterangan |
|---|---|---|
| `fc1-kerangka-berpikir.png` | 3.1 Diagram Alir Kerangka Berpikir Penelitian | Mengganti |
| `fc2-pencarian-lapangan.png` | 3.2 Flowchart Fitur Pencarian Lapangan Berbasis LBS | Mengganti |
| `fc3-pencarian-rekan.png` | 3.3 Flowchart Fitur Pencarian Rekan Bermain | Mengganti |
| `fc4-solusi3-reservasi.png` | Flowchart Fitur Informasi Lapangan Terpusat dan Reservasi | **Baru**, masuk sesudah 3.3 |
| `3.4-use-case.png` | 3.4 Use Case Diagram | Mengganti |
| `ad1-mencari-lapangan.png` | 3.5 Activity Diagram Use Case Mencari Lapangan Terdekat | Mengganti |
| `ad2-bergabung-aktivitas.png` | 3.6 Activity Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung | Mengganti |
| `ad3-reservasi.png` | Activity Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi | **Baru**, sesudah 3.6 |
| `3.7a-class-model.png` | 3.7 (a) Class Diagram: kelas Model | Mengganti |
| `3.7b-class-mvvm.png` | 3.7 (b) Class Diagram: kelas MVVM | **Baru** |
| `sd1-mencari-lapangan.png` | 3.8 Sequence Diagram Use Case Mencari Lapangan Terdekat | Mengganti |
| `sd2-bergabung-aktivitas.png` | 3.9 Sequence Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung | Mengganti |
| `sd3-reservasi.png` | Sequence Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi | **Baru**, sesudah 3.9 |
| `3.20-erd.png` | 3.20 Entity Relationship Diagram (ERD) Aplikasi | Mengganti. **Pakai `docs/uml/vp/png/3.20-erd.png`** (28 Des, bentuk tabel biru): 11 entitas, 23 relasi, dan semua atribut. Gambar acuan di folder ini masih versi Chen lama |

Nomor gambar di tabel ini masih nomor `_7`. Karena ada gambar baru, nomor gambar Bab 3 akan bergeser mulai Use Case Diagram. Nomor akhirnya ditetapkan sekaligus saat penomoran ulang (temuan F).

Catatan saat menggambar ulang di VP:
- *Guard* di Sequence Diagram diketik **tanpa kurung siku** (misalnya `kuota penuh`), karena VP menambahkan kurungnya sendiri.
- Penomoran pesan Sequence Diagram harus datar (1, 2, 3, …), bukan bertingkat seperti 1.2.1.
- `notifyListeners()` digambar sebagai panah ke ViewModel itu sendiri, bukan ke Screen.
- Di `3.7a`, dua angka di dekat BookingModel bertumpuk sehingga terbaca "0. 10..*". Isi yang benar: `0..1` untuk *merujuk (refId)* dan `0..*` untuk *dipesan*.
- Sesudah menggambar, jalankan daftar periksa di SPESIFIKASI-UML 5.6 (Sequence) dan 6.5 (flowchart).

### B. Daftar sisa kerja

Galih dan tim:
- [ ] **Menggambar ulang 14 diagram di VP** (langkah 3), memakai gambar acuan di atas. Ekspor PNG berlatar putih.
  - 28 Des: **4 flowchart (3.1, 3.2, 3.3, dan Solusi 3) tidak lagi digambar di VP.** Atas permintaan Galih, Claude membuatnya di draw.io: `docs/uml/drawio/flowchart-sportspace.drawio` (4 halaman, bisa diedit) beserta PNG siap tempel di folder yang sama. Menunggu ditinjau Galih. Sisa yang digambar di VP: 10 diagram.
  - 28 Des: **10 diagram sisanya sudah dibuat Claude langsung di VP**, mengikuti gambar acuan: `docs/uml/vp/sport-space-uml-biru.vpp` (bisa diedit di VP) dan 10 PNG siap tempel di `docs/uml/vp/png/`. Nama berkasnya sama dengan tabel di atas. **Disetujui Galih 28 Des.** Butir ini dicentang sesudah 4 flowchart juga disetujui dan ke-14 gambar ditempel ke docx.
- [ ] **Membaca draf SPESIFIKASI-UML bagian 2–6**, lalu memutuskan A6-4 (perlu tidaknya subbab teori flowchart di Bab 2) (langkah 2).
- [ ] **Meninjau ulang keputusan 21 Desember** yang diambil mengikuti saran Claude:
  - ~~ERD Chen dengan atribut penting saja dan *partial key*.~~ Diganti 28 Des menjadi ERD bentuk tabel dengan semua atribut;
  - frasa "wawancara pengelola lapangan" dihapus dari Gambar 3.1.
- [x] ~~**Wawancara pemilik lapangan** (1g, langkah 5).~~ Dibatalkan 28 Des: tidak diperlukan (Galih). Gantinya, Claude melunakkan klaim dari sisi pemilik lapangan di 1.4.2 dan 3.2.1 saat membuat `_8`. Gambar 3.1 tetap tanpa frasa wawancara.
- [ ] **1b:** hapus *post* forum foto SSD. Akun "andri Sw" **jangan dihapus**.
- [ ] **1e:** cocokkan 9 kutipan Dennis dengan bukunya (hlm. 122, 123, 132, 177, 178, 205, 206, 211, 248). Cek juga apakah buku itu membahas ERD dan notasi *crow's foot*; sumber ini dibutuhkan untuk Tabel 2.5 yang baru.
- [ ] **1f:** putuskan keterangan gambar "Rancangan Halaman …" (C8).
- [ ] **Data lapangan** (langkah 7):
  - SUS dan pernyataan pemecahan masalah ke 20–30 responden;
  - Black Box ulang di APK final dan HP fisik (kasus uji baru B16, BB-42, BB-49);
  - isi bagian [ISI TIM] di Tabel 4.2.

Claude:
- [ ] **Revisi teks menjadi `_8`** (langkah 4): Bab 2, benang merah Bab 1–3, teks UML, Bab 4 (B11, B15, B16), proofreading C1–C24, dan penomoran ulang. Termasuk perubahan ERD yang ditemukan saat membuat gambar acuan:
  - Tabel 3.15: tambah entitas Favorit dan atribut `olahragaFavorit`/`lokasiDefault` di Users;
  - Tabel 3.15 kolom Relasi: tambah "memiliki slot", "mengikuti", dan "menyimpan", lalu ganti "memiliki banyak Booking" menjadi "dipesan". Kalimat pengganti untuk relasi mitra–Booking ada di bagian C;
  - kalimat "sepuluh entitas" menjadi "sebelas", dan kotak kuning Gambar 3.20 dihapus;
  - Tabel 2.5: ganti notasi Chen menjadi *crow's foot* (rinciannya di langkah 4 MASUKAN; sumbernya menunggu 1e).
- [x] **Warna dan desain 9 diagram VP lain** (28 Des sore): disamakan dengan template lama di `_7` (isi biru RGB(122,207,245), garis hitam, latar putih, tata letak lama) dengan isi yang terbaru. Menunggu ditinjau Galih. Yang ditempel ke `_8`: 10 PNG di `docs/uml/vp/png/`. Yang diedit di VP: `docs/uml/vp/sport-space-uml-biru.vpp` (berisi ke-10 diagram, termasuk ERD tabel). `sport-space-uml.vpp` adalah versi putih lama, jangan dipakai lagi.
- [x] **Tata letak Gambar 3.4** (30 Des, disetujui Galih): Mitra dipindah ke kiri di bawah Pengguna, dan dua use case-nya dikelompokkan di paling bawah. PNG dan `.vpp` di `docs/uml/vp/` sudah diperbarui. Di Word, pasang selebar sekitar 12 cm (tinggi sekitar 16 cm).
- [x] **Ukuran SD-2 dan SD-3** (diputuskan 28 Des, jawaban yang disampaikan Galih): tetap **satu gambar utuh** per diagram, tidak dipecah. Tulisannya kecil di halaman cetak, jadi file `.vpp` ikut dicantumkan di berkas skripsi.
- [ ] **Menyiapkan file diagram untuk berkas skripsi** (setelah nomor gambar `_8` final): serahkan `docs/uml/vp/sport-space-uml-biru.vpp` (10 diagram) dan, untuk 4 flowchart, `docs/uml/drawio/flowchart-sportspace.drawio`. Nama diagram di dalam `.vpp` masih memakai nomor `_7` (misalnya "Gambar 3.4"), jadi samakan dulu dengan nomor `_8`.
- [ ] **Rekap kuesioner pra-penelitian** (langkah 6): B2 dan B4, beserta tabel/grafik dan lampiran instrumen.
- [ ] **Melengkapi Bab 4–5** setelah data lapangan masuk (langkah 8).
- [x] **Tugas kode K7** (28 Des): ganti nama `id` menjadi `postId`/`komentarId` di model Forum, dan `toMap()` menjadi `toFirestore()` (SPESIFIKASI-UML 4.5). Tanpa ini, Class Diagram tidak sama dengan kode. Di-commit di cabang sendiri, dan merge-nya oleh integrator.
- [x] **Tombol Buka Pengaturan** (28 Des): posisi dicek ulang saat pengguna kembali dari Pengaturan. Perlu dicoba di HP fisik, dan APK perlu dibangun ulang supaya perubahan ini ikut dipakai responden.

Bersama:
- [ ] **Proofreading bergiliran** atas `_8` lengkap (langkah 9).
- [ ] **Kirim ke Pak Gintoro** dengan stabilo masih ada (langkah 10).

### C. Catatan untuk `_8` dari pencocokan diagram dengan aplikasi (28 Desember 2026)

Diagram sudah diperbaiki mengikuti aplikasi. Kalimat di `_7` berikut belum ikut berubah, jadi diganti saat membuat `_8`. Kalimat penggantinya masih usulan dan boleh dipoles.

| Letak di `_7` | Kalimat sekarang | Diganti menjadi |
|---|---|---|
| Teks di bawah Gambar 3.2 | "…dimulai ketika pengguna membuka aplikasi dan memberikan izin akses lokasi. Sistem kemudian mengambil koordinat GPS pengguna…" | "…dimulai ketika pengguna membuka tab Home. Sistem memeriksa GPS, lalu meminta izin akses lokasi bila belum diberikan. Jika GPS mati atau izin ditolak, sistem memakai lokasi default pengguna. Jika lokasi default belum diatur, sistem menampilkan pesan "Lokasi belum aktif" beserta tombol Buka Pengaturan. Setelah posisi diperoleh, sistem mengambil data lapangan…" |
| Subbab 3.3.1, alur fungsi pencarian lapangan (sebelum Tabel 3.4) | "…diawali dengan permintaan izin akses lokasi kepada pengguna. Jika izin diberikan, sistem mengambil koordinat GPS…" dan "Jika izin lokasi ditolak, pengguna diarahkan untuk mengaktifkan lokasi secara manual melalui pengaturan perangkat." | "…diawali dengan pemeriksaan GPS. Jika GPS aktif, sistem meminta izin akses lokasi bila belum diberikan, lalu mengambil koordinat GPS…" dan "Jika GPS mati atau izin lokasi ditolak, sistem memakai lokasi default pengguna, atau mengarahkan pengguna ke pengaturan perangkat bila lokasi default belum diatur." |
| Teks di bawah Gambar 3.3 | "…memilih aktivitas yang sesuai, lalu mengirimkan permintaan bergabung. Pemilik aktivitas menerima notifikasi…" | "…memilih aktivitas yang sesuai, lalu menekan Gabung untuk mengirimkan permintaan bergabung. Tombol Gabung tidak ditampilkan pada aktivitas buatan sendiri atau yang sudah diikuti. Pembuat aktivitas menerima notifikasi…", ditambah kalimat bahwa kuota diperiksa sebelum pemohon ditambahkan |
| Tabel 3.15, baris Users, kolom Relasi | "Users ber-role mitra memiliki banyak Lapangan dan mengonfirmasi Booking" | "Users ber-role mitra memiliki banyak Lapangan dan mengelola banyak Booking" |
| Tabel 3.15, baris Booking, kolom Relasi | "dikonfirmasi oleh Users ber-role mitra" | "dikelola (dikonfirmasi atau ditolak) oleh Users ber-role mitra" |
| Gambar 3.7 | Satu gambar | Dua gambar dengan satu nomor: **(a) kelas Model** (`3.7a`) dan **(b) kelas MVVM** (`3.7b`). Keduanya dipasang, bukan dipilih salah satu. Teksnya memakai kalimat di SPESIFIKASI-UML 4.4 |

---

## Sebelum mulai (wajib dibaca, termasuk oleh asisten AI)

### Yang sengaja TIDAK diubah
Bagian berikut terlihat "kurang" bila dibandingkan dengan aplikasi, tetapi memang keputusan tim. Jangan ditambahkan atau diubah:

- **Favorit, olahraga favorit, dan lokasi default** tidak disebut di Bab 3 (ERD, use case, tabel UI). Itu sebabnya statistik Profil di Tabel 3.10 hanya menyebut pemesanan dan aktivitas, walaupun aplikasi juga menampilkan jumlah favorit.
- **Fitur pemanis tidak dijadikan use case, diagram, atau subbab baru di Bab 3** (arahan Pak Gintoro, 5 November 2026): lencana, WhatsApp dan bagikan, filter dan urutkan Home, blokir slot, promo, produk tambahan, ubah jadwal, aktivitas privat, balasan mitra, pengingat jadwal, mode gelap, cari rekan dari booking, riwayat main. Yang sudah tertulis dipertahankan, tetapi jangan ditambah lagi.
- **Pengecualian: Forum.** Sejak 21 November 2026 Forum masuk skripsi, lengkap dengan use case, rancangan layar, dan entitas ERD. Activity Diagram Forum **sengaja tidak dibuat**, karena fitur rating pun tidak punya.
- **Navigasi bawah 5 tab:** Home · Map · Teman · Profil · Forum.
- **Sumber data:** direktori pemesanan daring yang diverifikasi manual melalui Google Maps, ditambah lapangan mitra. Jangan menulis Google Places API, observasi langsung, maupun konfirmasi telepon.
- **Urutan bawaan hasil pencarian murni jarak (Haversine).** Rating hanya informasi.
- **Firebase Storage tidak dipakai.** Foto lapangan berupa URL eksternal. Foto profil dan gambar post forum disimpan sebagai Base64 di Firestore.
- **Nama atribut** ditulis persis seperti di kode (`lapanganId`, `jamBuka`, `peserta`, dan seterusnya; `createdAt` pada Forum memang berbahasa Inggris di kode).
- **Rating antar-pengguna, chat, dan payment gateway** tidak dibangun. Forum bukan chat.

### Aturan saat menyunting docx
1. Jangan mengubah atau menghapus gambar, kecuali saat menempel gambar pengganti (setelah itu hapus kotak kuningnya).
2. Jangan menghapus stabilo sebelum disetujui Pak Gintoro.
3. Jangan mengarang atau mengganti referensi tanpa membuka sumber aslinya.
4. Beri stabilo hijau pada setiap teks yang diubah atau ditambah, dan simpan sebagai file baru.

---

## 1. Sudah dikerjakan (21 November 2026)

### 1a. File `_2`: Forum dan sisa revisi teks

| Bagian | Perubahan |
|---|---|
| Bab 1.3 | Forum komunitas sebagai fitur pendukung; forum publik, bukan percakapan pribadi; foto profil dan gambar post forum sebagai Base64 |
| Bab 2.9 | Kalimat Base64 (dua tempat): foto profil dan gambar post forum |
| Tabel 3.1 | Sprint 4 ditambah forum komunitas |
| 3.2.2 | Kebutuhan fungsional ke-8: forum komunitas |
| 3.3.1 | Deskripsi jenis pengguna; "enam fungsi utama"; Tabel 3.3 baris 6 Forum Komunitas; narasi fungsi forum |
| Tabel 3.4 | Firestore dan image_picker menyebut gambar post forum; kalimat OSM dirapikan |
| Use case dan Class Diagram | Narasi dan kotak Gambar 3.4 dan 3.7 ditambah Forum |
| Rancangan UI | Paragraf pembuka, Tabel 3.6 dan 3.7, serta kotak 3.11 dan 3.12: navigasi 5 tab |
| **Subbab j (baru)** | Perancangan Halaman Forum: Gambar 3.19–3.21 (kotak "GAMBAR BELUM ADA") dan Tabel 3.14–3.16 |
| ERD | **Nomor bergeser:** Gambar 3.19 → **3.22**, Tabel 3.14 → **3.17**. Ada 10 entitas, termasuk atribut salinan nama dan `diblokirOleh`, ditambah paragraf penjelasan denormalisasi |
| Kotak gambar | Isi kotak 3.15 diganti; kotak baru di bawah Gambar 3.3, 3.6, dan 3.14 |

### 1b. File `_3`: semua teks dicocokkan dengan kode

Yang dicocokkan:
- setiap nama kelas dan metode di Bab 3;
- setiap atribut Tabel 3.17 terhadap data yang disimpan model ke Firestore;
- setiap baris Tabel 3.5–3.13 terhadap layar aplikasi;
- narasi alur, sequence, dan klaim Bab 1–2 tentang aplikasi.

Yang ternyata tidak cocok, lalu dibetulkan:

| Letak | Sebelum → sesudah |
|---|---|
| Tabel 3.6 (Header Home) | "lokasi saat ini" → "nama wilayah penelitian (Tangerang Selatan)", sesuai teks tetap di aplikasi. Kotak 3.11 ditambah keterangan header |
| Tabel 3.8 (Nama & Rating) | "jarak dari posisi pengguna" dihapus: layar Detail Lapangan tidak menampilkan jarak |
| Tabel 3.8 dan kotak 3.13 | Label tombol "Lihat di Peta" → "Lihat di peta" (sama dengan aplikasi) |
| Tabel 3.9 (Form Buat Aktivitas) | Ditambah jenis aktivitas, tingkat kemampuan, dan biaya per orang (opsional) |
| Tabel 3.10 (Menu Informasi) | "Tentang Aplikasi" → "Tentang" |
| Kotak Gambar 3.8 | Partisipan `HomeView` → `HomeScreen` (nama kelas sebenarnya) |
| Narasi Class Diagram | Haversine "pada kelas utilitas" → "fungsi utilitas tersendiri, yaitu `hitungJarakHaversine()`" |
| Narasi Gambar 3.2 | Marker membuka kartu ringkas; detail dibuka lewat tombol "Lihat" |
| Bab 2.8 dan 2.10 | Daftar data ERD dan daftar fitur yang diuji Black Box ditambah forum |
| Bab 2.12 | Nama menu persis: "Filter & Urutkan" |
| Referensi | "Puryanto et al." → "Puryanto dan Akbar (2025)" di teks dan daftar pustaka; Hermawan & Suharso ditambah halaman 1971–1981 dan DOI; Atsani et al. ditambah halaman 41–54 |

Hasil pemeriksaan: Word membuka `_3` tanpa pesan perbaikan; 93 halaman; semua gambar tidak berubah; diff teks hanya berisi perubahan di atas.

### 1c. File `_5`: rancangan UI Figma (4 Desember 2026)

Sebelas rancangan UI Bab 3 dibuat ulang di file Figma baru **"SportSpace — Rancangan UI Bab 3"** (https://www.figma.com/design/tp9dzXJNYmCqNToUBM2HWa, tim "Galih's team"), lalu ditempel ke `_5`. Kotak kuningnya dihapus.

| Gambar | Keterangan |
|---|---|
| 3.11 Home, 3.13 Detail Lapangan, 3.14 Cari Rekan | Gambar lama diganti sesuai kotak instruksi |
| 3.15 Profile | Dua layar berdampingan: (a) bagian atas, (b) setelah digulir. Profil di aplikasi berupa satu halaman panjang, jadi semua elemen Tabel 3.10 tidak muat dalam satu layar |
| 3.12 Map, 3.16 Login, 3.17 Registrasi, 3.18 Dashboard Mitra, 3.19 Forum, 3.21 Detail Post | Gambar baru |
| 3.20 Buat/Edit Post | Dua layar berdampingan: (a) mode buat, (b) mode edit |

Aturan yang dipakai saat menggambar:
- **Hanya elemen yang ada di tabel dan kotak instruksi yang digambar.** Fitur pemanis yang tidak disebut di Bab 3 sengaja tidak ikut, misalnya "Punya kode?", ikon Filter & Urutkan di Home, tombol WhatsApp, Ubah Jadwal, dan lencana.
- Label dan susunan diambil dari kode (`app_strings.dart` dan layar masing-masing). Warna dari `app_colors.dart` dan `app_palette.dart`. Ukuran frame 390 × 844, sama dengan Figma lama "App Skripsi - Sport Field Finder".
- Contoh data memakai nama lapangan dan pengguna **fiktif** ("GOR Cempaka Mas", "Kevin Tiofan", seperti rancangan lama), supaya rating dan ulasan karangan tidak menempel ke tempat usaha nyata. Tanggal, jam, harga, dan jumlah pemain dibuat saling konsisten antarlayar.
- Emoji memakai font **Noto Emoji** (satu warna). Renderer ekspor Figma tidak bisa menggambar emoji berwarna.

Di docx: keterangan Gambar 3.11 diberi stabilo hijau sebagai penanda gambarnya diganti. Keterangan lain sudah berstabilo sebelumnya. Teks keterangan tidak diubah. Nomor halaman Daftar Isi BAB IV sampai DAFTAR PUSTAKA bergeser +6 (diisi dari tata letak Word, 73 entri dicek cocok).

Hasil pemeriksaan: Word membuka `_5` tanpa pesan perbaikan; 137 halaman; diff teks terhadap `_4` hanya berisi isi 11 kotak kuning yang dihapus dan 30 nomor halaman Daftar Isi.

### 1d. File `_6`: rancangan UI hanya modul utama (4 Desember 2026)

Keputusan tim: rancangan UI Bab 3 cukup memuat halaman utama tiap modul. Sub-halaman Forum dikeluarkan. Daftar akhirnya sama dengan daftar yang diminta sejak awal: Splash, Home, Map, Detail Lapangan, Cari Rekan, Profile, Login, Registrasi, Dashboard Mitra, dan Forum (Gambar 3.10–3.19).

| Letak | Perubahan |
|---|---|
| Subbab j (Forum) | **Dihapus:** paragraf pengantar, Gambar 3.20, dan Tabel 3.15 (Buat/Edit Post), serta paragraf pengantar, Gambar 3.21, dan Tabel 3.16 (Detail Post). Halaman Forum (Gambar 3.19, Tabel 3.14) tetap |
| Pengantar subbab j | Kalimat "Rancangan forum terdiri atas tiga halaman…" diganti satu kalimat: tombol "+" membuka *form* Buat *Post*, kartu membuka Detail *Post* (isi lengkap dan komentar, edit/hapus oleh pembuatnya) |
| Paragraf pembuka 5. Perancangan UI | "serta halaman Forum beserta halaman Buat/Edit Post dan Detail Post" → "serta halaman Forum". *Form* penulisan *post* forum ditambahkan ke kalimat "*form* … dirancang sebagai halaman *form* atau modal yang dibuka dari halaman induknya", sejajar dengan *form* pemesanan dan rating yang juga tidak digambar |
| ERD | **Nomor bergeser:** Gambar 3.22 → **3.20**, Tabel 3.17 → **3.15** (keterangan, kotak kuning, dan dua rujukan di teks) |
| Daftar Isi | BAB IV sampai DAFTAR PUSTAKA bergeser −4 (73 entri dicek cocok) |

Aturan Forum dari tabel yang dihapus tetap tercatat di Bab 3: kebutuhan fungsional ke-8, Tabel 3.3 baris Forum Komunitas (validasi isi dan batas 500 KB), narasi fungsi forum, dan use case. Gambar 4.10 di Bab 4 (tangkapan layar Forum, Buat/Edit Post, dan Detail Post) tidak diubah, karena Bab 4 memperlihatkan implementasi.

Penghapusan tidak meninggalkan jejak di docx. Yang distabilo hanya kalimat pengganti dan nomor baru. Frame 3.20 dan 3.21 masih ada di file Figma sebagai arsip.

Hasil pemeriksaan: Word (lewat COM) membuka, menyimpan, dan mengekspor `_6` ke PDF tanpa galat; 133 halaman; urutan dan isi semua gambar lain sama persis dengan `_5` (dicek dari hash berkas); diff teks hanya berisi perubahan di atas.

### 1e. File `_7`: tangkapan layar Gambar 4.3 dan 4.4 diambil ulang (4 Desember 2026)

Kedua gambar diambil dari **APK rilis** yang dibangun dari `main` (commit `1a727b8`, 4 Desember 2026), di emulator `sportspace_pixel`, dengan akun **Pengguna Uji**, mode terang, dan GPS menyala di Binus Alam Sutera (−6,2214; 106,6520), titik acuan yang sama dengan `SEED-DATA.md` dan uji Haversine.

| Gambar | Sebelum | Sesudah |
|---|---|---|
| 4.3 Home | Akun teman ("andri Sw"), spanduk "Memakai lokasi default", jarak sekitar 13.994 km | "Halo, Pengguna Uji", tanpa spanduk, kartu terurut 1,0 → 1,9 → 3,7 → 3,8 (KM7 Mini Soccer, sama dengan angka uji Haversine di Bab 4) → 3,9 km |
| 4.4 Map | Tanpa atribusi OSM | Posisi pengguna, marker berbagai olahraga di Alam Sutera–Serpong, kartu ringkas Hey Beach Padel Club 1,9 km, dan atribusi "© OpenStreetMap contributors" di atas kartu |

- Tinggi gambar sama dengan gambar lama. Keterangan 4.3 dan 4.4 diberi stabilo hijau, dan kedua kotak kuningnya dihapus.
- Gambar 4.3 sebelumnya terpisah dari keterangannya (gambar di halaman 102, keterangan di halaman 103; sudah begitu sejak `_6`). Paragraf gambarnya kini memakai *keep with next*, jadi keduanya selalu satu halaman.
- Daftar Isi tidak berubah (73 entri dicek cocok). Diff teks terhadap `_6` hanya berisi dua kotak yang dihapus. Selain kedua gambar itu, isi dan urutan gambar lain sama persis.
- Kartu ringkas sengaja memakai Hey Beach (1,9 km), bukan The Good Padel Club. Kartu Home selalu menulis km satu desimal (PRD L-04), sedangkan kartu ringkas Map menulis meter di bawah 1 km, sehingga lapangan yang sama tampil "1.0 km" di Home dan "951 m" di Map. Perhitungannya sama (0,95 km), hanya formatnya berbeda.

**Masih ada gambar yang terpisah dari keterangannya** (sudah ada sebelum `_7`, tidak diubah): 2.9 Black Box Testing (gambar di halaman fisik 27, keterangan di 28), 3.5, dan 3.6. Gambar 3.5 dan 3.6 akan diganti diagram baru. Saat menempelnya, aktifkan *keep with next* pada paragraf gambar (Paragraph → Line and Page Breaks).

**Catatan emulator:** setelah dipulihkan dari snapshot lama, `system_server` emulator sempat macet (deadlock di modul GPS virtual saat `geo fix` dikirim berulang), sehingga aplikasi tampak membeku (ANR). Penyebabnya bukan kode aplikasi. Setelah cold boot (`-no-snapshot-load`) dan `geo fix` dikirim **sekali sebelum** aplikasi dibuka, semuanya normal.

---

## 2. Pekerjaan manual yang tersisa (Bab 1–3)

### 2.1 Gambar: diagram (Visual Paradigm, dikerjakan manual oleh tim)

> **Sudah digantikan (21 Desember 2026).** Daftar di bawah ini dibuat sebelum masukan dosen 7 Desember dan hanya disimpan sebagai riwayat. Yang berlaku sekarang adalah gambar acuan dan daftar kerja di bagian "Sisa kerja per 21 Desember 2026" (A dan B) di awal dokumen ini. Contohnya, ERD kini berisi 11 entitas.

Instruksi rinci ada di kotak kuning masing-masing gambar (tinggal 10 kotak). Untuk flowchart dan activity diagram, alur lengkap yang sudah dicocokkan dengan kode ada di `docs/ALUR-PENGGUNAAN-APLIKASI.md`.

**Rancangan UI Figma (3.11–3.19) sudah selesai di `_6`**, lihat bagian 1c dan 1d. Yang tersisa hanya diagram:

| Prioritas | Gambar | Pekerjaan | PRD |
|---|---|---|---|
| 1 | **3.20 ERD** (di `_5` bernomor 3.22, awalnya 3.19) | **Buat ERD sungguhan, 10 entitas sesuai Tabel 3.15.** Gambar sekarang salinan Class Diagram | M1, #39 |
| 2 | 3.5 Activity Pencarian Lapangan | Ganti total (isinya alur cari rekan) | M2 |
| 2 | 3.7 Class Diagram | Gambar ulang sesuai Model/ViewModel/Repository, termasuk kelas Forum | M3 |
| 2 | 3.8 Sequence Pencarian Lapangan | Hapus Google Places API; partisipan `HomeScreen`, `HomeViewModel`, `LocationService`, `LapanganRepository` | M4 |
| 3 | 3.1 Kerangka Berpikir | Sumber data dan "OSMDroid" → "flutter_map" | M5 |
| 3 | 3.4 Use Case | Tiga use case pembatalan + dua use case Forum | M6, #40 |
| 3 | 3.9 Sequence Pencarian Rekan | Ganti "Buka Halaman Kerja" dan "notif push" | M8 |
| 3 | 3.2 Flowchart Pencarian Lapangan | Ejaan "Harvesine" (2 tempat) | M8 |
| 4 | 3.3 Flowchart dan 3.6 Activity Pencarian Rekan | Disarankan, lihat kotaknya | — |

Setelah menempel diagram baru dan mengubah tata letak, perbarui lagi nomor halaman Daftar Isi.

### 2.2 Klaim tentang Anantha Sekoh et al. (2025), dulu tertulis "Mutia et al."
**Sudah dikerjakan di `_3` (21 November 2026):** nama penulis diganti di keenam tempat:
- Bab 1.1;
- Bab 2.13.1;
- Tabel 2.6;
- Tabel 3.2;
- Bab 3.2.2;
- daftar pustaka.

Entri daftar pustaka dipindah ke urutan abjad (setelah Alkodri) dan dilengkapi volume 269, halaman 1220–1228, serta DOI 10.1016/j.procs.2025.09.063. Data penulisnya dari Crossref dan OpenAlex. Para penulis berasal dari BINUS Online.

**Masih perlu dicek manual.** Teks lengkap artikel tidak bisa dibuka otomatis (ScienceDirect menolak akses), jadi pengecekan baru berdasarkan abstrak. Silakan unduh PDF-nya dari ScienceDirect (terbuka, CC BY-NC-ND) lalu cek:

| Letak | Klaim di skripsi | Hasil cek ke abstrak | Usulan bila tidak didukung teks lengkap |
|---|---|---|---|
| Bab 1.1 dan Bab 3.2.2 | Kesulitan menghubungi venue menurunkan minat berolahraga | **Didukung** | — |
| Bab 2.13.1 | "membuktikan bahwa … secara signifikan meningkatkan partisipasi olahraga pengguna dan mengurangi kendala akses ke fasilitas" | **Sebagian didukung.** Kata "signifikan" di abstrak dipakai untuk efisiensi pengelolaan jadwal, bukan partisipasi. Temuan partisipasi berasal dari wawancara 20 responden | "… melalui wawancara terhadap 20 responden menemukan bahwa aplikasi booking lapangan meningkatkan efisiensi pengelolaan jadwal, dan kemudahan akses mendorong partisipasi olahraga, …" |
| Tabel 2.6 kolom Metode/Teknologi | "Mobile App, LBS, Cloud Backend" | **Belum terbukti.** Abstrak hanya menyebut aplikasi mobile, metode agile, dan wawancara | "Mobile App, Agile, wawancara 20 responden" |
| Tabel 2.6 kolom Keterbatasan | "tidak multiolahraga" | **Belum terbukti.** Abstrak menyebut "sports field" secara umum | Hapus "tidak multiolahraga" kalau teks lengkap ternyata mendukung banyak olahraga |
| Tabel 3.2 kolom Anantha Sekoh et al. | LBS ✓, Informasi terpusat ✓, Rating ✗ | **Belum terbukti** dari abstrak | Sesuaikan tanda ✓/✗ dengan isi artikel |

Opsional: tautan Google Cloud (n.d.) dialihkan ke https://docs.cloud.google.com/firestore/quotas.

### 2.3 Daftar Isi dan judul Bab 5
**Sudah dikerjakan di `_4` dan diperbarui lagi di `_5`.** Catatan di bawah ini disimpan sebagai riwayat.
- Perbarui nomor halaman Daftar Isi secara manual (M10). Dokumen bertambah dari 88 ke 93 halaman. Daftar Isi hanya sampai 3.3.2, jadi subbab j tidak perlu ditambahkan, tetapi nomor halaman 3.3.2 dan Daftar Pustaka berubah.
- Di Bab 1.6 (Sistematika Penulisan), ganti "BAB 5 KESIMPULAN DAN SARAN" menjadi **"BAB 5 SIMPULAN DAN SARAN"** supaya sesuai template kampus.

### 2.4 Konsultasi, lalu hapus kotak dan stabilo
1. Konsultasikan semua revisi ke Pak Gintoro (M12). Kirim file `_3` yang masih berstabilo, supaya beliau bisa melihat apa saja yang berubah.
2. Hapus setiap kotak kuning setelah gambar penggantinya ditempel (M9).
3. **Hapus stabilo kuning dan hijau setelah disetujui** (M12). Di Word: pilih semua (Ctrl+A), lalu Home → Text Highlight Color → **No Color**.
4. Bila pembimbing meminta: sitasi untuk definisi Google Maps di paragraf pertama 2.5 (M11). Jangan mengarang referensi.

### 2.5 Perbaikan kode: atribusi OpenStreetMap di peta
**Sudah dikerjakan dan di-push ke `main` (21 November 2026).**
- `map_screen.dart` kini menampilkan "© OpenStreetMap contributors" di pojok kiri bawah peta (widget `_AtribusiOsm`; awalan "flutter_map |" dari widget bawaan package sengaja dibuang karena tidak wajib).
- Atribusi ikut naik saat kartu ringkas muncul, supaya tidak tertutup.
- Mengetuknya membuka `openstreetmap.org/copyright`.
- Teks atribusi ada di `AppStrings.atribusiOsm`.
- `flutter analyze` bersih dan `flutter test` lulus (272 tes).

Sudah dicek di emulator (21 November 2026, diulang setelah awalan "flutter_map |" dibuang):
- Atribusi tampil di mode terang dan mode gelap.
- Saat kartu ringkas muncul, atribusi ikut naik dan tidak tertutup.
- Ketukan pada atribusi membuka `openstreetmap.org/copyright` di Chrome.

Sisa langkah manual: **sudah dikerjakan di `_7`.** Tangkapan layar Map (Gambar 4.4) diambil ulang dan atribusinya terlihat, lihat 1e.

---

## 3. Bab 4–5

Panduan lengkap Bab 4–5 ada di **`docs/PANDUAN-BAB-4-5.md`**. Isinya:
- kerangka sesuai template kampus;
- spesifikasi sistem;
- daftar tangkapan layar;
- pemetaan delapan aturan emas;
- kasus Black Box yang dimasukkan;
- prosedur SUS;
- bukti untuk simpulan;
- daftar keterbatasan dan saran.

Daftar Bab 4–5 yang dulu ada di bagian ini sudah dipindah ke panduan itu.
