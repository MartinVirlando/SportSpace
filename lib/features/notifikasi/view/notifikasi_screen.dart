import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatter.dart';
import '../../../models/notifikasi_model.dart';
import '../../../repositories/notifikasi_repository.dart';
import '../../../routes/app_routes.dart';
import '../../aktivitas/view/detail_aktivitas_screen.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../mitra/view/dashboard_mitra_screen.dart';
import '../viewmodel/notifikasi_viewmodel.dart';

/// Halaman Notifikasi — PRD L-12.
///
/// ATURAN LAPISAN (CLAUDE.md): TIDAK ADA `cloud_firestore` di sini.
///
/// Menekan item menandai `sudahDibaca = true` lalu membuka objek terkait:
/// - `PERMINTAAN_*` (AB-06, `refId` = aktivitasId) → Detail Aktivitas
///   (L-09), sejak T-19.
/// - `BOOKING_BARU` (AB-04, penerimanya mitra) → Dashboard Mitra (L-14),
///   sejak T-25 — layar itu membaca ulang booking milik mitra lewat
///   `Stream`, jadi cukup dibuka tanpa membawa `refId`.
/// - `BOOKING_DIKONFIRMASI`/`BOOKING_DITOLAK` (penerimanya pemesan) →
///   tab Profil (L-13), tujuan "Riwayat Pemesanan". Sebelumnya tidak
///   bisa dicapai karena Profil ada di dalam `IndexedStack` milik
///   `ShellNavigasi`, bukan rute yang bisa di-`push` (Koreksi teknis
///   pasca-v1.1 20 Agustus 2026 #6) — sekarang dipakaikan mekanisme
///   yang sama dengan tombol "Lihat di peta" (L-06): pop sampai ke
///   `ShellNavigasi` (selalu jadi rute root tunggal), lalu perintahkan
///   pindah tab lewat `AppRoutes.kunciShell`.
class NotifikasiScreen extends StatelessWidget {
  const NotifikasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sama seperti home_screen.dart — jaga terhadap `user` yang sudah
    // null (mis. jendela logout) supaya tidak crash lewat `!`.
    final user = context.read<AuthViewModel>().user;
    if (user == null) {
      return Scaffold(
        backgroundColor: context.warna.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final userId = user.userId;

    return ChangeNotifierProvider<NotifikasiViewModel>(
      create: (context) => NotifikasiViewModel(
        repository: context.read<NotifikasiRepository>(),
        userId: userId,
      ),
      child: const _NotifikasiBody(),
    );
  }
}

class _NotifikasiBody extends StatelessWidget {
  const _NotifikasiBody();

  void _bukaItem(BuildContext context, NotifikasiModel item) {
    if (!item.sudahDibaca) {
      // Sengaja TIDAK ditunggu (`await`): tanpa internet, jawabannya tidak
      // pernah datang dan notifikasi jadi tidak bisa dibuka. Firestore
      // menyimpan tanda "dibaca" di HP dan mengirimnya saat tersambung lagi.
      final messenger = ScaffoldMessenger.of(context);
      context
          .read<NotifikasiViewModel>()
          .tandaiSudahDibaca(item.notifikasiId)
          .catchError((Object e) {
        messenger.showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      });
    }

    if (item.tipe.startsWith('PERMINTAAN_')) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetailAktivitasScreen(aktivitasId: item.refId),
        ),
      );
    } else if (item.tipe == 'BOOKING_BARU') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const DashboardMitraScreen()),
      );
    } else if (item.tipe == 'BOOKING_DIKONFIRMASI' ||
        item.tipe == 'BOOKING_DITOLAK') {
      // NotifikasiScreen selalu di-push di atas ShellNavigasi (dari bell
      // icon di Home) — popUntil(isFirst) kembali ke rute root tunggal
      // itu, lalu pindah ke tab Profil (indeks 3).
      Navigator.of(context).popUntil((route) => route.isFirst);
      AppRoutes.kunciShell.currentState?.pindahKeTab(3);
    } else if (item.tipe == 'BOOKING_DIBATALKAN' ||
        item.tipe == 'BOOKING_DIJADWALKAN_ULANG') {
      // Penerimanya mitra (T-46; T-62 untuk jadwal yang diubah) — sama
      // tujuannya dengan BOOKING_BARU: Dashboard Mitra, tempat konfirmasi
      // ulang dilakukan.
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const DashboardMitraScreen()),
      );
    }
    // AKTIVITAS_DIBATALKAN (T-47) sengaja tidak dinavigasikan ke mana pun
    // — sama seperti PESERTA_KELUAR sekarang, dokumen aktivitasnya sudah
    // dihapus jadi tidak ada Detail Aktivitas yang bisa dibuka lagi.
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotifikasiViewModel>();

    return Scaffold(
      backgroundColor: context.warna.background,
      appBar: AppBar(
        backgroundColor: context.warna.surface,
        elevation: 0,
        title:
            Text(AppStrings.notifikasi, style: AppTextStyles.judulSeksi(context)),
      ),
      body: SafeArea(
        child: StreamBuilder<List<NotifikasiModel>>(
          stream: vm.streamNotifikasi,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _Pesan(
                ikon: Icons.error_outline,
                judul: AppStrings.errGagalMuat,
                keterangan:
                    snapshot.error.toString().replaceFirst('Exception: ', ''),
              );
            }

            final daftar = snapshot.data ?? const [];
            if (daftar.isEmpty) {
              return const _Pesan(
                ikon: Icons.notifications_none,
                judul: AppStrings.kosongNotifikasi,
                keterangan: '',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: AppSizes.marginLayar,
              ),
              itemCount: daftar.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final item = daftar[i];
                return _KartuNotifikasi(
                  item: item,
                  onTap: () => _bukaItem(context, item),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _KartuNotifikasi extends StatelessWidget {
  final NotifikasiModel item;
  final VoidCallback onTap;

  const _KartuNotifikasi({required this.item, required this.onTap});

  IconData get _ikon {
    switch (item.tipe) {
      case 'PERMINTAAN_GABUNG':
        return Icons.person_add_outlined;
      case 'PERMINTAAN_DITERIMA':
        return Icons.check_circle_outline;
      case 'PERMINTAAN_DITOLAK':
        return Icons.cancel_outlined;
      case 'BOOKING_BARU':
      case 'BOOKING_DIKONFIRMASI':
      case 'BOOKING_DITOLAK':
      case 'BOOKING_DIBATALKAN':
        return Icons.event_note_outlined;
      case 'BOOKING_DIJADWALKAN_ULANG':
        return Icons.edit_calendar_outlined;
      case 'PESERTA_KELUAR':
      case 'AKTIVITAS_DIBATALKAN':
        return Icons.person_remove_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.warna.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
          boxShadow: context.warna.shadowKartu,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!item.sudahDibaca)
              Container(
                margin: const EdgeInsets.only(top: 4, right: 8),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              )
            else
              const SizedBox(width: 16),
            Icon(_ikon, size: 20, color: context.warna.textSecondary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.judul,
                    style: item.sudahDibaca
                        ? AppTextStyles.namaLapangan(context)
                        : AppTextStyles.namaLapangan(context).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.pesan, style: AppTextStyles.metaLapangan(context)),
                  const SizedBox(height: 4),
                  Text(
                    Formatter.tanggalDanJam(item.dibuatPada),
                    style: AppTextStyles.metaLapangan(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pesan extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String keterangan;

  const _Pesan({
    required this.ikon,
    required this.judul,
    required this.keterangan,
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
            Text(
              judul,
              style: AppTextStyles.judulSeksi(context),
              textAlign: TextAlign.center,
            ),
            if (keterangan.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                keterangan,
                textAlign: TextAlign.center,
                style: AppTextStyles.lokasi(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
