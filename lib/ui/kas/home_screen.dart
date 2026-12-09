import 'package:flutter/material.dart';

import '../../domain/models/transaksi.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/glass_widgets.dart';
import '../core/ilustrasi.dart';
import 'kas_view_model.dart';
import 'tambah_transaksi_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final KasViewModel viewModel;

  Future<void> _bukaTambah(BuildContext context) async {
    final hasil = await Navigator.of(context).push<Transaksi>(
      MaterialPageRoute<Transaksi>(
        builder: (_) => TambahTransaksiScreen(viewModel: viewModel),
      ),
    );
    if (hasil == null || !context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.ink.withValues(alpha: 0.25),
      builder: (_) => _BuktiTransaksi(transaksi: hasil),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final daftar = viewModel.daftar;
        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: GlassButton(
            key: const Key('tombolTambah'),
            label: 'Tambah transaksi',
            icon: Icons.add_rounded,
            expand: false,
            onPressed: () => _bukaTambah(context),
          ),
          body: GlassBackground(
            child: SafeArea(
              bottom: false,
              child: ListView.builder(
                key: const Key('daftarTransaksi'),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                itemCount: 2 + (daftar.isEmpty ? 1 : daftar.length),
                itemBuilder: (context, i) {
                  if (i == 0) return _Header(viewModel: viewModel);
                  if (i == 1) return _JudulSeksi(jumlah: daftar.length);
                  if (daftar.isEmpty) return const _KeadaanKosong();
                  return _TransaksiTile(
                    transaksi: daftar[i - 2],
                    viewModel: viewModel,
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.viewModel});

  final KasViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kas Himpunan',
                    style: teks.labelLarge?.copyWith(
                      color: AppColors.inkSoft,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hi, Bendahara',
                    style: teks.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const GlassCard(
              radius: 23,
              blur: 14,
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: 46,
                height: 46,
                child: Center(
                  child: Text(
                    'NK',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.tealDeep,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GlassCard(
          radius: 32,
          padding: const EdgeInsets.fromLTRB(22, 20, 14, 18),
          colors: [
            AppColors.tealLight.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.38),
          ],
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo total',
                      style: teks.bodyMedium?.copyWith(
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupiah(viewModel.saldo),
                        key: const Key('teksSaldo'),
                        style: teks.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${viewModel.daftar.length} transaksi tercatat',
                        style: teks.labelSmall?.copyWith(
                          color: AppColors.tealDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const IlustrasiDompet(width: 118),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _Ringkasan(
                label: 'Pemasukan',
                nilai: viewModel.totalPemasukan,
                ikon: Icons.south_west_rounded,
                warna: AppColors.pemasukan,
                kunciTeks: const Key('teksPemasukan'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Ringkasan(
                label: 'Pengeluaran',
                nilai: viewModel.totalPengeluaran,
                ikon: Icons.north_east_rounded,
                warna: AppColors.pengeluaran,
                kunciTeks: const Key('teksPengeluaran'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
      ],
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({
    required this.label,
    required this.nilai,
    required this.ikon,
    required this.warna,
    required this.kunciTeks,
  });

  final String label;
  final int nilai;
  final IconData ikon;
  final Color warna;
  final Key kunciTeks;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: warna.withValues(alpha: 0.15),
                ),
                child: Icon(ikon, size: 18, color: warna),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks.bodySmall?.copyWith(color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(nilai),
              key: kunciTeks,
              style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _JudulSeksi extends StatelessWidget {
  const _JudulSeksi({required this.jumlah});

  final int jumlah;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Transaksi terakhir',
              style: teks.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (jumlah > 0)
            Text(
              'Geser untuk hapus',
              style: teks.labelSmall?.copyWith(color: AppColors.inkSoft),
            ),
        ],
      ),
    );
  }
}

class _KeadaanKosong extends StatelessWidget {
  const _KeadaanKosong();

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return GlassCard(
      radius: 32,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(
        children: [
          const IlustrasiKosong(width: 200),
          const SizedBox(height: 10),
          Text(
            'Belum ada transaksi',
            style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Catat pemasukan atau pengeluaran kas himpunan pertamamu.',
            textAlign: TextAlign.center,
            style: teks.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _TransaksiTile extends StatelessWidget {
  const _TransaksiTile({required this.transaksi, required this.viewModel});

  final Transaksi transaksi;
  final KasViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final messenger = ScaffoldMessenger.of(context);
    final masuk = transaksi.jenis == JenisTransaksi.pemasukan;
    final warna = masuk ? AppColors.pemasukan : AppColors.pengeluaran;

    final latarHapus = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: AppColors.pengeluaran.withValues(alpha: 0.85),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 26),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key('dismiss_${transaksi.id}'),
        direction: DismissDirection.endToStart,
        background: latarHapus,
        secondaryBackground: latarHapus,
        confirmDismiss: (_) async {
          if (viewModel.bisaHapus(transaksi)) return true;
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text(KasViewModel.pesanTidakBisaHapus)),
            );
          return false;
        },
        onDismissed: (_) {
          viewModel.hapus(transaksi.id);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
        },
        child: GlassCard(
          radius: 24,
          blur: 14,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: warna.withValues(alpha: 0.14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
                ),
                child: Icon(
                  masuk ? Icons.south_west_rounded : Icons.north_east_rounded,
                  color: warna,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaksi.keterangan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: teks.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatTanggal(transaksi.tanggal)} · '
                      '${formatWaktu(transaksi.tanggal)}',
                      style: teks.bodySmall?.copyWith(color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${masuk ? '+' : '-'} ${formatRupiah(transaksi.nominal)}',
                      style: TextStyle(
                        color: warna,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bukti transaksi berbentuk bottom sheet kaca (bukan halaman tambahan).
class _BuktiTransaksi extends StatelessWidget {
  const _BuktiTransaksi({required this.transaksi});

  final Transaksi transaksi;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final masuk = transaksi.jenis == JenisTransaksi.pemasukan;
    final warna = masuk ? AppColors.pemasukan : AppColors.pengeluaran;

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: GlassCard(
              radius: 36,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              colors: [
                Colors.white.withValues(alpha: 0.9),
                Colors.white.withValues(alpha: 0.62),
              ],
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Bukti Transaksi',
                    style: teks.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const IlustrasiSukses(width: 150),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Berhasil',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 24,
                    blur: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    colors: [
                      Colors.white.withValues(alpha: 0.65),
                      Colors.white.withValues(alpha: 0.3),
                    ],
                    child: Column(
                      children: [
                        _BarisBukti(
                          label: 'Jenis',
                          nilai: transaksi.jenis.label,
                          warnaNilai: warna,
                        ),
                        _BarisBukti(
                          label: 'Nominal',
                          nilai: formatRupiah(transaksi.nominal),
                        ),
                        _BarisBukti(
                          label: 'Keterangan',
                          nilai: transaksi.keterangan,
                        ),
                        _BarisBukti(
                          label: 'Tanggal & waktu',
                          nilai: '${formatTanggal(transaksi.tanggal)}, '
                              '${formatWaktu(transaksi.tanggal)}',
                        ),
                        _BarisBukti(label: 'No. Ref', nilai: transaksi.id),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  GlassButton(
                    key: const Key('tombolSelesai'),
                    label: 'Selesai',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarisBukti extends StatelessWidget {
  const _BarisBukti({
    required this.label,
    required this.nilai,
    this.warnaNilai,
  });

  final String label;
  final String nilai;
  final Color? warnaNilai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: teks.bodyMedium?.copyWith(color: AppColors.inkSoft),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.end,
              style: teks.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: warnaNilai,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
