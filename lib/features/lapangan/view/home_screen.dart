import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/notifikasi_model.dart';
import '../../../repositories/favorit_repository.dart';
import '../../../repositories/notifikasi_repository.dart';
import '../../../widgets/chip_olahraga.dart';
import '../../../widgets/kartu_lapangan.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../favorit/viewmodel/favorit_viewmodel.dart';
import '../../notifikasi/view/notifikasi_screen.dart';
import '../../notifikasi/viewmodel/notifikasi_viewmodel.dart';
import '../viewmodel/home_viewmodel.dart';
import 'detail_lapangan_screen.dart';
import 'lembar_filter_lapangan.dart';

/// Halaman Home — PRD L-04.
///
/// ATURAN LAPISAN (CLAUDE.md): perhatikan daftar import di atas.
/// TIDAK ADA `cloud_firestore` di sini, dan tidak boleh pernah ada.
/// View hanya membaca state dari ViewModel dan menggambar.
///
/// Kalau kamu merasa butuh `FirebaseFirestore` di file view mana pun,
/// itu tandanya ada logika yang salah tempat — pindahkan ke Repository.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Mendengarkan siklus hidup aplikasi: `onResume` dipanggil saat pengguna
  /// kembali ke aplikasi, misalnya dari halaman Pengaturan HP.
  late final AppLifecycleListener _pendengarSiklus;

  /// `true` sejak "Buka Pengaturan" ditekan sampai pengguna kembali.
  /// Tanpa penanda ini, dialog izin lokasi (yang juga menjeda aplikasi)
  /// akan memicu pemuatan ulang, lalu dialognya muncul lagi berulang-ulang.
  bool _menungguPengaturan = false;

  @override
  void initState() {
    super.initState();
    _pendengarSiklus = AppLifecycleListener(onResume: _saatKembaliKeAplikasi);

    // `context.read` dipakai di initState karena kita hanya ingin
    // memanggil sebuah fungsi, bukan ikut membangun ulang widget.
    // `addPostFrameCallback` memastikan pemanggilan terjadi setelah
    // frame pertama selesai — memanggil notifyListeners saat widget
    // masih dibangun akan memicu error.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _muatLapanganDenganLokasiDefault(context);
    });
  }

  @override
  void dispose() {
    _pendengarSiklus.dispose();
    super.dispose();
  }

  Future<void> _bukaPengaturan() {
    _menungguPengaturan = true;
    return context.read<HomeViewModel>().bukaPengaturanLokasi();
  }

  /// AB-03: posisi dicek ulang setelah pengguna KEMBALI dari Pengaturan,
  /// bukan saat Pengaturan baru dibuka (GPS-nya belum sempat dinyalakan).
  void _saatKembaliKeAplikasi() {
    if (!_menungguPengaturan) return;
    _menungguPengaturan = false;
    _muatLapanganDenganLokasiDefault(context);
  }

  @override
  Widget build(BuildContext context) {
    // `context.watch` membuat widget ini dibangun ulang setiap kali
    // ViewModel memanggil notifyListeners().
    final vm = context.watch<HomeViewModel>();

    // Home hanya bisa dibuka setelah login (lihat splash_screen.dart —
    // ShellNavigasi cuma dituju kalau StatusAuth.sudahMasuk), jadi user
    // di sini biasanya selalu ada. Tapi kalau tab ini tetap hidup di
    // IndexedStack ShellNavigasi dan alur logout suatu saat berubah
    // (mis. AuthViewModel dikosongkan sebelum navigasi ke Login selesai),
    // `user!` di sini bisa crash — jaga dengan spinner, bukan asumsi.
    final user = context.read<AuthViewModel>().user;
    if (user == null) {
      return Scaffold(
        backgroundColor: context.warna.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final userId = user.userId;

    return ChangeNotifierProvider<FavoritViewModel>(
      create: (context) => FavoritViewModel(
        repository: context.read<FavoritRepository>(),
        userId: userId,
      ),
      child: Scaffold(
        backgroundColor: context.warna.background,
        body: SafeArea(
          child: Column(
            children: [
              const _Header(),
              const SizedBox(height: 4),
              _KolomPencarian(
                onBerubah: context.read<HomeViewModel>().ubahKataKunci,
                hanyaFavorit: vm.hanyaFavorit,
                onTapFavorit: context.read<HomeViewModel>().ubahHanyaFavorit,
                adaFilterLanjutan: vm.adaFilterLanjutan,
                onTapFilter: () {
                  // Lepas fokus kolom pencarian dulu. Kalau tidak, Flutter
                  // mengembalikan fokus ke kolom itu saat lembar ditutup
                  // dan keyboard muncul lagi.
                  //
                  // Sengaja `primaryFocus?.unfocus()`, BUKAN
                  // `FocusScope.of(context).unfocus()`: yang kedua hanya
                  // membersihkan riwayat scope di atasnya, sehingga scope
                  // layar ini masih mengingat kolom pencarian dan
                  // memulihkan fokusnya begitu lembar ditutup.
                  FocusManager.instance.primaryFocus?.unfocus();
                  showLembarFilterLapangan(context);
                },
              ),
              const SizedBox(height: 10),
              BarisChipOlahraga(
                terpilih: vm.filterOlahraga,
                onPilih: context.read<HomeViewModel>().ubahFilterOlahraga,
              ),
              const SizedBox(height: 14),
              if (vm.pakaiLokasiDefault) const _SpandukLokasiDefault(),
              // Expanded supaya daftar mengisi sisa layar dan bisa digulir.
              Expanded(child: _Isi(vm: vm, onBukaPengaturan: _bukaPengaturan)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Memuat lapangan dengan `lokasiDefault` milik pengguna (bila ada)
/// sebagai cadangan saat GPS ditolak/mati — PRD AB-03, T-37. Dipakai di
/// setiap tempat yang memanggil `muatLapangan()`: muat awal, tombol coba
/// lagi, dan tarik-untuk-menyegarkan.
Future<void> _muatLapanganDenganLokasiDefault(BuildContext context) {
  final lokasiDefault = context.read<AuthViewModel>().user?.lokasiDefault;
  return context.read<HomeViewModel>().muatLapangan(
        latDefault: (lokasiDefault?['latitude'] as num?)?.toDouble(),
        lonDefault: (lokasiDefault?['longitude'] as num?)?.toDouble(),
      );
}

/// Memilih apa yang digambar berdasarkan kondisi ViewModel.
///
/// Kelima kondisi ditangani eksplisit. Ini yang dimaksud "tidak boleh ada
/// layar putih polos" di Definisi Selesai PRD Bagian 12 poin 5.
class _Isi extends StatelessWidget {
  final HomeViewModel vm;
  final VoidCallback onBukaPengaturan;

  const _Isi({required this.vm, required this.onBukaPengaturan});

  @override
  Widget build(BuildContext context) {
    switch (vm.kondisi) {
      case KondisiHome.memuat:
        return const Center(child: CircularProgressIndicator());

      case KondisiHome.gagal:
        return _Pesan(
          ikon: Icons.error_outline,
          judul: AppStrings.errGagalMuat,
          keterangan: vm.pesanError ?? AppStrings.errTerjadiKesalahan,
          labelTombol: AppStrings.cobaLagi,
          onTekan: () => _muatLapanganDenganLokasiDefault(context),
        );

      case KondisiHome.lokasiDitolak:
        // PRD AB-03: arahkan ke pengaturan, JANGAN crash, dan sediakan
        // jalan keluar berupa tombol coba lagi.
        return _Pesan(
          ikon: Icons.location_off_outlined,
          judul: AppStrings.lokasiBelumAktif,
          keterangan: AppStrings.lokasiKeterangan,
          labelTombol: AppStrings.bukaPengaturan,
          onTekan: onBukaPengaturan,
        );

      case KondisiHome.kosong:
        return const _Pesan(
          ikon: Icons.search_off,
          judul: AppStrings.judulKosongLapangan,
          keterangan: AppStrings.kosongLapangan,
        );

      case KondisiHome.berhasil:
        final hasilFilter = vm.lapanganTampil;

        // Kondisi kosong kedua: data ADA, tapi filter/pencarian tidak
        // menyisakan apa pun. Pesannya harus beda dari kosong di atas,
        // karena solusinya beda — di sini pengguna tinggal mengubah filter.
        if (hasilFilter.isEmpty) {
          return const _Pesan(
            ikon: Icons.filter_alt_off_outlined,
            judul: AppStrings.judulTidakAdaHasil,
            keterangan: AppStrings.kosongHasilFilter,
          );
        }

        final favoritVm = context.watch<FavoritViewModel>();

        return RefreshIndicator(
          onRefresh: () => _muatLapanganDenganLokasiDefault(context),
          child: StreamBuilder<Set<String>>(
            stream: favoritVm.streamIdFavorit,
            builder: (context, snapshotFavorit) {
              final idFavorit = snapshotFavorit.data ?? const <String>{};

              // T-41: tombol toggle ♥ menyaring LAGI hasil di atas terhadap
              // ID favorit — urutan jarak (AB-02) tetap terjaga karena
              // `where` tidak mengubah urutan.
              final daftar = vm.hanyaFavorit
                  ? hasilFilter
                      .where((l) => idFavorit.contains(l.lapanganId))
                      .toList()
                  : hasilFilter;

              if (daftar.isEmpty) {
                return const _Pesan(
                  ikon: Icons.favorite_border,
                  judul: AppStrings.judulKosongFavorit,
                  keterangan: AppStrings.kosongLapanganFavorit,
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.marginLayar,
                  0,
                  AppSizes.marginLayar,
                  16,
                ),
                itemCount: daftar.length,
                itemBuilder: (context, i) {
                  final lapangan = daftar[i];
                  return KartuLapangan(
                    lapangan: lapangan,
                    onTap: () {
                      // Layar Detail dibuka sebagai route baru, di luar
                      // pohon Provider Home — jadi ViewModel diambil DI SINI
                      // lalu dititipkan lewat callback. Tujuannya: kartu ini
                      // ikut menampilkan rating baru setelah pengguna
                      // memberi rating (satu baca dokumen, bukan seluruh
                      // daftar).
                      final homeVm = context.read<HomeViewModel>();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DetailLapanganScreen(
                            lapanganId: lapangan.lapanganId,
                            onRatingBerubah: () => homeVm
                                .perbaruiSatuLapangan(lapangan.lapanganId),
                          ),
                        ),
                      );
                    },
                    difavoritkan: idFavorit.contains(lapangan.lapanganId),
                    onTapFavorit: () => _toggleFavorit(context, favoritVm, lapangan.lapanganId, lapangan.nama),
                  );
                },
              );
            },
          ),
        );
    }
  }

  /// Menekan ikon ♡/♥ pada kartu — PRD AB-10. Repository melempar pesan
  /// berbahasa Indonesia yang siap tampil (CLAUDE.md "Menangani kesalahan"),
  /// jadi cukup ditangkap dan ditampilkan lewat SnackBar.
  Future<void> _toggleFavorit(
    BuildContext context,
    FavoritViewModel vm,
    String lapanganId,
    String namaLapangan,
  ) async {
    try {
      await vm.toggle(lapanganId, namaLapangan);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final nama = user?.nama ?? '';

    return Container(
      color: context.warna.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.marginLayar,
        12,
        AppSizes.marginLayar,
        12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppStrings.sapaan}, $nama 👋', style: AppTextStyles.sambutan(context)),
                const SizedBox(height: 2),
                Text(
                  '📍 ${AppStrings.wilayahPenelitian}',
                  style: AppTextStyles.lokasi(context),
                ),
              ],
            ),
          ),
          // Ikon lonceng + badge — PRD L-04, belum ada di Figma.
          //
          // NotifikasiViewModel dibuat LOKAL di sini (bukan Provider
          // global — CLAUDE.md aturan 6), terpisah dari instance yang
          // dibuat NotifikasiScreen saat dibuka. Lihat catatan di
          // notifikasi_viewmodel.dart.
          if (user != null)
            ChangeNotifierProvider<NotifikasiViewModel>(
              create: (context) => NotifikasiViewModel(
                repository: context.read<NotifikasiRepository>(),
                userId: user.userId,
              ),
              child: const _IkonLonceng(),
            ),
        ],
      ),
    );
  }
}

/// Ikon lonceng dengan badge titik — hanya muncul kalau ada notifikasi
/// yang belum dibaca. Dihitung dari daftar `StreamBuilder` yang sama,
/// BUKAN query kedua (lihat catatan di `notifikasi_repository.dart`).
class _IkonLonceng extends StatelessWidget {
  const _IkonLonceng();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotifikasiViewModel>();

    return StreamBuilder<List<NotifikasiModel>>(
      stream: vm.streamNotifikasi,
      builder: (context, snapshot) {
        final adaBelumDibaca =
            (snapshot.data ?? const []).any((n) => !n.sudahDibaca);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none),
              color: context.warna.textPrimary,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotifikasiScreen()),
              ),
            ),
            if (adaBelumDibaca)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _KolomPencarian extends StatelessWidget {
  final ValueChanged<String> onBerubah;
  final bool hanyaFavorit;
  final VoidCallback onTapFavorit;
  final bool adaFilterLanjutan;
  final VoidCallback onTapFilter;

  const _KolomPencarian({
    required this.onBerubah,
    required this.hanyaFavorit,
    required this.onTapFavorit,
    required this.adaFilterLanjutan,
    required this.onTapFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.marginLayar),
      child: Container(
        height: AppSizes.tinggiPencarian,
        decoration: BoxDecoration(
          color: context.warna.surfaceVariant,
          borderRadius: BorderRadius.circular(AppSizes.radiusPencarian),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Icon(Icons.search, size: 18, color: context.warna.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: onBerubah,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: AppStrings.cariLapangan,
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: context.warna.textSecondary,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            // T-41: toggle "hanya tampilkan favorit" — dipindah dari daftar
            // di Profil (AB-10). Tidak mengubah urutan jarak (AB-02),
            // hanya menyaring — lihat HomeViewModel.hanyaFavorit.
            GestureDetector(
              onTap: onTapFavorit,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  hanyaFavorit ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: hanyaFavorit
                      ? AppColors.primary
                      : context.warna.textSecondary,
                ),
              ),
            ),
            // T-57 (AB-16): lembar Filter & Urutkan. Titik hijau kecil
            // menandakan ada pilihan selain bawaan yang sedang aktif.
            GestureDetector(
              onTap: onTapFilter,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.tune,
                      size: 18,
                      color: adaFilterLanjutan
                          ? AppColors.primary
                          : context.warna.textSecondary,
                    ),
                    if (adaFilterLanjutan)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Spanduk saat jarak dihitung dari lokasi default, bukan GPS (AB-03).
class _SpandukLokasiDefault extends StatelessWidget {
  const _SpandukLokasiDefault();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        AppSizes.marginLayar,
        0,
        AppSizes.marginLayar,
        12,
      ),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.warna.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppStrings.spandukLokasiDefault,
        style: AppTextStyles.metaLapangan(context),
      ),
    );
  }
}

/// Satu widget untuk semua kondisi kosong/gagal, supaya tampilannya seragam.
class _Pesan extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String keterangan;
  final String? labelTombol;
  final VoidCallback? onTekan;

  const _Pesan({
    required this.ikon,
    required this.judul,
    required this.keterangan,
    this.labelTombol,
    this.onTekan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 48, color: context.warna.textSecondary),
            const SizedBox(height: 12),
            Text(judul, style: AppTextStyles.judulSeksi(context)),
            const SizedBox(height: 6),
            Text(
              keterangan,
              textAlign: TextAlign.center,
              style: AppTextStyles.lokasi(context),
            ),
            if (labelTombol != null) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: onTekan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusChip),
                  ),
                ),
                child: Text(labelTombol!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
