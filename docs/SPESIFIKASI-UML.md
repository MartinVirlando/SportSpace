# Spesifikasi UML Sport Space (Langkah 2)

Disusun mulai 8 Desember 2026 untuk menjawab masukan Pak Gintoro 7 Desember (lihat `docs/MASUKAN-DOSEN-7-DES-2026.md`, temuan A).

Dokumen ini menjadi **satu-satunya acuan nama** untuk semua diagram dan teks UML di skripsi:
- Use Case Diagram (3.4);
- Use Case Description;
- Activity Diagram;
- Class Diagram (a)(b);
- Sequence Diagram;
- flowchart 3.2, 3.3, dan Solusi 3;
- keterangan gambar;
- tabel keterlacakan (B8).

Kalau sebuah nama berubah, ubah di sini dulu, baru di diagram dan docx.

**Status:**
- Bagian 1 (kamus) **disetujui Galih 8 Desember 2026**. Keputusan [K1]–[K4] semuanya mengikuti usulan:
  - K1: aktor Pengguna dan Mitra;
  - K2: istilah "reservasi";
  - K3: UC-05 sebagai *include*;
  - K4: Keluar menjadi bagian dari Mengelola Profil.
- Bagian 2–6 sudah ditulis sebagai draf (8 Des) dan menunggu dibaca Galih.
- **21 Des:** VP CE tidak bisa mengimpor PlantUML, dan jalur XML VP sudah ditinggalkan. Untuk itu ke-14 diagram dibuat sebagai **gambar acuan** di `docs/uml/png/`, lalu Galih menggambarnya ulang di VP. Cara kerjanya ada di `MASUKAN-DOSEN-7-DES-2026.md` langkah 3. Petunjuk impor di 1.6, 4, dan 5 tidak berlaku lagi; berkas `.puml` tetap menjadi sumber gambar acuan.
- **28 Des:** 10 diagram UML dan ERD dibuat Claude langsung di VP lewat plugin Open API, dari sumber yang sama dengan gambar acuan. Hasilnya di `docs/uml/vp/`. Empat flowchart ada di `docs/uml/drawio/`. Setelah itu diagram dicocokkan ulang dengan kode, dan lima ketidakcocokan diperbaiki di sini, di gambar acuan, di VP, dan di draw.io (rinciannya di `MASUKAN-DOSEN-7-DES-2026.md` langkah 3).

Sumber yang dicocokkan:
- kode aplikasi (`lib/features`, `lib/models`, `lib/repositories`, label di `app_strings.dart`);
- teks `_7` (3.2.2, 3.2.3, Tabel 3.3, 3.3.2);
- 46 kasus uji Black Box di Tabel 4.9.

---

## 1. Kamus

### 1.1 Aktor

| Aktor | Siapa | Dasar di kode |
|---|---|---|
| **Pengguna** | Pemain olahraga yang memakai aplikasi | `users.role = pengguna`; pilihan peran "Pengguna" di halaman Registrasi |
| **Mitra** | Pemilik lapangan yang bermitra dengan Sport Space | `users.role = mitra`; pilihan peran "Pemilik Lapangan" di Registrasi; "Dashboard Mitra" |

- **[K1] Nama aktor (diputuskan 8 Des): Pengguna dan Mitra**, mengikuti nilai `role`, Dashboard Mitra, dan kalimat kasus uji ("Mitra mengonfirmasi pemesanan"). Saat ini namanya tidak seragam: diagram memakai "User"/"Pemilik", teks memakai "Pengguna Umum"/"Pemilik Lapangan Mitra". Di teks cukup dijelaskan sekali: "Mitra, yaitu akun berperan Pemilik Lapangan (atribut `role` bernilai `mitra`)".
- **Generalisasi:** Mitra → Pengguna (garis bersegitiga kosong mengarah ke Pengguna). Artinya Mitra bisa melakukan semua use case Pengguna. Hal ini sudah tertulis di 3.3.2 hlm. 56 (A1-5).
- **"Pembuat Aktivitas" dan "Pemohon" bukan aktor baru.** Keduanya peran seorang Pengguna dalam satu alur, dan hanya dipakai sebagai nama *swimlane*, misalnya "Pengguna (Pemohon)" dan "Pengguna (Pembuat Aktivitas)". Kata "Pemilik" tidak dipakai untuk aktivitas (A1-1). Label di aplikasi juga "Pembuat".
- **Firebase Firestore bukan aktor di Use Case Diagram**, karena ia bagian dari sistem. Di Sequence Diagram, Firestore digambar sebagai objek `:FirebaseFirestore` (K9, bagian 5.0).
- **Halaman seed data (AdminSeedScreen) tidak dimodelkan.** Itu alat pengembang yang dipakai satu kali sebelum aplikasi digunakan (4.1.7), bukan fungsi untuk pengguna.

### 1.2 Istilah baku

| Pakai | Jangan pakai (di nama use case, judul, keterangan gambar, dan narasi) | Catatan |
|---|---|---|
| **reservasi** | *booking*, pemesanan | **[K2] diputuskan 8 Des.** Sama dengan tombol "Ajukan Reservasi" dan pesan "Reservasi berhasil diajukan". "*Booking*" hanya dipakai untuk nama di kode (`BookingModel`, koleksi `booking`) dan label UI "Booking Masuk". "Pemesanan" hanya untuk label UI "Riwayat Pemesanan" (C24) |
| **aktivitas bermain** | *room*, aktifitas, *match* | Sama dengan `AktivitasBermainModel` |
| **permintaan gabung** | *request*, permintaan bergabung | Sama dengan `PermintaanGabungModel` |
| **rekan bermain** | teman bermain, *partner* | Judul tetap "teman bermain" sampai ditanyakan ke Pak Gintoro (C22) |
| **lapangan mitra** | lapangan partner, venue | |
| ***post*** **forum**, **komentar** | *postingan*, kiriman | *Post* dan *rating* dicetak miring di teks. Di diagram ditulis tegak |
| **menanggapi** (= menerima atau menolak) | *approve*, *accept* | Dipakai untuk permintaan gabung dan reservasi, lihat UC-12 dan UC-20 |
| **notifikasi** (di dalam aplikasi) | *push notification*, notif push | Notifikasi ditulis ke koleksi `notifikasi` lalu dibaca lewat Firestore *listener* (A5-2) |

Pola nama use case mengikuti Dennis: **kata kerja + objek**, bahasa Indonesia, berawalan *me-* (A1-4). Satu use case untuk satu tujuan aktor. Pekerjaan buat, ubah, dan hapus atas objek yang sama digabung sebagai "Mengelola …".

### 1.3 Daftar use case final

Kode masalah: **M1** lapangan, **M2** rekan bermain, **M3** informasi terpusat dan reservasi, **P** pendukung.
**KF** adalah nomor kebutuhan fungsional di 3.2.2 poin 2. KF-1…KF-8 sudah ada di teks. KF-9…KF-11 adalah **usulan tambahan** (B6) yang akan ditulis di langkah 4:
- KF-9: autentikasi, peran akun, dan pengelolaan profil;
- KF-10: notifikasi dalam aplikasi;
- KF-11: pengelolaan lapangan dan tanggapan reservasi oleh mitra.

**F** adalah nomor fungsi di Tabel 3.3.

| ID | Nama use case | Aktor | Relasi | Masalah | KF | F | Kasus uji |
|---|---|---|---|---|---|---|---|
| UC-01 | Mendaftar Akun | Pengguna | — | P | 9 | — | BB-01, 02 |
| UC-02 | Masuk ke Aplikasi | Pengguna | — | P | 9 | — | BB-03, 04 |
| UC-03 | Mencari Lapangan Terdekat | Pengguna | *include* UC-05 | M1 | 1 | 1 | BB-05, 06, 07, 08 |
| UC-04 | Melihat Peta Lapangan | Pengguna | *include* UC-05 | M1 | 3 | 1 | BB-09, 10, 40 |
| UC-05 | Menghitung Jarak Lapangan | — (di-*include*) | — | M1 | 1 | 1 | BB-13 |
| UC-06 | Melihat Detail Lapangan | Pengguna | — | M3 | 2 | — | BB-11, 12, 33, 34, 41 |
| UC-07 | Memberi Rating Lapangan | Pengguna | *extend* UC-06 | M3 | 6 | 4 | BB-21, 22, 23 |
| UC-08 | Mengajukan Reservasi | Pengguna | *extend* UC-06, syarat `[lapangan mitra]` | M3 | 7 | 5 | BB-24, 25 |
| UC-09 | Membatalkan Reservasi | Pengguna | — | M3 | 7 | 5 | BB-38, 28 |
| UC-10 | Membuat Aktivitas Bermain | Pengguna | — | M2 | 4 | 2 | BB-14, 15 |
| UC-11 | Bergabung ke Aktivitas Bermain | Pengguna | — | M2 | 5 | 3 | BB-16 |
| UC-12 | Menanggapi Permintaan Gabung | Pengguna | — | M2 | 4 | 3 | BB-17, 18, 19, 20 |
| UC-13 | Membatalkan Keikutsertaan | Pengguna | — | M2 | 5 | 3 | BB-108 |
| UC-14 | Membatalkan Aktivitas Bermain | Pengguna | — | M2 | 4 | 3 | BB-39 |
| UC-15 | Mengelola Post Forum | Pengguna | — | P (M2) | 8 | 6 | BB-42, 43, 44, 45, 47, 48, 49 |
| UC-16 | Mengomentari Post Forum | Pengguna | — | P (M2) | 8 | 6 | BB-46 |
| UC-17 | Melihat Notifikasi | Pengguna | — | P | 10 | — | **belum ada (B16)** |
| UC-18 | Mengelola Profil | Pengguna | — | P | 9 | — | BB-30 + **uji ubah profil (B16)** |
| UC-19 | Mengelola Lapangan | Mitra | — | M3 | 11 | — | BB-29, 109 |
| UC-20 | Menanggapi Reservasi | Mitra | — | M3 | 11 | 5 | BB-26, 27 |

Catatan:
- **Kolom F yang kosong** (UC-01, 02, 06, 17, 18, 19): fungsinya ada di aplikasi, tapi tidak punya baris sendiri di Tabel 3.3. Ini **tidak harus** diubah, karena Tabel 3.3 memuat fungsi utama, bukan semua fungsi. Tabel keterlacakan (B8) cukup menunjukkan bahwa use case ini mendukung fungsi utama.
- **Sejumlah use case sengaja tidak ditarik dari aktor Mitra.** Use case milik Pengguna diwarisi Mitra lewat generalisasi.
- **[K3] UC-05 Menghitung Jarak Lapangan sebagai use case *include* (diputuskan 8 Des: ya).** Alasannya: di aplikasi, jarak selalu dihitung dengan `hitungJarakHaversine()`, baik di daftar Home maupun di kartu ringkas Map. Menurut Dennis, *include* dipakai untuk perilaku yang **selalu** dijalankan dan **dipakai bersama** oleh beberapa use case. Selain itu, inti kontribusi penelitian (Haversine) jadi terlihat di Use Case Diagram. Risikonya, penguji bisa berpendapat bahwa ini proses internal, bukan use case. Kalau UC-05 tidak dipakai, Haversine cukup tampil sebagai langkah di Activity Diagram dan *self-message* di Sequence Diagram, dan BB-13 pindah ke UC-03.
- **[K4] Keluar dari akun (diputuskan 8 Des).** Tombol Keluar ada di halaman Profil, jadi dijadikan *subflow* UC-18 Mengelola Profil. Kasus ujinya BB-30. Pilihan yang tidak diambil: use case sendiri "Keluar dari Aplikasi".
- Arti *extend* pada UC-07 dan UC-08: keduanya hanya bisa dimulai dari halaman Detail Lapangan, dan sifatnya **kadang terjadi**. Panah *extend* mengarah **dari** UC-07/UC-08 **ke** UC-06, dengan *extension point* "Beri Rating" dan "Ajukan Reservasi". Ini kebalikan dari diagram lama (A1-2).
- UC-11 tidak di-*include* atau di-*extend* ke UC-10, karena membuat aktivitas dan bergabung adalah dua tujuan yang berbeda dan tidak saling bergantung (A1-2).

### 1.4 Use case yang dimodelkan di Activity dan Sequence Diagram

Keputusan 7 Desember: tiga skenario. Skenario 2 dan 3 melibatkan dua use case, karena tanggapan pihak kedua bagian dari alurnya. Karena itu, keterangan gambar menyebut **keduanya**.

| No. | Keterangan gambar (usulan) | Use case | *Swimlane* Activity |
|---|---|---|---|
| 1 | "… Use Case Mencari Lapangan Terdekat" | UC-03 (+ UC-05) | Pengguna, Sistem |
| 2 | "… Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung" | UC-11, UC-12 | Pengguna (Pemohon), Sistem, Pengguna (Pembuat Aktivitas) |
| 3 | "… Use Case Mengajukan Reservasi dan Menanggapi Reservasi" | UC-08, UC-20 | Pengguna, Sistem, Mitra |

"…" diisi "Activity Diagram" atau "Sequence Diagram". Ketiga Sequence Diagram memakai skenario yang sama persis dengan Activity Diagram pasangannya.

### 1.5 Fitur yang tidak dimodelkan sebagai use case

Fitur-fitur berikut adalah fitur pendukung di Tabel 4.5. Usul B11: subbab 4.1.8 diberi judul "Fitur Pendukung di Luar Fungsi Utama", dan fitur di sana tidak masuk use case maupun Black Box.

- filter dan urutkan lanjutan di Home;
- jenis, tingkat, biaya, dan visibilitas aktivitas, termasuk kode aktivitas privat;
- promo, produk tambahan, dan ubah jadwal reservasi;
- blokir slot dan balas ulasan oleh mitra;
- lencana, riwayat main, dan cari rekan dari reservasi;
- bagikan ke WhatsApp, tombol WhatsApp, dan "Buka di Google Maps";
- favorit, olahraga favorit, dan lokasi default;
- pengingat jadwal dan mode tampilan.

Ada dua pengecualian yang tetap diuji, karena keduanya langkah di dalam use case utama:
- **BB-40** (zoom peta), bagian dari UC-04;
- **BB-41** (Buka di Google Maps), bagian dari UC-06.

### 1.6 Kode PlantUML Gambar 3.4 dan uji impor ke Visual Paradigm

Kodenya ada di **`docs/uml/3.4-use-case.puml`**. Isinya:
- 2 aktor;
- 20 use case di dalam batas sistem "Sport Space" (A1-6);
- generalisasi Mitra → Pengguna;
- 17 asosiasi;
- 2 *include*;
- 2 *extend*.

UC-05, UC-07, dan UC-08 sengaja **tidak** dihubungkan langsung ke aktor. UC-05 dijalankan oleh UC-03/UC-04, sedangkan UC-07 dan UC-08 dijangkau dari UC-06 lewat *extend*.

Cara uji di VP CE 18.1:
1. Buat proyek baru, lalu cari menu impor PlantUML (menurut panduan VP: *Tools > Import > PlantUML*; letak menu di versi ini belum dipastikan).
2. Tempel seluruh isi berkas `.puml`.
3. Cek hasilnya:
   - [ ] 2 aktor berbentuk figur orang;
   - [ ] 20 elips use case di dalam kotak "Sport Space";
   - [ ] garis generalisasi bersegitiga kosong dari Mitra ke Pengguna;
   - [ ] asosiasi berupa garis **tanpa** kepala panah (gaya Dennis). Kalau VP menggambar kepala panah, hapus kepalanya;
   - [ ] 2 *include* dan 2 *extend* berupa garis putus-putus dengan arah seperti di kode.
4. Yang tidak ikut terimpor ditambahkan manual. *Extension point* "Beri Rating" dan "Ajukan Reservasi" pada UC-06 memang ditambahkan manual, karena kode ini tidak memuatnya.
5. Rapikan tata letak, lalu ekspor PNG berlatar putih.

Hasil uji ditulis di sini supaya cara kerja diagram berikutnya bisa disesuaikan.

---

## 2. Use Case Description

**Status: DRAF 8 Desember 2026**, menunggu dibaca Galih. Setelah disetujui, Claude memindahkannya ke docx: satu tabel per use case di 3.3.2 poin 1, setelah Gambar 3.4.

### 2.0 Aturan penulisan

**Format** mengikuti templat *use case description* Dennis et al. (2021). Isiannya diterjemahkan sebagai berikut:

| Dennis | Di skripsi |
|---|---|
| Use Case Name / ID / Importance Level | Nama Use Case / ID / Tingkat Kepentingan |
| Primary Actor / Use Case Type | Aktor Utama / Jenis Use Case |
| Stakeholders and Interests | Pihak Berkepentingan |
| Brief Description | Deskripsi Singkat |
| Trigger / Type | Pemicu / Jenis Pemicu |
| Relationships (Association, Include, Extend, Generalization) | Relasi (Asosiasi, *Include*, *Extend*, Generalisasi) |
| Normal Flow of Events | Alur Normal |
| SubFlows | *Subflow* |
| Alternate/Exceptional Flows | Alur Alternatif/Eksepsi |

**Isi setiap butir:**
- **Jenis use case:** semuanya **Detail, Real**. Disebut *detail* karena langkahnya rinci, dan *real* karena langkahnya merujuk ke halaman dan tombol aplikasi yang sebenarnya.
- **Tingkat kepentingan:**
  - Tinggi: inti penyelesaian masalah M1–M3, beserta prasyarat masuknya.
  - Sedang: pelengkap fungsi inti.
  - Rendah: fungsi pendukung.
- **Nomor alur alternatif** menunjuk langkah alur normal tempat ia bercabang. Misalnya "3a" bercabang di langkah 3.
- **Kalimat dalam tanda kutip** adalah teks persis yang tampil di aplikasi (`app_strings.dart` dan pesan dari Repository). Label UI yang memakai kata *booking* ("Booking Masuk", "Booking ini sudah diproses.") dikutip apa adanya. Di luar kutipan dipakai "reservasi" (K2).
- **Relasi "Generalisasi"** di templat Dennis adalah generalisasi antar-use case, dan tidak ada di sistem ini. Generalisasi aktor Mitra → Pengguna sudah terlihat di Gambar 3.4, jadi tidak diulang di setiap tabel.
- **Fitur pendukung** (Tabel 4.5) hanya disebut kalau mengubah alur, misalnya lokasi default dan aktivitas privat. Fitur pendukung tidak diuraikan.

---

### UC-01 Mendaftar Akun

- **ID / Tingkat kepentingan:** UC-01 / Tinggi
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Calon pengguna: ingin punya akun supaya bisa memakai seluruh fitur.
  - Pemilik lapangan: ingin mendaftar sebagai Mitra supaya bisa mengelola lapangan dan reservasi.
- **Deskripsi singkat:** Calon pengguna membuat akun baru dan memilih peran Pengguna atau Pemilik Lapangan (Mitra).
- **Pemicu:** Calon pengguna menekan tautan "Belum punya akun? Daftar" di halaman Login.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan halaman Registrasi.
  2. Calon pengguna mengisi nama, surel, nomor telepon, kata sandi, dan konfirmasi kata sandi, lalu memilih peran: Pengguna atau Pemilik Lapangan.
  3. Calon pengguna menekan tombol Daftar.
  4. Sistem memeriksa isian.
  5. Sistem membuat akun di Firebase Authentication dan dokumen `users` dengan atribut `role` bernilai `pengguna` atau `mitra`.
  6. Sistem menampilkan halaman Home dalam keadaan sudah masuk.
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 4a. Isian tidak valid, misalnya "Format surel tidak valid.", "Kata sandi minimal 6 karakter.", "Konfirmasi kata sandi tidak cocok.", atau "Nomor telepon tidak valid.": sistem menampilkan pesan di bawah isian, lalu kembali ke langkah 2.
  - 5a. Surel sudah terdaftar: sistem menampilkan "Surel ini sudah terdaftar." dan akun tidak dibuat (BB-02).
  - 5b. Tidak ada koneksi: sistem menampilkan "Tidak ada koneksi internet. Coba lagi."

### UC-02 Masuk ke Aplikasi

- **ID / Tingkat kepentingan:** UC-02 / Tinggi
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:** Pengguna dan Mitra: ingin masuk ke akunnya dengan aman dan cepat.
- **Deskripsi singkat:** Pengguna masuk dengan surel dan kata sandi. Peran akunnya menentukan menu yang tersedia.
- **Pemicu:** Pengguna menekan "Mulai Sekarang" di halaman Splash saat belum masuk.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan halaman Login.
  2. Pengguna mengisi surel dan kata sandi.
  3. Pengguna menekan tombol Masuk.
  4. Sistem memverifikasi surel dan kata sandi melalui Firebase Authentication.
  5. Sistem membaca dokumen `users` milik pengguna untuk mengetahui perannya.
  6. Sistem menampilkan halaman Home.
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Sesi masih aktif: menekan "Mulai Sekarang" langsung membuka Home, dan use case selesai.
  - 4a. Surel atau kata sandi salah: sistem menampilkan "Surel atau kata sandi salah." (BB-04), lalu kembali ke langkah 2.
  - 4b. Terlalu banyak percobaan: sistem menampilkan "Terlalu banyak percobaan. Coba lagi nanti."
  - 4c. Tidak ada koneksi: sistem menampilkan "Tidak ada koneksi internet. Coba lagi."

### UC-03 Mencari Lapangan Terdekat

- **ID / Tingkat kepentingan:** UC-03 / Tinggi
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin menemukan lapangan terdekat beserta informasinya dalam satu tempat.
  - Mitra: ingin lapangannya ditemukan calon penyewa di sekitarnya.
- **Deskripsi singkat:** Sistem menampilkan daftar lapangan yang diurutkan dari yang terdekat dengan posisi pengguna. Daftar ini bisa disaring dengan kata kunci dan jenis olahraga.
- **Pemicu:** Pengguna membuka tab Home.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: UC-05 Menghitung Jarak Lapangan · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Pengguna membuka tab Home.
  2. Sistem memeriksa GPS. Bila GPS aktif, sistem meminta izin akses lokasi bila belum diberikan.
  3. Pengguna mengizinkan akses lokasi.
  4. Sistem mengambil koordinat GPS pengguna.
  5. Sistem mengambil seluruh data lapangan dari basis data.
  6. Sistem menjalankan UC-05 Menghitung Jarak Lapangan untuk setiap lapangan.
  7. Sistem mengurutkan lapangan dari jarak terdekat, lalu menampilkannya sebagai daftar kartu berisi foto, nama, alamat, jarak, harga, dan rating.
  8. Bila perlu, pengguna menyaring daftar (S-1).
  9. Pengguna memilih satu lapangan untuk dilihat detailnya (UC-06 Melihat Detail Lapangan).
- ***Subflow*:**
  - S-1 Menyaring daftar:
    1. Pengguna mengetik kata kunci nama atau alamat di kotak pencarian, dan/atau memilih chip olahraga (Semua, Futsal, Mini Soccer, Badminton, Padel).
    2. Sistem hanya menampilkan lapangan yang cocok, tetap terurut dari jarak terdekat (BB-07, BB-08).
- **Alur alternatif/eksepsi:**
  - 3a. GPS mati (izin tidak diminta) atau izin ditolak, dan pengguna sudah menetapkan lokasi default (fitur pendukung): sistem memakai lokasi default dan menampilkan "Memakai lokasi default. Aktifkan GPS untuk hasil lebih akurat.", lalu lanjut ke langkah 5.
  - 3b. GPS mati (izin tidak diminta) atau izin ditolak, tanpa lokasi default: sistem menampilkan "Lokasi belum aktif" dengan tombol "Buka Pengaturan". Setelah pengguna kembali dari pengaturan, sistem mengulang dari langkah 2 (BB-06).
  - 5a. Data gagal dimuat: sistem menampilkan pesan kesalahan dengan tombol Coba Lagi.
  - 7a. Tidak ada data lapangan: sistem menampilkan "Belum ada lapangan di sekitar kamu."
  - S-1a. Tidak ada lapangan yang cocok: sistem menampilkan "Tidak ada hasil" dengan keterangan "Coba ubah kata kunci atau pilih olahraga lain."

### UC-04 Melihat Peta Lapangan

- **ID / Tingkat kepentingan:** UC-04 / Sedang
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:** Pengguna: ingin melihat sebaran lapangan di sekitarnya secara visual.
- **Deskripsi singkat:** Sistem menampilkan peta OpenStreetMap berisi posisi pengguna dan marker setiap lapangan. Menekan marker menampilkan kartu ringkas beserta jaraknya.
- **Pemicu:** Pengguna membuka tab Map, atau menekan "Lihat di peta" di Detail Lapangan.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: UC-05 Menghitung Jarak Lapangan · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Pengguna membuka tab Map.
  2. Sistem mengambil posisi pengguna dengan cara yang sama seperti UC-03 langkah 2–4.
  3. Sistem mengambil data lapangan dan menjalankan UC-05 Menghitung Jarak Lapangan.
  4. Sistem menampilkan peta OpenStreetMap (flutter_map) dengan marker posisi pengguna dan marker setiap lapangan (BB-09).
  5. Pengguna menekan marker sebuah lapangan.
  6. Sistem menampilkan kartu ringkas berisi nama, jarak, dan harga.
  7. Pengguna menekan "Lihat" untuk membuka Detail Lapangan (UC-06), BB-10.
- ***Subflow*:**
  - S-1 Mengatur tampilan peta: pengguna menekan tombol zoom + atau −, dan peta berubah satu tingkat per tekan, antara tingkat 3 dan 18 (BB-40). Pengguna juga bisa menekan tombol untuk kembali ke posisinya.
- **Alur alternatif/eksepsi:**
  - 1a. Dibuka dari "Lihat di peta": sistem langsung memusatkan peta ke lapangan tersebut.
  - 2a. Izin lokasi ditolak atau GPS mati: sama dengan UC-03 3a dan 3b.
  - 3a. Data gagal dimuat: sistem menampilkan pesan kesalahan dengan tombol Coba Lagi.

### UC-05 Menghitung Jarak Lapangan

- **ID / Tingkat kepentingan:** UC-05 / Tinggi
- **Aktor utama:** Tidak ada. Use case ini dijalankan oleh UC-03 dan UC-04.
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:** Pengguna: ingin jarak yang ditampilkan akurat, supaya lapangan yang benar-benar terdekat muncul paling atas.
- **Deskripsi singkat:** Sistem menghitung jarak antara posisi pengguna dan setiap lapangan di permukaan bumi dengan Haversine Formula. Rumus ini ditulis manual sebagai fungsi `hitungJarakHaversine()`, tanpa *library*.
- **Pemicu:** UC-03 atau UC-04 sudah memperoleh posisi pengguna dan data lapangan.
- **Jenis pemicu:** Eksternal, melalui use case dasar.
- **Relasi:** Asosiasi: — · *Include*: di-*include* oleh UC-03 dan UC-04 · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menerima koordinat pengguna (φ1, λ1) dan koordinat lapangan (φ2, λ2) dalam derajat.
  2. Sistem mengubah Δφ = φ2 − φ1, Δλ = λ2 − λ1, φ1, dan φ2 ke radian.
  3. Sistem menghitung a = sin²(Δφ/2) + cos φ1 · cos φ2 · sin²(Δλ/2).
  4. Sistem menghitung c = 2 · atan2(√a, √(1 − a)).
  5. Sistem menghitung d = R · c, dengan R = 6.371 km (jari-jari bumi).
  6. Sistem mengembalikan jarak d dalam kilometer ke use case pemanggil.
- ***Subflow*:** —
- **Alur alternatif/eksepsi:** —
- **Bukti uji:** selisih hasil aplikasi dengan perhitungan manual kurang dari 0,1 km (BB-13), ditambah tujuh uji unit otomatis (4.1.9).

### UC-06 Melihat Detail Lapangan

- **ID / Tingkat kepentingan:** UC-06 / Tinggi
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin informasi lengkap dan ulasan pengguna lain sebelum memilih lapangan.
  - Mitra: ingin informasi lapangannya tersampaikan dengan benar.
- **Deskripsi singkat:** Sistem menampilkan informasi lengkap sebuah lapangan beserta ulasannya. Dari halaman ini, pengguna bisa memberi *rating*, dan khusus lapangan mitra, mengajukan reservasi.
- **Pemicu:** Pengguna memilih lapangan di daftar Home (UC-03), atau menekan "Lihat" pada kartu ringkas di Map (UC-04).
- **Jenis pemicu:** Eksternal
- **Relasi:**
  - Asosiasi: Pengguna · *Include*: — · Generalisasi: —
  - *Extend*: diperluas oleh UC-07 Memberi Rating Lapangan (*extension point* "Beri Rating") dan UC-08 Mengajukan Reservasi (*extension point* "Ajukan Reservasi", syarat lapangan mitra).
- **Alur normal:**
  1. Sistem menampilkan foto, nama, jenis olahraga, rata-rata *rating* dan jumlah ulasan, alamat, jam operasional, fasilitas, harga, kontak, dan daftar ulasan pengguna.
  2. Untuk lapangan mitra, sistem juga menampilkan label "Mitra Terdaftar" dan tombol "Ajukan Reservasi" (BB-12, BB-33).
  3. Pengguna membaca informasi dan ulasan.
  4. Pengguna dapat memilih tindakan lanjutan:
     - "Lihat di peta" (UC-04);
     - "Buka di Google Maps";
     - "Beri Rating" (*extension point*, UC-07);
     - "Ajukan Reservasi" (*extension point*, UC-08).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada ulasan: sistem menampilkan "Belum ada ulasan".
  - 2a. Lapangan bukan mitra: label "Mitra Terdaftar" dan tombol "Ajukan Reservasi" tidak tampil (BB-11, BB-34).
  - 4a. Lapangan tidak punya tautan lokasi: tombol "Buka di Google Maps" tidak tampil (BB-41).

### UC-07 Memberi Rating Lapangan

- **ID / Tingkat kepentingan:** UC-07 / Sedang
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin membagikan penilaian.
  - Pengguna lain: ingin bahan pertimbangan sebelum memilih lapangan.
  - Mitra: ingin mendapat masukan atas lapangannya.
- **Deskripsi singkat:** Pengguna memberi atau mengubah *rating* bintang 1–5 dan ulasan opsional. Rata-rata *rating* lapangan diperbarui secara atomik. Setiap pengguna hanya punya satu *rating* per lapangan.
- **Pemicu:** Pengguna menekan "Beri Rating" di Detail Lapangan.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: — (dijangkau dari UC-06) · *Include*: — · *Extend*: memperluas UC-06 di *extension point* "Beri Rating" · Generalisasi: —
- **Alur normal:**
  1. Sistem memuat *rating* lama milik pengguna untuk lapangan tersebut.
  2. Sistem menampilkan form Beri Rating yang masih kosong.
  3. Pengguna memilih bintang 1–5 dan, bila mau, menulis ulasan (maksimal 500 karakter).
  4. Pengguna menekan Kirim.
  5. Dalam satu Firestore Transaction, sistem menyimpan dokumen *rating* dan memperbarui `ratingTotal`, `jumlahRating`, dan `ratingRata2` pada dokumen lapangan.
  6. Sistem menampilkan "Terima kasih atas ratingmu!", dan ulasan baru tampil di Detail Lapangan (BB-21, BB-23).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. *Rating* lama gagal dimuat: sistem menampilkan pesan dengan tombol Coba Lagi, dan form tidak dibuka.
  - 2a. Pengguna sudah pernah menilai lapangan ini: form berjudul "Ubah Rating" dan terisi nilai lama. Di langkah 5, `jumlahRating` tetap dan `ratingTotal` disesuaikan dengan selisih nilainya (BB-22).
  - 3a. Ulasan mencapai 500 karakter: kolom ulasan tidak menerima karakter berikutnya.
  - 4a. Bintang belum dipilih: sistem menampilkan "Pilih rating bintang dulu."
  - 5a. Penyimpanan gagal: sistem menampilkan "Gagal mengirim rating. Coba lagi."

### UC-08 Mengajukan Reservasi

- **ID / Tingkat kepentingan:** UC-08 / Tinggi
- **Aktor utama:** Pengguna (penyewa)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin memesan jam bermain tanpa menghubungi pengelola secara manual.
  - Mitra: ingin menerima reservasi tanpa jadwal bentrok (*double booking*).
- **Deskripsi singkat:** Pengguna memilih tanggal, jam mulai, dan durasi di lapangan mitra, lalu mengajukan reservasi. Slot jam dikunci secara atomik supaya tidak bisa dipesan dua kali. Reservasi menunggu tanggapan Mitra (UC-20).
- **Pemicu:** Pengguna menekan "Ajukan Reservasi" di Detail Lapangan mitra.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: — (dijangkau dari UC-06) · *Include*: — · *Extend*: memperluas UC-06 di *extension point* "Ajukan Reservasi", dengan syarat lapangan berstatus mitra · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan form reservasi beserta jam operasional lapangan.
  2. Pengguna memilih tanggal, dari hari ini sampai 60 hari ke depan.
  3. Sistem menampilkan pilihan jam pada tanggal itu. Jam yang sudah dipesan atau diblokir ditandai penuh.
  4. Pengguna memilih durasi (1–3 jam) dan jam mulai.
  5. Sistem menampilkan estimasi total dengan keterangan "dibayar di lokasi".
  6. Pengguna menekan "Ajukan Reservasi".
  7. Dalam satu Firestore Transaction, sistem memeriksa dokumen kunci slot `slotBooking/{lapanganId}_{tanggal}_{jam}` untuk setiap jam yang dipilih.
  8. Semua slot masih kosong, maka sistem:
     - membuat reservasi berstatus MENUNGGU;
     - mengunci setiap slot;
     - mengirim notifikasi BOOKING_BARU ke Mitra pemilik lapangan.
  9. Sistem menampilkan "Reservasi berhasil diajukan." lalu kembali ke Detail Lapangan (BB-24).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 3a. Tidak ada jam tersedia: sistem menampilkan "Tidak ada jam tersedia di tanggal ini.", lalu kembali ke langkah 2.
  - 6a. Tanggal atau jam belum dipilih: sistem menampilkan "Pilih tanggal dulu." atau "Pilih jam mulai."
  - 7a. Ada slot yang sudah terisi, misalnya karena didahului pengguna lain: transaksi dibatalkan dan sistem menampilkan "Slot sudah dipesan" (BB-25), lalu kembali ke langkah 3.
  - 7b. Penyimpanan gagal: sistem menampilkan "Gagal mengajukan reservasi. Coba lagi."

### UC-09 Membatalkan Reservasi

- **ID / Tingkat kepentingan:** UC-09 / Sedang
- **Aktor utama:** Pengguna (penyewa)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin membatalkan jadwal yang batal dimainkan.
  - Mitra: ingin jam yang dibatalkan segera bisa dipesan orang lain.
- **Deskripsi singkat:** Pengguna membatalkan reservasinya yang masih berlaku. Kunci slot dilepas dan Mitra diberi tahu.
- **Pemicu:** Pengguna menekan "Batalkan" pada sebuah reservasi di Riwayat Pemesanan (halaman Profil).
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Pengguna membuka tab Profil, dan sistem menampilkan Riwayat Pemesanan.
  2. Pengguna menekan "Batalkan" pada reservasi berstatus MENUNGGU atau DIKONFIRMASI yang jam selesainya belum lewat.
  3. Sistem menampilkan dialog "Batalkan reservasi ini?".
  4. Pengguna mengonfirmasi.
  5. Dalam satu transaksi, sistem:
     - mengubah status menjadi DIBATALKAN;
     - menghapus kunci slot, sehingga jam tersebut bisa dipesan lagi;
     - mengirim notifikasi BOOKING_DIBATALKAN ke Mitra.
  6. Sistem menampilkan "Reservasi berhasil dibatalkan." (BB-38).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada reservasi: sistem menampilkan "Belum ada riwayat pemesanan."
  - 1b. Ada reservasi DIKONFIRMASI yang jam selesainya sudah lewat: saat riwayat dimuat, sistem mengubah statusnya menjadi SELESAI (BB-28), dan tombol "Batalkan" tidak tampil.
  - 2a. Status reservasi DITOLAK, DIBATALKAN, atau SELESAI: tombol "Batalkan" tidak tampil.
  - 4a. Pengguna menutup dialog: tidak ada perubahan.
  - 5a. Status berubah sebelum diproses: sistem menampilkan "Booking ini tidak bisa dibatalkan." atau "Booking ini sudah lewat jam selesainya."

### UC-10 Membuat Aktivitas Bermain

- **ID / Tingkat kepentingan:** UC-10 / Tinggi
- **Aktor utama:** Pengguna (pembuat aktivitas)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pembuat: ingin mendapat rekan untuk melengkapi jumlah pemain.
  - Pengguna lain: ingin menemukan aktivitas yang bisa diikuti.
- **Deskripsi singkat:** Pengguna membuat aktivitas bermain dengan menentukan olahraga, lapangan, waktu, dan jumlah pemain yang dibutuhkan. Aktivitas ini lalu tampil di daftar Cari Rekan.
- **Pemicu:** Pengguna menekan tombol + di tab Teman (halaman Cari Rekan).
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan form Buat Aktivitas beserta daftar lapangan.
  2. Pengguna mengisi:
     - jenis olahraga dan lapangan;
     - tanggal dan jam;
     - jumlah pemain dibutuhkan (2–30) dan tingkat kemampuan;
     - catatan (opsional).
     
     Isian pendukung lain (jenis aktivitas, biaya per orang, dan visibilitas) dijelaskan di Tabel 4.5.
  3. Pengguna menekan "Buat Aktivitas".
  4. Sistem memeriksa isian.
  5. Sistem menyimpan aktivitas berstatus TERBUKA, dengan pembuat tercatat sebagai peserta pertama.
  6. Aktivitas tampil di daftar Cari Rekan (BB-14).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Daftar lapangan gagal dimuat: sistem menampilkan "Gagal memuat daftar lapangan."
  - 4a. Waktu sudah lewat: sistem menampilkan "Waktu harus di masa depan." (BB-15), lalu kembali ke langkah 2.
  - 4b. Isian lain tidak valid ("Lapangan wajib dipilih.", "Pilih tingkat kemampuan dulu.", atau "Jumlah pemain antara 2 dan 30."): sistem menampilkan pesannya, lalu kembali ke langkah 2.
  - 5a. Aktivitas privat (fitur pendukung): sistem membuat kode akses 6 karakter dan menampilkannya. Aktivitas ini tidak tampil di daftar umum.
  - 5b. Penyimpanan gagal: sistem menampilkan "Gagal membuat aktivitas. Coba lagi."

### UC-11 Bergabung ke Aktivitas Bermain

- **ID / Tingkat kepentingan:** UC-11 / Tinggi
- **Aktor utama:** Pengguna (pemohon)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pemohon: ingin ikut bermain sesuai olahraga yang diminati.
  - Pembuat aktivitas: ingin tahu siapa yang ingin bergabung.
- **Deskripsi singkat:** Pengguna mencari aktivitas yang masih membutuhkan pemain, menyaringnya berdasarkan olahraga, lalu mengirim permintaan gabung kepada pembuatnya.
- **Pemicu:** Pengguna membuka tab Teman (halaman Cari Rekan).
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan daftar aktivitas publik berstatus TERBUKA yang waktunya belum lewat.
  2. Pengguna memilih chip olahraga untuk menyaring daftar.
  3. Pengguna memilih sebuah aktivitas dan menekan "Gabung", dari kartu atau dari Detail Aktivitas.
  4. Dalam satu operasi *batch*, sistem menyimpan permintaan gabung berstatus MENUNGGU dan mengirim notifikasi PERMINTAAN_GABUNG ke pembuat aktivitas (BB-16).
  5. Sistem menampilkan pesan "Permintaan gabung terkirim." Bila Gabung ditekan dari Detail Aktivitas, tombolnya juga berganti menjadi label "Menunggu persetujuan pembuat".
  6. Pembuat menanggapi permintaan tersebut (UC-12).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Tidak ada aktivitas: sistem menampilkan "Belum ada aktivitas yang bisa diikuti."
  - 2a. Tidak ada yang cocok dengan saringan: sistem menampilkan "Tidak ada aktivitas yang cocok dengan filter."
  - 3a. Aktivitas buatan sendiri: tombol "Gabung" tidak ditampilkan, baik di kartu maupun di Detail Aktivitas.
  - 3b. Sudah menjadi peserta: tombol "Gabung" juga tidak ditampilkan.
  - 4a. Pengiriman gagal: sistem menampilkan "Gagal mengirim permintaan gabung. Coba lagi."

### UC-12 Menanggapi Permintaan Gabung

- **ID / Tingkat kepentingan:** UC-12 / Tinggi
- **Aktor utama:** Pengguna (pembuat aktivitas)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pembuat: ingin memilih siapa yang ikut tanpa melebihi kuota.
  - Pemohon: ingin segera tahu apakah permintaannya diterima.
- **Deskripsi singkat:** Pembuat aktivitas menerima atau menolak permintaan gabung. Penerimaan dijalankan secara atomik supaya kuota pemain tidak terlampaui.
- **Pemicu:** Pembuat menekan notifikasi PERMINTAAN_GABUNG, atau membuka Detail Aktivitas miliknya.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan Detail Aktivitas beserta daftar "Permintaan Masuk" yang punya tombol Terima dan Tolak.
  2. Pembuat menekan Terima.
  3. Dalam satu Firestore Transaction, sistem:
     - memeriksa sisa kuota;
     - mengubah status permintaan menjadi DITERIMA;
     - menambahkan `userId` pemohon ke `peserta`;
     - menaikkan `jumlahPemainSaatIni` sebanyak satu.
  4. Bila jumlah pemain mencapai jumlah yang dibutuhkan, sistem mengubah status aktivitas menjadi PENUH, dan aktivitas tidak lagi tampil di daftar (BB-20).
  5. Sistem mengirim notifikasi PERMINTAAN_DITERIMA ke pemohon dan menampilkan "‹nama› diterima bergabung." (BB-17).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 2a. Pembuat menekan Tolak: sistem mengubah status permintaan menjadi DITOLAK dan mengirim notifikasi PERMINTAAN_DITOLAK ke pemohon (BB-19).
  - 3a. Kuota sudah penuh: transaksi dibatalkan dan sistem menampilkan "Slot penuh" (BB-18).
  - 3b. Permintaan sudah diproses sebelumnya: sistem menampilkan "Permintaan ini sudah diproses."
  - 3c. Penyimpanan gagal: sistem menampilkan "Gagal menerima permintaan. Coba lagi."

### UC-13 Membatalkan Keikutsertaan

- **ID / Tingkat kepentingan:** UC-13 / Sedang
- **Aktor utama:** Pengguna (peserta)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Peserta: ingin keluar dari aktivitas yang batal diikuti.
  - Pembuat: ingin tahu ada slot yang kosong lagi.
- **Deskripsi singkat:** Peserta yang bukan pembuat keluar dari aktivitas. Slotnya terbuka kembali untuk pengguna lain.
- **Pemicu:** Peserta menekan "Batalkan Keikutsertaan" di Detail Aktivitas.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan dialog "Batalkan keikutsertaanmu di aktivitas ini?".
  2. Peserta mengonfirmasi.
  3. Dalam satu transaksi, sistem:
     - mengeluarkan peserta dari `peserta`;
     - mengurangi `jumlahPemainSaatIni` sebanyak satu;
     - mengembalikan status PENUH menjadi TERBUKA bila perlu;
     - menghapus dokumen permintaan milik peserta.
  4. Sistem mengirim notifikasi PESERTA_KELUAR ke pembuat aktivitas.
  5. Aktivitas tampil lagi di daftar Cari Rekan dengan tombol "Gabung" (BB-108).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Pengguna adalah pembuat aktivitas: tombol tidak tampil. Pembuat memakai UC-14.
  - 2a. Peserta menutup dialog: tidak ada perubahan.
  - 3a. Aktivitas sudah selesai atau dibatalkan: sistem menampilkan "Aktivitas ini sudah selesai atau dibatalkan."
  - 3b. Penyimpanan gagal: sistem menampilkan "Gagal membatalkan keikutsertaan. Coba lagi."

### UC-14 Membatalkan Aktivitas Bermain

- **ID / Tingkat kepentingan:** UC-14 / Sedang
- **Aktor utama:** Pengguna (pembuat aktivitas)
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pembuat: ingin membatalkan aktivitas yang tidak jadi diadakan.
  - Peserta: ingin segera diberi tahu.
- **Deskripsi singkat:** Pembuat membatalkan aktivitasnya. Aktivitas dihapus dan seluruh peserta diberi tahu.
- **Pemicu:** Pembuat menekan "Batalkan Aktivitas" di Detail Aktivitas.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan dialog konfirmasi: "Batalkan aktivitas ini? Seluruh peserta akan diberi tahu …".
  2. Pembuat mengonfirmasi.
  3. Sistem menghapus aktivitas dan mengirim notifikasi AKTIVITAS_DIBATALKAN ke seluruh peserta selain pembuat.
  4. Sistem menampilkan "Aktivitas berhasil dibatalkan.", dan aktivitas hilang dari daftar Cari Rekan (BB-39).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 2a. Pembuat menutup dialog: tidak ada perubahan.
  - 3a. Aktivitas sudah dibatalkan sebelumnya: sistem menampilkan "Aktivitas ini sudah dibatalkan."
  - 3b. Penghapusan gagal: sistem menampilkan "Gagal membatalkan aktivitas. Coba lagi."

### UC-15 Mengelola Post Forum

- **ID / Tingkat kepentingan:** UC-15 / Rendah
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin berbagi informasi seputar olahraga dan mencari teman bermain secara terbuka.
  - Pengguna lain: ingin membaca *post* terbaru.
- **Deskripsi singkat:** Pengguna membuat *post* publik berupa teks dan/atau satu gambar. Pengguna juga bisa mengedit dan menghapus *post* miliknya sendiri.
- **Pemicu:** Pengguna membuka tab Forum.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan 20 *post* terbaru secara *real-time* (BB-42).
  2. Pengguna menekan tombol +.
  3. Sistem menampilkan form Buat Post.
  4. Pengguna menulis teks dan/atau memilih satu gambar dari galeri.
  5. Pengguna menekan Kirim.
  6. Sistem memeriksa isian dan menyimpan *post*. Gambar dikompresi lalu disimpan dalam format Base64.
  7. *Post* tampil paling atas dengan nama pembuat dan jumlah komentar 0 (BB-43, BB-45).
- ***Subflow*:**
  - S-1 Mengedit *post* (khusus pemilik):
    1. Pemilik menekan menu ⋮ lalu "Edit Post".
    2. Pemilik mengubah isi *post* dan menekan Simpan.
    3. Sistem menyimpan perubahan dan menandai *post* dengan "(diedit)" (BB-47).
  - S-2 Menghapus *post* (khusus pemilik):
    1. Pemilik menekan menu ⋮ lalu "Hapus Post".
    2. Sistem menampilkan dialog "Post dan semua komentarnya akan dihapus permanen. Lanjutkan?".
    3. Pemilik mengonfirmasi.
    4. Sistem menghapus seluruh komentar, lalu *post*-nya, kemudian menampilkan "Post dihapus." (BB-48).
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada *post*: sistem menampilkan "Belum ada post. Jadi yang pertama!"
  - 1b. Forum gagal dimuat: sistem menampilkan "Gagal memuat forum. Coba lagi."
  - 4a. Gambar lebih dari 500 KB: sistem menampilkan "Ukuran foto terlalu besar. Pilih foto lain."
  - 6a. Teks dan gambar sama-sama kosong: sistem menampilkan "Post tidak boleh kosong." (BB-44).
  - S-1a/S-2a. Pengguna bukan pemilik: menu ⋮ tidak tampil. Upaya mengubah dari luar aplikasi ditolak Security Rules (BB-49).

### UC-16 Mengomentari Post Forum

- **ID / Tingkat kepentingan:** UC-16 / Rendah
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Pengguna: ingin menanggapi *post* pengguna lain.
  - Pemilik *post*: ingin mendapat tanggapan.
- **Deskripsi singkat:** Pengguna menulis komentar pada sebuah *post*. Jumlah komentar pada *post* bertambah.
- **Pemicu:** Pengguna menekan kartu *post* di Forum.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan Detail Post, berisi isi lengkap *post* dan daftar komentarnya.
  2. Pengguna menulis komentar.
  3. Pengguna menekan tombol kirim.
  4. Dalam satu operasi *batch*, sistem menyimpan komentar dan menaikkan `jumlahKomentar` *post* sebanyak satu.
  5. Komentar tampil, dan jumlah komentar pada kartu *post* bertambah satu (BB-46).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada komentar: sistem menampilkan "Belum ada komentar. Jadilah yang pertama!"
  - 3a. Komentar kosong: sistem tidak mengirim apa pun, dan pengguna tetap di Detail Post.
  - 4a. Penyimpanan gagal: sistem menampilkan "Gagal mengirim komentar. Coba lagi."

### UC-17 Melihat Notifikasi

- **ID / Tingkat kepentingan:** UC-17 / Sedang
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:** Pengguna dan Mitra: ingin segera tahu perkembangan permintaan gabung dan reservasi tanpa harus memeriksa satu per satu.
- **Deskripsi singkat:** Pengguna melihat daftar notifikasi di dalam aplikasi. Notifikasi diperbarui secara *real-time* lewat Firestore *listener*. Menekan notifikasi membuka halaman yang terkait. Notifikasi ini bukan *push notification* dari server.
- **Pemicu:** Pengguna menekan ikon lonceng di Home. *Badge* pada ikon menunjukkan jumlah notifikasi yang belum dibaca.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan daftar notifikasi milik pengguna, yang terbaru di atas.
  2. Pengguna menekan sebuah notifikasi.
  3. Sistem menandai notifikasi itu sudah dibaca.
  4. Sistem membuka halaman tujuan sesuai tipe notifikasi:
     - PERMINTAAN_GABUNG, PERMINTAAN_DITERIMA, PERMINTAAN_DITOLAK: Detail Aktivitas;
     - BOOKING_BARU, BOOKING_DIBATALKAN: Dashboard Mitra;
     - BOOKING_DIKONFIRMASI, BOOKING_DITOLAK: tab Profil (Riwayat Pemesanan).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada notifikasi: sistem menampilkan "Belum ada notifikasi."
  - 1b. Notifikasi gagal dimuat: sistem menampilkan "Gagal memuat notifikasi. Coba lagi."
  - 3a. Penandaan gagal: halaman tujuan tidak dibuka, dan notifikasi tetap berstatus belum dibaca.
  - 4a. Tipe PESERTA_KELUAR atau AKTIVITAS_DIBATALKAN: notifikasi hanya ditandai sudah dibaca, tanpa membuka halaman lain.
- **Kasus uji:** belum ada (B16). Usulan: "Menekan notifikasi PERMINTAAN_GABUNG → Detail Aktivitas terbuka dan notifikasi tidak lagi berstatus belum dibaca."

### UC-18 Mengelola Profil

- **ID / Tingkat kepentingan:** UC-18 / Rendah
- **Aktor utama:** Pengguna
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:** Pengguna: ingin datanya benar, melihat riwayatnya, dan bisa keluar dari akun.
- **Deskripsi singkat:** Pengguna melihat profil, riwayat reservasi, dan aktivitasnya. Pengguna juga bisa mengubah nama, nomor telepon, dan foto profil, serta keluar dari akun.
- **Pemicu:** Pengguna membuka tab Profil.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Pengguna · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan:
     - foto, nama, surel, dan nomor telepon;
     - statistik "Booking", "Aktivitas", dan "Favorit";
     - Riwayat Pemesanan;
     - Aktivitas Saya.
  2. Pengguna menekan "Edit Profil".
  3. Sistem menampilkan form berisi nama, nomor telepon, dan foto profil.
  4. Pengguna mengubah data. Foto diambil dari galeri.
  5. Pengguna menekan Simpan.
  6. Sistem memeriksa isian dan menyimpannya ke dokumen `users`. Foto disimpan dalam format Base64.
  7. Profil tampil dengan data baru.
- ***Subflow*:**
  - S-1 Keluar dari akun:
    1. Pengguna menekan Keluar.
    2. Sistem membatalkan pengingat jadwal yang belum muncul dan mengakhiri sesi Firebase Authentication.
    3. Sistem menampilkan halaman Login (BB-30).
- **Alur alternatif/eksepsi:**
  - 1a. Akun berperan Mitra: sistem juga menampilkan menu "Dashboard Mitra" (UC-19, UC-20).
  - 4a. Foto lebih dari 500 KB: sistem menampilkan "Ukuran foto terlalu besar. Pilih foto lain."
  - 6a. Isian tidak valid ("Nama wajib diisi." atau "Nomor telepon tidak valid."): sistem menampilkan pesannya, lalu kembali ke langkah 4.
  - 6b. Penyimpanan gagal: sistem menampilkan "Gagal menyimpan profil. Coba lagi."
- **Kasus uji:** BB-30 untuk S-1. Ubah profil belum punya kasus uji (B16). Usulan: "Mengubah nama dan nomor telepon → data baru tampil di Profil setelah aplikasi dibuka ulang."

### UC-19 Mengelola Lapangan

- **ID / Tingkat kepentingan:** UC-19 / Sedang
- **Aktor utama:** Mitra
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Mitra: ingin mendaftarkan lapangan dan memperbarui informasinya sendiri.
  - Pengguna: ingin mendapat informasi lapangan yang mutakhir.
- **Deskripsi singkat:** Mitra menambah lapangan baru, atau mengubah data lapangan miliknya, melalui Dashboard Mitra.
- **Pemicu:** Mitra membuka "Dashboard Mitra" dari tab Profil.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Mitra · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan Dashboard Mitra, berisi daftar "Lapangan Saya" dan "Booking Masuk".
  2. Mitra menekan "Tambah Lapangan".
  3. Sistem menampilkan form lapangan.
  4. Mitra mengisi:
     - nama dan alamat;
     - koordinat, diketik atau diambil dari lokasi saat ini;
     - jenis olahraga, harga, jam buka dan tutup;
     - fasilitas dan URL foto.
  5. Mitra menekan Simpan.
  6. Sistem memeriksa isian, lalu menyimpan lapangan dengan `isMitra = true` dan `pemilikId` milik Mitra.
  7. Lapangan tampil di "Lapangan Saya" dan di hasil pencarian Pengguna sebagai lapangan mitra (BB-29).
- ***Subflow*:**
  - S-1 Mengubah data lapangan:
    1. Mitra menekan kartu lapangannya.
    2. Sistem menampilkan form berisi data lama.
    3. Mitra mengubah data dan menekan Simpan.
    4. Sistem menyimpan perubahan, dan perubahan itu tampil di Home serta Detail Lapangan. Reservasi yang sudah ada tidak berubah (BB-109).
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada lapangan: sistem menampilkan "Belum ada lapangan terdaftar."
  - 4a. Lokasi saat ini gagal diambil: sistem menampilkan "Gagal mengambil lokasi. Isi koordinat manual."
  - 6a. Isian tidak valid ("Pilih minimal satu jenis olahraga.", "Jam buka dan tutup wajib diisi.", "Jam tutup tidak boleh sama dengan jam buka.", atau "‹isian› wajib diisi."): sistem menampilkan pesannya, lalu kembali ke langkah 4.
  - 6b. Penyimpanan gagal: sistem menampilkan "Gagal menambah lapangan. Coba lagi." Pada S-1, pesannya "Gagal menyimpan perubahan lapangan. Coba lagi."

### UC-20 Menanggapi Reservasi

- **ID / Tingkat kepentingan:** UC-20 / Tinggi
- **Aktor utama:** Mitra
- **Jenis use case:** Detail, Real
- **Pihak berkepentingan:**
  - Mitra: ingin memutuskan reservasi yang masuk.
  - Pengguna (penyewa): ingin kepastian jadwal.
- **Deskripsi singkat:** Mitra mengonfirmasi atau menolak reservasi berstatus MENUNGGU di lapangan miliknya. Penyewa diberi tahu hasilnya.
- **Pemicu:** Mitra menekan notifikasi BOOKING_BARU, atau membuka Dashboard Mitra.
- **Jenis pemicu:** Eksternal
- **Relasi:** Asosiasi: Mitra · *Include*: — · *Extend*: — · Generalisasi: —
- **Alur normal:**
  1. Sistem menampilkan daftar "Booking Masuk", yaitu reservasi di lapangan milik Mitra.
  2. Mitra menekan Konfirmasi pada reservasi berstatus MENUNGGU.
  3. Dalam satu transaksi, sistem memastikan statusnya masih MENUNGGU, lalu mengubahnya menjadi DIKONFIRMASI dan mengirim notifikasi BOOKING_DIKONFIRMASI ke penyewa.
  4. Sistem menampilkan "Booking dikonfirmasi." (BB-26).
- ***Subflow*:** —
- **Alur alternatif/eksepsi:**
  - 1a. Belum ada reservasi masuk: sistem menampilkan "Belum ada booking masuk."
  - 2a. Mitra menekan Tolak: sistem mengubah status menjadi DITOLAK, menghapus kunci slot sehingga jam bisa dipesan lagi, mengirim notifikasi BOOKING_DITOLAK ke penyewa, lalu menampilkan "Booking ditolak." (BB-27).
  - 3a. Reservasi sudah diproses sebelumnya, misalnya dibatalkan penyewa: sistem menampilkan "Booking ini sudah diproses."
  - 3b. Penyimpanan gagal: sistem menampilkan "Gagal mengonfirmasi booking. Coba lagi."

## 3. Activity Diagram ×3

**Status: DRAF 8 Desember 2026.** Digambar manual oleh Galih di VP. Contoh PlantUML bawaan VP 18.1 tidak mencakup Activity Diagram, jadi bagian ini disusun sebagai panduan menggambar.

### 3.0 Aturan notasi (Dennis; temuan A3)

| Elemen | Bentuk | Aturan di diagram ini |
|---|---|---|
| *Initial node* | Lingkaran hitam penuh | Satu per diagram, di lajur aktor yang memulai |
| Aksi (*action*) | Persegi panjang bersudut bulat | Label **kata kerja + objek**, bahasa Indonesia. Teks UI dikutip persis |
| *Control flow* | Panah garis penuh | Satu arah dan tidak bercabang tanpa *decision* |
| *Decision node* | Belah ketupat, 1 masuk, ≥2 keluar | Setiap panah keluar diberi ***guard*** **dalam kurung siku**, misalnya `[kuota penuh]` (A3-4). Guard dalam satu *decision* harus saling lepas. Keputusan milik aktor diletakkan di lajur aktor itu (A3-4) |
| *Merge node* | Belah ketupat, ≥2 masuk, 1 keluar | Dipakai setiap kali dua alur bertemu atau alur kembali ke langkah sebelumnya (*loop*) |
| *Activity final node* | Lingkaran hitam di dalam lingkaran | Boleh lebih dari satu |
| *Swimlane* | Lajur vertikal | Nama lajur ditulis persis seperti di spesifikasi |
| *Note* | Kotak sudut terlipat | Hanya untuk keterangan transaksi atomik |

Larangan (A3-2, A3-3):
- **Tidak ada *fork/join*.** Tidak ada aksi yang benar-benar berjalan paralel. Tulisan atomik (Firestore Transaction atau *batch*) digambar sebagai satu aksi, atau beberapa aksi berurutan dengan *note*.
- Tidak ada tanda "M" atau "a" di pojok elemen. Kalau VP memunculkannya, matikan penanda elemen tersebut.
- Latar putih dan tidak ada warna gelap.

Cara membaca tabel: kolom **Ke** berisi *node* berikutnya. Untuk *decision*, kolom ini berisi *guard* → *node*. Kolom **UCD** menunjuk langkah di Use Case Description bagian 2, contohnya "03-n4" untuk UC-03 alur normal langkah 4 dan "03-3a" untuk alur alternatif 3a.

---

### AD-1 Activity Diagram Use Case Mencari Lapangan Terdekat

- **Mengganti Gambar 3.5.** Keterangannya: "Gambar 3.5 Activity Diagram Use Case Mencari Lapangan Terdekat".
- **Use case:** UC-03, dengan langkah UC-05 di dalamnya.
- **Lajur (kiri → kanan):** Pengguna | Sistem

| ID | Lajur | Jenis | Label | Ke | UCD |
|---|---|---|---|---|---|
| N0 | Pengguna | *Initial* | — | A1 | |
| A1 | Pengguna | Aksi | Membuka tab Home | M1 | 03-n1 |
| M1 | Sistem | *Merge* | — | D5 | |
| D5 | Sistem | *Decision* | — | `[GPS aktif]` → A2; `[GPS mati]` → M4 | |
| A2 | Sistem | Aksi | Meminta izin akses lokasi | A3 | 03-n2 |
| A3 | Pengguna | Aksi | Mengizinkan atau menolak akses lokasi | D1 | 03-n3 |
| D1 | Sistem | *Decision* | — | `[izin diberikan]` → A4; `[izin ditolak]` → M4 | |
| A4 | Sistem | Aksi | Mengambil koordinat GPS pengguna | M2 | 03-n4 |
| M4 | Sistem | *Merge* | — | D2 | |
| D2 | Sistem | *Decision* | — | `[ada lokasi default]` → A5; `[tidak ada lokasi default]` → A6 | |
| A5 | Sistem | Aksi | Memakai lokasi default dan menampilkan pemberitahuan | M2 | 03-3a |
| A6 | Sistem | Aksi | Menampilkan "Lokasi belum aktif" dan tombol Buka Pengaturan | A7 | 03-3b |
| A7 | Pengguna | Aksi | Mengaktifkan lokasi lewat pengaturan | M1 | 03-3b |
| M2 | Sistem | *Merge* | — | A8 | |
| A8 | Sistem | Aksi | Mengambil seluruh data lapangan | D3 | 03-n5 |
| D3 | Sistem | *Decision* | — | `[gagal dimuat]` → A9; `[data kosong]` → A10; `[data tersedia]` → A11 | |
| A9 | Sistem | Aksi | Menampilkan pesan kesalahan dan tombol Coba Lagi | F1 | 03-5a |
| A10 | Sistem | Aksi | Menampilkan "Belum ada lapangan di sekitar kamu." | F1 | 03-7a |
| A11 | Sistem | Aksi | Menghitung jarak setiap lapangan dengan Haversine Formula | A12 | 03-n6, UC-05 |
| A12 | Sistem | Aksi | Mengurutkan lapangan dari jarak terdekat | A13 | 03-n7 |
| A13 | Sistem | Aksi | Menampilkan daftar lapangan beserta jaraknya | M3 | 03-n7 |
| M3 | Pengguna | *Merge* | — | D4 | |
| D4 | Pengguna | *Decision* | — | `[ingin menyaring]` → A14; `[tidak menyaring]` → A16 | |
| A14 | Pengguna | Aksi | Mengetik kata kunci atau memilih chip olahraga | A15 | 03-S-1 |
| A15 | Sistem | Aksi | Menampilkan lapangan yang cocok | M3 | 03-S-1 |
| A16 | Pengguna | Aksi | Memilih satu lapangan | A17 | 03-n9 |
| A17 | Sistem | Aksi | Menampilkan Detail Lapangan | F1 | 03-n9 |
| F1 | Sistem | *Activity final* | — | — | |

Catatan:
- GPS diperiksa **sebelum** izin, sesuai `LocationService.ambilPosisi()`. Bila GPS mati, izin tidak diminta.
- *Note* pada A2: "Bila izin sudah pernah diberikan, permintaan tidak tampil lagi."
- *Note* pada A11: "UC-05 Menghitung Jarak Lapangan: d = 2R · atan2(√a, √(1−a)), R = 6.371 km."
- F1 boleh digambar sebagai tiga *final node* terpisah (dari A9, A10, A17) supaya garisnya tidak bersilangan.

### AD-2 Activity Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung

- **Mengganti Gambar 3.6.** Keterangannya: "Gambar 3.6 Activity Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung".
- **Use case:** UC-11, lalu UC-12.
- **Lajur (kiri → kanan):** Pengguna (Pemohon) | Sistem | Pengguna (Pembuat Aktivitas)
- **Membuat aktivitas tidak digambar di sini.** Itu use case lain (UC-10), dan pencampurannya adalah masalah A3-3.

| ID | Lajur | Jenis | Label | Ke | UCD |
|---|---|---|---|---|---|
| N0 | Pemohon | *Initial* | — | B1 | |
| B1 | Pemohon | Aksi | Membuka tab Teman | B2 | 11-pemicu |
| B2 | Sistem | Aksi | Menampilkan daftar aktivitas berstatus TERBUKA | M1 | 11-n1 |
| M1 | Pemohon | *Merge* | — | D1 | |
| D1 | Pemohon | *Decision* | — | `[ingin menyaring]` → B3; `[tidak menyaring]` → B5 | |
| B3 | Pemohon | Aksi | Memilih chip olahraga | B4 | 11-n2 |
| B4 | Sistem | Aksi | Menampilkan aktivitas yang cocok | M1 | 11-n2 |
| B5 | Pemohon | Aksi | Memilih satu aktivitas | D2 | 11-n3 |
| D2 | Sistem | *Decision* | — | `[aktivitas sendiri atau sudah menjadi peserta]` → B6; `[boleh bergabung]` → B18 | |
| B6 | Sistem | Aksi | Menampilkan aktivitas tanpa tombol Gabung | F1 | 11-3a, 11-3b |
| B18 | Pemohon | Aksi | Menekan Gabung | B7 | 11-n3 |
| B7 | Sistem | Aksi | Menyimpan permintaan gabung berstatus MENUNGGU dan mengirim notifikasi PERMINTAAN_GABUNG | B8 | 11-n4 |
| B8 | Sistem | Aksi | Menampilkan "Permintaan gabung terkirim." | B9 | 11-n5 |
| B9 | Pembuat | Aksi | Membuka notifikasi permintaan gabung | B10 | 12-pemicu |
| B10 | Sistem | Aksi | Menampilkan daftar Permintaan Masuk | D3 | 12-n1 |
| D3 | Pembuat | *Decision* | — | `[terima]` → B11; `[tolak]` → B15 | 12-n2, 12-2a |
| B11 | Sistem | Aksi | Memeriksa sisa kuota pemain | D4 | 12-n3 |
| D4 | Sistem | *Decision* | — | `[kuota penuh]` → B12; `[kuota tersedia]` → B13 | |
| B12 | Sistem | Aksi | Menampilkan "Slot penuh" | F2 | 12-3a |
| B13 | Sistem | Aksi | Mengubah status permintaan menjadi DITERIMA dan menambahkan pemohon ke daftar peserta | D5 | 12-n3 |
| D5 | Sistem | *Decision* | — | `[jumlah pemain tercapai]` → B14; `[belum tercapai]` → M2 | |
| B14 | Sistem | Aksi | Mengubah status aktivitas menjadi PENUH | M2 | 12-n4 |
| M2 | Sistem | *Merge* | — | B16 | |
| B16 | Sistem | Aksi | Mengirim notifikasi PERMINTAAN_DITERIMA | M3 | 12-n5 |
| B15 | Sistem | Aksi | Mengubah status permintaan menjadi DITOLAK dan mengirim notifikasi PERMINTAAN_DITOLAK | M3 | 12-2a |
| M3 | Sistem | *Merge* | — | B17 | |
| B17 | Pemohon | Aksi | Membuka notifikasi hasil permintaan | F3 | |
| F1, F2, F3 | lajur masing-masing | *Activity final* | — | — | |

Catatan:
- Di aplikasi tombol Gabung memang disembunyikan untuk pembuat dan peserta. Pemeriksaan yang sama di ViewModel hanya pengaman tambahan yang tidak bisa dicapai lewat tombol itu, jadi tidak digambar.
- *Note* pada B7: "Disimpan dalam satu operasi *batch*."
- *Note* yang mencakup B11–B16: "Dijalankan dalam satu Firestore Transaction."
- Nama lajur memakai kata "Pengguna" karena keduanya aktor yang sama (Pengguna) dalam peran berbeda, sesuai kamus 1.1. Jangan memakai "User A/User B" (A3-3).

### AD-3 Activity Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi

- **Gambar baru**, sesudah Gambar 3.6 (nomor akhirnya ditetapkan di langkah penomoran ulang, F). Keterangannya: "Activity Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi".
- **Use case:** UC-08, lalu UC-20.
- **Lajur (kiri → kanan):** Pengguna | Sistem | Mitra

| ID | Lajur | Jenis | Label | Ke | UCD |
|---|---|---|---|---|---|
| N0 | Pengguna | *Initial* | — | R1 | |
| R1 | Pengguna | Aksi | Menekan "Ajukan Reservasi" di Detail Lapangan mitra | R2 | 08-pemicu |
| R2 | Sistem | Aksi | Menampilkan form reservasi dan jam operasional | M1 | 08-n1 |
| M1 | Pengguna | *Merge* | — | R3 | |
| R3 | Pengguna | Aksi | Memilih tanggal | M2 | 08-n2 |
| M2 | Sistem | *Merge* | — | R4 | |
| R4 | Sistem | Aksi | Menampilkan pilihan jam beserta jam yang sudah penuh | D1 | 08-n3 |
| D1 | Sistem | *Decision* | — | `[tidak ada jam tersedia]` → R5; `[ada jam tersedia]` → R6 | |
| R5 | Sistem | Aksi | Menampilkan "Tidak ada jam tersedia di tanggal ini." | M1 | 08-3a |
| R6 | Pengguna | Aksi | Memilih durasi dan jam mulai | R7 | 08-n4 |
| R7 | Sistem | Aksi | Menampilkan estimasi total "dibayar di lokasi" | R8 | 08-n5 |
| R8 | Pengguna | Aksi | Menekan "Ajukan Reservasi" | R9 | 08-n6 |
| R9 | Sistem | Aksi | Memeriksa kunci slot setiap jam yang dipilih | D2 | 08-n7 |
| D2 | Sistem | *Decision* | — | `[ada slot yang sudah terisi]` → R10; `[semua slot kosong]` → R11 | |
| R10 | Sistem | Aksi | Menampilkan "Slot sudah dipesan" | M2 | 08-7a |
| R11 | Sistem | Aksi | Membuat reservasi berstatus MENUNGGU, mengunci slot, dan mengirim notifikasi BOOKING_BARU | R12 | 08-n8 |
| R12 | Sistem | Aksi | Menampilkan "Reservasi berhasil diajukan." | R13 | 08-n9 |
| R13 | Mitra | Aksi | Membuka notifikasi reservasi baru | R14 | 20-pemicu |
| R14 | Sistem | Aksi | Menampilkan daftar Booking Masuk | D3 | 20-n1 |
| D3 | Mitra | *Decision* | — | `[konfirmasi]` → R15; `[tolak]` → R16 | 20-n2, 20-2a |
| R15 | Sistem | Aksi | Mengubah status menjadi DIKONFIRMASI dan mengirim notifikasi BOOKING_DIKONFIRMASI | M3 | 20-n3 |
| R16 | Sistem | Aksi | Mengubah status menjadi DITOLAK, menghapus kunci slot, dan mengirim notifikasi BOOKING_DITOLAK | M3 | 20-2a |
| M3 | Sistem | *Merge* | — | R17 | |
| R17 | Pengguna | Aksi | Melihat status reservasi di Riwayat Pemesanan | F1 | |
| F1 | Pengguna | *Activity final* | — | — | |

Catatan:
- *Note* yang mencakup R9–R11: "Dijalankan dalam satu Firestore Transaction. Kunci slot: `slotBooking/{lapanganId}_{tanggal}_{jam}`." Inilah pencegahan *double booking*. Penguji kemungkinan besar menanyakannya.
- *Note* pada R15 dan R16: "Dijalankan dalam satu transaksi yang lebih dulu memastikan status masih MENUNGGU."
- Pembatalan oleh penyewa (UC-09) **tidak** digambar di sini. Pembatalan adalah use case tersendiri, dan cukup dijelaskan di Use Case Description-nya.

### 3.4 Yang sengaja tidak digambar

Alur pengecualian kecil hanya ada di Use Case Description, tidak di Activity Diagram, supaya diagramnya tetap terbaca:
- isian belum lengkap;
- koneksi terputus;
- "Permintaan ini sudah diproses." dan "Booking ini sudah diproses.";
- produk tambahan dan promo (fitur pendukung).

Jawaban bila ditanya penguji: Activity Diagram difokuskan pada alur utama dan keputusan penting, sedangkan seluruh pengecualian dirinci di Use Case Description. Jangan atributkan kalimat ini ke Dennis sebelum dicocokkan dengan bukunya (sejalan dengan langkah 1e).

## 4. Class Diagram (a) Model dan (b) MVVM

**Status: DRAF 8 Desember 2026.**
- Kode PlantUML ada di `docs/uml/3.7a-class-model.puml` dan `docs/uml/3.7b-class-mvvm.puml`.
- Class termasuk jenis diagram yang punya contoh PlantUML bawaan di VP, jadi kemungkinan bisa diimpor.
- Gambar 3.7 dipecah menjadi **(a)** dan **(b)** dengan satu nomor, supaya nomor gambar tidak bergeser (A4-5).

### 4.0 Keputusan 8 Desember 2026

| Kode | Keputusan | Akibatnya |
|---|---|---|
| K5 | **ERD ditambah**: Users mendapat `olahragaFavorit[]` dan `lokasiDefault`, dan ada entitas baru **Favorit** (subkoleksi `users/{userId}/favorit`, ID dokumen = `lapanganId`) | Tabel 3.15 menjadi **11 entitas**. Kalimat "sepuluh entitas" dan kotak kuning ERD (A7) disesuaikan di langkah 4. Class (a) memuat FavoritModel |
| K6 | **SlotBooking tidak digambar di Class Diagram** | Di kode tidak ada kelas SlotBooking. Dokumen kunci slot ditulis langsung oleh BookingRepository. Teks 3.3.2 poin 3 diberi satu kalimat penjelas (4.4) |
| K7 | **Kode forum disesuaikan dengan ERD**: `ForumPostModel.id` → `postId`, `ForumKomentarModel.id` → `komentarId`, `toMap()` → `toFirestore()` | **Selesai 28 Des** (lihat 4.5). Hanya rename, jadi perilaku aplikasi tidak berubah dan APK untuk SUS tidak perlu diganti. Diagram (a) **sudah** memakai nama baru |
| K8 | **Cakupan (b): kelas yang muncul di ketiga Sequence Diagram** | 17 kelas MVVM, ditambah ChangeNotifier, FirebaseFirestore (K9, bagian 5.0), dan 5 kotak nama Model. Teks menyebut bahwa modul lain (Map, Rating, Forum, Profil, Auth) memakai pola yang sama |

### 4.1 Aturan notasi (Dennis; temuan A4)

- **Kotak kelas tiga bagian:** nama, atribut, dan operasi.
- **Visibilitas:** `+` publik dan `-` privat. Di Dart, nama berawalan `_` bersifat privat.
- **Format atribut:** `nama: Tipe`.
- **Format operasi:** `nama(parameter: Tipe): TipeKembali`.
  - Operasi yang muncul di Sequence Diagram ditulis dengan parameter lengkap.
  - Operasi lain boleh ditulis tanpa parameter, misalnya `tambahLapangan()`.
  - *Getter* Dart, misalnya `get streamAktivitas`, digambar sebagai operasi tanpa parameter `streamAktivitas()`, karena di Sequence ia dipanggil seperti operasi.
  - Tipe berakhiran `?` boleh bernilai null. Di ViewModel, `Future<String?>` berarti null = berhasil dan teks = pesan kesalahan. `Future<BookingModel?>` berarti null = gagal (pesan disimpan di `pesanError`).
- **Stereotip lapisan:** `<<Model>>`, `<<View>>`, `<<ViewModel>>`, `<<Repository>>`, `<<Service>>`, `<<Flutter>>`, `<<Firebase>>`. Stereotip ini yang memperlihatkan MVVM. Bila mau, Galih boleh menambah *package* per lapisan di VP.
- **Jenis garis (A4-2):**

| Hubungan | Garis | Dipakai untuk |
|---|---|---|
| *Association* | Garis penuh, **multiplisitas di kedua ujung** | Hubungan data di (a). Di (b): ViewModel menyimpan Repository/Service di atributnya (berarah). Multiplisitasnya `0..*` ke `1`, karena satu objek Repository yang dibuat di `main.dart` dipakai bersama oleh ViewModel yang dibuat per layar. Khusus HomeViewModel `1` ke `1`, karena HomeViewModel hanya ada satu. Repository menyimpan FirebaseFirestore di atribut `_db` (berarah, `0..*` ke `1`, karena satu `FirebaseFirestore.instance` dipakai bersama) |
| *Composition* | Garis penuh, belah ketupat **hitam** di sisi "keseluruhan" | Bagian yang tidak bisa berdiri sendiri: subkoleksi (PermintaanGabung, ForumKomentar, Favorit) dan daftar tertanam (ProdukTambahan, ProdukPesanan) |
| *Generalization* | Segitiga kosong mengarah ke induk | ViewModel → ChangeNotifier |
| *Dependency* | Garis putus-putus berpanah, **tanpa multiplisitas** | `<<use>>`: View memakai ViewModel lewat Provider. `<<navigate>>`: View membuka View lain. `<<create>>`: Repository membuat objek Model |

Larangan: *dependency* tidak boleh diberi multiplisitas, dan tidak boleh ada relasi *extends* yang tidak ada di kode (A4-2).

### 4.2 Gambar 3.7 (a): kelas Model

Ada 12 kelas: 10 kelas yang mencerminkan entitas ERD, ditambah 2 kelas tertanam. Atributnya disalin dari kode dan sama dengan Tabel 3.15 setelah K5 dan K7 (A4-4).

| Kelas | Entitas ERD | Catatan |
|---|---|---|
| UserModel | Users | Termasuk `olahragaFavorit` dan `lokasiDefault` (K5). Operasi `salinDengan()` |
| LapanganModel | Lapangan | Ada atribut tambahan **`jarakKm`** yang **tidak disimpan di Firestore**. Atribut ini diisi HomeViewModel lewat `salinDenganJarak()` setelah Haversine dihitung. Atribut turunan `slotTersedia[]` di ERD tidak menjadi atribut kelas |
| ProdukTambahanModel | atribut *multivalued* `produkTambahan[]` pada Lapangan | *Composition* `1 *-- 0..5` (maksimal 5 produk) |
| AktivitasBermainModel | AktivitasBermain | Sama persis dengan ERD |
| PermintaanGabungModel | PermintaanGabung (*weak entity*) | *Composition* dari AktivitasBermainModel |
| RatingModel | Rating | Sama persis |
| BookingModel | Booking | Sama persis |
| ProdukPesananModel | atribut *multivalued* `produkTambahan[]` pada Booking | *Composition* `1 *-- 0..*` |
| NotifikasiModel | Notifikasi | Sama persis |
| ForumPostModel | ForumPost | `postId` (K7) |
| ForumKomentarModel | ForumKomentar (*weak entity*) | `komentarId` (K7). *Composition* dari ForumPostModel |
| FavoritModel | Favorit (baru, K5) | *Composition* dari UserModel. Berasosiasi `0..* -- 1` dengan LapanganModel |
| — | SlotBooking | Tidak punya kelas (K6) |

Relasi dan multiplisitasnya ada di berkas `.puml` dan diturunkan dari kolom Relasi Tabel 3.15. Ada dua relasi yang perlu diperhatikan:
- UserModel–LapanganModel `0..1 -- 0..*` (memiliki): lapangan umum hasil *seed* tidak punya pemilik.
- UserModel–BookingModel ada **dua** asosiasi: "melakukan" (penyewa, `userId`) dan "mengelola" (mitra, `pemilikId`). Sebelum 28 Des namanya "mengonfirmasi"; diganti karena mitra juga bisa menolak, dan karena garis ganda di ERD berarti setiap Booking pasti ikut relasi ini, padahal Booking berstatus MENUNGGU belum dikonfirmasi.
- **Ditambahkan 21 Des.** Tiga asosiasi ini sudah ada di Tabel 3.15 tetapi belum digambar, jadi sekarang ditambahkan:
  - UserModel–RatingModel `0..1 -- 0..*`, "membalas", untuk mitra yang membalas ulasan (`balasanMitra`). Hubungan ini terpisah dari "memberikan" oleh penulis ulasan.
  - NotifikasiModel–AktivitasBermainModel `0..* -- 0..1`, "merujuk (refId)".
  - NotifikasiModel–BookingModel `0..* -- 0..1`, "merujuk (refId)".

### 4.3 Gambar 3.7 (b): kelas MVVM

| Lapisan | Kelas | Muncul di Sequence |
|---|---|---|
| View | HomeScreen | SD-1 |
| | CariRekanScreen, DetailAktivitasScreen | SD-2 |
| | AjukanReservasiScreen, DashboardMitraScreen | SD-3 |
| | NotifikasiScreen | SD-2, SD-3 (penerima membuka notifikasi) |
| ViewModel | HomeViewModel | SD-1 |
| | AktivitasViewModel, DetailAktivitasViewModel | SD-2 |
| | BookingViewModel, DashboardMitraViewModel | SD-3 |
| | NotifikasiViewModel | SD-2, SD-3 |
| Repository | LapanganRepository | SD-1 |
| | AktivitasRepository | SD-2 |
| | BookingRepository | SD-3 |
| | NotifikasiRepository | SD-2, SD-3 |
| Service | LocationService (+ HasilLokasi) | SD-1 |
| Flutter | ChangeNotifier | Induk semua ViewModel. Di Sequence, `notifyListeners()` digambar sebagai *self-message* pada ViewModel, karena operasi ini milik ViewModel (warisan ChangeNotifier), bukan milik View. *Note* menjelaskan bahwa View mendengarkan ViewModel lewat Provider lalu membangun ulang tampilannya. (Diperbaiki 21 Des. Sebelumnya digambar sebagai pesan ViewModel → View, yang melanggar aturan 5.2.) |
| Firebase | FirebaseFirestore | SD-1, SD-2, SD-3 (K9). Operasi `collection()`, `runTransaction()`, `batch()`. Disimpan keempat Repository di atribut `- _db` |
| Model (nama saja) | LapanganModel, AktivitasBermainModel, PermintaanGabungModel, BookingModel, NotifikasiModel | Rinciannya di (a) |

- **Haversine tidak digambar sebagai kelas**, karena di kode ia berupa fungsi tingkat atas `hitungJarakHaversine()` di `core/utils/haversine.dart`, bukan kelas. Di (b), hal ini ditunjukkan dengan *note* pada HomeViewModel. Di Sequence, ia menjadi *self-message* HomeViewModel.
- **FirebaseFirestore digambar (K9).** Kelas ini berasal dari pustaka `cloud_firestore`, bukan buatan tim. Ia tetap dimasukkan karena di Sequence ia menjadi partisipan `:FirebaseFirestore`, dan aturan dosen menuntut setiap partisipan ada di Class Diagram. Yang terhubung dengannya hanya Repository, sehingga aturan lapisan View → ViewModel → Repository → Firestore terlihat di gambar.
- **Operasi fitur pendukung tidak ditampilkan**, misalnya `ubahUrutan()`, `ubahJadwal()`, `blokirSlot()`, dan `cariAktivitasByKode()`.

### 4.4 Kalimat untuk teks 3.3.2 poin 3 (ditulis di langkah 4)

- **Pemetaan ERD ke kelas (A7-2):** "Setiap entitas pada ERD (Gambar 3.20) dipetakan ke satu kelas Model dengan nama entitas ditambah akhiran Model, misalnya entitas Lapangan menjadi LapanganModel, dengan atribut yang sama. Pengecualiannya adalah SlotBooking: entitas ini hanya berupa dokumen kunci yang dibuat dan dihapus oleh BookingRepository di dalam Firestore Transaction, sehingga tidak memerlukan kelas Model."
- **Cakupan (b):** "Gambar 3.7 (b) memuat kelas View, ViewModel, Repository, dan Service yang terlibat pada ketiga Sequence Diagram, ditambah kelas FirebaseFirestore dari pustaka cloud_firestore yang dipakai Repository untuk mengakses basis data. Modul lain, seperti peta, rating, forum, profil, dan autentikasi, mengikuti pola lapisan yang sama."

### 4.5 Tugas kode dari K7 (terpisah dari langkah 2)

- [x] (28 Des) Rename `ForumPostModel.id` → `postId` dan `ForumKomentarModel.id` → `komentarId` beserta seluruh pemakainya, lalu `toMap()` → `toFirestore()` pada kedua model.
- [x] (28 Des) Jalankan `flutter analyze` dan `flutter test`, lalu pemeriksaan lapisan (`grep … cloud_firestore`).
- [x] (28 Des) Commit di cabang tersendiri (`perbaikan/nama-forum-dan-cek-ulang-lokasi`). Perubahan di `models/` hanya boleh di-merge integrator.
- Nama field di dokumen Firestore **tidak** berubah, karena ID diambil dari `doc.id` dan tidak disimpan sebagai field. Jadi tidak perlu migrasi data maupun perubahan Security Rules. (Sudah dicek 8 Des: `toMap()` kedua model tidak menyimpan `id`, dan pemakainya hanya ada di `buat_post_screen.dart` dan `detail_post_screen.dart`.)

## 5. Sequence Diagram ×3

**Status: DRAF 8 Desember 2026.**
- Kode PlantUML: `docs/uml/sd1-mencari-lapangan.puml`, `docs/uml/sd2-bergabung-aktivitas.puml`, dan `docs/uml/sd3-reservasi.puml`.
- VP punya contoh PlantUML bawaan untuk Sequence (*InteractionDiagram*), jadi kemungkinan bisa diimpor. Impornya belum diuji.
- Kalau impor gagal, gambar manual di VP dengan mengikuti berkas `.puml` dari atas ke bawah. Setiap baris `A -> B: x` adalah satu pesan.
- **21 Des:** impor memang tidak bisa. Gambar manual dengan acuan `docs/uml/png/sd1…sd3-*.png`. Nomor pesan di gambar acuan sama dengan tabel 5.4.

### 5.0 Keputusan 8 Desember 2026

| Kode | Keputusan | Akibatnya |
|---|---|---|
| K9 | **Firestore digambar sebagai objek `:FirebaseFirestore`** (*lifeline* biasa), bukan sebagai aktor | Kelas FirebaseFirestore masuk Class (b) dengan stereotip `<<Firebase>>`, dan keempat Repository mendapat atribut `- _db: FirebaseFirestore` (bagian 4.3). Usul lama A5-4, yaitu Firestore sebagai aktor sistem eksternal, dibatalkan |

Alasan K9, berguna bila penguji bertanya:
1. **Aturan dosen terpenuhi.** Setiap partisipan Sequence harus berupa objek dari kelas di Class Diagram. FirebaseFirestore memang kelas (dari pustaka `cloud_firestore`) dan objeknya disimpan setiap Repository di atribut `_db`, jadi ia sah dimasukkan ke Class (b).
2. **Sinkron dengan Use Case Diagram.** Di UCD, Firestore bukan aktor (kamus 1.1). Kalau di Sequence ia digambar sebagai aktor, kedua diagram tidak lagi sejalan.
3. **Aturan lapisan terlihat.** Hanya Repository yang mengirim pesan ke `:FirebaseFirestore`. View dan ViewModel tidak pernah menyentuhnya.

### 5.1 Aturan notasi (Dennis Tabel 2.4; temuan A5)

| Elemen | Aturan di diagram ini |
|---|---|
| Aktor | **Figur orang**, bukan kotak (A5-3). Namanya sama dengan UCD: Pengguna dan Mitra. Di SD-2, perannya ditulis dalam kurung, "Pengguna (Pemohon)" dan "Pengguna (Pembuat Aktivitas)", sama dengan lajur AD-2 |
| Objek | `:NamaKelas` (objek anonim). Nama kelas disalin persis dari Class (b). Di VP, isi *base classifier* setiap *lifeline* dengan kelas yang bersangkutan supaya VP ikut memeriksa kecocokannya (lewat jendela *Specification* lifeline; nama menunya bisa sedikit berbeda) |
| Pesan sinkron | Panah garis penuh. Labelnya **nama operasi di Class Diagram beserta argumennya**, misalnya `ambilSemuaLapangan()` |
| Pesan balik | Panah garis putus-putus. Labelnya nilai atau tipe yang dikembalikan, misalnya `List<LapanganModel>` atau `null (berhasil)` |
| Pesan dari/ke aktor | Kalimat tindakan atau teks UI yang dikutip persis, misalnya "Permintaan gabung terkirim." |
| *Self-message* | Panah kembali ke *lifeline* sendiri. Dipakai untuk `hitungJarakHaversine()` (UC-05), pengurutan jarak, pengambilan koordinat GPS, dan `notifyListeners()` |
| `<<create>>` | NotifikasiScreen membuka (membuat) DetailAktivitasScreen atau DashboardMitraScreen. Kotak objek yang dibuat diletakkan sejajar pesan ini, tidak di baris paling atas |
| *Combined fragment* | `alt` untuk pilihan yang saling lepas, dengan *guard* di setiap bagian. `opt` untuk langkah yang boleh terjadi. `loop` untuk perulangan |
| *Guard* | Tampil dengan **satu** pasang kurung siku, misalnya `[kuota penuh]`. Jangan dobel seperti "[[approve]]" (A5-3). **Di VP, ketik isinya saja, tanpa kurung** (`kuota penuh`), karena VP dan PlantUML menambahkan kurung sendiri. Kurung yang diketik manual menjadi ganda; ini dugaan kuat penyebab "[[approve]]" dan perlu dipastikan di VP. Tulis huruf kecil, sama dengan Activity: `terima`, `tolak`, `konfirmasi` |
| *Note* | Isi Firestore Transaction atau *batch*. Semua tulisan di dalamnya terjadi dalam satu operasi atomik, jadi tidak dipecah menjadi pesan terpisah |
| Penomoran | **Datar: 1, 2, 3, …** (A5-3). VP biasanya membuat nomor bertingkat seperti "1.2.1". Ubah lewat klik kanan latar diagram → *Sequence Number* → *Single Level* (nama menu perlu dicocokkan di VP) |
| *Execution occurrence* | Batang aktivasi digambar otomatis oleh VP. Istilah di teks dan Tabel 2.4: "*execution occurrence*", bukan "activation bar" (A8-2) |

Aturan penulisan pesan ke `:FirebaseFirestore`:
- Panggilan berantai ditulis sebagai satu pesan, misalnya `collection("notifikasi").doc(notifikasiId).update(sudahDibaca: true)`.
- `where(...)` ditulis karena menunjukkan data yang diminta. `orderBy(...)` dan `limit(...)` tidak ditulis karena hanya mengatur urutan dan jumlah. Pengurutan lapangan menurut jarak tetap terjadi di klien (pesan 15 SD-1), bukan di Firestore.
- Pesan yang berakhir dengan `snapshots()` adalah **Firestore listener**. Data baru datang sendiri tanpa diminta ulang, dan pesan baliknya diberi keterangan "(real-time)". Inilah cara kerja notifikasi in-app, **bukan** notifikasi *push* (A5-2).

### 5.2 Partisipan dan kecocokannya dengan Class Diagram

Semua partisipan di bawah ini ada di Gambar 3.7 (b), sesuai aturan A5-1. Partisipan lama yang **dihapus**: LBSService, Google Places API, "Aktivitas", dan NotifikasiService.

| Partisipan | Kelas di 3.7 (b) | SD-1 | SD-2 | SD-3 |
|---|---|---|---|---|
| Pengguna / Pengguna (Pemohon) / Pengguna (Pembuat Aktivitas) | — (aktor UCD) | ✓ | ✓ | ✓ |
| Mitra | — (aktor UCD) | | | ✓ |
| `:HomeScreen` | HomeScreen | ✓ | | |
| `:HomeViewModel` | HomeViewModel | ✓ | | |
| `:LocationService` | LocationService | ✓ | | |
| `:LapanganRepository` | LapanganRepository | ✓ | | |
| `:CariRekanScreen` | CariRekanScreen | | ✓ | |
| `:AktivitasViewModel` | AktivitasViewModel | | ✓ | |
| `:DetailAktivitasScreen` | DetailAktivitasScreen | | ✓ | |
| `:DetailAktivitasViewModel` | DetailAktivitasViewModel | | ✓ | |
| `:AktivitasRepository` | AktivitasRepository | | ✓ | |
| `:AjukanReservasiScreen` | AjukanReservasiScreen | | | ✓ |
| `:BookingViewModel` | BookingViewModel | | | ✓ |
| `:DashboardMitraScreen` | DashboardMitraScreen | | | ✓ |
| `:DashboardMitraViewModel` | DashboardMitraViewModel | | | ✓ |
| `:BookingRepository` | BookingRepository | | | ✓ |
| `:NotifikasiScreen` | NotifikasiScreen | | ✓ | ✓ |
| `:NotifikasiViewModel` | NotifikasiViewModel | | ✓ | ✓ |
| `:NotifikasiRepository` | NotifikasiRepository | | ✓ | ✓ |
| `:FirebaseFirestore` | FirebaseFirestore (K9) | ✓ | ✓ | ✓ |

Setiap pesan sinkron antarobjek juga ada sebagai operasi di kelas penerimanya. Pengecualiannya:
- `hitungJarakHaversine()` adalah fungsi tingkat atas, dan ini sudah dijelaskan oleh *note* di Class (b);
- pesan `<<create>>` memanggil konstruktor.

Cara memeriksa setelah gambar jadi: buka setiap pesan di VP, lalu pastikan operasinya bisa dipilih dari kelas *lifeline* penerima.

### 5.3 Daftar Sequence Diagram

| Kode | Keterangan gambar (A5-7) | Use case | Pasangan Activity | Berkas |
|---|---|---|---|---|
| SD-1 | "Gambar 3.8 Sequence Diagram Use Case Mencari Lapangan Terdekat" | UC-03 + UC-05 | AD-1 | `sd1-mencari-lapangan.puml` |
| SD-2 | "Gambar 3.9 Sequence Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung" | UC-11 + UC-12 | AD-2 | `sd2-bergabung-aktivitas.puml` |
| SD-3 | "Sequence Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi" (gambar baru; nomornya ditetapkan saat penomoran ulang, F) | UC-08 + UC-20 | AD-3 | `sd3-reservasi.puml` |

SD-2 dan SD-3 dibagi dua bagian dengan garis pemisah (`==`): bagian aktor pertama, lalu bagian aktor kedua yang menerima notifikasi. Kalau gambarnya terlalu lebar untuk halaman A4, Galih boleh memecah setiap diagram menjadi (a) dan (b) di garis pemisah itu, dengan satu nomor gambar (sama seperti Gambar 3.7).

### 5.4 Tabel sinkronisasi: pesan ↔ Activity ↔ Use Case Description

Nomor pesan adalah urutan panah di berkas `.puml`, termasuk pesan balik. Kalau VP tidak menomori pesan balik, nomor di gambar bisa berbeda dari tabel ini. Tabel ini tetap berguna untuk mencocokkan urutannya.

**SD-1 (dengan AD-1 dan UC-03/UC-05)**

| Pesan | Isi | AD-1 | UCD |
|---|---|---|---|
| 1–2 | Membuka tab Home, `muatLapangan()` | A1 | 03-n1 |
| 3–5 | `ambilPosisi()`, `opt` meminta izin lokasi (hanya bila GPS aktif) | D5, A2, A3 | 03-n2, 03-n3 |
| 6–7 | Mengambil koordinat GPS, `HasilLokasi` | D1, A4 | 03-n4 |
| 8–9 | `alt` lokasi tidak tersedia: "Lokasi belum aktif" | D2, A6 | 03-3b |
| *guard* bagian kedua `alt` | "[koordinat GPS atau lokasi default tersedia]": lokasi default dipakai bila GPS tidak tersedia | D2, A5 | 03-3a |
| 10–13 | `ambilSemuaLapangan()` → `collection("lapangan").get()` | A8 | 03-n5 |
| *note* | Gagal memuat → `pesanError`, Coba Lagi | A9 | 03-5a |
| 14 | `loop` `hitungJarakHaversine()` | A11 | 03-n6, UC-05 |
| 15 | Mengurutkan dari jarak terdekat | A12 | 03-n7 |
| 16–17 | `notifyListeners()`, daftar terurut tampil | A13 | 03-n7 |
| 18–21 | `opt` chip olahraga → `ubahFilterOlahraga()` | A14, A15 | 03-S-1 |

Sengaja tidak digambar:
- A7 (mengaktifkan lokasi di Pengaturan HP) terjadi di luar aplikasi.
- A10 (data kosong) hanya kondisi tampilan HomeScreen, tanpa pesan baru.
- A16–A17 (memilih lapangan) termasuk use case lain, UC-06.

**SD-2 (dengan AD-2 dan UC-11/UC-12)**

| Pesan | Isi | AD-2 | UCD |
|---|---|---|---|
| 1–8 | Membuka tab Teman, *stream* aktivitas TERBUKA | B1, B2 | 11-pemicu, 11-n1 |
| 9–11 | `opt` chip olahraga → `ubahFilterOlahraga()` | B3, B4 | 11-n2 |
| 12 | `alt` aktivitas sendiri / sudah peserta: tampil tanpa tombol Gabung | B5, D2, B6 | 11-3a, 11-3b |
| 13–14 | Menekan Gabung → `kirimPermintaanGabung()` | B18 | 11-n3 |
| 15–18 | `batch().commit()`: permintaan MENUNGGU + notifikasi | B7 | 11-n4 |
| 19–20 | "Permintaan gabung terkirim." | B8 | 11-n5 |
| 21–33 | Pembuat membuka notifikasi, ditandai dibaca, membuka Detail Aktivitas | B9 | 12-pemicu |
| 34–40 | *Stream* Permintaan Masuk | B10 | 12-n1 |
| 41–44 | Terima → `runTransaction()` | D3, B11 | 12-n2, 12-n3 |
| 45–48 | `alt` kuota penuh: "Slot penuh" | D4, B12 | 12-3a |
| 49–52 | Kuota tersedia: DITERIMA, peserta bertambah, PENUH bila tercapai, notifikasi | B13, D5, B14, B16 | 12-n3, 12-n4, 12-n5 |
| 53–60 | Tolak → `batch().commit()`: DITOLAK + notifikasi | B15 | 12-2a |

Sengaja tidak digambar:
- B17 (pemohon membuka notifikasi hasil), karena polanya sama dengan pesan 21–32.

**SD-3 (dengan AD-3 dan UC-08/UC-20)**

| Pesan | Isi | AD-3 | UCD |
|---|---|---|---|
| 1 | Membuka halaman Ajukan Reservasi | R1, R2 | 08-pemicu, 08-n1 |
| 2–9 | Memilih tanggal → `ambilSlotTerisi()`, jam penuh ditandai | R3, R4 | 08-n2, 08-n3 |
| 10–13 | Memilih durasi dan jam → `hitungRincian()`, estimasi "dibayar di lokasi" | R6, R7 | 08-n4, 08-n5 |
| 14–17 | Menekan Ajukan Reservasi → `runTransaction()` memeriksa kunci slot | R8, R9 | 08-n6, 08-n7 |
| 18–21 | `alt` ada slot terisi: "Slot sudah dipesan" | D2, R10 | 08-7a |
| 22–25 | Booking MENUNGGU + kunci slot + notifikasi BOOKING_BARU, "Reservasi berhasil diajukan." | R11, R12 | 08-n8, 08-n9 |
| 26–38 | Mitra membuka notifikasi, ditandai dibaca, membuka Dashboard Mitra | R13 | 20-pemicu |
| 39–45 | *Stream* Booking Masuk | R14 | 20-n1 |
| 46–53 | Konfirmasi → `runTransaction()`: DIKONFIRMASI + notifikasi | D3, R15 | 20-n2, 20-n3 |
| 54–61 | Tolak → `runTransaction()`: DITOLAK, kunci slot dihapus, notifikasi | R16 | 20-2a |

Sengaja tidak digambar:
- D1/R5 ("Tidak ada jam tersedia di tanggal ini.") hanya kondisi tampilan setelah pesan 9.
- R17 (Riwayat Pemesanan) termasuk alur use case lain.

### 5.5 Kalimat untuk teks (ditulis di langkah 4)

- **Pengganti kalimat hlm. 59 (A5-4, sekaligus C15):** "Sequence Diagram menggambarkan urutan pesan antarobjek pada tiga skenario utama, yaitu pencarian lapangan terdekat, pencarian rekan bermain, dan reservasi lapangan. Setiap partisipan merupakan objek dari kelas pada Gambar 3.7 (b), termasuk objek FirebaseFirestore yang dipakai lapisan Repository untuk membaca dan menulis data di Cloud Firestore."
- **Penjelasan Firestore listener (A5-2):** "Notifikasi diterima melalui Firestore listener: NotifikasiRepository memanggil snapshots() pada koleksi notifikasi, sehingga setiap dokumen notifikasi baru langsung diteruskan ke NotifikasiScreen tanpa layanan push."
- **Penjelasan *double booking* (SD-3):** "Pemeriksaan slot dan penyimpanan reservasi dijalankan dalam satu Firestore Transaction. Setiap jam yang dipilih memiliki dokumen kunci dengan ID slotBooking/{lapanganId}_{tanggal}_{jam}. Bila salah satu dokumen kunci sudah ada, transaksi dibatalkan dan pengguna menerima pesan 'Slot sudah dipesan', sehingga dua pengguna tidak dapat memesan jam yang sama."

### 5.6 Daftar periksa setelah digambar di VP

- [ ] Aktor berbentuk figur orang, namanya Pengguna atau Mitra (dengan peran dalam kurung di SD-2).
- [ ] Semua *lifeline* objek berformat `:NamaKelas`, dan kelasnya ada di Gambar 3.7 (b).
- [ ] Penomoran datar 1, 2, 3, …
- [ ] *Guard* memakai satu pasang kurung siku.
- [ ] Tidak ada tulisan "notif push", LBSService, Google Places API, atau NotifikasiService.
- [ ] Ada *note* transaksi di SD-2 (terima) dan SD-3 (ajukan, konfirmasi, tolak).
- [ ] Keterangan gambar memakai nama use case (5.3).
- [ ] Latar putih. *Watermark* Community Edition dibiarkan (A5-5).

## 6. Flowchart 3.1–3.3 dan Solusi 3

**Status: DRAF 8 Desember 2026.**
- Digambar manual. Contoh PlantUML bawaan VP tidak mencakup flowchart.
- Kalau VP Community Edition tidak menyediakan jenis diagram *Flowchart*, pakai alat yang dipakai untuk gambar lama (3.2 dan 3.3 tampaknya dibuat di draw.io). Syaratnya: latar putih dan tanpa *grid*.
- Gambar lama sudah dibaca ulang dari `_7`. Temuannya ditulis per gambar di bawah, sebagai tambahan atas kotak kuning A6-1.

### 6.0 Aturan notasi

Flowchart **bukan UML**, jadi aturannya berbeda dengan Activity Diagram.

| Simbol | Bentuk | Dipakai untuk |
|---|---|---|
| Terminator | Oval | "Mulai" dan "Selesai". Satu "Mulai"; "Selesai" boleh lebih dari satu |
| Proses | Persegi panjang | Pekerjaan sistem, misalnya menyimpan, menghitung, mengubah status |
| Input/Output | Jajaran genjang | Masukan pengguna (memilih, mengisi, menekan) dan keluaran ke layar (menampilkan) |
| Keputusan | Belah ketupat | **Pertanyaan** yang diakhiri tanda tanya, misalnya "Izin lokasi diberikan?". Cabangnya berlabel **Ya/Tidak** tanpa kurung siku, karena kurung siku adalah notasi *guard* UML |
| Konektor | Lingkaran kecil berhuruf | Menyambung alur yang terpotong kolom atau halaman (A, B, …) |
| Garis alir | Panah | Satu arah. Garis yang kembali ke langkah sebelumnya masuk ke **garis**, bukan ke simbol lain |

Aturan label (A6-3):
- Label langkah **disalin dari label aksi Activity Diagram** (AD-1, AD-2, AD-3) bila langkahnya sama. Kolom "AD" di setiap tabel menunjukkan pasangannya.
- Istilah mengikuti kamus 1.2: "aktivitas" (bukan *room*), "Pengguna" (bukan *user*), "pembuat aktivitas" (bukan *pemilik*), dan "reservasi".
- Teks UI dikutip persis, sama dengan Use Case Description.

**Temuan baru A6-4: Bab 2 belum punya teori flowchart.** Bab 2 hanya membahas UML (2.7) dan ERD (2.8), padahal 3.2.3 memakai empat flowchart. Usulannya, tambahkan subbab singkat "Flowchart" berisi definisi dan tabel simbol di atas, dengan sumber yang bisa dicek tim. Subbab ini menggeser nomor subbab Bab 2 sesudahnya, sehingga sebaiknya dikerjakan bersamaan dengan usul subbab MVVM (A8-1) supaya penomoran ulangnya cukup sekali. **Perlu keputusan Galih.**

Cara membaca tabel: kolom **Ke** berisi simbol berikutnya. Untuk keputusan, isinya "Ya → …; Tidak → …".

---

### FC-1 Gambar 3.1 Diagram Alir Kerangka Berpikir Penelitian

Keterangan gambar tetap. Masalah pada gambar lama, selain kotak kuning:
- **Kelima Sprint digambar bercabang** dari satu kotak lalu menyatu lagi, sehingga terlihat seperti berjalan paralel. Padahal Tabel 3.1 menyusunnya berurutan, dan keluaran setiap Sprint menjadi masukan Sprint berikutnya.
- **Kotak Evaluasi mengulang Sprint 5** ("Pengujian & Evaluasi").
- **Evaluasi hanya SUS dan Black Box**, padahal evaluasi pemecahan masalah ditambahkan (B12–B14).
- **Kotak akhir "Aplikasi berhasil menyelesaikan 3 permasalahan utama"** sudah menyimpulkan hasil sebelum penelitian dilakukan.
- **Deskripsi responden "usia 17–35 tahun, aktif olahraga, pengguna Android"** tidak bisa dibuktikan dari data kuesioner (B4). Kotak kuning `_7` masih memuat kalimat ini, jadi kotak kuning tersebut ikut diganti spesifikasi ini.

Inti perbaikannya adalah **benang merah yang terlihat di gambar**. Nomor masalah M1–M3 muncul lagi di kotak solusi dan kotak evaluasi, sehingga penguji bisa menelusuri satu masalah dari atas sampai bawah.

| ID | Simbol | Isi kotak | Ke |
|---|---|---|---|
| K1 | Proses (judul tahap) | **Identifikasi Masalah** | K2 |
| K2 | Proses | M1. Kesulitan mencari lapangan olahraga secara efisien · M2. Kesulitan mencari rekan bermain · M3. Kurangnya informasi lapangan yang terpusat dan *real-time* | K3 |
| K3 | Proses (judul tahap) | **Studi Literatur** | K4 |
| K4 | Proses | Tinjauan jurnal dan prosiding 2020–2025 · Hasil: tabel *State-of-the-Art* dan landasan teori (LBS, Haversine Formula, UML, Agile Scrum, SUS) | K5 |
| K5 | Proses (judul tahap) | **Pengumpulan Data** | K6 |
| K6 | Proses | Data primer: kuesioner daring 101 responden (1–25 April 2026) dan data lapangan mitra · Data sekunder: direktori pemesanan lapangan daring, diverifikasi manual melalui Google Maps | K7 |
| K7 | Proses (judul tahap) | **Perancangan Solusi** | K8 |
| K8 | Proses | Aplikasi mobile Android (Flutter, Firebase Firestore) · S1 → M1: pencarian lapangan berbasis LBS + GPS, Haversine Formula, peta flutter_map (OpenStreetMap) · S2 → M2: pencarian rekan bermain multiolahraga dan forum komunitas · S3 → M3: informasi lapangan terpusat, *rating* dan ulasan, serta reservasi lapangan mitra | K9 |
| K9 | Proses (judul tahap) | **Pengembangan Sistem: Agile Scrum, 5 Sprint** | K10 |
| K10 | Proses | Sprint 1: Analisis dan Perancangan Awal | K11 |
| K11 | Proses | Sprint 2: Perancangan Sistem (UML dan ERD) | K12 |
| K12 | Proses | Sprint 3: Implementasi Fitur Inti (LBS) | K13 |
| K13 | Proses | Sprint 4: Implementasi Fitur Sosial, *Rating*, dan Reservasi | K14 |
| K14 | Proses | Sprint 5: Pengujian dan Evaluasi | K15, K16, K17 |
| K15 | Proses | Black Box Testing: setiap fungsi berjalan sesuai kebutuhan fungsional | K18 |
| K16 | Proses | System Usability Scale (SUS): tingkat kemudahan penggunaan | K18 |
| K17 | Proses | Evaluasi pemecahan masalah: pernyataan PM-1–PM-4 untuk M1–M3 | K18 |
| K18 | Proses (judul tahap) | **Simpulan**: jawaban atas rumusan masalah 1–3 berdasarkan hasil evaluasi | K19 |
| K19 | Proses (judul tahap) | **Saran**: pengembangan lanjutan dari keterbatasan penelitian dan masukan responden | — |

Catatan:
- K10–K14 digambar **berurutan ke bawah**. Pilihan lain, kalau tempatnya sempit: ke samping kiri ke kanan, tetap dengan panah dari Sprint ke Sprint.
- K15–K17 boleh bercabang dari K14 dan menyatu di K18. Ketiganya memang pengukuran terpisah yang tidak saling menunggu, jadi percabangan di sini tidak menyesatkan.
- Diagram ini kerangka berpikir, bukan alur program, jadi tidak memakai Mulai/Selesai maupun keputusan. Ini sama dengan gambar lama.
- "Wawancara pengelola lapangan" **tidak ditulis** di K6. Frasa ini dihapus 21 Des, dan pada 28 Des Galih memutuskan wawancaranya tidak dilakukan (B5).
- Label Sprint disalin dari Tabel 3.1. Sprint 4 ditambah kata "Reservasi" karena isi Tabel 3.1 baris Sprint 4 memang mencakup reservasi. Kolom Tahapan Tabel 3.1 diubah sama di langkah 4.

### FC-2 Gambar 3.2 Flowchart Fitur Pencarian Lapangan Berbasis LBS

Keterangan gambar tetap. Masalah pada gambar lama, selain kotak kuning ("Harvesine"):
- Latar gelap.
- **Langkah Haversine digambar dua kali**, sebelum dan sesudah konektor A.
- **Langkah pengambilan data lapangan dari Firestore tidak ada**, padahal teks di bawah gambar menyebutnya.
- Keputusan "Meminta Izin Lokasi" bukan pertanyaan.
- Cabang tolak izin berakhir di "Tampilkan eror", padahal aplikasi memakai lokasi default atau menampilkan "Lokasi belum aktif" dan tombol Buka Pengaturan.
- Peta tidak tergambar, padahal teks di bawah gambar menyebut marker dan tombol "Lihat".
- Masih tertulis "User".

| ID | Simbol | Label | Ke | AD-1 |
|---|---|---|---|---|
| T0 | Terminator | Mulai | I1 | N0 |
| I1 | Input/Output | Membuka tab Home | D1 | A1 |
| D1 | Keputusan | Izin lokasi diberikan dan GPS aktif? | Ya → P1; Tidak → D2 | A2, A3, D1 |
| P1 | Proses | Mengambil koordinat GPS pengguna | P3 | A4 |
| D2 | Keputusan | Ada lokasi default? | Ya → P2; Tidak → O1 | D2 |
| P2 | Proses | Memakai lokasi default dan menampilkan pemberitahuan | P3 | A5 |
| O1 | Input/Output | Menampilkan "Lokasi belum aktif" dan tombol Buka Pengaturan | I2 | A6 |
| I2 | Input/Output | Mengaktifkan lokasi lewat pengaturan | garis menuju D1 | A7 |
| P3 | Proses | Mengambil seluruh data lapangan dari Firebase Firestore | P4 | A8 |
| P4 | Proses | Menghitung jarak setiap lapangan dengan Haversine Formula | P5 | A11 |
| P5 | Proses | Mengurutkan lapangan dari jarak terdekat | O2 | A12 |
| O2 | Input/Output | Menampilkan daftar lapangan beserta jaraknya | D3 | A13 |
| D3 | Keputusan | Ingin melihat peta? | Ya → I3; Tidak → I5 | — |
| I3 | Input/Output | Membuka tab Map | O3 | (UC-04) |
| O3 | Input/Output | Menampilkan marker lapangan di peta | I4 | (UC-04) |
| I4 | Input/Output | Mengetuk marker lalu menekan "Lihat" | O4 | (UC-04) |
| I5 | Input/Output | Memilih satu lapangan | O4 | A16 |
| O4 | Input/Output | Menampilkan Detail Lapangan | T1 | A17 |
| T1 | Terminator | Selesai | — | F1 |

Catatan:
- Konektor A hanya dipakai bila gambar dipecah dua kolom, misalnya di antara P3 dan P4. Haversine **tidak** diulang setelah konektor.
- Penyaringan chip olahraga dan pesan gagal memuat sengaja tidak digambar. Keduanya ada di AD-1 dan Use Case Description.
- Teks di bawah Gambar 3.2 sudah sesuai alur ini. Kalimat yang perlu ditambah: bila izin lokasi tidak diberikan, sistem memakai lokasi default pengguna, atau meminta pengguna mengaktifkan lokasi.

### FC-3 Gambar 3.3 Flowchart Fitur Pencarian Rekan Bermain

Keterangan gambar tetap. Masalah pada gambar lama, selain kotak kuning ("Room", "Aktifitas", cabang *rating*, latar gelap):
- **Tiga cabang buntu tanpa Selesai**: "Permintaan Ditolak", "Ubah Status jadi Penuh", dan "Menunggu Waktu Tiba".
- **Pemeriksaan kuota dilakukan sesudah peserta ditambahkan**. Di aplikasi, kuota diperiksa dulu di dalam transaksi (AD-2 B11, D4), dan bila penuh muncul "Slot penuh".
- **Cabang membuat aktivitas digabung dengan cabang bergabung** di "Aktivitas Bermain Siap", sehingga alurnya kabur.
- Penyaringan olahraga dan notifikasi ke pembuat tidak tergambar, padahal teks di bawah gambar menyebut keduanya.

| ID | Simbol | Label | Ke | AD-2 |
|---|---|---|---|---|
| T0 | Terminator | Mulai | I1 | N0 |
| I1 | Input/Output | Membuka tab Teman | O1 | B1 |
| O1 | Input/Output | Menampilkan daftar aktivitas berstatus TERBUKA | D1 | B2 |
| D1 | Keputusan | Membuat aktivitas baru? | Ya → I2; Tidak → D2 | — |
| I2 | Input/Output | Mengisi form aktivitas (jenis olahraga, jumlah pemain dibutuhkan, waktu, dan lapangan) | P1 | (UC-10) |
| P1 | Proses | Menyimpan aktivitas berstatus TERBUKA | O2 | (UC-10) |
| O2 | Input/Output | Menampilkan aktivitas di daftar pengguna lain | T1 | (UC-10) |
| D2 | Keputusan | Ingin menyaring? | Ya → I3; Tidak → I4 | D1 |
| I3 | Input/Output | Memilih chip olahraga | O3 | B3 |
| O3 | Input/Output | Menampilkan aktivitas yang cocok | garis menuju D2 | B4 |
| I4 | Input/Output | Memilih satu aktivitas | D3 | B5 |
| D3 | Keputusan | Aktivitas sendiri atau sudah menjadi peserta? | Ya → O4; Tidak → I6 | D2 |
| O4 | Input/Output | Menampilkan aktivitas tanpa tombol Gabung | T1 | B6 |
| I6 | Input/Output | Menekan Gabung | P2 | B18 |
| P2 | Proses | Menyimpan permintaan gabung berstatus MENUNGGU dan mengirim notifikasi PERMINTAAN_GABUNG | O5 | B7 |
| O5 | Input/Output | Menampilkan "Permintaan gabung terkirim." | I5 | B8 |
| I5 | Input/Output | Pembuat aktivitas membuka notifikasi permintaan gabung | O6 | B9 |
| O6 | Input/Output | Menampilkan daftar Permintaan Masuk | D4 | B10 |
| D4 | Keputusan | Pembuat menerima permintaan? | Ya → D5; Tidak → P5 | D3 |
| D5 | Keputusan | Kuota pemain masih tersedia? | Ya → P3; Tidak → O7 | B11, D4 |
| O7 | Input/Output | Menampilkan "Slot penuh" | T1 | B12 |
| P3 | Proses | Mengubah status permintaan menjadi DITERIMA dan menambahkan pemohon ke daftar peserta | D6 | B13 |
| D6 | Keputusan | Jumlah pemain tercapai? | Ya → P4; Tidak → P6 | D5 |
| P4 | Proses | Mengubah status aktivitas menjadi PENUH | P6 | B14 |
| P6 | Proses | Mengirim notifikasi PERMINTAAN_DITERIMA | T1 | B16 |
| P5 | Proses | Mengubah status permintaan menjadi DITOLAK dan mengirim notifikasi PERMINTAAN_DITOLAK | T1 | B15 |
| T1 | Terminator | Selesai | — | F1–F3 |

Catatan:
- Cabang membuat aktivitas (I2–O2) **boleh** ada di flowchart ini, walaupun tidak ada di AD-2. Flowchart menggambarkan seluruh fitur Solusi 2, sedangkan AD-2 hanya satu skenario use case. Labelnya mengikuti Use Case Description UC-10.
- T1 boleh digambar sebagai beberapa simbol Selesai supaya garisnya tidak bersilangan.
- Teks di bawah Gambar 3.3: "Pemilik aktivitas" diganti "Pembuat aktivitas". Tambahkan juga kalimat bahwa kuota diperiksa sebelum pemohon ditambahkan, sehingga jumlah peserta tidak melebihi kebutuhan.

### FC-4 Flowchart Solusi 3 (gambar baru)

- **Letak:** di 3.2.3 poin 3, setelah paragraf kedua Solusi 3 ("Untuk lapangan yang telah bermitra …") dan sebelum paragraf "Pengguna mengakses detail lapangan …".
- **Keterangan:** "Gambar 3.4 Flowchart Fitur Informasi Lapangan Terpusat dan Reservasi".
- **Penomoran:** gambar ini menggeser semua nomor gambar Bab 3 mulai dari Use Case Diagram (3.4 → 3.5, dan seterusnya). Nomor gambar di bagian 3 dan 5 spesifikasi ini masih memakai nomor lama sebagai penanda. Nomor akhirnya ditetapkan sekaligus saat penomoran ulang (F).
- **Cakupan:** sesuai rumusan masalah 3. Ada informasi lapangan, *rating*, dan reservasi lapangan mitra beserta tanggapan mitra.

| ID | Simbol | Label | Ke | AD / UCD |
|---|---|---|---|---|
| T0 | Terminator | Mulai | I1 | |
| I1 | Input/Output | Memilih lapangan dari daftar atau peta | O1 | 06-pemicu |
| O1 | Input/Output | Menampilkan Detail Lapangan: harga, jam operasional, fasilitas, kontak, *rating*, dan ulasan | D1 | 06-n1 |
| D1 | Keputusan | Ingin memberi *rating*? | Ya → I2; Tidak → D2 | 06-n4 |
| I2 | Input/Output | Memilih bintang 1–5 dan menulis ulasan | P1 | 07-n3 |
| P1 | Proses | Menyimpan *rating* dan memperbarui rata-rata *rating* lapangan | O2 | 07-n5 |
| O2 | Input/Output | Menampilkan "Terima kasih atas ratingmu!" | garis menuju D2 | 07-n6 |
| D2 | Keputusan | Lapangan mitra? | Ya → D3; Tidak → T1 | 06-n2, 06-2a |
| D3 | Keputusan | Ingin mengajukan reservasi? | Ya → I3; Tidak → T1 | 06-n4 |
| I3 | Input/Output | Memilih tanggal | O3 | AD-3 R3 |
| O3 | Input/Output | Menampilkan pilihan jam beserta jam yang sudah penuh | I4 | AD-3 R4 |
| I4 | Input/Output | Memilih durasi dan jam mulai, lalu menekan "Ajukan Reservasi" | D4 | AD-3 R6, R8 |
| D4 | Keputusan | Semua slot masih kosong? | Ya → P2; Tidak → O4 | AD-3 R9, D2 |
| O4 | Input/Output | Menampilkan "Slot sudah dipesan" | garis menuju O3 | AD-3 R10 |
| P2 | Proses | Membuat reservasi berstatus MENUNGGU, mengunci slot, dan mengirim notifikasi BOOKING_BARU | O5 | AD-3 R11 |
| O5 | Input/Output | Menampilkan "Reservasi berhasil diajukan." | I5 | AD-3 R12 |
| I5 | Input/Output | Mitra membuka notifikasi reservasi baru | D5 | AD-3 R13 |
| D5 | Keputusan | Mitra mengonfirmasi reservasi? | Ya → P3; Tidak → P4 | AD-3 D3 |
| P3 | Proses | Mengubah status menjadi DIKONFIRMASI dan mengirim notifikasi BOOKING_DIKONFIRMASI | T1 | AD-3 R15 |
| P4 | Proses | Mengubah status menjadi DITOLAK, menghapus kunci slot, dan mengirim notifikasi BOOKING_DITOLAK | T1 | AD-3 R16 |
| T1 | Terminator | Selesai | — | |

Catatan:
- D2 adalah inti Solusi 3. Lapangan umum hanya menampilkan informasi, sedangkan lapangan mitra bisa langsung direservasi tanpa menghubungi pengelola. Pembedaan ini juga ada di kasus uji BB-11/BB-12 dan BB-33/BB-34.
- Kalimat pengantar sebelum gambar: "Alur proses fitur informasi lapangan terpusat dan reservasi digambarkan pada Gambar 3.4 berikut."
- Paragraf sesudah gambar dimulai dengan "Berdasarkan Gambar 3.4, …", lalu ditambah kalimat tentang tanggapan mitra (konfirmasi atau tolak) dan pencegahan *double booking*. Tambahan ini dikerjakan di langkah 4, bersama B10.
- Pengelolaan informasi lapangan oleh mitra (UC-19) tidak digambar di sini, karena itu alur aktor lain dengan titik mulai sendiri. Cukup disebut di narasi Solusi 3, yang sudah ada.

### 6.5 Daftar periksa setelah digambar

- [ ] Latar putih, tanpa *grid*, dan semua teks terbaca saat dicetak A4.
- [ ] Tidak ada kata *room*, *aktifitas*, *harvesine*, *user*, OSMDroid, atau Google Places API.
- [ ] Setiap keputusan berupa pertanyaan, dan cabangnya berlabel Ya/Tidak.
- [ ] Tidak ada cabang buntu: setiap jalur berakhir di Selesai atau kembali ke garis sebelumnya.
- [ ] Label langkah sama dengan label aksi di AD-1, AD-2, dan AD-3 (kolom AD).
- [ ] Di Gambar 3.1, nomor M1–M3 muncul di kotak masalah, solusi, dan evaluasi.
