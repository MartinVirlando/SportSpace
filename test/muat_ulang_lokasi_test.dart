import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sport_space/core/constants/app_strings.dart';
import 'package:sport_space/core/services/location_service.dart';
import 'package:sport_space/core/theme/app_theme.dart';
import 'package:sport_space/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:sport_space/features/lapangan/view/home_screen.dart';
import 'package:sport_space/features/lapangan/view/map_screen.dart';
import 'package:sport_space/features/lapangan/viewmodel/home_viewmodel.dart';
import 'package:sport_space/features/lapangan/viewmodel/map_viewmodel.dart';
import 'package:sport_space/models/lapangan_model.dart';
import 'package:sport_space/models/notifikasi_model.dart';
import 'package:sport_space/models/user_model.dart';
import 'package:sport_space/repositories/auth_repository.dart';
import 'package:sport_space/repositories/favorit_repository.dart';
import 'package:sport_space/repositories/lapangan_repository.dart';
import 'package:sport_space/repositories/notifikasi_repository.dart';

/// Uji otomatis tombol "Buka Pengaturan" — PRD AB-03.
///
/// Posisi harus dicek ulang saat pengguna KEMBALI dari Pengaturan HP, bukan
/// saat Pengaturan baru dibuka. Semua kelas `...Palsu` di bawah menggantikan
/// GPS dan Firestore, jadi uji ini berjalan tanpa HP dan tanpa internet.

class _LokasiPalsu implements LocationService {
  bool gpsMenyala = false;
  int jumlahCek = 0;
  int jumlahBukaPengaturan = 0;

  @override
  Future<HasilLokasi> ambilPosisi() async {
    jumlahCek++;
    return gpsMenyala
        ? const HasilLokasi(
            status: StatusLokasi.berhasil,
            latitude: -6.2,
            longitude: 106.6,
          )
        : const HasilLokasi(status: StatusLokasi.layananMati);
  }

  @override
  Future<void> bukaPengaturanLokasi() async => jumlahBukaPengaturan++;
}

class _LapanganPalsu implements LapanganRepository {
  @override
  Future<List<LapanganModel>> ambilSemuaLapangan() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthPalsu implements AuthRepository {
  @override
  Stream<String?> get perubahanStatusLogin => Stream.value('u1');

  @override
  Future<UserModel> ambilUser(String uid) async => UserModel(
        userId: uid,
        nama: 'Penguji',
        surel: 'penguji@contoh.id',
        role: 'pengguna',
        tanggalDaftar: DateTime(2026),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FavoritPalsu implements FavoritRepository {
  @override
  Stream<Set<String>> streamIdFavorit(String userId) => Stream.value({});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NotifikasiPalsu implements NotifikasiRepository {
  @override
  Stream<List<NotifikasiModel>> streamNotifikasi(String userId) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Meniru aplikasi ditinggal (Pengaturan HP terbuka) lalu dibuka lagi.
Future<void> _pergiLaluKembali(WidgetTester tester) async {
  for (final keadaan in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(keadaan);
  }
  await tester.pumpAndSettle();
}

void main() {
  late _LokasiPalsu lokasi;

  Future<void> pasang(WidgetTester tester, Widget layar) async {
    lokasi = _LokasiPalsu();
    final auth = AuthViewModel(repository: _AuthPalsu());
    addTearDown(auth.dispose);
    // Tunggu `ambilUser` selesai supaya Home tidak berhenti di spinner.
    await tester.pump();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>.value(value: auth),
          Provider<FavoritRepository>(create: (_) => _FavoritPalsu()),
          Provider<NotifikasiRepository>(create: (_) => _NotifikasiPalsu()),
          ChangeNotifierProvider<HomeViewModel>(
            create: (_) => HomeViewModel(
              repository: _LapanganPalsu(),
              locationService: lokasi,
            ),
          ),
          ChangeNotifierProvider<MapViewModel>(
            create: (_) => MapViewModel(
              repository: _LapanganPalsu(),
              locationService: lokasi,
            ),
          ),
        ],
        child: MaterialApp(theme: AppTheme.terang(), home: layar),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Home: posisi dicek ulang setelah kembali dari Pengaturan',
      (tester) async {
    await pasang(tester, const HomeScreen());
    expect(find.text(AppStrings.lokasiBelumAktif), findsOneWidget);
    expect(lokasi.jumlahCek, 1);

    await tester.tap(find.text(AppStrings.bukaPengaturan));
    await tester.pumpAndSettle();
    expect(lokasi.jumlahBukaPengaturan, 1);
    expect(lokasi.jumlahCek, 1, reason: 'GPS belum sempat dinyalakan');

    lokasi.gpsMenyala = true;
    await _pergiLaluKembali(tester);
    expect(lokasi.jumlahCek, 2);
    expect(find.text(AppStrings.lokasiBelumAktif), findsNothing);
    expect(find.text(AppStrings.kosongLapangan), findsOneWidget);
  });

  testWidgets('Home: kembali ke aplikasi tanpa membuka Pengaturan tidak '
      'memuat ulang', (tester) async {
    await pasang(tester, const HomeScreen());
    await _pergiLaluKembali(tester);
    expect(lokasi.jumlahCek, 1);
  });

  testWidgets('Map: posisi dicek ulang sekali setelah kembali dari Pengaturan',
      (tester) async {
    await pasang(tester, const MapScreen());
    await tester.tap(find.text(AppStrings.bukaPengaturan));
    await tester.pumpAndSettle();
    expect(lokasi.jumlahCek, 1);

    await _pergiLaluKembali(tester);
    expect(lokasi.jumlahCek, 2);
    expect(find.text(AppStrings.lokasiBelumAktif), findsOneWidget);

    // Kembali lagi tanpa menekan tombol: tidak ada pemuatan tambahan.
    await _pergiLaluKembali(tester);
    expect(lokasi.jumlahCek, 2);
  });
}
