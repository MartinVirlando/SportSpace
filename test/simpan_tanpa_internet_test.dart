// `DocumentReference` dkk. ditandai `@sealed`. Dilanggar di sini saja, karena
// uji ini butuh Firestore palsu yang tidak pernah menjawab.
// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_space/core/constants/app_aktivitas.dart';
import 'package:sport_space/core/constants/app_slot.dart';
import 'package:sport_space/core/constants/app_strings.dart';
import 'package:sport_space/features/aktivitas/viewmodel/buat_aktivitas_viewmodel.dart';
import 'package:sport_space/models/aktivitas_bermain_model.dart';
import 'package:sport_space/models/booking_model.dart';
import 'package:sport_space/repositories/aktivitas_repository.dart';
import 'package:sport_space/repositories/batas_waktu_firestore.dart';
import 'package:sport_space/repositories/booking_repository.dart';
import 'package:sport_space/repositories/favorit_repository.dart';
import 'package:sport_space/repositories/forum_repository.dart';
import 'package:sport_space/repositories/lapangan_repository.dart';
import 'package:sport_space/repositories/rating_repository.dart';

/// Uji otomatis penyimpanan saat internet bermasalah.
///
/// Asalnya dari bug nyata (30 Desember 2026): tombol "Buat Aktivitas" berputar
/// tanpa akhir di HP dengan internet jelek.

/// Firestore palsu. [hasil] menentukan jawaban "server": selesai, gagal, atau
/// tidak pernah menjawab. Kalau [isi] diberikan, transaction sungguh dijalankan
/// terhadap isi itu (kuncinya "koleksi/idDokumen").
class _DbPalsu implements FirebaseFirestore {
  final Future<void> Function() hasil;
  final Map<String, Map<String, dynamic>>? isi;

  _DbPalsu(this.hasil, {this.isi});

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    await hasil();
    final isi = this.isi;
    if (isi != null) return transactionHandler(_TransactionPalsu(isi));
    return null as T;
  }

  @override
  WriteBatch batch() => _BatchPalsu(hasil);

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _KoleksiPalsu(path, hasil);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TransactionPalsu implements Transaction {
  final Map<String, Map<String, dynamic>> isi;

  _TransactionPalsu(this.isi);

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async =>
      _SnapshotPalsu(documentReference.id, isi[documentReference.path])
          as DocumentSnapshot<T>;

  @override
  Transaction set<T>(
    DocumentReference<T> documentReference,
    T data, [
    SetOptions? options,
  ]) {
    isi[documentReference.path] = data as Map<String, dynamic>;
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SnapshotPalsu implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic>? isi;

  _SnapshotPalsu(this.id, this.isi);

  @override
  bool get exists => isi != null;

  @override
  Map<String, dynamic>? data() => isi;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _BatchPalsu implements WriteBatch {
  final Future<void> Function() hasil;

  _BatchPalsu(this.hasil);

  @override
  Future<void> commit() => hasil();

  // `set` dan `update` tidak perlu melakukan apa-apa di uji ini.
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _KoleksiPalsu implements CollectionReference<Map<String, dynamic>> {
  static int _nomor = 0;

  final String nama;
  final Future<void> Function() hasil;

  _KoleksiPalsu(this.nama, this.hasil);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _DokumenPalsu(nama, path ?? 'baru${_nomor++}', hasil);

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    await hasil();
    return _HasilKosong();
  }

  // Penyaringan (`where`, `orderBy`, `limit`) tidak mengubah apa pun di sini.
  @override
  dynamic noSuchMethod(Invocation invocation) => this;
}

class _DokumenPalsu implements DocumentReference<Map<String, dynamic>> {
  final String koleksi;
  @override
  final String id;
  final Future<void> Function() hasil;

  _DokumenPalsu(this.koleksi, this.id, this.hasil);

  @override
  String get path => '$koleksi/$id';

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _KoleksiPalsu(path, hasil);

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    await hasil();
    throw StateError('Tidak dipakai di uji ini.');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _HasilKosong implements QuerySnapshot<Map<String, dynamic>> {
  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _tidakPernahMenjawab() => Completer<void>().future;

Matcher _melempar(String pesan) => throwsA(
      isA<Exception>()
          .having((e) => e.toString(), 'pesan', 'Exception: $pesan'),
    );

final _pesanInternet = _melempar(AppStrings.errTanpaKoneksi);

Future<AktivitasBermainModel> _buatAktivitas(
  AktivitasRepository repo, {
  String visibilitas = AppVisibilitas.publik,
}) =>
    repo.buatAktivitas(
      aktivitasId: 'a1',
      jenisOlahraga: 'futsal',
      jumlahPemainDibutuhkan: 5,
      waktu: DateTime.now().add(const Duration(days: 1)),
      lapanganId: 'l1',
      namaLapangan: 'Lapangan Uji',
      pembuatId: 'u1',
      namaPembuat: 'Penguji',
      jenisAktivitas: AppJenisAktivitas.mainBareng,
      tingkatKemampuan: AppTingkat.daftarPilihan.first,
      biayaPerOrang: 0,
      visibilitas: visibilitas,
    );

class _AktivitasRepoPalsu implements AktivitasRepository {
  final idDipakai = <String>[];
  bool gagal = true;
  int _nomor = 0;

  @override
  String idAktivitasBaru() => 'id${_nomor++}';

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #buatAktivitas) {
      idDipakai.add(invocation.namedArguments[#aktivitasId] as String);
      if (gagal) {
        return Future<AktivitasBermainModel>.error(
          Exception(AppStrings.errTanpaKoneksi),
        );
      }
      return _buatAktivitas(
          AktivitasRepository(firestore: _DbPalsu(() async {})),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

final _booking = BookingModel(
  bookingId: 'b1',
  userId: 'u1',
  namaUser: 'Penguji',
  lapanganId: 'l1',
  namaLapangan: 'Lapangan Uji',
  pemilikId: 'm1',
  tanggal: '2027-01-02',
  jamMulai: '19:00',
  jamSelesai: '21:00',
  status: 'MENUNGGU',
  totalHarga: 200000,
  dibuatPada: DateTime(2027),
);

Future<BookingModel> _ajukan(
  BookingRepository repo, {
  String userId = 'u1',
  String jamMulai = '19:00',
  String jamSelesai = '21:00',
}) =>
    repo.ajukanReservasi(
      lapanganId: 'l1',
      namaLapangan: 'Lapangan Uji',
      pemilikId: 'm1',
      userId: userId,
      namaUser: 'Penguji',
      tanggal: '2027-01-02',
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      totalHarga: 200000,
    );

void main() {
  group('Server tidak pernah menjawab: berhenti dengan pesan', () {
    final aktivitas =
        AktivitasRepository(firestore: _DbPalsu(_tidakPernahMenjawab));
    final forum = ForumRepository(firestore: _DbPalsu(_tidakPernahMenjawab));
    final lapangan =
        LapanganRepository(firestore: _DbPalsu(_tidakPernahMenjawab));
    final rating = RatingRepository(firestore: _DbPalsu(_tidakPernahMenjawab));
    final booking =
        BookingRepository(firestore: _DbPalsu(_tidakPernahMenjawab));
    final favorit =
        FavoritRepository(firestore: _DbPalsu(_tidakPernahMenjawab));

    const kirimGabung = 'kirim permintaan gabung';
    const tolakGabung = 'tolak permintaan gabung';
    const kirimKomentar = 'kirim komentar';
    // Tiga ini lewat batch: tetap terkirim nanti, jadi pesannya berbeda.
    const lewatBatch = {kirimGabung, tolakGabung, kirimKomentar};

    final daftarAksi = <String, Future<void> Function()>{
      'buat aktivitas': () => _buatAktivitas(aktivitas),
      // Privat memeriksa dulu apakah kode aksesnya sudah dipakai.
      'buat aktivitas privat': () => _buatAktivitas(
            aktivitas,
            visibilitas: AppVisibilitas.privat,
          ),
      kirimGabung: () => aktivitas.kirimPermintaanGabung(
            aktivitasId: 'a1',
            pembuatId: 'u1',
            userId: 'u2',
            namaUser: 'Pemohon',
          ),
      tolakGabung: () => aktivitas.tolakPermintaan(
            aktivitasId: 'a1',
            userId: 'u2',
            namaUser: 'Pemohon',
            namaLapangan: 'Lapangan Uji',
          ),
      'buat post': () => forum.buatPost(
            postId: 'p1',
            userId: 'u1',
            namaUser: 'Penguji',
            teks: 'Halo',
          ),
      'edit post': () => forum.editPost(postId: 'p1', teks: 'Halo lagi'),
      'hapus post': () => forum.hapusPost('p1'),
      kirimKomentar: () => forum.tambahKomentar(
            postId: 'p1',
            userId: 'u1',
            namaUser: 'Penguji',
            teks: 'Ikut',
          ),
      'tambah lapangan': () => lapangan.tambahLapangan(
            lapanganId: 'l1',
            nama: 'Lapangan Uji',
            alamat: 'Jalan Uji',
            latitude: -6.2,
            longitude: 106.6,
            jenisOlahraga: const ['futsal'],
            harga: 100000,
            jamBuka: '08:00',
            jamTutup: '22:00',
            fasilitas: const [],
            fotoURL: const [],
            pemilikId: 'm1',
          ),
      'edit lapangan': () => lapangan.perbaruiLapangan(
            lapanganId: 'l1',
            nama: 'Lapangan Uji',
            alamat: 'Jalan Uji',
            latitude: -6.2,
            longitude: 106.6,
            jenisOlahraga: const ['futsal'],
            harga: 100000,
            jamBuka: '08:00',
            jamTutup: '22:00',
            fasilitas: const [],
            fotoURL: const [],
          ),
      'balas ulasan': () =>
          rating.balasUlasan(ratingId: 'u1_l1', teks: 'Terima kasih'),
      'beri rating': () => rating.beriRating(
            lapanganId: 'l1',
            userId: 'u1',
            namaUser: 'Penguji',
            nilaiRating: 5,
          ),
      'terima permintaan gabung': () => aktivitas.terimaPermintaan(
            aktivitasId: 'a1',
            userId: 'u2',
            namaUser: 'Pemohon',
          ),
      'batalkan keikutsertaan': () => aktivitas.batalkanKeikutsertaan(
            aktivitasId: 'a1',
            userId: 'u2',
            namaUser: 'Pemohon',
          ),
      'favorit': () => favorit.toggleFavorit(
            userId: 'u1',
            lapanganId: 'l1',
            namaLapangan: 'Lapangan Uji',
          ),
      'ajukan reservasi': () => _ajukan(booking),
      'konfirmasi booking': () => booking.konfirmasiBooking(_booking),
      'tolak booking': () => booking.tolakBooking(_booking),
      'batalkan booking': () => booking.batalkanBooking(_booking),
      'ubah jadwal booking': () => booking.ubahJadwalBooking(
            booking: _booking,
            userId: 'u1',
            tanggalBaru: '2027-01-03',
            jamMulaiBaru: '19:00',
            jamSelesaiBaru: '21:00',
            totalHargaBaru: 200000,
          ),
      'blokir slot': () => booking.blokirSlot(
            lapanganId: 'l1',
            tanggal: '2027-01-02',
            jam: 19,
            mitraId: 'm1',
          ),
      'buka blokir slot': () => booking.bukaBlokir(
            lapanganId: 'l1',
            tanggal: '2027-01-02',
            jam: 19,
            mitraId: 'm1',
          ),
      'muat semua lapangan': lapangan.ambilSemuaLapangan,
      'muat detail lapangan': () => lapangan.ambilSatuLapangan('l1'),
      'muat rating saya': () =>
          rating.ambilRatingSaya(userId: 'u1', lapanganId: 'l1'),
      'muat slot terisi': () =>
          booking.ambilSlotTerisi(lapanganId: 'l1', tanggal: '2027-01-02'),
      'cari aktivitas lewat kode': () =>
          aktivitas.cariAktivitasByKode('ABC234'),
    };

    daftarAksi.forEach((nama, jalankan) {
      // `testWidgets` dipakai karena jamnya palsu: 15 detik tidak perlu
      // ditunggu sungguhan, cukup `pump`.
      testWidgets(nama, (tester) async {
        final harapan = expectLater(
          jalankan(),
          lewatBatch.contains(nama)
              ? _melempar(AppStrings.errDikirimNanti)
              : _pesanInternet,
        );
        await tester.pump(batasWaktuFirestore);
        await harapan;
      });
    });
  });

  group('simpanDenganTransaction', () {
    test('server tidak terjangkau: pesan internet', () async {
      final db = _DbPalsu(
        () async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
        ),
      );
      await expectLater(
        simpanDenganTransaction(db, (_) async {}),
        _pesanInternet,
      );
    });

    test('kesalahan lain diteruskan, tidak disamarkan jadi soal internet',
        () async {
      final db = _DbPalsu(
        () async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      await expectLater(
        simpanDenganTransaction(db, (_) async {}),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  group('Mencoba ulang tidak membuat data dobel', () {
    test('aktivitas: ID yang sama, dan tombol aktif lagi setelah gagal',
        () async {
      final repo = _AktivitasRepoPalsu();
      final vm = BuatAktivitasViewModel(
        aktivitasRepository: repo,
        lapanganRepository:
            LapanganRepository(firestore: _DbPalsu(() async {})),
      );
      Future<bool> tekan() => vm.buatAktivitas(
            jenisOlahraga: 'futsal',
            jumlahPemainDibutuhkan: 5,
            waktu: DateTime.now().add(const Duration(days: 1)),
            lapanganId: 'l1',
            namaLapangan: 'Lapangan Uji',
            pembuatId: 'u1',
            namaPembuat: 'Penguji',
            jenisAktivitas: AppJenisAktivitas.mainBareng,
            tingkatKemampuan: AppTingkat.daftarPilihan.first,
            biayaPerOrang: 0,
            visibilitas: AppVisibilitas.publik,
          );

      expect(await tekan(), isFalse);
      expect(vm.sedangProses, isFalse);
      expect(vm.pesanError, AppStrings.errTanpaKoneksi);

      repo.gagal = false;
      expect(await tekan(), isTrue);
      expect(repo.idDipakai, ['id0', 'id0']);
    });

    // Reservasi tidak memegang ID di ViewModel; repository mengenali
    // reservasi milik pengguna itu sendiri dari kunci slotnya.
    test('reservasi: ditekan ulang mengembalikan reservasi yang sama',
        () async {
      final isi = <String, Map<String, dynamic>>{};
      final repo = BookingRepository(
        firestore: _DbPalsu(() async {}, isi: isi),
      );
      int jumlah(String koleksi) =>
          isi.keys.where((k) => k.startsWith('$koleksi/')).length;

      final pertama = await _ajukan(repo);
      final kedua = await _ajukan(repo);

      expect(kedua.bookingId, pertama.bookingId);
      expect(jumlah('booking'), 1);
      expect(jumlah('slotBooking'), 2);
      expect(jumlah('notifikasi'), 1); // mitra tidak diberi tahu dua kali
    });

    test('reservasi: slot orang lain, jam beririsan, atau diblokir ditolak',
        () async {
      final isi = <String, Map<String, dynamic>>{};
      final repo = BookingRepository(
        firestore: _DbPalsu(() async {}, isi: isi),
      );
      final ditolak = _melempar('Slot sudah dipesan');

      final milikSendiri = await _ajukan(repo);
      await expectLater(_ajukan(repo, userId: 'u2'), ditolak);
      await expectLater(_ajukan(repo, jamMulai: '20:00'), ditolak);

      // Sudah dikonfirmasi mitra berarti bukan lagi percobaan yang terputus.
      isi['booking/${milikSendiri.bookingId}']!['status'] = 'DIKONFIRMASI';
      await expectLater(_ajukan(repo), ditolak);

      isi['slotBooking/l1_2027-01-02_9'] = {
        'bookingId': AppSlot.bookingIdBlokir,
      };
      await expectLater(
        _ajukan(repo, jamMulai: '09:00', jamSelesai: '10:00'),
        ditolak,
      );
    });
  });
}
