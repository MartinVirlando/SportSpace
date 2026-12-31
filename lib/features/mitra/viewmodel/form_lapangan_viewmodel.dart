import 'package:flutter/foundation.dart';

import '../../../models/lapangan_model.dart';
import '../../../models/produk_tambahan_model.dart';
import '../../../repositories/lapangan_repository.dart';

/// ViewModel untuk form Tambah/Edit Lapangan (L-15).
///
/// ATURAN LAPISAN: TIDAK `import cloud_firestore`. Data ditulis lewat
/// [LapanganRepository.tambahLapangan] / [LapanganRepository.perbaruiLapangan].
///
/// Dibuat lokal tiap kali layar ini dibuka (lewat ChangeNotifierProvider
/// di `form_lapangan_screen.dart`) — bukan Provider global, sama seperti
/// BuatAktivitasViewModel.
class FormLapanganViewModel extends ChangeNotifier {
  final LapanganRepository _repository;

  FormLapanganViewModel({required LapanganRepository repository})
      : _repository = repository;

  bool _sedangProses = false;
  bool get sedangProses => _sedangProses;

  String? _pesanError;
  String? get pesanError => _pesanError;

  /// Dibuat sekali per form, lalu dipakai lagi kalau mitra menekan ulang
  /// setelah gagal, supaya lapangannya tidak dobel.
  String? _idLapangan;

  /// Mengembalikan `true` kalau berhasil. Kalau `false`, baca
  /// [pesanError] untuk pesan yang siap ditampilkan.
  Future<bool> tambahLapangan({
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
    _sedangProses = true;
    _pesanError = null;
    notifyListeners();

    try {
      await _repository.tambahLapangan(
        lapanganId: _idLapangan ??= _repository.idLapanganBaru(),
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
        pemilikId: pemilikId,
      );
      _sedangProses = false;
      notifyListeners();
      return true;
    } catch (e) {
      _pesanError = e.toString().replaceFirst('Exception: ', '');
      _sedangProses = false;
      notifyListeners();
      return false;
    }
  }

  /// Mengembalikan `true` kalau berhasil. [lapanganLama] cuma dipakai
  /// untuk `lapanganId` — field lain (`pemilikId`/`isMitra`/`sumberData`/
  /// `hargaSlot`/rating) TIDAK pernah dikirim ulang ke repository sama
  /// sekali (lihat `LapanganRepository.perbaruiLapangan`, yang cuma
  /// `.update()` field yang memang bisa diedit form ini), jadi field-field
  /// itu tidak mungkin tertimpa apa pun yang dibawa `lapanganLama`.
  Future<bool> perbaruiLapangan(
    LapanganModel lapanganLama, {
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
    _sedangProses = true;
    _pesanError = null;
    notifyListeners();

    try {
      await _repository.perbaruiLapangan(
        lapanganId: lapanganLama.lapanganId,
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
      );
      _sedangProses = false;
      notifyListeners();
      return true;
    } catch (e) {
      _pesanError = e.toString().replaceFirst('Exception: ', '');
      _sedangProses = false;
      notifyListeners();
      return false;
    }
  }
}
