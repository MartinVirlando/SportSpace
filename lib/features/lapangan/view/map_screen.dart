import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sports.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatter.dart';
import '../../../models/lapangan_model.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../../widgets/harga_lapangan.dart';
import '../viewmodel/map_viewmodel.dart';
import 'detail_lapangan_screen.dart';

/// Halaman Peta Lapangan — PRD L-05. BB-09 (marker tampil), BB-10 (tekan
/// marker membuka kartu ringkas menuju Detail).
///
/// ATURAN LAPISAN (CLAUDE.md): TIDAK ADA `cloud_firestore` di sini.
/// Data diambil lewat MapViewModel, yang tidak dibuat di sini tapi
/// disuntik dari ShellNavigasi supaya sesuai pola Provider yang sama
/// dengan HomeScreen.
///
/// `latlong2` di sini HANYA untuk tipe `LatLng` yang dibutuhkan
/// flutter_map — PRD Bagian 4 melarang `Distance()` bawaannya untuk
/// menghitung jarak. Jarak tetap dari `hitungJarakHaversine` manual,
/// dihitung di MapViewModel.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _muatPetaDenganLokasiDefault(context);
    });
  }

  @override
  void dispose() {
    _pendengarSiklus.dispose();
    super.dispose();
  }

  Future<void> _bukaPengaturan() {
    _menungguPengaturan = true;
    return context.read<MapViewModel>().bukaPengaturanLokasi();
  }

  /// AB-03: posisi dicek ulang setelah pengguna KEMBALI dari Pengaturan,
  /// bukan saat Pengaturan baru dibuka (GPS-nya belum sempat dinyalakan).
  void _saatKembaliKeAplikasi() {
    if (!_menungguPengaturan) return;
    _menungguPengaturan = false;
    _muatPetaDenganLokasiDefault(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MapViewModel>();

    return Scaffold(
      backgroundColor: context.warna.background,
      body: SafeArea(
        child: _Isi(vm: vm, onBukaPengaturan: _bukaPengaturan),
      ),
    );
  }
}

/// Memuat peta dengan `lokasiDefault` milik pengguna (bila ada) sebagai
/// cadangan saat GPS ditolak/mati — PRD AB-03, T-37. Pola yang sama
/// dengan `home_screen.dart`.
Future<void> _muatPetaDenganLokasiDefault(BuildContext context) {
  final lokasiDefault = context.read<AuthViewModel>().user?.lokasiDefault;
  return context.read<MapViewModel>().muatPeta(
        latDefault: (lokasiDefault?['latitude'] as num?)?.toDouble(),
        lonDefault: (lokasiDefault?['longitude'] as num?)?.toDouble(),
      );
}

class _Isi extends StatelessWidget {
  final MapViewModel vm;
  final VoidCallback onBukaPengaturan;

  const _Isi({required this.vm, required this.onBukaPengaturan});

  @override
  Widget build(BuildContext context) {
    switch (vm.kondisi) {
      case KondisiMap.memuat:
        return const Center(child: CircularProgressIndicator());

      case KondisiMap.gagal:
        return _Pesan(
          ikon: Icons.error_outline,
          judul: AppStrings.errGagalMuat,
          keterangan: vm.pesanError ?? AppStrings.errTerjadiKesalahan,
          labelTombol: AppStrings.cobaLagi,
          onTekan: () => _muatPetaDenganLokasiDefault(context),
        );

      case KondisiMap.lokasiDitolak:
        // Sama seperti Home — AB-03, JANGAN crash, sediakan jalan keluar.
        return _Pesan(
          ikon: Icons.location_off_outlined,
          judul: AppStrings.lokasiBelumAktif,
          keterangan: AppStrings.lokasiKeterangan,
          labelTombol: AppStrings.bukaPengaturan,
          onTekan: onBukaPengaturan,
        );

      case KondisiMap.berhasil:
        return _PetaBerhasil(vm: vm);
    }
  }
}

class _PetaBerhasil extends StatefulWidget {
  final MapViewModel vm;

  const _PetaBerhasil({required this.vm});

  @override
  State<_PetaBerhasil> createState() => _PetaBerhasilState();
}

class _PetaBerhasilState extends State<_PetaBerhasil> {
  static const _zoomMin = 3.0;
  static const _zoomMax = 18.0;

  final _mapController = MapController();

  // T-42 lanjutan: daftar saran ala Google Maps di bawah search bar,
  // tampil hanya selagi field ini fokus DAN ada kata kunci. Status fokus
  // murni state UI (bukan milik MapViewModel) — sama seperti alasan
  // `hanyaFavorit` di Home tetap di ViewModel tapi `idFavorit` tetap di
  // View: yang bersifat "cuma buat menggambar" tidak perlu naik ke
  // ViewModel.
  final _fokusPencarian = FocusNode();

  @override
  void initState() {
    super.initState();
    // Menutupi kasus permintaan fokus (dari "Lihat di peta" L-06) yang
    // sudah masuk ke MapViewModel SEBELUM peta ini pernah selesai
    // dibangun (mis. tab Map belum pernah dibuka) — postFrameCallback
    // supaya `_mapController` sudah terpasang ke FlutterMap sebelum
    // `.move()` dipanggil.
    WidgetsBinding.instance.addPostFrameCallback((_) => _terapkanFokusJikaAda());
    // FocusNode tidak memicu rebuild sendiri — perlu didengarkan manual
    // supaya daftar saran muncul/hilang begitu fokus berubah.
    _fokusPencarian.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _fokusPencarian.dispose();
    super.dispose();
  }

  /// Menekan satu saran — auto-pan ke lokasinya (pola sama dengan "Lihat
  /// di peta" L-06) sekaligus memilihnya supaya kartu ringkas muncul,
  /// dari situ pengguna bisa lanjut ke Detail Lapangan lewat tombol
  /// "Lihat" yang sudah ada.
  void _pilihSaran(LapanganModel lapangan) {
    final vm = widget.vm;
    vm.fokusKeLapangan(lapangan.latitude, lapangan.longitude);
    vm.pilihLapangan(lapangan);
    _fokusPencarian.unfocus();
  }

  @override
  void didUpdateWidget(covariant _PetaBerhasil oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Kasus lain: tab Map sudah terbuka duluan, lalu permintaan fokus
    // datang belakangan — `vm.fokusKeLapangan()` memicu `notifyListeners`,
    // MapScreen rebuild, widget ini dapat instance baru lewat sini.
    _terapkanFokusJikaAda();
  }

  void _terapkanFokusJikaAda() {
    final vm = widget.vm;
    final lat = vm.fokusLat;
    final lon = vm.fokusLon;
    if (lat == null || lon == null) return;

    _mapController.move(LatLng(lat, lon), 16);
    vm.fokusSudahDitangani();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final posisiPengguna = LatLng(vm.latPengguna!, vm.lonPengguna!);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: posisiPengguna,
            initialZoom: 14,
            // Batas bawah/atas ini juga otomatis berlaku untuk pinch dan
            // scroll mouse (bawaan flutter_map, bukan cuma tombol +/- di
            // bawah), supaya ketiga cara zoom konsisten.
            minZoom: _zoomMin,
            maxZoom: _zoomMax,
            onTap: (_, __) => context.read<MapViewModel>().pilihLapangan(null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'id.ac.binus.sport_space',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: posisiPengguna,
                  width: 24,
                  height: 24,
                  child: const _PenandaPengguna(),
                ),
                for (final l in vm.lapanganTampil)
                  Marker(
                    point: LatLng(l.latitude, l.longitude),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () =>
                          context.read<MapViewModel>().pilihLapangan(l),
                      child: _PenandaLapangan(lapangan: l),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 12,
          left: AppSizes.marginLayar,
          right: AppSizes.marginLayar,
          child: Column(
            children: [
              // T-42: search bar — tidak ada di PRD L-05 awal, disaring
              // nama/alamat lapangan di klien, pola sama dengan L-04.
              _KolomPencarianPeta(
                focusNode: _fokusPencarian,
                onBerubah: context.read<MapViewModel>().ubahKataKunci,
              ),
              // Daftar saran ala Google Maps — tampil selagi field fokus
              // dan ada kata kunci. Menggantikan spanduk kosong di bawah
              // selagi aktif, supaya tidak dobel pesan.
              if (_fokusPencarian.hasFocus && vm.kataKunci.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _SaranPencarian(
                    daftar: vm.lapanganTampil,
                    onPilih: _pilihSaran,
                  ),
                )
              else ...[
                if (vm.pakaiLokasiDefault) ...[
                  const SizedBox(height: 8),
                  const _SpandukLokasiDefault(),
                ],
                // Peta tetap valid secara visual dengan hanya marker
                // posisi pengguna, tapi spanduk ini tetap dibutuhkan
                // supaya "kosong" terlihat sebagai kondisi yang memang
                // ditangani, bukan cuma peta yang belum selesai memuat.
                // Dua kondisi kosong dibedakan: tidak ada data sama
                // sekali, versus pencarian tidak menyisakan hasil (beda
                // solusi, beda pesan — sama seperti Home).
                if (vm.lapangan.isEmpty) ...[
                  const SizedBox(height: 8),
                  const _SpandukKosong(teks: AppStrings.kosongLapangan),
                ] else if (vm.lapanganTampil.isEmpty) ...[
                  const SizedBox(height: 8),
                  const _SpandukKosong(teks: AppStrings.kosongHasilPencarian),
                ],
              ],
            ],
          ),
        ),
        if (vm.lapanganTerpilih != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _KartuRingkas(lapangan: vm.lapanganTerpilih!),
          ),
        Positioned(
          right: 12,
          bottom: (vm.lapanganTerpilih != null ? 132 : 16) + 52,
          child: _KontrolZoom(
            onZoomIn: () => _ubahZoom(1),
            onZoomOut: () => _ubahZoom(-1),
          ),
        ),
        Positioned(
          right: 12,
          bottom: vm.lapanganTerpilih != null ? 132 : 16,
          child: _TombolRecenter(
            onTap: () => _mapController.move(posisiPengguna, 14),
          ),
        ),
        // Atribusi "© OpenStreetMap contributors" — wajib menurut kebijakan
        // tile OSM (Bab 2.4). Sengaja diletakkan di luar FlutterMap dan ikut
        // naik saat kartu ringkas muncul, karena kebijakan itu melarang
        // atribusi tertutup elemen lain. Pojok kiri dipakai supaya tidak
        // bertabrakan dengan tombol zoom dan "posisi saya" di kanan.
        Positioned(
          left: 8,
          bottom: vm.lapanganTerpilih != null ? 132 : 8,
          child: _AtribusiOsm(onTap: () => _bukaHakCiptaOsm(context)),
        ),
      ],
    );
  }

  /// Membuka halaman hak cipta OSM di browser — pola sama dengan
  /// "Buka di Google Maps" di Detail Lapangan (AB-15: tanpa canLaunchUrl,
  /// gagal ditampilkan lewat SnackBar).
  Future<void> _bukaHakCiptaOsm(BuildContext context) async {
    final berhasil = await launchUrl(
      Uri.parse('https://www.openstreetmap.org/copyright'),
      mode: LaunchMode.externalApplication,
    );
    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.gagalBukaTautan)),
      );
    }
  }

  /// Zoom in/out lewat tombol — tidak ada di PRD L-05 eksplisit.
  /// Pinch-to-zoom bawaan flutter_map sudah aktif secara default, tapi
  /// gesture itu sulit disimulasikan lewat tap tunggal (mis. saat
  /// testing manual via adb/uiautomator), jadi tombol +/- ala kontrol
  /// zoom Leaflet ditambahkan sebagai cara lain yang setara.
  void _ubahZoom(double delta) {
    final zoomBaru =
        (_mapController.camera.zoom + delta).clamp(_zoomMin, _zoomMax);
    _mapController.move(_mapController.camera.center, zoomBaru);
  }
}

/// Tombol kembali ke posisi pengguna — tidak ada di PRD L-05 secara
/// eksplisit, ditambahkan karena marker posisi bisa keluar layar begitu
/// peta digeser untuk lihat lapangan lain, dan tidak ada cara lain untuk
/// kembali selain geser manual.
/// Kotak atribusi "© OpenStreetMap contributors" di pojok peta.
///
/// Dibuat sendiri, bukan `SimpleAttributionWidget` bawaan flutter_map,
/// karena widget bawaan itu selalu menambahkan teks "flutter_map |" di
/// depannya (tertulis mati di dalam package, tidak bisa dimatikan).
/// Teks itu tidak wajib: lisensi flutter_map (BSD-3) sudah terpenuhi lewat
/// daftar lisensi yang otomatis ikut di aplikasi Flutter. Yang wajib
/// tampil hanya atribusi OSM.
class _AtribusiOsm extends StatelessWidget {
  final VoidCallback onTap;

  const _AtribusiOsm({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ColoredBox(
        color: context.warna.surface,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Text(
            AppStrings.atribusiOsm,
            style: TextStyle(color: context.warna.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _TombolRecenter extends StatelessWidget {
  final VoidCallback onTap;

  const _TombolRecenter({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: context.warna.surface,
          shape: BoxShape.circle,
          boxShadow: context.warna.shadowKartu,
        ),
        child: const Icon(
          Icons.my_location,
          size: 20,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Kontrol zoom in/out ala Leaflet — dua tombol bertumpuk di atas
/// tombol recenter, lihat penjelasan di `_ubahZoom`.
class _KontrolZoom extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _KontrolZoom({required this.onZoomIn, required this.onZoomOut});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.warna.surface,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        boxShadow: context.warna.shadowKartu,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TombolZoom(ikon: Icons.add, onTap: onZoomIn),
            const Divider(height: 1, thickness: 1, indent: 8, endIndent: 8),
            _TombolZoom(ikon: Icons.remove, onTap: onZoomOut),
          ],
        ),
      ),
    );
  }
}

class _TombolZoom extends StatelessWidget {
  final IconData ikon;
  final VoidCallback onTap;

  const _TombolZoom({required this.ikon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(ikon, size: 20, color: AppColors.primary),
      ),
    );
  }
}

class _PenandaPengguna extends StatelessWidget {
  const _PenandaPengguna();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4),
        ],
      ),
    );
  }
}

class _PenandaLapangan extends StatelessWidget {
  final LapanganModel lapangan;

  const _PenandaLapangan({required this.lapangan});

  @override
  Widget build(BuildContext context) {
    final olahragaUtama =
        lapangan.jenisOlahraga.isNotEmpty ? lapangan.jenisOlahraga.first : '';

    return Container(
      decoration: BoxDecoration(
        color: _warnaOlahraga(context, olahragaUtama),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        AppSports.ikonDari(olahragaUtama),
        style: const TextStyle(fontSize: 18),
      ),
    );
  }

  Color _warnaOlahraga(BuildContext context, String kode) {
    switch (kode) {
      case AppSports.futsal:
        return AppColors.futsal;
      case AppSports.badminton:
        return AppColors.badminton;
      case AppSports.padel:
        return AppColors.padel;
      case AppSports.miniSoccer:
        return AppColors.miniSoccer;
      default:
        return context.warna.surfaceVariant;
    }
  }
}

/// Kartu ringkas saat marker ditekan — PRD L-05, BB-10: nama, jarak,
/// harga, tombol menuju Detail (L-06).
class _KartuRingkas extends StatelessWidget {
  final LapanganModel lapangan;

  const _KartuRingkas({required this.lapangan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSizes.marginLayar),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.warna.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
        boxShadow: context.warna.shadowKartu,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lapangan.nama,
                  style: AppTextStyles.namaLapangan(context).copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  lapangan.jarakKm != null
                      ? Formatter.jarak(lapangan.jarakKm!)
                      : '',
                  style: AppTextStyles.metaLapangan(context),
                ),
                const SizedBox(height: 4),
                // v1.5 (T-65): ikut menampilkan promo bila ada.
                HargaLapangan(lapangan: lapangan),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    DetailLapanganScreen(lapanganId: lapangan.lapanganId),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusChip),
              ),
            ),
            child: const Text(AppStrings.lihat, style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _SpandukLokasiDefault extends StatelessWidget {
  const _SpandukLokasiDefault();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.warna.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: context.warna.shadowKartu,
      ),
      child: Text(
        AppStrings.spandukLokasiDefault,
        style: AppTextStyles.metaLapangan(context),
      ),
    );
  }
}

class _SpandukKosong extends StatelessWidget {
  final String teks;

  const _SpandukKosong({required this.teks});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.warna.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: context.warna.shadowKartu,
      ),
      child: Text(teks, style: AppTextStyles.metaLapangan(context)),
    );
  }
}

/// Search bar mengambang di atas peta — T-42, fitur baru di luar PRD L-05
/// awal. Gaya sama dengan `_KolomPencarian` milik Home (L-04).
class _KolomPencarianPeta extends StatelessWidget {
  final FocusNode focusNode;
  final ValueChanged<String> onBerubah;

  const _KolomPencarianPeta({required this.focusNode, required this.onBerubah});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.tinggiPencarian,
      decoration: BoxDecoration(
        color: context.warna.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusPencarian),
        boxShadow: context.warna.shadowKartu,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: context.warna.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              focusNode: focusNode,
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
        ],
      ),
    );
  }
}

/// Daftar saran di bawah search bar, ala Google Maps — muncul selagi
/// field fokus dan ada kata kunci (T-42 lanjutan). Menekan satu baris
/// auto-pan peta ke lokasinya + memunculkan kartu ringkas (`_KartuRingkas`)
/// tempat pengguna lanjut ke Detail Lapangan lewat tombol "Lihat" yang
/// sudah ada — jadi tidak perlu jalur navigasi baru.
class _SaranPencarian extends StatelessWidget {
  final List<LapanganModel> daftar;
  final ValueChanged<LapanganModel> onPilih;

  const _SaranPencarian({required this.daftar, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    if (daftar.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.warna.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
          boxShadow: context.warna.shadowKartu,
        ),
        child: Text(
          AppStrings.kosongHasilPencarian,
          style: AppTextStyles.metaLapangan(context),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(
        color: context.warna.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusKartu),
        boxShadow: context.warna.shadowKartu,
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: daftar.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, indent: 14, endIndent: 14),
        itemBuilder: (context, i) {
          final l = daftar[i];
          return InkWell(
            onTap: () => onPilih(l),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: context.warna.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.nama, style: AppTextStyles.namaLapangan(context)),
                        Text(
                          l.alamat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.metaLapangan(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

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
