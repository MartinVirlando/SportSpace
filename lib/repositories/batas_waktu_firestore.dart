import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_strings.dart';

/// Batas waktu menunggu jawaban server. Sama dengan batas waktu
/// login/daftar di `AuthRepository`.
const batasWaktuFirestore = Duration(seconds: 15);

/// Menyimpan data lewat Firestore Transaction dengan batas waktu.
///
/// Kenapa tidak cukup `await ref.set(...)`: saat internet putus, `set()`,
/// `update()`, dan `batch.commit()` menaruh data di antrean HP lalu menunggu
/// jawaban server TANPA batas waktu. Akibatnya tombol berputar terus, dan
/// data tetap terkirim belakangan walau pengguna sudah mengira gagal.
///
/// Transaction tidak memakai antrean itu: tanpa server ia gagal. `timeout`
/// menangani koneksi yang menggantung (tersambung, tapi tidak pernah dijawab).
///
/// Yang dilempar kalau internet bermasalah adalah `Exception` siap tampil.
/// `FirebaseException` lain (mis. `permission-denied`) diteruskan apa adanya
/// supaya pemanggil bisa memberi pesan yang lebih tepat.
Future<void> simpanDenganTransaction(
  FirebaseFirestore db,
  Future<void> Function(Transaction transaction) isi,
) async {
  try {
    await db.runTransaction<void>(isi).timeout(batasWaktuFirestore);
  } on TimeoutException {
    throw Exception(AppStrings.errTanpaKoneksi);
  } on FirebaseException catch (e) {
    if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
      throw Exception(AppStrings.errTanpaKoneksi);
    }
    rethrow;
  }
}

/// Mengirim [batch] dengan batas waktu yang sama.
///
/// Beda dari transaction, batch yang belum terjawab TETAP ada di antrean HP
/// dan terkirim sendiri saat internet kembali. Karena itu pesannya bukan
/// "gagal". Pakai hanya untuk tulisan yang aman terkirim belakangan.
Future<void> kirimBatch(WriteBatch batch) async {
  try {
    await batch.commit().timeout(batasWaktuFirestore);
  } on TimeoutException {
    throw Exception(AppStrings.errDikirimNanti);
  }
}

/// Menunggu [permintaan] dengan batas waktu yang sama. Dipakai untuk pembacaan
/// sekali ambil (`get()`), supaya layar tidak memuat terus saat koneksi
/// menggantung.
Future<T> denganBatasWaktu<T>(Future<T> permintaan) async {
  try {
    return await permintaan.timeout(batasWaktuFirestore);
  } on TimeoutException {
    throw Exception(AppStrings.errTanpaKoneksi);
  } on FirebaseException catch (e) {
    if (e.code == 'unavailable') throw Exception(AppStrings.errTanpaKoneksi);
    rethrow;
  }
}
