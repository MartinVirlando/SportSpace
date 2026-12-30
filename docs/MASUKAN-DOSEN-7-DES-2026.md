# Masukan Dosen Pembimbing (7 Desember 2026) dan Rencana Kerja

Masukan dari Pak Gintoro ini diberikan untuk file `_4`. Pengerjaannya dimulai dari file terbaru, **`SportSpace_Bab 1-5 Highlight hijau_7.docx`**. Sejak `_4`, yang berubah hanya rancangan UI (Gambar 3.10–3.19) dan tangkapan layar 4.3–4.4. Karena itu semua temuan di bawah masih berlaku di `_7`.

**Bagian 3 disusun dari pembacaan ulang seluruh `_7` (133 halaman) pada 7 Desember 2026.** Pembacaan dilakukan kalimat per kalimat, lalu dicocokkan dengan kode aplikasi dan gambar diagram aslinya.

Langkah kerja ada di **bagian 6**. Lanjutkan dari langkah pertama yang belum dicentang.

**Nomor halaman** di dokumen ini adalah nomor cetak di kaki halaman (BAB I mulai dari hlm. 1). Nomor di status bar Word = nomor cetak + 4.

---

## 1. Masukan dosen (teks asli)

> Perlu diperhatikan sinkronisasi antara semua diagram UML yang ada, mulai dari Use Case Diagram, Use Case Description, Activity Diagram, Classs Diagram, Sequence Diagram, pastikan semua konsisten untuk nama Use Case nya, pastikan semua Class yang digunakan di Sequence Diagram sinkron dg Class yang ada di Class Diagram, dan pastikan semuanya sudah sesuai dg teori UML dari buku referensi Allan Dennis (matkul Software Engineering).
>
> Silakan dibaca ulang dan diperhatikan 1 per 1 ya diagram2 ini
>
> Kmd pastikan dari tujuan dan manfaat penelitian - Identifikasi Permasalahan - verifikasinya (kuesioner/wawancara) bukti2 nya, kmd landasan teori pendukung permasalaahan tsb, solusi pemecahan masalah (fungsi2 dari solusi Anda harus bisa menjawab masalah2 yang muncul di atas), pastikan desain UML semua fungsinya sdh sesuai dan sinkron, kmd lanjut ke evaluasi solusi Anda, bgm cara mengukur solusi Anda sudah dapat memecahkan masalah di atas, bukti2nya ditampilkan, desain interfacenya dievaluasi, cek kesimpulan sudah menampilkan hal ini kah, kmd bagian yg masih blm baik atau bs ditingkatkan, bs masuk ke Saran
>
> Lakukan proof reading: baca bergantian 1 orang dulu, baca sampai selesai, lakukan pengecekan typo dan hal2 di atas, pastikan format sudah benar, kmd lakukan revisi perbaikan. Lanjutkan dengan orang kedua dari hasil proof reading dan perbaikan orang pertama, dst nya. Jadi yang dikirimkan ke saya, sdh dicek bergantian dan direvisi.

## 2. Cara kami memahaminya

- **A. UML.** Semua diagram harus saling sinkron dan sesuai teori di buku Dennis, Wixom, & Tegarden (2021), *Systems Analysis and Design: An Object-Oriented Approach with UML*, edisi 6. Rinciannya:
  - nama use case sama persis di Use Case Diagram, Use Case Description, Activity Diagram, dan Sequence Diagram;
  - setiap objek di Sequence Diagram adalah kelas yang ada di Class Diagram.
- **B. Benang merah.** Alur dari tujuan dan manfaat, masalah, bukti (kuesioner/wawancara), teori, solusi, UML, evaluasi (termasuk antarmuka), simpulan, sampai saran harus nyambung. Fungsi solusi harus menjawab masalah. Evaluasi harus mengukur apakah masalahnya terpecahkan, dan buktinya ditampilkan.
- **C. Proofreading bergiliran oleh anggota tim.** Orang kedua membaca hasil perbaikan orang pertama, dan seterusnya. Yang dikirim ke dosen adalah hasil akhirnya.

## 3. Temuan lengkap di `_7`

Setiap temuan diberi kode supaya bisa dirujuk di langkah kerja (bagian 6). Kolom **Siapa**: **C** = Claude (teks docx), **VP** = tim menggambar di Visual Paradigm, **T** = tim (data, uji, keputusan).

### A. UML dan teori UML

#### A1. Use Case Diagram (Gambar 3.4, hlm. 55)

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A1-1 | Nama aktor di diagram "User" dan "Pemilik", di teks "Pengguna Umum" dan "Pemilik Lapangan Mitra". "Pemilik" juga dipakai untuk "Mengelola aktivitas", padahal itu pemilik *aktivitas* | Satu nama aktor dipakai di semua diagram dan teks (ditetapkan di kamus, langkah 2) | VP |
| A1-2 | `<<include>>`/`<<extend>>` salah arti: "Mencari lapangan" *include* "Lihat detail"; "Booking" *extend* "Beri rating"; "Kelola info lapangan" *extend* "Booking"; "Mencari rekan" *include* "Membuat aktivitas" dan "Bergabung" | Ikuti spesifikasi langkah 2. *Include* = selalu terjadi, *extend* = kadang terjadi | VP |
| A1-3 | Use case belum ada: konfirmasi/tolak reservasi, tambah lapangan, terima/tolak permintaan gabung, batalkan reservasi, batalkan aktivitas, batalkan keikutsertaan, kelola post forum, berkomentar, lihat notifikasi, kelola profil | Ditambahkan sesuai daftar use case final | VP |
| A1-4 | Gaya nama campur: "Login / Register" (Inggris, digabung), "Lihat/Beri" bercampur dengan "Mencari/Membuat" | Pola Dennis: kata kerja + objek, bahasa Indonesia, seragam | VP |
| A1-5 | Generalisasi aktor belum ada, padahal teks (hlm. 56) menyebut mitra bisa memakai semua fungsi Pengguna Umum | Garis generalisasi Mitra → Pengguna Umum | VP |
| A1-6 | Batas sistem berlabel "System" | Ganti "Sport Space" | VP |

#### A2. Use Case Description

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A2-1 | **Belum ada sama sekali**, padahal Bab 2.7.1 (hlm. 15) menjelaskannya | Satu tabel per use case di 3.3.2, format Dennis: nama, ID, aktor utama, deskripsi singkat, *trigger*, relasi (*association, include, extend, generalization*), alur normal, *subflow*, alur alternatif/eksepsi | C |

#### A3. Activity Diagram (Gambar 3.5 hlm. 57, 3.6 hlm. 58)

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A3-1 | Isi 3.5 salah: yang tergambar alur cari rekan/buat aktivitas, bukan pencarian lapangan | Gambar baru sesuai spesifikasi | VP |
| A3-2 | 3.5 memakai fork/join untuk alur yang tidak paralel; ada tanda "M" di setiap elemen | Hapus fork/join yang tidak perlu dan tanda "M" | VP |
| A3-3 | 3.6: swimlane campur (User, User A, User B); urutan kacau ("Aktivitas berhasil dibuat" sesudah "Simpan request"); tanda "a" kecil; Mini Soccer belum ada di filter | Sesuai kotak kuning yang ada + spesifikasi | VP |
| A3-4 | **(baru)** *Guard* di 3.5 dan 3.6 ditulis "Ya"/"Tidak" tanpa kurung siku. Keputusan "Buat Aktivitas" milik pengguna, tapi diletakkan di lajur Sistem | *Guard* `[ya]`/`[tidak]`; keputusan pengguna di lajur pengguna | VP |
| A3-5 | Cakupan: hanya dua proses. Booking (solusi masalah 3) belum punya | **Tambah Activity Diagram Mengajukan Reservasi** (termasuk konfirmasi mitra). Keputusan 7 Des: ya | VP |
| A3-6 | Teks 3.3.2 poin 2 (hlm. 56): "dibuat untuk dua alur proses utama" | Jadi tiga, dengan nama use case yang persis sama | C |

#### A4. Class Diagram (Gambar 3.7, hlm. 58)

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A4-1 | Kelas di diagram (User, PemilikLapangan, LBSService, Peserta, NotifikasiService) tidak ada di teks, kode, maupun ERD | Gambar ulang dari kode | VP |
| A4-2 | "User *extends* LBSService" salah; semua relasi digambar *dependency* putus-putus tapi diberi *multiplicity* | *Association* garis lurus dengan *multiplicity* | VP |
| A4-3 | Kelas PermintaanGabung, Notifikasi, ForumPost, dan ForumKomentar tidak ada | Ditambahkan | VP |
| A4-4 | **(baru)** Nama atribut berbahasa Inggris dan tidak sama dengan ERD (`id`, `email`, `hargaSewa`, `ratingRata`, `bintang`), padahal aturan proyek: nama atribut = ERD Tabel 3.15 persis (`userId`, `surel`, `harga`, `ratingRata2`, `nilaiRating`) | Atribut kelas Model disalin dari Tabel 3.15 dan kode | VP |
| A4-5 | **(baru)** Sequence Diagram akan memakai kelas View (`HomeScreen` dst.), tapi kotak kuning 3.7 tidak mendaftarkan kelas View. Ini persis yang diminta dosen: kelas di Sequence harus ada di Class Diagram | Class Diagram memuat semua kelas yang muncul di ketiga Sequence Diagram. Usul: Gambar 3.7 **(a)** kelas Model (cermin ERD) dan **(b)** kelas MVVM (View, ViewModel, Repository, LocationService), supaya nomor gambar tidak bergeser | VP |

#### A5. Sequence Diagram (Gambar 3.8 hlm. 60, 3.9 hlm. 61)

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A5-1 | Partisipan LBSService, Google Places API (tidak dipakai), "Aktivitas", NotifikasiService tidak ada di Class Diagram baru | Partisipan = objek dari kelas di Gambar 3.7 | VP |
| A5-2 | Tertulis "notif push", padahal notifikasi lewat koleksi `notifikasi` + Firestore listener | Ganti sesuai kode | VP |
| A5-3 | Nomor pesan sampai "3.6.1.7.1.2", *guard* dobel "[[approve]]", aktor digambar kotak, pesan 1 "Buka Halaman Kerja", **(baru)** "Pilih Filter(Futsal" kurung tidak ditutup | Penomoran datar 1, 2, 3…; *guard* satu kurung; aktor figur orang | VP |
| A5-4 | **(baru)** Teks hlm. 59 menyebut Firebase Firestore "turut diikutsertakan sebagai partisipan", padahal Firestore bukan kelas di Class Diagram, jadi melanggar aturan dosen | ~~Usul: Firestore digambar sebagai aktor sistem eksternal~~. **Diputuskan 8 Des (K9):** Firestore digambar sebagai objek `:FirebaseFirestore`, dan kelasnya dimasukkan ke Class (b). Kalimat pengganti ada di SPESIFIKASI-UML 5.5 | VP + C |
| A5-5 | Ada *watermark* "Powered By: Visual Paradigm Community Edition" di pojok kanan bawah 3.8 dan 3.9 | Hilang sendiri bila memakai lisensi akademik. Dengan Community Edition, biarkan saja (itu ketentuan lisensinya) | VP |
| A5-6 | Cakupan: hanya dua skenario | **Tambah Sequence Diagram Mengajukan Reservasi** (termasuk konfirmasi mitra) | VP |
| A5-7 | Keterangan gambar belum memakai nama use case | Contoh: "Sequence Diagram Use Case Mencari Lapangan Terdekat" | C |

#### A6. Flowchart dan kerangka berpikir (Gambar 3.1–3.3)

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A6-1 | Kotak kuning 3.1 (Google Places API, OSMDroid), 3.2 ("Harvesine"), dan 3.3 ("Room", "Aktifitas", cabang rating, latar gelap) belum dikerjakan | Sesuai kotak kuning | VP |
| A6-2 | Solusi 3 tidak punya flowchart, padahal judul 3.2.3 "Narasi dan Flowchart" | **Tambah flowchart Solusi 3** (detail lapangan → rating / reservasi) | VP |
| A6-3 | Label langkah di flowchart harus sama dengan nama use case dan langkah Activity Diagram | Ikuti kamus | VP |
| A6-4 | **(baru, 8 Des)** Bab 2 tidak punya teori flowchart (hanya UML 2.7 dan ERD 2.8), padahal 3.2.3 memakai empat flowchart | Usul: subbab singkat "Flowchart" (definisi + tabel simbol), digabung dengan penomoran ulang A8-1. **Perlu keputusan Galih** dan sumber yang bisa dicek | C |
| A6-5 | **(baru, 8 Des)** Hasil baca ulang gambar: 3.1 menggambar 5 Sprint bercabang paralel, kotak Evaluasi mengulang Sprint 5, kotak akhir sudah menyimpulkan hasil. 3.2 mengulang langkah Haversine dua kali dan tidak punya langkah ambil data Firestore. 3.3 punya tiga cabang buntu dan memeriksa kuota sesudah menambah peserta | Spesifikasi FC-1…FC-3 di SPESIFIKASI-UML bagian 6 | VP |

#### A7. ERD (Gambar 3.20, hlm. 84)

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A7-1 | Gambar masih salinan Class Diagram | Kotak kuning sudah rinci (10 entitas, notasi Tabel 2.5) | VP |
| A7-2 | **(baru)** Nama entitas ERD (Users, Lapangan, …) dan kelas Model (UserModel, LapanganModel, …) perlu dipetakan | Satu kalimat pemetaan di teks ERD | C |

#### A8. Teori UML di Bab 2

| Kode | Masalah | Perbaikan | Siapa |
|---|---|---|---|
| A8-1 | MVVM belum punya subbab (hanya satu paragraf di 2.1, hlm. 10, tanpa sumber MVVM). Class dan Sequence Diagram disusun berdasarkan MVVM | Subbab baru tentang MVVM. Sumber usulan: dokumentasi resmi Flutter "Guide to app architecture" (memakai istilah View, ViewModel, Repository, Service, sama dengan kode). Usul letak: 2.2, lalu 2.2–2.13 bergeser +1 dan semua rujukan "Subbab 2.x" diperbarui | C |
| A8-2 | **(baru)** Tabel 2.4 (hlm. 20) menulis "Actor / Object (kotak di bagian atas)". Menurut Dennis, aktor digambar sebagai **figur orang** dan objek sebagai kotak `objek:Kelas`. Ini juga penyebab aktor di 3.8 dan 3.9 berbentuk kotak | Pisahkan baris Actor dan Object; tambah baris *Guard Condition* `[kondisi]`; "Activation Bar" → *Execution Occurrence* | C |
| A8-3 | **(baru)** Tabel 2.1 (hlm. 15) belum memuat relasi *generalization*, padahal diagram baru akan memakainya. "System Boundary" di Dennis bernama *subject boundary* | Tambah baris *Generalization*; sesuaikan istilah | C |
| A8-4 | **(baru)** Tabel 2.2 (hlm. 17) belum menjelaskan *guard condition* `[ ]` pada *decision node* | Tambahkan pada baris Decision Node | C |
| A8-5 | **(baru)** 2.7.1 (hlm. 15) menyebut "basic flow" dan "alternative flow". Dennis memakai *normal flow of events*, *subflows*, dan *alternate/exceptional flows*, serta daftar isian deskripsi (lihat A2-1) | Selaraskan istilah dan sebut isian deskripsinya dalam teks (tanpa tabel baru supaya nomor tabel Bab 2 tidak bergeser) | C |
| A8-6 | Nomor halaman kutipan Dennis belum terverifikasi. Gambar 2.5 dari hlm. 248, Tabel 2.2 dari hlm. 132, padahal keduanya tentang Activity Diagram. Definisi ERD (hlm. 211) dan Tabel 2.5 (notasi Chen) **mungkin tidak ada di buku edisi berorientasi objek ini**. Pengecekan otomatis lewat Google Books diblokir | Tim mencocokkan 9 kutipan Dennis yang bernomor halaman dengan buku/PDF. Kalau ERD tidak ada di Dennis, ganti sumber ERD (misalnya Visual Paradigm, n.d., yang sudah ada di pustaka) | T, lalu C |

### B. Benang merah: masalah → bukti → teori → solusi → UML → evaluasi → simpulan → saran

| Kode | Letak | Masalah | Perbaikan | Siapa |
|---|---|---|---|---|
| B1 | 2.13.4, hlm. 29 | **(baru)** Gap (1) berbunyi "tidak adanya platform yang mengintegrasikan LBS dengan fitur pencarian rekan bermain". Padahal Tabel 2.6 baris 2 sendiri menyebut Bawono & Prasetyo (2021) memakai LBS **dan** pencarian lawan tanding. Penguji bisa langsung menunjuk kontradiksi ini | Rumuskan gap sebagai **gabungan**: LBS + rekan bermain + multiolahraga + reservasi dalam satu aplikasi. Sama dengan kalimat penutup Tabel 3.2 (hlm. 38), yang sudah benar | C |
| B2 | 1.1 hlm. 2; 3.2.1 hlm. 37; 3.2.2 hlm. 39 | **(baru, terkonfirmasi data)** "85,2% responden pernah mengalami kesulitan mencari rekan". Data: 15 "Tidak Pernah", jadi 86 orang = **85,1%** | 85,1% di ketiga tempat | C |
| B2a | 1.1 hlm. 2; 3.2.1 hlm. 37; 3.2.2 hlm. 39 | **(baru, dari data mentah)** Cara mencari rekan tertulis "53,5% teman, 29,7% media sosial, 13,9% WhatsApp". Data sebenarnya: **teman 46 (45,5%), media sosial 36 (35,6%), WhatsApp 17 (16,8%)**, lainnya 2 (2,0%) | Ganti di ketiga tempat | C |
| B3 | 2.13.4, hlm. 29 | **(baru, terkonfirmasi data)** "56 responden (55,5%)": 56/101 = 55,4%. Angka 55,5 berasal dari menjumlahkan 31,7% + 23,8% yang sudah dibulatkan | 55,4% | C |
| B4 | 1.1, 1.5, 3.1, 3.2.2 | Bukti kuesioner hanya berupa angka di dalam kalimat dan tidak ada lampiran. **Dari data mentah:** kuesioner tidak menanyakan **usia** maupun **jenis HP**, padahal teks menyebut "101 responden aktif berolahraga berusia 17–35 tahun … pengguna Android". Selain itu, **9 responden (8,9%) menjawab "Tidak Pernah" berolahraga** | Rekap per masalah di 3.2.2 + **Lampiran** (daftar pertanyaan dan rekap). Deskripsi responden diganti dengan yang bisa dibuktikan: disebar daring **1–25 April 2026**, 101 jawaban, dan 92 responden (91,1%) berolahraga minimal 1–2 kali seminggu. Usia 17–35 dan Android disebut sebagai **sasaran penyebaran**, bukan hasil | C |
| B5 | 1.4.2 hlm. 6; 3.2.1 hlm. 36 | Manfaat bagi pemilik lapangan dan kalimat "telepon/WA rentan miskomunikasi, double booking" belum didukung bukti. Kuesioner hanya untuk pemain, mitra masih simulasi | ~~Wawancara pemilik lapangan (12–13 Des)~~ **tidak dilakukan (keputusan Galih, 28 Des)**. Jadi: lunakkan klaim menjadi manfaat yang *berpotensi* didapat, dan jadikan keterbatasan di Saran | C |
| B6 | 3.2.2 poin 2, hlm. 40–41 | **(baru)** Kebutuhan fungsional (8 butir) belum mencakup: autentikasi dan peran akun, notifikasi dalam aplikasi, serta pengelolaan lapangan dan konfirmasi/tolak reservasi oleh mitra. Padahal semuanya ada di Tabel 3.3, use case, dan Black Box. Akibatnya beberapa use case tidak punya kebutuhan asal | Lengkapi daftar kebutuhan fungsional | C |
| B7 | 3.3.1, hlm. 50 | **(baru)** Teks menyebut "kebutuhan fungsional dan nonfungsional sistem", padahal kebutuhan nonfungsional tidak pernah dijabarkan. Dennis membahas keduanya | Tambah daftar singkat kebutuhan nonfungsional di 3.2.2 (operasional: Android 7.0+, paket Firebase gratis; kinerja; keamanan: Security Rules; bahasa Indonesia) | C |
| B8 | akhir 3.2.3 | **(baru)** Belum ada satu tempat yang menunjukkan fungsi mana menjawab masalah mana, padahal ini inti permintaan dosen | **Tabel keterlacakan**: Masalah → bukti → kebutuhan fungsional → fungsi (Tabel 3.3) → use case → diagram → kasus uji Black Box → pernyataan evaluasi. Dipakai lagi di 4.3 dan Bab 5 | C |
| B9 | 1.3, 3.2.2, 3.3.1 | Forum (fungsi ke-6, kebutuhan ke-8) tidak terhubung ke masalah mana pun | Pijakan sebagai fungsi pendukung masalah 2: menurut data mentah, 36 responden (35,6%) mencari rekan lewat media sosial, dan Forum memberi ruang publik serupa di dalam aplikasi. Selain itu, 38 responden (37,6%) memilih "Pencarian rekan bermain" sebagai fitur yang paling diharapkan, dan angka ini belum dipakai di teks. Didukung Radzuan et al. (2024) tentang interaksi sosial antarpemain | C |
| B10 | 3.3.1, hlm. 49–50 | **(baru)** Narasi setelah Tabel 3.3 menjelaskan fungsi 1, 2–3, 4, dan 6, tetapi **fungsi 5 (Booking) tidak punya paragraf** | Tambah paragraf fungsi reservasi (kunci slot, konfirmasi mitra, pembatalan) | C |
| B11 | Tabel 3.3 hlm. 48; Tabel 3.9 hlm. 72; Tabel 3.10 hlm. 75; 2.12 hlm. 26 vs 4.1.8 hlm. 97 | **(baru)** 4.1.8 menyebut balas ulasan, jenis/tingkat/biaya aktivitas, mode tampilan, pengingat, serta Filter & Urutkan sebagai "Fitur Tambahan di Luar Rancangan Awal". Padahal semuanya sudah disebut di Bab 3 (Tabel 3.3 baris rating, Tabel 3.9, Tabel 3.10, dan 2.12) | Usul: judul 4.1.8 → "Fitur Pendukung di Luar Fungsi Utama", dengan kalimat bahwa fitur ini tidak dimodelkan dalam use case dan tidak diuji Black Box. Kalimat "Mitra … dapat membalas ulasan" dihapus dari Tabel 3.3 | C |
| B12 | 3.1 hlm. 34 | **(baru)** "SUS … memungkinkan klaim objektif mengenai keberhasilan aplikasi dalam menyelesaikan permasalahan **usability yang diangkat pada rumusan masalah**". Rumusan masalah tidak menyebut usability | Tulis ulang. Black Box membuktikan fitur berfungsi (rumusan "mengembangkan fitur"), SUS mengukur kemudahan pakai, dan **pernyataan pemecahan masalah** mengukur apakah masalah 1–3 terjawab | C |
| B13 | 1.3 poin 3 hlm. 4; 1.5 poin 4 hlm. 8; 1.6 BAB 4 hlm. 8; 3.1 ringkasan hlm. 35; 3.2.3 penutup hlm. 45; 4.3 pembuka hlm. 114 | Semua menyebut evaluasi hanya Black Box + SUS ("dua sisi") | Tambahkan evaluasi pemecahan masalah di semua tempat itu | C |
| B14 | 4.3 | **Belum ada yang mengukur apakah masalahnya terpecahkan** | Subbab baru **4.3.3 Evaluasi Pemecahan Masalah**: 4–5 pernyataan Likert di kuesioner SUS yang sama (draf di bagian 5), tabel rata-rata dan persentase setuju per masalah, dikaitkan dengan tabel keterlacakan (B8) | T (kuesioner), C (tulisan) |
| B15 | 4.3.1 | Antarmuka dinilai lewat Eight Golden Rules (oleh peneliti) dan SUS. Belum ada perbandingan rancangan Figma (Gambar 3.10–3.19) dengan hasil implementasi (Gambar 4.x) | Usul: tabel singkat "Kesesuaian rancangan dan implementasi antarmuka" (sesuai/berbeda + alasan) | C |
| B16 | 4.3.2 | Setiap use case harus punya minimal satu kasus uji. Saat ini **Melihat Notifikasi** dan **Mengelola Profil** belum punya | Tambah kasus uji, diuji ulang bersama yang lain di APK final | C (tulis), T (uji) |
| B17 | 5.1, hlm. 123–124 | Simpulan sudah per rumusan masalah, tapi buktinya hanya Black Box | Tambahkan hasil pernyataan pemecahan masalah per butir, dan SUS di butir 4 | C (setelah data) |
| B18 | 5.2, hlm. 124–125 | Saran berisi 10 keterbatasan teknis. Belum ada saran yang berasal dari **hasil evaluasi** (butir SUS terendah, pernyataan dengan skor terendah, masukan terbuka responden, kasus uji yang gagal). Daftar tunggu sudah ada, tapi co-host dan level pemain (keputusan 6 Nov) belum | Tambahkan setelah data ada | C |
| B19 | 4.1.9 hlm. 99 | "Per 23 November 2026 … 272 pengujian" | Perbarui tanggal saat build final. Jumlah uji di kode saat ini masih 272 | C |

### C. Proofreading (pembaca pertama: Claude, cek otomatis + baca utuh)

| Kode | Letak | Temuan | Perbaikan |
|---|---|---|---|
| C1 | 1.1 par. 2, hlm. 1 | Kalimat rusak: "Berdasarkan hasil kuesioner yang disebarkan, terdapat 101 responden …, ditemukan bahwa …"; "informasi lengkap dan terintegrasi harga, jam operasional, …" | "Hasil kuesioner terhadap 101 responden … menunjukkan bahwa …"; "informasi yang lengkap dan terintegrasi **mengenai** harga, …" |
| C2 | 1.3 poin 4, hlm. 5 | "dalam **peneliti** ini" | "penelitian" |
| C3 | Ket. Gambar 2.5, 2.6, 2.7 (hlm. 16, 18, 19) | "Dennis et al, 2021" | "et al." |
| C4 | Ket. Gambar 2.4 dan Tabel 2.1–2.5 (enam tempat) | Spasi sebelum ")": "p. 123 )" | "p. 123)" |
| C5 | Ket. Gambar 2.4, 2.5, 2.7 | Spasi ganda setelah nomor gambar | Satu spasi |
| C6 | Ket. Gambar 2.9, hlm. 24 | "(Imperva. n.d.)" | "(Imperva, n.d.)" |
| C7 | 2.9, 3.5, 3.6 | Gambar terpisah dari keterangannya | *Keep with next* pada paragraf gambar (3.5 dan 3.6 sekalian saat diganti) |
| C8 | Ket. Gambar 3.10, 3.11, 3.13, 3.14, 3.15 | "Rancangan **Perancangan** Halaman …", sedangkan 3.12 dan 3.16–3.19 "Rancangan Halaman …" | Seragamkan "Rancangan Halaman …" (**perlu konfirmasi**) |
| C9 | hlm. 2, 5, 27, 28, 39, 43, 54 | "antar pengguna", "antar pemain" | "antarpengguna", "antarpemain" (kata *antar* ditulis serangkai) |
| C10 | hlm. 5, 43, 125 | "multi-olahraga" bercampur "multiolahraga" (19 kali) | "multiolahraga". Label UI "Multi-Olahraga" di Tabel 3.5 tetap, karena itu teks aplikasi |
| C11 | hlm. 34, 40 | "booking online" | "pemesanan daring" atau *booking* daring |
| C12 | hlm. 35 | "Kesimpulan:" di ringkasan kerangka berpikir | "Simpulan:" (sama dengan judul Bab 5) |
| C13 | hlm. 50 | "koleksi Rating" | "koleksi rating" (nama koleksi di Firestore huruf kecil) |
| C14 | hlm. 50 | "status aktivitas menjadi status PENUH" | "status aktivitas menjadi PENUH" |
| C15 | hlm. 59 | "pencarian lapangan berbasis LBS, dan pencarian rekan bermain" (koma sebelum "dan" pada dua unsur) | Hapus koma (kalimat ini juga diubah oleh A5) |
| C16 | 2.11.1, hlm. 24 | "melalui storyboard dan wireframe sebelum implementasi", padahal skripsi tidak memuat storyboard atau wireframe | "melalui rancangan antarmuka di Figma sebelum implementasi" |
| C17 | Tabel 4.9 BB-33, hlm. 119 | Emoji "✅ Mitra Terdaftar" di dokumen formal | "Mitra Terdaftar" |
| C18 | hlm. 29–30 dan 88 | Belasan paragraf kosong dipakai untuk pindah halaman | Ganti dengan *page break*, supaya tata letak tidak bergeser saat isi di atasnya diubah |
| C19 | Daftar Pustaka, hlm. 126 | **"Figma. (n.d.). Use case diagram template & examples"**, padahal di teks (hlm. 62) dikutip sebagai alat perancangan UI | Ganti entri dengan situs Figma sebagai alat desain, atau hapus kutipannya |
| C20 | Daftar Pustaka, hlm. 128 | **"Visual Paradigm. (n.d.-a). What is class diagram?" tidak pernah dikutip di teks** | Hapus, lalu "n.d.-b" menjadi "n.d." (pustaka dan keterangan Gambar 2.8) |
| C21 | Daftar Pustaka | Format sumber daring tidak seragam: Imperva, flutter_map (2024), dan OSM (2024) tanpa "Diakses pada …", sedangkan yang lain memakainya. Entri buku Dennis memakai URL Google Books | Seragamkan. URL buku boleh dihapus |
| C22 | Judul (sampul) vs isi | Judul: "PENCARIAN **TEMAN** BERMAIN"; isi seluruhnya "rekan bermain" (55 kali) | Judul biasanya sudah terdaftar, jadi jangan diubah sepihak. Tanyakan ke Pak Gintoro, atau tambahkan satu kalimat di 1.1 bahwa yang dimaksud "teman bermain" pada judul adalah rekan bermain |
| C23 | 2.1, hlm. 9 | Flutter digolongkan sebagai *hybrid app*. Flutter lazim disebut *cross-platform* yang dikompilasi ke kode native | Opsional. Ini berpotensi ditanyakan penguji |
| C24 | Seluruh dokumen | Istilah *booking* (78 kali), pemesanan (60), dan reservasi (40) dipakai bergantian | Minimal untuk nama use case, judul subbab, dan keterangan gambar, pakai satu istilah sesuai label aplikasi ("Ajukan Reservasi", "Riwayat Pemesanan"). Ditetapkan di kamus langkah 2 |

**Yang sudah dicek dan aman:** tidak ada kata ganda, tidak ada halaman kosong (halaman 57 di status bar Word berisi lanjutan Tabel 3.4), dan semua nama kelas yang disebut di teks Bab 3–4 (`HomeViewModel`, `MapViewModel`, `AktivitasViewModel`, `BookingViewModel`, `ForumViewModel`, `ProfilViewModel`, `HomeScreen`, `MapScreen`, `DetailLapanganScreen`, `CariRekanScreen`, `LocationService`, dan ketujuh Repository) ada di kode.

### D. Hasil cek sumber dan data (7 Desember 2026, setelah file dari Galih masuk)

#### D1. Kuesioner pra-penelitian 101 responden

Sumber: Google Sheet "Kuesioner Validasi Kebutuhan … (Jawaban)" dan salinan xlsx-nya. Isinya sama: 101 baris, diisi 1–25 April 2026.

| Angka di skripsi | Data | Status |
|---|---|---|
| Cara mencari lapangan: Google Maps 39,6%, media sosial 30,7%, teman 15,8%, datang langsung 8,9% | 40, 31, 16, 9 (+5 lainnya, antara lain aplikasi AYO) | ✓ |
| Kesulitan mencari lapangan: sering 35,6%, selalu 18,8% | 36, 19 | ✓ |
| Informasi dibutuhkan: harga 68,3%, ketersediaan 60,4%, lokasi 42,6%, jam buka 40,6%, fasilitas 32,7% | 69, 61, 43, 41, 33 (rating 19 = 18,8%, belum disebut) | ✓ |
| Pernah kesulitan mencari rekan 85,2% | 86 = **85,1%** | ✗ (B2) |
| Kesulitan rekan: sering 31,7%, selalu 23,8% | 32, 24 | ✓ |
| Cara mencari rekan: teman 53,5%, media sosial 29,7%, WhatsApp 13,9% | **46 (45,5%), 36 (35,6%), 17 (16,8%)** | ✗ (B2a) |
| Tertarik aplikasi lapangan terdekat 87,1% | 88 | ✓ |
| Fitur rekan penting 77,2% | 78 | ✓ |
| Fitur diharapkan: harga & jam buka 72, booking 63, rating 45, peta 24 | 72, 63, 45, 24 (rekan bermain 38, belum disebut) | ✓ |
| Bersedia memakai 88,1% | 89 | ✓ |
| Sering/selalu kesulitan rekan: 56 (55,5%) | 56 = **55,4%** | ✗ (B3) |
| "101 responden aktif berolahraga berusia 17–35 tahun, pengguna Android" | Tidak ada pertanyaan usia/HP; 9 orang "Tidak Pernah" berolahraga | ✗ (B4) |

Catatan untuk lampiran: pertanyaan frekuensi olahraga tertulis "dalam sebulan?", tetapi pilihannya "x Seminggu". Biarkan apa adanya, karena instrumen yang sudah disebar tidak boleh diubah. Saat menulis cukup pakai satuan "per minggu" sesuai pilihan jawaban.

#### D2. Artikel Anantha Sekoh et al. (2025), dibaca utuh dari PDF

Aplikasinya bernama **AnyField**. Dibangun dengan Flutter/Dart, memakai metode Agile, dengan data dari wawancara 20 responden (10 pengelola fasilitas dan 10 pengguna) serta pengujian UAT. Isinya: login/registrasi, daftar lapangan per kategori olahraga (**badminton, sepak bola, futsal, tenis**), pemesanan tanggal/jam, pembayaran transfer bank, riwayat, dan pembatalan oleh admin. **Tidak ada GPS, jarak, maupun lapangan terdekat. Tidak ada rating. Tidak ada pencarian rekan bermain.**

| Letak di skripsi | Klaim | Hasil cek | Perbaikan |
|---|---|---|---|
| 1.1 hlm. 1; 3.2.2 hlm. 39 | Kesulitan menghubungi venue menurunkan minat berolahraga | ✓ Ada di abstrak, sebagai latar masalah | Tetap |
| 2.13.1 hlm. 27 | "membuktikan … secara signifikan meningkatkan partisipasi olahraga … mengurangi kendala akses" | ✗ Terlalu kuat. "Signifikan" hanya dipakai untuk efisiensi pengelolaan jadwal. Partisipasi berasal dari wawancara kualitatif | "… melalui wawancara terhadap 20 responden (10 pengelola dan 10 pengguna) menemukan bahwa aplikasi pemesanan meningkatkan efisiensi pengelolaan jadwal, dan kemudahan aksesnya mendorong partisipasi olahraga …" |
| Tabel 2.6 baris 5, hlm. 28 | Metode: "Mobile App, LBS, Cloud Backend" | ✗ Tidak ada LBS | "Flutter (Dart), Agile, wawancara 20 responden, UAT" |
| Tabel 2.6 baris 5 | Keterbatasan: "tidak multiolahraga" | ✗ **Salah**, AnyField mendukung 4 olahraga | "Tidak ada LBS (lapangan dipilih per kategori, tanpa jarak), tidak ada rating, tidak ada pencarian rekan bermain" |
| Tabel 2.6 baris 5 | Perbedaan: "mendukung multiolahraga" | ✗ Bukan pembeda | "Penelitian ini menambahkan LBS dengan jarak Haversine, pencarian rekan bermain, dan rating" |
| Tabel 3.2 kolom Anantha Sekoh, hlm. 37–38 | Jenis olahraga "Umum"; LBS ✓ | ✗ | Jenis olahraga: "Multiolahraga (badminton, sepak bola, futsal, tenis)". **LBS ✗**. Rekan ✗, rating ✗, booking ✓ tetap. Platform: "Android (Flutter)" |
| 2.13.4 gap (2), hlm. 29 | "tidak ada platform yang mencakup multiolahraga" | ✗ Dibantah artikel ini **dan** Febriansyah & Waluyo ("multifasilitas") | Masuk ke perbaikan B1: gap = **gabungan** LBS + rekan bermain + rating + reservasi |

**Peringatan tentang mutu artikel ini:** daftar pustakanya memuat entri yang tampak seperti contoh palsu, misalnya "J. Doe, R. Smith…", "A. Researcher, B. Developer, and C. Analyst", dan DOI berawalan 10.1234 (awalan contoh). Artikelnya sah terbit di Procedia, jadi boleh tetap dikutip. Tapi jangan jadikan satu-satunya penopang sebuah klaim: di 1.1 dan 3.2.2 klaim itu sudah didampingi Yolanda et al. dan Puntadewa et al. **Nilai tambahnya:** artikel ini mewawancarai 10 pengelola fasilitas, sehingga bisa dipakai sebagai pendukung literatur untuk manfaat bagi pemilik lapangan (B5), berdampingan dengan wawancara kita sendiri.

#### D3. Form SUS (https://forms.gle/bywAcxp8RLXmRPPH7)

**Sudah sesuai teori SUS (Brooke, 1996):** ada 10 pernyataan dengan urutan sama seperti aslinya; nomor ganjil bernada positif dan nomor genap negatif; skala 1–5; semua wajib diisi; ada bagian Masukan (bug, kebingungan, saran) yang bisa menjadi bahan Saran (B18). Dengan susunan ini, skor dihitung begini:
1. ganjil (1, 3, 5, 7, 9): jawaban − 1;
2. genap (2, 4, 6, 8, 10): 5 − jawaban;
3. jumlah kesepuluh skor × 2,5 = skor 0–100 per responden;
4. rata-ratakan seluruh responden, lalu tafsirkan dengan Bangor et al. (2009).

Pernyataan PM **dihitung terpisah** (rata-rata dan persentase setuju), jangan dimasukkan ke skor SUS.

| Kode | Temuan | Perbaikan |
|---|---|---|
| S1 | Label ujung skala kosong. Keterangan "1 = Sangat Tidak Setuju, 5 = Sangat Setuju" hanya ada di deskripsi bagian, sehingga mudah terlewat saat menggulir di HP | Isi label di **setiap** pertanyaan skala: 1 "Sangat Tidak Setuju", 5 "Sangat Setuju" |
| S2 | Bagian pernyataan pemecahan masalah (PM-1…PM-5, bagian 5a) belum ada | Bagian baru **setelah** 10 pernyataan SUS dan **sebelum** Masukan, dengan skala dan label yang sama |
| S3 | Belum ada daftar tugas yang harus dicoba responden | Tambahkan di deskripsi halaman pertama (bagian 5a) |
| S4 | Pilihan "Fitur yang sudah dicoba" belum memuat peta, rating, dan forum. Istilahnya "venue" dan "partner", sedangkan aplikasi memakai "lapangan" dan "rekan bermain" | Tambah pilihan "Melihat peta", "Memberi rating", "Menggunakan forum"; samakan istilah |
| S5 | Butir 4 "Saya membutuhkan bantuan orang agar bisa menggunakan aplikasi ini" kehilangan makna asli SUS (*technical person*) dan tanpa titik. Butir 7 "orang - orang" | Butir 4: "Saya rasa saya akan membutuhkan bantuan orang yang paham teknis untuk dapat menggunakan aplikasi ini." Butir 7: "Saya rasa kebanyakan orang akan cepat memahami cara menggunakan aplikasi ini." **Hanya ubah kalau belum ada jawaban yang masuk.** Kalau sudah ada, biarkan supaya semua responden menjawab kalimat yang sama |
| S6 | Pilihan "Tidak Pernah" pada frekuensi olahraga, dan usia diisi bebas | Tetap. Saat analisis, responden "Tidak Pernah" atau di luar 17–35 tahun dikeluarkan, dan hal ini disebut di 4.3.1 |
| S7 | "Nama" wajib, padahal deskripsi menjanjikan kerahasiaan | Jadikan opsional, atau tulis "Nama/inisial". Di skripsi responden ditulis R1, R2, … |
| S8 | Kalimat SUS di form berbeda dengan Tabel 4.7 skripsi (butir 1, 2, 4, 5, 6, 7, 10) | Setelah form final, Tabel 4.7 disalin persis dari form (sesuai kotak kuning) |

### E. Isian dan kotak kuning yang masih terbuka

- **Kotak kuning diagram (10):** 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8, 3.9, 3.20. Diganti spesifikasi langkah 2.
- **Kotak kuning Bab 4 (5):**
  - data Tabel 4.2;
  - SARAN Gambar 4.10 (foto SSD di post forum);
  - OPSIONAL faktor manusia;
  - DATA SUS;
  - PERLU DIUJI ULANG Tabel 4.9.
- **[ISI TIM]:**
  - prosesor dan RAM laptop, serta HP uji (Tabel 4.2);
  - jumlah, tanggal, dan media SUS;
  - Tabel 4.8;
  - kategori dan pembahasan SUS;
  - merek HP di 4.3.2;
  - BB-42 (forum kosong) dan BB-49 (Security Rules);
  - Simpulan butir 4.

### F. Konsekuensi penomoran

Tiga gambar baru (flowchart Solusi 3, Activity Reservasi, Sequence Reservasi) dan tabel baru (Use Case Description, keterlacakan, kebutuhan nonfungsional, kesesuaian UI) menggeser nomor gambar dan tabel Bab 3 dan Bab 4. Subbab MVVM baru menggeser 2.2–2.13 (kalau usul A8-1 diterima). Semua rujukan "Gambar/Tabel/Subbab x.y" di teks dan Daftar Isi diperbarui sekaligus di langkah 4 dan 8.

## 4. Keputusan dan jawaban

**Sebelumnya:**
- **Diagram tetap digambar tim di Visual Paradigm.** Claude membuat kamus nama (use case dan kelas, diambil dari kode) dan spesifikasi setiap diagram. Use Case Description dan teori MVVM ditulis Claude langsung di docx.
- **Wawancara pemilik lapangan tidak harus 10.** Satu narasumber boleh; 2–3 dari jenis lapangan berbeda lebih kuat. Wawancara hanya pendukung, bukti utama tetap kuesioner. Boleh lewat telepon, WhatsApp call, atau video call. Nomor lapangan ada di data seed. Nama boleh disamarkan ("Pengelola Lapangan A").
- **Proofreading dikerjakan tim secara bergiliran.** Claude menjadi pembaca pertama.

**Jawaban 7 Desember 2026:**
1. **Cakupan diagram: ya.** Tambah Activity dan Sequence Diagram untuk Reservasi (termasuk konfirmasi mitra). Rating dan Forum cukup use case dan Use Case Description.
2. **Data mentah kuesioner 101 responden masih ada.** Wawancara pemilik lapangan belum pernah; Galih bisa melakukannya akhir pekan **12–13 Desember 2026**.
3. **Kuesioner SUS dan pernyataan pemecahan masalah diurus teman Galih.**
4. **Urutan proofreading diatur tim sendiri.**
5. **PDF Anantha Sekoh dan konfirmasi keterangan "Rancangan Halaman": belum dikerjakan.**
6. **SUS dicoba di dua jenis perangkat:** pengguna Android memakai HP sendiri, pengguna iOS memakai HP Android yang disediakan peneliti. Akibatnya kriteria "menggunakan smartphone Android" di 1.3 butir 3 dan 4.3.1c harus diganti: responden mencoba aplikasi pada perangkat Android yang disediakan peneliti atau miliknya sendiri. Formulir memuat tautan APK dan pertanyaan perangkat yang dipakai, supaya jumlah per kelompok bisa dilaporkan.

## 5. Bahan yang dibutuhkan sebelum akhir pekan

### 5a. Draf pernyataan pemecahan masalah (untuk Google Form SUS)

Taruh sebagai **bagian terpisah setelah 10 pernyataan SUS**. Kalimat SUS jangan diubah. Skala 1 (sangat tidak setuju) sampai 5 (sangat setuju).

| Kode | Pernyataan | Menjawab |
|---|---|---|
| PM-1 | Dengan Sport Space, saya lebih mudah menemukan lapangan olahraga terdekat dari lokasi saya. | Masalah 1 |
| PM-2 | Informasi lapangan di Sport Space (harga, jam buka, fasilitas, rating) membantu saya memilih lapangan. | Masalah 3 |
| PM-3 | Dengan fitur Cari Rekan, saya lebih mudah menemukan rekan bermain. | Masalah 2 |
| PM-4 | Mengajukan reservasi lapangan mitra lewat Sport Space lebih mudah daripada menghubungi pengelola lapangan secara manual. | Masalah 3 |
| PM-5 (opsional) | Forum di Sport Space memudahkan saya berinteraksi dengan sesama pemain. | Pendukung masalah 2 |

Tambahan di formulir yang sama:
- identitas singkat (usia, olahraga yang dimainkan, HP Android), supaya kriteria *purposive sampling* bisa dibuktikan;
- satu pertanyaan terbuka: "Apa yang masih kurang atau perlu ditingkatkan dari Sport Space?" Jawabannya menjadi bahan Saran (B18).
- daftar tugas singkat yang harus dicoba responden sebelum mengisi: cari lapangan terdekat, buka detail, buat atau gabung aktivitas, ajukan reservasi di lapangan mitra, dan buat *post*. Tanpa ini, PM-4 dan PM-5 tidak bisa dijawab dengan jujur.

### 5b. Pedoman wawancara pemilik lapangan

Catat: nama/jabatan (boleh disamarkan), nama lapangan, jenis olahraga, tanggal, cara (telepon/WA), dan izin untuk dikutip.

1. Bagaimana pelanggan biasanya memesan lapangan: telepon, WhatsApp, datang langsung, atau aplikasi lain?
2. Kira-kira berapa pesanan per minggu, dan bagaimana jadwalnya dicatat?
3. Masalah apa yang pernah terjadi: jadwal bentrok (*double booking*), pelanggan tidak datang, salah paham jam atau harga? Seberapa sering?
4. Bagaimana calon pelanggan mengetahui harga, jam buka, dan jam yang masih kosong?
5. Bagaimana lapangan dipromosikan saat ini?
6. Setelah ditunjukkan Dashboard Mitra di APK: apakah fitur konfirmasi/tolak pemesanan, kunci jam, dan ubah informasi lapangan membantu? Apa yang kurang?
7. Bolehkah nama lapangan disebut di skripsi, atau disamarkan?

## 6. Langkah kerja

Urutan disusun supaya pekerjaan yang paling lama (SUS dan wawancara) dimulai lebih dulu.

- [ ] **1. Segera, tidak menunggu apa pun (tim)**
  - [x] 1a. Form SUS diperbaiki dan dicek (7 Des): S1–S5, S7, bagian PM, tautan APK (Drive, isinya sama persis dengan APK 4 Des), dan pertanyaan perangkat. Siap disebar. APK jangan diganti selama masa pengisian.
  - [ ] 1b. Hapus *post* forum foto SSD sebelum responden berikutnya. Akun "andri Sw" **jangan dihapus**: ia responden SUS pertama. Pastikan jawabannya memakai formulir versi final.
  - [x] 1c. Data mentah kuesioner 101 responden: Google Sheet dan xlsx sudah diterima dan dicek (bagian 3D1).
  - [x] 1d. PDF Anantha Sekoh et al. (2025) sudah diterima dan dibaca utuh (bagian 3D2).
  - [ ] 1e. Cocokkan 9 kutipan Dennis dengan buku/PDF (A8-6): hlm. 122, 123, 132, 177, 178, 205, 206, 211, 248. Cek juga apakah ERD dibahas di buku itu.
  - [ ] 1f. Putuskan keterangan "Rancangan Halaman …" (C8).
  - [x] ~~1g. Hubungi 2–3 pengelola lapangan untuk jadwal wawancara 12–13 Desember.~~ Dibatalkan 28 Des: wawancara tidak diperlukan (Galih).
- [ ] **2. Kamus dan spesifikasi UML (Claude)**, ditulis di `docs/SPESIFIKASI-UML.md`:
  - nama aktor, daftar use case final, dan istilah baku (C24);
  - isi Use Case Description;
  - spesifikasi Activity ×3, Class (a)(b), Sequence ×3, flowchart Solusi 3, serta perbaikan 3.1–3.3.
  - Hasilnya didiskusikan dulu bersama Galih sebelum digambar tim.
  - [x] 8 Des: kamus (aktor, istilah, 20 use case beserta relasi dan pemetaan ke KF, Tabel 3.3, dan BB) disetujui. Keputusannya: aktor **Pengguna/Mitra**, istilah **reservasi**, Haversine sebagai *include* "Menghitung Jarak Lapangan", dan Keluar masuk ke "Mengelola Profil".
  - [x] Kode PlantUML Use Case Diagram: `docs/uml/3.4-use-case.puml`.
  - [x] Galih menguji impornya ke VP (8 Des).
    - VP CE ternyata tidak bisa mengimpor PlantUML. Jalur yang dipakai sekarang: Claude membuat XML VP (`docs/uml/vpgen/`), lalu Galih mengimpornya lewat Project → Import → XML.
    - Use Case 3.4 sudah berhasil diimpor ke `uji-xml.vpp`, lengkap dengan System, Include, Extend, dan Generalisasi. Yang belum muncul hanya nama "Sport Space" di kotak System.
  - [x] ~~Galih membuat set contoh VP sekali (`docs/uml/vpgen/KIT-CONTOH.md`), lalu Claude membuat XML untuk semua diagram.~~ Dibatalkan 21 Des. Jalur XML VP ditinggalkan karena Claude tidak bisa memakai VP sepenuhnya. Penggantinya ada di langkah 3.
  - [x] Draf Use Case Description untuk 20 use case (8 Des), menunggu dibaca Galih.
  - [x] Draf spesifikasi Activity Diagram ×3 (8 Des), digambar manual, karena contoh PlantUML bawaan VP tidak mencakup Activity (belum diuji langsung).
  - [x] Draf spesifikasi Class Diagram (a) Model dan (b) MVVM beserta kode PlantUML (8 Des). Keputusan: ERD menjadi 11 entitas (Favorit + 2 atribut Users), SlotBooking tanpa kelas, rename forum id → postId/komentarId (tugas kode terpisah), dan cakupan (b) = kelas di 3 Sequence.
  - [x] Draf spesifikasi Sequence Diagram ×3 beserta kode PlantUML `docs/uml/sd1…sd3-*.puml` (8 Des). Keputusan K9: Firestore digambar sebagai objek `:FirebaseFirestore`, sehingga kelasnya ditambahkan ke Class (b) beserta atribut `_db` di Repository. Tipe kembalian ViewModel di (b) dicocokkan dengan kode (`String?`, `BookingModel?`), dan UC-11 n5 / AD-2 B8 disamakan dengan pesan "Permintaan gabung terkirim."
  - [x] Draf spesifikasi flowchart FC-1…FC-4 (3.1, 3.2, 3.3, dan Solusi 3 baru) (8 Des). Digambar manual. Temuan baru A6-4 (teori flowchart di Bab 2) dan A6-5 (kesalahan alur gambar lama).
  - [ ] Galih membaca seluruh draf (bagian 2–6) dan memutuskan A6-4.
- [ ] **3. Menggambar di Visual Paradigm (tim)**: 3.1, 3.2, 3.3, flowchart Solusi 3 (baru), Use Case, Activity ×3 (1 baru), Class (a)(b), Sequence ×3 (1 baru), ERD. Ekspor PNG berlatar putih. Diputuskan 7 Des: digambar Galih di Visual Paradigm.
  - 8 Des: **VP Community Edition 18.1** (gratis, non-komersial) terpasang di laptop Galih, di `%LOCALAPPDATA%\Programs\Visual Paradigm CE 18.1`; installer dicek SHA-256 dan tanda tangan digitalnya. Hasil ekspornya bertanda *watermark* Community Edition, sama dengan 3.8 dan 3.9 yang lama.
  - ~~Cara kerja 8 Des: Claude menulis PlantUML, lalu Galih mengimpornya ke VP~~. Impor ini ternyata tidak bisa (lihat langkah 2), dan jalur XML VP penggantinya juga ditinggalkan pada 21 Des.
  - **Cara kerja sejak 21 Des.** Claude membuat 14 gambar acuan di luar VP. Galih lalu menggambar ulang semuanya di VP dengan melihat gambar itu berdampingan dengan spesifikasi. Gambar acuan bukan gambar final skripsi.
    - **28 Des: 4 flowchart (FC-1…FC-4) dikerjakan Claude di draw.io**, bukan VP, karena flowchart bukan UML. Hasilnya di `docs/uml/drawio/`: satu berkas `.drawio` berisi 4 halaman dan 4 PNG. Label, bentuk, panah, dan cabang Ya/Tidak sudah dicocokkan dengan tabel spesifikasi bagian 6. Satu beda yang disengaja: FC-2 I3 ditulis "Membuka tab **Map**", sama dengan label di aplikasi dan UC-04 (tabel spesifikasi dan gambar acuan ikut diganti 28 Des).
    - **28 Des: 10 diagram sisanya dibuat Claude langsung di Visual Paradigm CE** lewat plugin Open API resminya, atas permintaan Galih supaya sama dengan gambar acuan. Hasilnya di `docs/uml/vp/`: proyek `sport-space-uml.vpp` (bisa dibuka dan diedit biasa) dan 10 PNG di `png/`. **Disetujui Galih 28 Des.**
      - Isi diagram di VP dicocokkan otomatis dengan sumber `.puml`/`.dot` (simpul, alur, *guard*, anggota kelas, multiplisitas, pesan, relasi, kardinalitas, atribut, catatan): semuanya cocok. Setiap gambar juga dibandingkan dengan acuannya, dan `.vpp`-nya sudah dicoba dibuka ulang.
      - Beda yang berasal dari VP: batang aktor di Sequence digambar penuh, pesan *create* putus-putus, *guard* berada di bawah tab fragmen, panah Activity terbuka, nama kelas tebal, dan ada *watermark* Community Edition.
      - Beda yang disengaja supaya terbaca: beberapa label dan ujung garis digeser agar tidak bertumpuk (termasuk "0. 10..*" di BookingModel); *lifeline* SD-1 berakhir di atas catatan penutup dan catatan itu lebih pendek; judul bagian di SD-2 dan SD-3 digeser dari *lifeline*.
      - Di ERD, sisi pemilik pada tiga relasi lemah (Users–menyimpan, AktivitasBermain–memiliki, ForumPost–memiliki) memakai *Generic Connector*, karena VP menolak garis tunggal pada relasi lemah.
      - Membuat ulang (VP harus tertutup): `bash docs/uml/vp/jalankan.sh`, lalu `node docs/uml/vp/periksa.js <folder hasil>`. Skrip menulis ke folder sementara, jadi suntingan tangan di `sport-space-uml.vpp` tidak tertimpa.
    - **28 Des: diagram dicocokkan ulang dengan kode, lalu diperbaiki** atas persetujuan Galih. Perbaikannya sudah ada di gambar acuan, VP, draw.io, dan spesifikasi:
      1. AD-2, SD-2, FC-3, UC-11: aktivitas sendiri atau yang sudah diikuti tampil **tanpa tombol Gabung**, bukan dengan pesan penolakan. "Menekan Gabung" menjadi langkah sendiri, dan SD-2 kini 60 pesan (tadinya 61).
      2. AD-1, SD-1, UC-03: GPS diperiksa lebih dulu. Bila GPS mati, izin tidak diminta.
      3. Class (b): enam garis ViewModel → Repository menjadi `0..*` ke `1`. HomeViewModel tetap `1` ke `1`.
      4. FC-2: "tab Peta" di gambar acuan dan spesifikasi menjadi "tab Map". Versi draw.io sudah benar sejak awal.
      5. ERD dan Class (a): relasi mitra ke Booking "mengonfirmasi" menjadi **"mengelola"**. Tabel 3.15 menyusul di `_8`.
      - Kode: K7 selesai. Di Home dan Map, posisi kini dicek ulang saat pengguna **kembali** dari Pengaturan (dulu saat Pengaturan baru dibuka), sesuai UC-03 3b. Tiga test baru di `test/muat_ulang_lokasi_test.dart`. Belum dicoba di HP fisik.
    - Sumber diagram ada di `docs/uml/`. Use Case, Class, dan Sequence ditulis dengan PlantUML (`.puml`). Flowchart, Activity, dan ERD ditulis dengan Graphviz DOT (`.dot`), karena Activity PlantUML tidak bisa menggambar *merge node* dan lajur persis seperti spesifikasi.
    - Hasil gambarnya ada di `docs/uml/png/`. Cara membuat ulang: `bash docs/uml/render.sh [berkas…]`. Alat yang dipakai PlantUML 1.2026.10 di `C:\Users\galih\tools\plantuml\`, dan Chrome headless untuk mengubah SVG menjadi PNG.
    - [x] Ke-14 gambar sudah dirender dan dicocokkan dengan tabel spesifikasi:
      - FC-1…FC-4: `fc1`–`fc4`;
      - Use Case: `3.4`;
      - Activity: `ad1`–`ad3`;
      - Class: `3.7a`, `3.7b`;
      - Sequence: `sd1`–`sd3`;
      - ERD satu gambar: `3.20-erd`. (`3.20a` dan `3.20b` hanya bahan pembuatnya, tidak dipakai di skripsi.)
    - Perubahan yang dibuat saat menggambar acuan (21 Des):
      - Sequence: *guard* ditulis **tanpa kurung siku**, karena PlantUML dan VP menambahkannya sendiri. Kurung yang diketik manual menjadi `[[…]]`; inilah dugaan penyebab A5-3.
      - Sequence: *guard* `terima`/`tolak`/`konfirmasi` ditulis huruf kecil, sama dengan Activity.
      - Class (a) mendapat tiga asosiasi yang ada di Tabel 3.15 tetapi belum digambar: *membalas* (mitra–Rating), dan *merujuk* dua kali (Notifikasi–Aktivitas, Notifikasi–Booking).
    - [x] **Bentuk ERD (diputuskan 22 Des, Galih mengikuti saran Claude).** Satu gambar Chen dengan semua atribut (sekitar 110) tidak terbaca. Jadi Gambar 3.20 adalah **satu gambar** (`3.20-erd`) berisi 11 entitas, 23 relasi, kardinalitas, partisipasi, dan **atribut penting saja**: atribut kunci (garis bawah; *partial key* putus-putus), *multivalued* (elips ganda), dan *derived* (elips putus-putus). Atribut lengkap ada di Tabel 3.15.
      - Alasannya: ERD tanpa atribut sama sekali tidak memakai notasi atribut di Tabel 2.5, padahal kotak kuning 3.20 meminta atributnya.
      - Pilihan sebelumnya (dua lembar, entitas-relasi dan atribut) dibatalkan. `3.20b` tidak dipakai karena tanpa relasi ia bukan ERD.
      - Kekurangan: hasilnya lebar. Saat menggambar di VP, taruh Users di tengah supaya garisnya tidak memanjang, dan tata letak agar muat satu halaman A4 landscape.
    - [x] **ERD diganti ke bentuk tabel (28 Des sore, permintaan Galih; menggantikan keputusan 22 Des).** Gambar 3.20 kini memakai jenis diagram ERD bawaan VP (notasi *crow's foot*) dengan warna dan gaya diagram lama di `_7`: isi biru RGB(122,207,245), garis hitam, judul tebal.
      - Isinya 11 entitas, 23 relasi, dan **semua** 106 atribut beserta PK, FK, dan tipe data Firestore. `node docs/uml/vp/periksa.js` mencocokkannya dengan `3.20a`, `3.20b`, dan `3.7a`.
      - Berkas: `docs/uml/vp/png/3.20-erd.png` (siap tempel) dan `docs/uml/vp/sport-space-uml-biru.vpp` (bisa diedit; versi ERD saja: `sport-space-erd.vpp`). ERD di dalam `sport-space-uml.vpp` dan `docs/uml/png/` masih versi Chen lama, jangan dipakai.
      - Garis utuh = subkoleksi (*identifying*), garis putus-putus = relasi biasa. `<<turunan>>` = atribut turunan.
      - Alasannya: Gambar 2.8 di Bab 2 juga berbentuk tabel, dan semua atribut terbaca. Akibatnya Tabel 2.5 harus diganti (langkah 4).
    - [x] **9 diagram VP lain disamakan dengan template lama (28 Des sore, permintaan Galih).** Warna dan desain gambar lama di `_7` dipelajari dulu, lalu ditiru. Isi diagram tidak berubah. Menunggu ditinjau Galih.
      - Yang ditiru: isi biru RGB(122,207,245), garis hitam, latar putih; Use Case dengan garis siku, aktor di kiri dan kanan, dan kotak sistem biru; lajur Activity bergaris tebal dengan label di samping garis; Class dalam kolom dengan garis siku; Sequence dengan kepala dan batang aktivasi biru serta label di tengah panah.
      - Yang sengaja **tidak** ditiru karena masukan dosen (A5-3, A8-2): aktor tetap figur orang, nomor pesan tetap datar (1, 2, 3, …), dan *guard* tetap berkurung siku tunggal.
      - Berkas: 10 PNG siap tempel di `docs/uml/vp/png/` dan `docs/uml/vp/sport-space-uml-biru.vpp` (ke-10 diagram, termasuk ERD tabel). `sport-space-uml.vpp` adalah versi putih lama.
      - Pemeriksaan: `periksa.js` mencocokkan semua kelompok isi dengan sumbernya, termasuk ujung pesan di batang aktivasi; `.vpp`-nya dicoba dibuka ulang dan ke-10 diagramnya bisa diekspor. Tata letaknya dibuat oleh `docs/uml/vp/gaya-lama.js`, yang dipanggil `jalankan.sh`.
      - Diputuskan 28 Des (jawaban yang disampaikan Galih): SD-2 dan SD-3 tetap satu gambar utuh walau tulisannya kecil di halaman cetak (sekitar 1,7 pt, halaman rebah). File `.vpp` dicantumkan di berkas skripsi supaya bisa dibuka dan diperbesar.
      - **Tata letak Gambar 3.4 diubah (30 Des, dipilih Galih dari pratinjau).** Use case Mitra tadinya berada di tengah use case Pengguna, sehingga membingungkan. Sekarang Mitra di kiri, di bawah Pengguna, dan "Mengelola Lapangan" serta "Menanggapi Reservasi" menjadi kelompok sendiri di paling bawah. Panah generalisasinya lurus ke atas. Isinya tidak berubah: 2 aktor, 20 use case, 22 relasi. Letak ini sengaja berbeda dari gambar lama di `_7`.
    - [x] **Partial key (21 Des).** (Tidak berlaku lagi sejak ERD berbentuk tabel.) Key ketiga weak entity (PermintaanGabung.userId, ForumKomentar.komentarId, Favorit.lapanganId) kini bergaris bawah **putus-putus**. Ini sesuai Tabel 2.5 yang menyebut weak entity "tidak memiliki kunci primer sendiri". Akibatnya Tabel 2.5 perlu baris baru (lihat langkah 4).
    - [x] **K6 FC-1 (21 Des).** Frasa "wawancara pengelola lapangan" dihapus, karena wawancaranya belum terkonfirmasi. 28 Des: wawancara dipastikan tidak dilakukan, jadi FC-1 yang sekarang sudah final untuk butir ini.
    - Tambahan "memiliki slot" di Tabel 3.15 masuk langkah 4, karena itu perubahan docx.
    - [x] **Pemeriksaan silang mekanis (21 Des)**, dengan skrip yang membaca berkas diagram, spesifikasi, kode, dan teks `_7`:
      - AD-1…AD-3 dan FC-1…FC-4 ↔ tabel spesifikasi: setiap node, label, lajur, panah, dan *guard* cocok.
      - SD-1…SD-3 ↔ tabel 5.4: nomor dan isi pesan cocok.
      - SD ↔ Class (b): setiap partisipan adalah kelas di (b), dan setiap pesan adalah operasi kelas penerimanya, dengan parameter yang sama.
      - Class (b) ↔ kode: 11 kelas, 49 operasi, dan 27 atribut semuanya ada di `lib/`.
      - Use Case 3.4 ↔ spesifikasi 1.3: 20 nama, asosiasi, *include*, *extend*, dan generalisasi cocok.
      - Tabel 3.15 ↔ ERD (b) ↔ Class (a) ↔ `lib/models`: bedanya hanya yang sudah diputuskan, yaitu K5 (Favorit, `olahragaFavorit`, `lokasiDefault`), `slotTersedia`/`jarakKm` (4.2), dan K7 (`postId`/`komentarId` saat itu masih `id` di kode; selesai 28 Des).
    - [x] **Diperbaiki dari hasil pemeriksaan itu:**
      - Sequence: `notifyListeners()` sebelumnya digambar sebagai pesan ViewModel → Screen. Ini melanggar aturan 5.2, karena Screen tidak punya operasi itu dan di VP operasinya tidak bisa dipilih. Sekarang digambar sebagai *self-message* pada ViewModel (warisan ChangeNotifier), ditambah *note* "Screen mendengarkan ViewModel lewat Provider". Nomor pesan tidak berubah. Spesifikasi 4.3 dan 5.1 ikut diperbaiki.
      - Class (a): "AktivitasBermain *diikuti peserta* User" diganti menjadi "User **mengikuti (peserta)** AktivitasBermain", supaya namanya sama dengan relasi ERD. Multiplisitasnya tetap.
      - FC-2 P2 "Memakai lokasi default" disalin utuh dari AD-1 A5, menjadi "Memakai lokasi default dan menampilkan pemberitahuan" (aturan A6-3). Tiga perbedaan FC–AD lain memang disengaja: D5 berbentuk pertanyaan, I5 menyebut "Pembuat aktivitas" karena flowchart tanpa lajur, dan P3 menyebut Firestore (A6-5).
      - Di gambar acuan Class (a), dua multiplisitas di ujung BookingModel bertumpuk sehingga terbaca "0. 10..*". Isi yang benar: `0..1` untuk *merujuk (refId)* dan `0..*` untuk *dipesan*, sesuai berkas `.puml`.
- [ ] **4. Revisi teks `_8` yang tidak menunggu data (Claude)**:
  - Bab 2: A8-1…A8-5;
  - Bab 1–3 benang merah: B1, B3, B5 (melunakkan klaim sisi pemilik lapangan, tanpa wawancara), B6–B13;
  - UML di teks: A2-1, A3-6, A5-4, A5-7, A7-2;
  - ERD (dari langkah 3, 21 Des):
    - Tabel 3.15 kolom Atribut dan baris baru (K5): Users ditambah `olahragaFavorit[]` dan `lokasiDefault`. Tambah baris **Favorit**: `lapanganId` (PK sekaligus FK), `namaLapangan`, `dibuatPada`, dengan relasi "Subkoleksi dari Users; disimpan oleh Users; merujuk ke Lapangan";
    - Tabel 3.15 kolom Relasi, disamakan dengan `3.20a` (23 relasi):
      - tambah Lapangan–SlotBooking "memiliki slot";
      - Lapangan "memiliki banyak Booking" menjadi "**dipesan** melalui banyak Booking", sama dengan ERD dan Class (a);
      - Users ditambah "**mengikuti** banyak AktivitasBermain sebagai peserta (M:N, lewat atribut `peserta[]`)";
      - Users ditambah "menyimpan banyak Favorit";
    - kotak kuning Gambar 3.20 dihapus, karena gambarnya sudah memuat semua atribut di Tabel 3.15;
    - kalimat "sepuluh entitas" menjadi sebelas (Favorit, K5);
    - Tabel 2.5: ganti notasi Chen (elips, belah ketupat) menjadi notasi *crow's foot* yang dipakai Gambar 3.20 dan Gambar 2.8: entitas (tabel), atribut (baris), PK (ikon kunci), FK (ikon panah), tepat satu, nol atau satu, satu atau banyak, nol atau banyak, garis utuh, garis putus-putus. Sumbernya harus bisa dicek (kaitkan dengan 1e). Baris Partial Key tidak diperlukan lagi;
  - Bab 4: B11, B15, B16, kerangka 4.3.3;
  - proofreading C1–C24, kecuali yang menunggu keputusan;
  - penomoran ulang (F).
- [x] ~~**5. Wawancara pemilik lapangan (Galih, 12–13 Desember).**~~ Dibatalkan 28 Des: tidak diperlukan (Galih). Bukti utama tetap kuesioner 101 responden. Penggantinya masuk langkah 4: klaim dari sisi pemilik lapangan di 1.4.2 dan 3.2.1 dilunakkan (B5), dan keterbatasannya ditulis di Saran. Pedoman di 5b tidak dipakai.
- [ ] **6. Rekap kuesioner pra-penelitian (Claude, setelah 1c):** B2, B4, beserta tabel/grafik dan lampiran instrumen.
- [ ] **7. Data lapangan (tim):**
  - SUS + PM ke 20–30 responden;
  - Black Box ulang di APK final dan HP fisik, termasuk kasus uji baru (B16), BB-42 forum kosong, dan BB-49 lewat Rules Playground;
  - isi [ISI TIM] Tabel 4.2.
- [ ] **8. Melengkapi Bab 4–5 (Claude):**
  - 4.3.1c, 4.3.2, 4.3.3 dari data;
  - Simpulan (B17) dan Saran (B18);
  - tempel diagram;
  - lampiran (kuesioner, rekap, bukti uji);
  - B19;
  - Daftar Isi (dan Daftar Lampiran bila diminta template).
- [ ] **9. Proofreading bergiliran:** Claude sebagai pembaca pertama atas `_8` lengkap, lalu tim sesuai urutan yang disepakati. Setiap pembaca bekerja dari hasil perbaikan pembaca sebelumnya.
- [ ] **10. Kirim ke Pak Gintoro** dengan stabilo masih ada. Setelah disetujui, hapus stabilo dan kotak kuning.

**Bahan untuk konsultasi berikutnya (opsional):**
- "teman" vs "rekan" pada judul (C22);
- apakah Activity/Sequence untuk tiga use case utama sudah cukup.

**Sumber terkait:**
- `docs/SISA-REVISI-SKRIPSI.md` (riwayat `_2`–`_7`, kotak gambar, artikel Anantha Sekoh);
- `docs/PANDUAN-BAB-4-5.md` (Black Box, SUS, Eight Golden Rules);
- `docs/ALUR-PENGGUNAAN-APLIKASI.md` (alur yang sudah dicocokkan dengan kode, untuk activity diagram dan flowchart).
- APK rilis 4 Desember 2026 (commit `1a727b8`): `build/app/outputs/flutter-apk/app-release.apk`.
