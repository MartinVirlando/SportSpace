/// Seluruh teks yang dilihat pengguna.
///
/// PRD Bagian 2.3 mewajibkan semua teks antarmuka berbahasa Indonesia.
/// Menaruhnya di satu tempat membuat aturan itu mudah diperiksa — cukup
/// baca berkas ini, tidak perlu menyisir puluhan widget.
///
/// Ini BUKAN persiapan multi-bahasa. Multi-bahasa (i18n) ada di daftar
/// "tidak dibangun" PRD Bagian 2.2.
class AppStrings {
  AppStrings._();

  static const namaAplikasi = 'Sport Space';
  static const tagline = 'Temukan lapangan & rekan olahraga di sekitarmu';

  // ---------- Splash Screen (L-01) ----------
  static const mulaiSekarang = 'Mulai Sekarang';
  static const splashBadgeLokasi = 'Berbasis Lokasi';
  static const splashBadgeMultiOlahraga = 'Multi-Olahraga';
  static const splashBadgeCariRekan = 'Cari Rekan';
  static const splashDaftarOlahraga =
      'Futsal · Badminton · Padel · Mini Soccer';

  // ---------- Navigasi bawah (4 tab, PRD v1.1) ----------
  static const tabHome = 'Home';
  static const tabMap = 'Map';
  static const tabTeman = 'Teman';
  static const tabProfil = 'Profil';

  // ---------- Umum ----------
  static const cobaLagi = 'Coba Lagi';
  static const batal = 'Batal';
  static const simpan = 'Simpan';
  static const kirim = 'Kirim';
  static const memuat = 'Memuat...';
  static const lihat = 'Lihat';
  static const satuanPemain = 'pemain';
  static const satuanUlasan = 'ulasan';
  static const pilihTanggal = 'Pilih tanggal';
  static const pilihJam = 'Pilih jam';
  static const jam = 'Jam';
  static const olahraga = 'Olahraga';
  static const lapangan = 'Lapangan';
  static const pilihLapangan = 'Pilih lapangan';

  // ---------- Auth (L-02, L-03) ----------
  static const masuk = 'Masuk';
  static const daftar = 'Daftar';
  static const keluar = 'Keluar';
  static const surel = 'Surel';
  static const kataSandi = 'Kata Sandi';
  static const konfirmasiKataSandi = 'Konfirmasi Kata Sandi';
  static const nama = 'Nama';
  static const nomorTelepon = 'Nomor Telepon';
  static const perannya = 'Saya adalah';
  static const peranPengguna = 'Pengguna';
  static const peranMitra = 'Pemilik Lapangan';

  static const errKredensialSalah = 'Surel atau kata sandi salah.';
  static const errSurelTerpakai = 'Surel ini sudah terdaftar.';
  static const errKataSandiBeda = 'Konfirmasi kata sandi tidak cocok.';
  static const belumPunyaAkun = 'Belum punya akun? Daftar';
  static const errGagalDaftar = 'Gagal mendaftar.';

  // ---------- Home (L-04) ----------
  static const sapaan = 'Halo';
  // Label wilayah tetap di bawah sapaan Home — wilayah penelitian (Bab 1.3),
  // bukan hasil membaca alamat dari GPS.
  static const wilayahPenelitian = 'Tangerang Selatan';
  static const judulKosongLapangan = 'Belum ada lapangan';
  static const judulTidakAdaHasil = 'Tidak ada hasil';
  static const judulKosongFavorit = 'Belum ada favorit';
  static const cariLapangan = 'Cari lapangan olahraga...';
  static const kosongLapangan = 'Belum ada lapangan di sekitar kamu.';
  static const kosongHasilFilter =
      'Coba ubah kata kunci atau pilih olahraga lain.';

  // ---------- Peta Lapangan (L-05), search bar T-42 ----------
  static const kosongHasilPencarian =
      'Tidak ada lapangan yang cocok dengan pencarian ini.';

  // ---------- Lokasi (AB-03) ----------
  static const lokasiBelumAktif = 'Lokasi belum aktif';
  static const lokasiKeterangan =
      'Aktifkan izin lokasi supaya kami bisa menghitung jarak lapangan '
      'dari posisimu.';
  static const bukaPengaturan = 'Buka Pengaturan';
  static const spandukLokasiDefault =
      'Memakai lokasi default. Aktifkan GPS untuk hasil lebih akurat.';

  // ---------- Detail Lapangan (L-06) ----------
  static const jamBuka = 'Jam Buka';
  static const kontak = 'Kontak';
  static const harga = 'Harga';
  static const fasilitas = 'Fasilitas';
  static const jenisOlahraga = 'Jenis';
  static const beriRating = 'Beri Rating';
  static const ajukanReservasi = 'Ajukan Reservasi';
  static const bukaGoogleMaps = 'Buka di Google Maps';
  static const gagalBukaTautan = 'Tidak bisa membuka tautan peta.';

  // ---------- Atribusi peta (Map, L-05) ----------
  /// Wajib tampil di peta menurut kebijakan tile OpenStreetMap
  /// (operations.osmfoundation.org/policies/tiles). Sengaja tidak
  /// diterjemahkan: kebijakan itu meminta nama proyek ditulis apa adanya.
  static const atribusiOsm = '© OpenStreetMap contributors';

  // ---------- Promo / diskon (T-65, AB-18) ----------
  static const diskonPersenOpsional = 'Diskon (%) (opsional)';
  static const hintDiskon = 'Kosongkan kalau tanpa promo';
  static const bantuDiskon = 'Hanya untuk sewa lapangan, 0–90.';
  static const errDiskonAngka = 'Diskon harus berupa angka.';
  static const errDiskonRentang = 'Diskon antara 0 dan 90 persen.';
  static String labelDiskon(int persen) => 'Diskon $persen%';
  static const sewaLapangan = 'Sewa lapangan';
  static const potongan = 'Potongan';

  // ---------- Aktivitas publik / privat (T-64, AB-21) ----------
  static const visibilitas = 'Visibilitas';
  static const keteranganPrivat =
      'Kode akses dibuat otomatis setelah disimpan. Aktivitas privat tidak '
      'tampil di daftar, hanya bisa dibuka lewat kode.';
  static const keteranganPublik = 'Tampil di daftar Cari Rekan untuk semua.';
  static const labelPrivat = 'Privat';
  static const kodeAkses = 'Kode akses';
  static const bagikanKodeAkses = 'Kode akses';
  static const punyaKode = 'Punya kode?';
  static const judulMasukkanKode = 'Masukkan Kode Aktivitas';
  static const hintKode = 'Mis. AB3K9X';
  static const bukaAktivitas = 'Buka';
  static const kodeTidakDitemukan = 'Kode tidak ditemukan.';
  static const judulAktivitasPrivatDibuat = 'Aktivitas Privat Dibuat';
  static const isiAktivitasPrivatDibuat =
      'Bagikan kode ini ke temanmu. Hanya yang punya kode yang bisa membuka '
      'aktivitasnya.';
  static const salinKode = 'Salin';
  static const kodeDisalin = 'Kode disalin.';
  static const selesaiTombol = 'Selesai';

  // ---------- Ubah jadwal booking (T-62, AB-20) ----------
  static const ubahJadwal = 'Ubah Jadwal';
  static const simpanJadwalBaru = 'Simpan Jadwal Baru';
  static const jadwalDiubah =
      'Jadwal diubah. Menunggu konfirmasi ulang dari mitra.';
  static const errGagalUbahJadwal = 'Gagal mengubah jadwal.';

  // ---------- Produk tambahan (T-60, AB-19) ----------
  static const produkTambahanJudul = 'Produk Tambahan';
  static const produkTambahanOpsional = 'Tambahan (opsional)';
  static const keteranganProdukTambahan =
      'Mis. sewa bola atau rompi. Maksimal 5 produk, dibayar di lokasi.';
  static const namaProduk = 'Nama produk';
  static const hargaProduk = 'Harga (Rp)';
  static const tambahProduk = 'Tambah Produk';
  static const hapusProduk = 'Hapus produk';
  static const produkMasihKosong = 'Belum ada produk tambahan.';
  static const tambahanLabel = 'Tambahan';
  static const errNamaProdukWajib = 'Nama produk wajib diisi.';
  static const errNamaProdukRentang = 'Nama produk 1–30 karakter.';
  static const errHargaProdukWajib = 'Harga produk wajib diisi.';
  static const errHargaProdukAngka = 'Harga produk harus berupa angka.';
  static const errHargaProdukRentang =
      'Harga produk antara Rp 1 dan Rp 1.000.000.';
  static const errProdukTerlalubanyak = 'Maksimal 5 produk tambahan.';
  static const errProdukPesananTidakValid =
      'Produk yang dipilih tidak valid.';

  // ---------- Atur Slot mitra (L-19, T-59, AB-17) ----------
  static const aturSlot = 'Atur Slot';
  static const judulAturSlot = 'Atur Slot';
  static const keteranganAturSlot =
      'Tekan jam kosong untuk memblokirnya, tekan jam yang diblokir untuk '
      'membukanya. Jam yang sudah dipesan pengguna tidak bisa diubah.';
  static const slotDiblokirLabel = 'Diblokir';
  static const slotDipesanLabel = 'Dipesan';
  static const slotLewatLabel = 'Lewat';
  static const slotBerhasilDiblokir = 'Jam berhasil diblokir.';
  static const slotBerhasilDibuka = 'Blokir dibuka.';
  static const kosongJamOperasional =
      'Lapangan ini tidak punya jam operasional yang valid.';
  static const pilihTanggalDulu = 'Pilih tanggal dulu untuk melihat jamnya.';

  // ---------- Filter & Urutkan Home (L-04, T-57, AB-16) ----------
  static const filterUrutkan = 'Filter & Urutkan';
  static const resetFilter = 'Reset';
  static const urutkan = 'Urutkan';
  static const urutTerdekat = 'Terdekat';
  static const urutRating = 'Rating tertinggi';
  static const urutPopuler = 'Terpopuler';
  static const bukaSekarang = 'Buka sekarang';
  static const keteranganBukaSekarang =
      'Hanya lapangan yang jam operasionalnya mencakup jam ini';
  static const tampilkanHasil = 'Tampilkan Hasil';

  // ---------- Bagikan & WhatsApp (T-61, T-63, AB-15) ----------
  static const bagikan = 'Bagikan';
  static const bagikanKeWhatsApp = 'Bagikan ke WhatsApp';
  static const gagalBukaWhatsApp = 'Tidak bisa membuka WhatsApp.';
  static const hubungiViaWhatsApp = 'Chat via WhatsApp';
  static const bagikanJudulAktivitas =
      'Yuk main bareng lewat Sport Space! 🏟️';
  static const bagikanJudulLapangan =
      'Rekomendasi lapangan dari Sport Space 🏟️';
  static const bagikanLapangan = 'Lapangan';
  static const bagikanAlamat = 'Alamat';
  static const bagikanWaktu = 'Waktu';
  static const bagikanPemain = 'Pemain';
  static const bagikanBiaya = 'Biaya';
  static const bagikanCatatan = 'Catatan';
  static const bagikanJamBuka = 'Jam buka';
  static const bagikanOlahraga = 'Olahraga';
  static const bagikanPeta = 'Peta';
  static const ulasanPengguna = 'Ulasan Pengguna';
  static const belumAdaUlasan = 'Belum ada ulasan';
  static const badgeMitra = '✅ Mitra Terdaftar';
  static const lihatDiPeta = 'Lihat di peta';

  // ---------- Beri Rating (L-11) ----------
  static const ulasanOpsional = 'Ulasan (opsional)';
  static const errPilihBintang = 'Pilih rating bintang dulu.';
  static const ratingTerkirim = 'Terima kasih atas ratingmu!';
  static const errGagalKirimRating = 'Gagal mengirim rating.';
  // Lembar Beri Rating kalau pengguna sudah pernah menilai lapangan itu:
  // mengirim ulang MENGGANTI rating lama (satu rating per pengguna).
  static const ubahRating = 'Ubah Rating';
  // Pengingat jadwal booking — v1.5 (T-67), PRD AB-23.
  static const pengingatJudul = 'Sebentar lagi waktunya main!';
  // Kata "sekitar": alarm tidak-tepat-waktu boleh terlambat beberapa menit,
  // jadi "60 menit lagi" bisa keliru ketika notifikasi benar-benar muncul.
  static String pengingatIsi(
    String namaLapangan,
    String jamMulai,
    String jamSelesai,
    int menitLagi,
  ) {
    final lama =
        menitLagi % 60 == 0 ? '${menitLagi ~/ 60} jam' : '$menitLagi menit';
    return '$namaLapangan · $jamMulai–$jamSelesai, mulai sekitar $lama lagi.';
  }
  static const namaKanalPengingat = 'Pengingat Jadwal';
  static const deskripsiKanalPengingat =
      'Pengingat sebelum jadwal booking yang sudah dikonfirmasi';
  static const judulPengaturan = 'Pengaturan';
  static const pengingatJadwal = 'Pengingat jadwal';
  static const keteranganPengingat =
      'Notifikasi 1 jam sebelum jadwal booking yang sudah dikonfirmasi mitra.';
  static const izinNotifikasiBelum =
      'Izin notifikasi belum diberikan. Aktifkan lewat pengaturan HP '
      'supaya pengingat muncul.';
  static const errGagalAturPengingat = 'Gagal mengatur pengingat. Coba lagi.';

  // Riwayat main — v1.5 (T-70), PRD AB-26.
  static const riwayatMain = 'Riwayat Main';
  static const kosongRiwayatMain =
      'Belum ada riwayat main. Aktivitas yang sudah lewat akan tampil di sini.';
  static const kosongAktivitasMendatang = 'Belum ada aktivitas mendatang.';
  static String infoBatasRiwayat(int tampil, int total) =>
      'Menampilkan $tampil dari $total aktivitas terakhir.';

  // Cari rekan dari booking — v1.5 (T-69), PRD AB-25.
  static const cariRekanDariBooking = 'Cari rekan untuk jadwal ini';
  static const errJadwalBookingTidakTerbaca =
      'Jadwal booking ini tidak bisa dibaca, jadi form tidak bisa diisi '
      'otomatis.';
  static String infoDariBooking(String namaLapangan) =>
      'Dari booking di $namaLapangan. Lapangan, tanggal, dan jam sudah '
      'terisi sesuai jadwalmu; tinggal lengkapi sisanya.';

  // Mode tampilan — v1.5, PRD AB-24.
  static const modeTampilan = 'Mode tampilan';
  static const modeTerang = 'Terang';
  static const modeGelap = 'Gelap';
  static const modeSistem = 'Ikuti HP';
  static const errGagalSimpanModeTema =
      'Pilihan tampilan belum tersimpan dan akan kembali ke bawaan saat '
      'aplikasi dibuka lagi.';

  // Balasan mitra terhadap ulasan — v1.5 (T-66), PRD AB-22.
  static const balas = 'Balas';
  static const ubahBalasan = 'Ubah balasan';
  static const balasanPemilik = 'Balasan pemilik';
  static const judulBalasUlasan = 'Balas Ulasan';
  static const labelBalasan = 'Balasanmu';
  static const balasanTerkirim = 'Balasan terkirim.';
  static const errBalasanWajib = 'Balasan wajib diisi.';
  static const errBalasanPanjang = 'Balasan maksimal 500 karakter.';
  static const errGagalKirimBalasan = 'Gagal mengirim balasan.';
  static const ratingSudahAda =
      'Kamu sudah pernah menilai lapangan ini. Mengirim lagi akan '
      'mengganti rating dan ulasanmu sebelumnya.';

  // ---------- Cari Rekan (L-07) ----------
  static const cariRekan = 'Cari Rekan Bermain';
  static const buatAktivitas = 'Buat Aktivitas';
  static const gabung = 'Gabung';
  static const terima = 'Terima';
  static const tolak = 'Tolak';
  static const errSlotPenuh = 'Slot penuh';
  static const kosongAktivitas = 'Belum ada aktivitas yang bisa diikuti.';
  static const kosongFilterAktivitas =
      'Tidak ada aktivitas yang cocok dengan filter.';
  // Filter jenis dan tingkat dipindah ke lembar bawah (T-28, 6 Nov 2026).
  static const filterAktivitas = 'Filter Aktivitas';
  static const filterAktif = 'Filter';
  static const jenisAktivitas = 'Jenis Aktivitas';
  static const tingkatKemampuan = 'Tingkat Kemampuan';
  static const errTingkatWajib = 'Pilih tingkat kemampuan dulu.';
  static const biayaPerOrangOpsional = 'Biaya per Orang (opsional)';
  static const hintBiayaPerOrang = 'Kosongkan kalau gratis';
  static const bantuBiayaPerOrang = 'Informasi saja, dibayar di lokasi.';
  static const biayaGratis = 'Gratis';
  static const satuanBiayaPerOrang = '/ orang';
  static const errBiayaAngka = 'Biaya harus berupa angka.';
  static const errBiayaRentang = 'Biaya antara Rp 0 dan Rp 1.000.000.';

  // ---------- Buat Aktivitas (L-08) ----------
  static const jumlahPemainDibutuhkan = 'Jumlah Pemain Dibutuhkan';
  static const hintJumlahPemain = '2 – 30';
  static const catatanOpsional = 'Catatan (opsional)';
  static const errLapanganWajib = 'Lapangan wajib dipilih.';
  static const errGagalBuatAktivitas = 'Gagal membuat aktivitas.';
  static const errGagalMuatDaftarLapangan = 'Gagal memuat daftar lapangan.';
  static const kosongDaftarLapangan = 'Belum ada lapangan terdaftar.';

  // ---------- Detail Aktivitas (L-09) ----------
  static const detailAktivitas = 'Detail Aktivitas';
  static const daftarPeserta = 'Daftar Peserta';
  static const permintaanMasuk = 'Permintaan Masuk';
  static const kosongPermintaan = 'Belum ada permintaan gabung.';
  static const permintaanTerkirim = 'Permintaan gabung terkirim.';
  static const menungguPersetujuan = 'Menunggu persetujuan pembuat';
  static const sudahBergabung = 'Kamu sudah bergabung';
  static const pembuatAktivitas = 'Pembuat';
  static const batalkanKeikutsertaan = 'Batalkan Keikutsertaan';
  static const konfirmasiBatalKeikutsertaan =
      'Batalkan keikutsertaanmu di aktivitas ini?';
  static const keikutsertaanDibatalkan = 'Kamu keluar dari aktivitas ini.';
  static const errGagalKirimPermintaan = 'Gagal mengirim permintaan.';
  static const errGabungAktivitasSendiri =
      'Tidak bisa gabung ke aktivitas buatan sendiri.';
  static const errSudahPeserta = 'Kamu sudah jadi peserta aktivitas ini.';
  static String diterimaBergabung(String nama) => '$nama diterima bergabung.';
  static String permintaanDitolak(String nama) => 'Permintaan $nama ditolak.';

  // ---------- Batalkan Aktivitas (T-47) ----------
  static const batalkanAktivitas = 'Batalkan Aktivitas';
  static const konfirmasiBatalAktivitas =
      'Batalkan aktivitas ini? Seluruh peserta akan diberi tahu dan tidak '
      'bisa dibatalkan lagi.';
  static const aktivitasDibatalkan = 'Aktivitas berhasil dibatalkan.';

  // ---------- Notifikasi (L-12) ----------
  static const notifikasi = 'Notifikasi';
  static const kosongNotifikasi = 'Belum ada notifikasi.';

  // ---------- Booking (L-10) ----------
  static const pilihSlot = 'Pilih Slot';
  static const slotPenuh = 'Penuh';
  static const estimasiDibayarDiLokasi = 'Estimasi, dibayar di lokasi';
  static const errSlotSudahDipesan = 'Slot sudah dipesan';
  static const tanggal = 'Tanggal';
  static const jamMulai = 'Jam Mulai';
  static const durasi = 'Durasi';
  static const satuanJam = 'jam';
  static const totalEstimasi = 'Total Estimasi';
  static const reservasiTerkirim = 'Reservasi berhasil diajukan.';
  static const errPilihTanggalDulu = 'Pilih tanggal dulu.';
  static const errPilihJamMulai = 'Pilih jam mulai.';
  static const kosongJamTersedia = 'Tidak ada jam tersedia di tanggal ini.';
  static const errGagalAjukanReservasi = 'Gagal mengajukan reservasi.';

  // ---------- Label status booking (L-13, L-14) ----------
  static const statusMenunggu = 'Menunggu';
  static const statusDikonfirmasi = 'Dikonfirmasi';
  static const statusDitolak = 'Ditolak';
  static const statusSelesai = 'Selesai';
  static const statusDibatalkan = 'Dibatalkan';

  // ---------- Batalkan Booking (T-46) ----------
  static const batalkanBooking = 'Batalkan';
  static const konfirmasiBatalBooking = 'Batalkan reservasi ini?';
  static const bookingDibatalkan = 'Reservasi berhasil dibatalkan.';

  // ---------- Profil (L-13) ----------
  static const editProfil = 'Edit Profil';
  static const pilihFoto = 'Pilih Foto';
  static const gantiFoto = 'Ganti Foto';
  static const hapusFoto = 'Hapus Foto';
  static const errFotoTerlaluBesar =
      'Ukuran foto terlalu besar. Pilih foto lain.';
  static const errGagalPilihFoto = 'Gagal memilih foto. Coba lagi.';
  static const statBooking = 'Booking';
  static const statAktivitas = 'Aktivitas';

  // ---------- Lencana pencapaian (L-13, T-58, AB-14) ----------
  static const judulLencana = 'Lencana';
  static const errGagalMuatLencana = 'Lencana belum bisa dimuat.';
  static const lencanaPemesanPertama = 'Pemesan Pertama';
  static const syaratPemesanPertama = 'Buat 1 booking';
  static const lencanaLangganan = 'Langganan Lapangan';
  static const syaratLangganan = 'Dapat 5 booking terkonfirmasi';
  static const lencanaRekanBermain = 'Rekan Bermain';
  static const syaratRekanBermain = 'Buat atau ikut 1 aktivitas';
  static const lencanaPenggerak = 'Penggerak Komunitas';
  static const syaratPenggerak = 'Buat atau ikut 5 aktivitas';
  static const lencanaKolektorFavorit = 'Kolektor Favorit';
  static const syaratKolektorFavorit = 'Favoritkan 3 lapangan';
  static const statFavorit = 'Favorit';
  static const olahragaFavorit = 'Olahraga Favorit';
  static const lokasiDefault = 'Lokasi Default';
  static const riwayatPemesanan = 'Riwayat Pemesanan';
  static const aktivitasSaya = 'Aktivitas Saya';
  static const dashboardMitra = 'Dashboard Mitra';
  static const errMasukDuluFavorit = 'Masuk dulu untuk menyimpan favorit.';
  static const namaLokasi = 'Nama Lokasi';
  static const contohNamaLokasi = 'Rumah, Kantor, dll';
  static const errGagalSimpanLokasi = 'Gagal menyimpan lokasi default.';
  static const errGagalSimpanOlahraga = 'Gagal menyimpan olahraga favorit.';
  static const errGagalSimpanProfil = 'Gagal menyimpan profil.';

  // ---------- Dashboard Mitra (L-14) ----------
  static const lapanganSaya = 'Lapangan Saya';
  static const tambahLapangan = 'Tambah Lapangan';
  static const bookingMasuk = 'Booking Masuk';
  static const konfirmasi = 'Konfirmasi';
  static const kosongLapanganMitra = 'Belum ada lapangan terdaftar.';
  static const kosongBookingMasuk = 'Belum ada booking masuk.';
  static const bookingDikonfirmasi = 'Booking dikonfirmasi.';
  static const bookingDitolak = 'Booking ditolak.';

  // ---------- Tambah/Edit Lapangan (L-15) ----------
  static const tambahLapanganJudul = 'Tambah Lapangan';
  static const editLapanganJudul = 'Edit Lapangan';
  static const alamat = 'Alamat';
  static const latitude = 'Latitude';
  static const longitude = 'Longitude';
  static const ambilLokasiSaatIni = 'Ambil Lokasi Saat Ini';
  static const jamTutup = 'Jam Tutup';
  static const urlFotoOpsional = 'URL Foto (opsional)';
  static const nomorTeleponLapanganOpsional =
      'Nomor Telepon Lapangan (opsional)';
  static const lapanganTersimpan = 'Lapangan berhasil disimpan.';
  static const errPilihOlahraga = 'Pilih minimal satu jenis olahraga.';
  static const errGagalAmbilLokasi =
      'Gagal mengambil lokasi. Isi koordinat manual.';
  static const hintHarga = 'Rupiah per jam';
  static const errJamWajib = 'Jam buka dan tutup wajib diisi.';
  static const errJamSama = 'Jam tutup tidak boleh sama dengan jam buka.';
  static const errGagalSimpanLapangan = 'Gagal menyimpan lapangan.';

  // ---------- Forum ----------
  static const String forum = 'Forum';
  static const String kosongForum = 'Belum ada post. Jadi yang pertama!';

  // ---------- Buat Forum ----------
  static const String buatPost = 'Buat Post';
  static const String hintBuatPost = 'Apa yang ingin kamu bagikan?';
  static const String errPostKosong = 'Post tidak boleh kosong.';

  // ---------- Detail Post Forum ----------
  static const String detailPost = 'Detail Post';
  static const String komentar = 'Komentar';
  static const String kosongKomentar = 'Belum ada komentar. Jadilah yang pertama!';
  static const String hintKomentar = 'Tulis komentar...';

  static const String editPost = 'Edit Post';
  static const String hapusPost = 'Hapus Post';
  static const String konfirmasiHapusPost =
      'Post dan semua komentarnya akan dihapus permanen. Lanjutkan?';
  static const String postDihapus = 'Post dihapus.';
  static const String tandaDiedit = '(diedit)';
  // ---------- Kesalahan umum ----------
  static const errGagalMuat = 'Gagal memuat';
  static const errTanpaKoneksi = 'Tidak ada koneksi internet. Coba lagi.';

  /// Untuk tulisan yang sudah masuk antrean HP (`kirimBatch`): bukan gagal,
  /// jadi pengguna tidak perlu menekan ulang.
  static const errDikirimNanti =
      'Tidak ada koneksi internet. Akan dikirim otomatis saat tersambung lagi.';
  static const errTerjadiKesalahan = 'Terjadi kesalahan.';

  // ---------- Validasi form (core/utils/validators.dart) ----------
  static String errWajibDiisi(String namaField) => '$namaField wajib diisi.';
  static String errHarusAngka(String namaField) =>
      '$namaField harus berupa angka.';
  static String errRentang(String namaField, num min, num max) =>
      '$namaField harus antara $min dan $max.';
  static const errSurelWajib = 'Surel wajib diisi.';
  static const errFormatSurel = 'Format surel tidak valid.';
  static const errKataSandiWajib = 'Kata sandi wajib diisi.';
  static const errKataSandiPendek = 'Kata sandi minimal 6 karakter.';
  static const errNomorTelepon = 'Nomor telepon tidak valid.';
  static const errJumlahPemainWajib = 'Jumlah pemain wajib diisi.';
  static const errJumlahPemainAngka = 'Jumlah pemain harus berupa angka.';
  static const errJumlahPemainRentang = 'Jumlah pemain antara 2 dan 30.';
  static const errWaktuWajib = 'Waktu wajib diisi.';
  static const errWaktuLampau = 'Waktu harus di masa depan.';
  static const errUlasanPanjang = 'Ulasan maksimal 500 karakter.';
  static const errHargaWajib = 'Harga wajib diisi.';
  static const errHargaAngka = 'Harga harus berupa angka.';
  static const errHargaNol = 'Harga harus lebih dari 0.';
  static const errUrlFoto = 'URL foto tidak valid.';

  // ---------- Profil (L-13) lanjutan ----------
  static const segeraHadir = 'Segera hadir.';
  static const belumDipilih = 'Belum dipilih';
  static const belumDiatur = 'Belum diatur';
  static const ubah = 'Ubah';
  static const kosongRiwayatBooking = 'Belum ada riwayat pemesanan.';
  static const kosongAktivitasSaya =
      'Belum ada aktivitas yang kamu buat atau ikuti.';
  // Dipakai Home (L-04) saat toggle ♥ aktif tapi belum ada favorit — T-41.
  static const kosongLapanganFavorit = 'Belum ada lapangan favorit.';
  static const bantuan = 'Bantuan';
  static const kebijakanPrivasi = 'Kebijakan Privasi';
  static const tentang = 'Tentang';

  static const isiBantuan =
      'Sport Space membantu kamu menemukan lapangan olahraga dan rekan '
      'bermain di sekitarmu.\n\n'
      '• Cari lapangan lewat tab Home, urut berdasarkan jarak terdekat.\n'
      '• Buka tab Map untuk melihat lapangan di peta.\n'
      '• Buat atau gabung aktivitas bermain lewat tab Teman.\n'
      '• Lapangan bertanda "Mitra Terdaftar" bisa direservasi langsung '
      'lewat aplikasi; pembayaran dilakukan di lokasi.\n\n'
      'Ada kendala? Hubungi peneliti lewat kontak yang tertera pada '
      'lembar kuesioner.';

  static const isiKebijakanPrivasi =
      'Data yang kamu masukkan (nama, surel, nomor telepon, lokasi) '
      'hanya dipakai untuk menjalankan fitur aplikasi ini: pencarian '
      'lapangan berbasis lokasi, rekan bermain, dan reservasi.\n\n'
      'Data disimpan di Firebase (Google Cloud) dan tidak dibagikan ke '
      'pihak ketiga di luar keperluan operasional aplikasi. Aplikasi ini '
      'dibangun untuk keperluan penelitian skripsi, bukan produk '
      'komersial.';

  // ---------- Admin Seed (T-10 — lihat catatan di admin_seed_screen.dart) ----------
  static const adminSeedJudul = 'Seed Data Awal';
  static const adminSeedKeterangan =
      'Mengisi 30 lapangan awal ke Firestore, termasuk 5 lapangan mitra '
      'yang dimiliki akun ini. Hanya bisa dijalankan sekali — hapus data '
      'lapangan di Firebase Console dulu kalau perlu mengulang.';
  static const adminSeedTombol = 'Isi Data Awal';
  static const adminSeedBerhasil = 'lapangan berhasil ditambahkan.';
  static const adminSeedPerluLogin = 'Masuk dulu untuk menjalankan seed data.';
  static const adminSeedGagal = 'Gagal menjalankan seed.';

  static const isiTentang = 'Sport Space v1.1\n\n'
      'Aplikasi pencarian lapangan olahraga dan rekan bermain berbasis '
      'lokasi, dikembangkan sebagai bagian dari tugas akhir (skripsi).\n\n'
      'Dibangun dengan Flutter dan Firebase. Perhitungan jarak memakai '
      'rumus Haversine yang ditulis manual sebagai kontribusi penelitian.';
}
