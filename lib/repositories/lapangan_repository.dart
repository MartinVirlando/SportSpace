import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/data/seed_lapangan.dart';
import '../core/utils/harga.dart';
import '../core/utils/produk_tambahan.dart';
import '../models/lapangan_model.dart';
import '../models/produk_tambahan_model.dart';
import 'batas_waktu_firestore.dart';

/// Satu-satunya lapisan yang boleh menyentuh Firestore untuk data lapangan.
///
/// ATURAN LAPISAN (CLAUDE.md): View dan ViewModel TIDAK BOLEH
/// `import cloud_firestore`. Semua akses data lewat kelas ini.
///
/// Repository melempar `Exception` dengan pesan berbahasa Indonesia yang
/// sudah siap ditampilkan ke pengguna. ViewModel menangkapnya dan
/// menyimpannya ke `pesanError`.
class LapanganRepository {
  final FirebaseFirestore _db;

  /// `_db` bisa disuntik dari luar supaya nanti mudah diuji.
  /// Kalau tidak diisi, pakai instance bawaan.
  LapanganRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  /// Mengambil seluruh lapangan — PRD AB-02.
  ///
  /// Sengaja TANPA `.where()` dan TANPA `.orderBy()`. Penyaringan olahraga,
  /// pencarian teks, dan pengurutan jarak semuanya dikerjakan di klien.
  /// Dua alasannya:
  ///
  /// 1. Jarak Haversine tidak bisa dihitung Firestore, jadi pengurutan
  ///    jarak memang harus di klien (AB-02).
  /// 2. Query tanpa where/orderBy tidak butuh composite index sama sekali.
  ///
  /// Batas 500 mengikuti PRD. Untuk 30 lapangan hasil seeding ini sangat
  /// longgar; batasnya ada supaya kalau data membengkak, aplikasi tidak
  /// diam-diam menarik ribuan dokumen.
  Future<List<LapanganModel>> ambilSemuaLapangan() async {
    try {
      final snapshot = await denganBatasWaktu(
        _db.collection('lapangan').limit(500).get(),
      );

      return snapshot.docs
          .map((doc) => LapanganModel.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      // Pesan bawaan Firebase berbahasa Inggris dan teknis. Diterjemahkan
      // di sini supaya View tinggal menampilkan apa adanya.
      if (e.code == 'permission-denied') {
        throw Exception('Tidak punya izin membaca data lapangan.');
      }
      throw Exception('Gagal memuat data lapangan. Coba lagi.');
    }
  }

  /// Seed data awal — PRD Bagian 10, T-10. Menulis seluruh 30 lapangan dari
  /// [seedLapangan] ke Firestore lewat satu batch. [uidMitra] diisi ke
  /// `pemilikId` untuk entri yang `isMitra == true` (5 lapangan) supaya
  /// alur reservasi (AB-04) bisa langsung didemokan memakai akun yang
  /// sedang login.
  ///
  /// Dipanggil sekali dari `AdminSeedScreen`, halaman tersembunyi yang
  /// rutenya dinonaktifkan setelah dijalankan (PRD §10).
  ///
  /// Cek "sudah pernah di-seed" memakai `whereIn` atas seluruh nama
  /// lapangan (30 nilai, masih di bawah batas 30 milik `whereIn`) — cukup
  /// satu dokumen ditemukan untuk menolak, supaya tidak pernah menulis
  /// dobel. Kalau pernah menjalankan seed prototipe lama (7 lapangan) di
  /// project Firestore yang sama, hapus dulu 7 dokumen itu di Firebase
  /// Console sebelum menjalankan ini.
  Future<int> seedSemuaLapangan({required String uidMitra}) async {
    final namaSeed = seedLapangan.map((e) => e['nama'] as String).toList();
    final existing = await _db
        .collection('lapangan')
        .where('nama', whereIn: namaSeed)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw Exception('Data lapangan sudah pernah di-seed sebelumnya.');
    }

    final batch = _db.batch();
    for (final data in seedLapangan) {
      final ref = _db.collection('lapangan').doc();
      batch.set(ref, {
        ...data,
        'lapanganId': ref.id,
        'pemilikId': data['isMitra'] == true ? uidMitra : null,
      });
    }
    await batch.commit();
    return seedLapangan.length;
  }

  /// Stream lapangan milik satu mitra — PRD L-14, T-25.
  ///
  /// `Stream`, bukan `Future` (CLAUDE.md aturan 6): dashboard mitra perlu
  /// langsung menunjukkan lapangan yang baru didaftarkan (T-26) tanpa
  /// menyegarkan layar. Beda dari [ambilSemuaLapangan] (Home, AB-02) yang
  /// sengaja sekali ambil karena datanya besar dan diolah di klien.
  ///
  /// Index #1 — (pemilikId ASC, nama ASC).
  Stream<List<LapanganModel>> streamLapanganMitra(String pemilikId) {
    return _db
        .collection('lapangan')
        .where('pemilikId', isEqualTo: pemilikId)
        .orderBy('nama')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LapanganModel.fromFirestore(doc))
              .toList(),
        )
        .handleError((Object error) {
      if (error is FirebaseException && error.code == 'permission-denied') {
        throw Exception('Tidak punya izin membaca lapangan milikmu.');
      }
      throw Exception('Gagal memuat lapangan milikmu. Coba lagi.');
    });
  }

  /// ID untuk lapangan yang belum disimpan. Dipakai lagi saat mitra menekan
  /// ulang, supaya lapangannya tidak dobel.
  String idLapanganBaru() => _db.collection('lapangan').doc().id;

  /// Tambah lapangan baru oleh mitra — PRD L-15, T-26, BB-29.
  ///
  /// [lapanganId] berasal dari [idLapanganBaru].
  ///
  /// `isMitra`, `pemilikId`, `sumberData`, dan field rating awal DITENTUKAN
  /// di sini, bukan diisi form — PRD Bagian 10: lapangan yang didaftarkan
  /// lewat aplikasi selalu `sumberData: "mitra"` dan `isMitra: true`.
  Future<LapanganModel> tambahLapangan({
    required String lapanganId,
    required String nama,
    required String alamat,
    required double latitude,
    required double longitude,
    required List<String> jenisOlahraga,
    required int harga,
    required String jamBuka,
    required String jamTutup,
    required List<String> fasilitas,
    required List<String> fotoURL,
    String nomorTelepon = '',
    int diskonPersen = 0,
    List<ProdukTambahanModel> produkTambahan = const [],
    required String pemilikId,
  }) async {
    _periksaDiskon(diskonPersen);
    _periksaProduk(produkTambahan);

    try {
      final ref = _db.collection('lapangan').doc(lapanganId);
      final lapangan = LapanganModel(
        lapanganId: ref.id,
        nama: nama,
        alamat: alamat,
        latitude: latitude,
        longitude: longitude,
        jenisOlahraga: jenisOlahraga,
        harga: harga,
        jamBuka: jamBuka,
        jamTutup: jamTutup,
        fasilitas: fasilitas,
        fotoURL: fotoURL,
        nomorTelepon: nomorTelepon,
        diskonPersen: diskonPersen,
        produkTambahan: produkTambahan,
        isMitra: true,
        pemilikId: pemilikId,
        sumberData: 'mitra',
        ratingTotal: 0,
        jumlahRating: 0,
        ratingRata2: 0.0,
      );
      await simpanDenganTransaction(_db, (transaction) async {
        transaction.set(ref, lapangan.toFirestore());
      });
      return lapangan;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('Tidak punya izin menambah lapangan.');
      }
      throw Exception('Gagal menambah lapangan. Coba lagi.');
    }
  }

  /// Perbarui lapangan milik mitra — PRD L-15, T-26.
  ///
  /// `.update()` dengan HANYA field yang benar-benar bisa diubah lewat
  /// form (bukan `.set()` menimpa seluruh dokumen) — sengaja tidak
  /// menyentuh `hargaSlot`, `isMitra`, `pemilikId`, `sumberData`,
  /// `ratingTotal`/`jumlahRating`/`ratingRata2` sama sekali. Sebelumnya
  /// `perbaruiLapangan` menerima `LapanganModel` utuh dan `.set()`
  /// seluruh dokumen dengan field-field itu disalin apa adanya dari
  /// snapshot yang dibaca saat form DIBUKA — dua bug nyata akibatnya:
  /// (1) form tidak punya kolom `hargaSlot` sama sekali, jadi field itu
  /// selalu ikut tertimpa `null`; (2) kalau ada pengguna lain memberi
  /// rating baru (AB-05) SELAMA mitra sedang mengisi form, submit form
  /// akan menimpa balik `ratingTotal`/`jumlahRating`/`ratingRata2` ke
  /// nilai basi (lost update). `.update()` pada subset field membuat
  /// kedua bug itu mustahil terjadi lagi, terlepas dari field baru apa
  /// pun yang nanti ditambahkan ke `LapanganModel`.
  Future<void> perbaruiLapangan({
    required String lapanganId,
    required String nama,
    required String alamat,
    required double latitude,
    required double longitude,
    required List<String> jenisOlahraga,
    required int harga,
    required String jamBuka,
    required String jamTutup,
    required List<String> fasilitas,
    required List<String> fotoURL,
    String nomorTelepon = '',
    int diskonPersen = 0,
    List<ProdukTambahanModel> produkTambahan = const [],
  }) async {
    _periksaDiskon(diskonPersen);
    _periksaProduk(produkTambahan);

    try {
      final ref = _db.collection('lapangan').doc(lapanganId);
      final perubahan = {
        'nama': nama,
        'alamat': alamat,
        'latitude': latitude,
        'longitude': longitude,
        'jenisOlahraga': jenisOlahraga,
        'harga': harga,
        'jamBuka': jamBuka,
        'jamTutup': jamTutup,
        'fasilitas': fasilitas,
        'fotoURL': fotoURL,
        'nomorTelepon': nomorTelepon,
        'diskonPersen': diskonPersen,
        'produkTambahan': [for (final p in produkTambahan) p.toMap()],
      };
      await simpanDenganTransaction(_db, (transaction) async {
        transaction.update(ref, perubahan);
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception('Tidak punya izin mengubah lapangan ini.');
      }
      throw Exception('Gagal menyimpan perubahan lapangan. Coba lagi.');
    }
  }

  /// Pengaman kedua untuk diskon (PRD AB-18): sudah dicek di form
  /// (`Validators.diskonPersen`), diulang di sini supaya pemanggil lain di
  /// masa depan tidak bisa menyimpan diskon di luar 0–90.
  void _periksaDiskon(int diskonPersen) {
    if (diskonPersen < 0 || diskonPersen > diskonPersenMaksimal) {
      throw Exception('Diskon harus antara 0 dan $diskonPersenMaksimal persen.');
    }
  }

  /// Pengaman kedua untuk produk tambahan (PRD AB-19, BB-73): maksimal 5
  /// produk, nama 1–30 karakter, harga Rp 1–1.000.000. Aturannya di
  /// `core/utils/produk_tambahan.dart`; form sudah memeriksa per kolom.
  void _periksaProduk(List<ProdukTambahanModel> produkTambahan) {
    final pesan = periksaDaftarProduk(produkTambahan);
    if (pesan != null) throw Exception(pesan);
  }

  /// Mengambil satu lapangan — dipakai halaman Detail (L-06).
  Future<LapanganModel> ambilSatuLapangan(String lapanganId) async {
    try {
      final doc = await denganBatasWaktu(
        _db.collection('lapangan').doc(lapanganId).get(),
      );

      if (!doc.exists) {
        throw Exception('Lapangan tidak ditemukan.');
      }
      return LapanganModel.fromFirestore(doc);
    } on FirebaseException {
      throw Exception('Gagal memuat detail lapangan. Coba lagi.');
    }
  }
}
