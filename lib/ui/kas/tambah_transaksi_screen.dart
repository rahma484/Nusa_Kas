import 'package:flutter/material.dart';

import '../../domain/models/transaksi.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/glass_widgets.dart';
import 'kas_view_model.dart';

class TambahTransaksiScreen extends StatefulWidget {
  const TambahTransaksiScreen({super.key, required this.viewModel});

  final KasViewModel viewModel;

  @override
  State<TambahTransaksiScreen> createState() => _TambahTransaksiScreenState();
}

class _TambahTransaksiScreenState extends State<TambahTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keteranganC = TextEditingController();
  final _nominalC = TextEditingController();
  JenisTransaksi _jenis = JenisTransaksi.pemasukan;

  @override
  void dispose() {
    _keteranganC.dispose();
    _nominalC.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final nominal = int.tryParse(_nominalC.text.trim());
    if (nominal == null) return;

    final galat = widget.viewModel.tambah(
      keterangan: _keteranganC.text,
      nominal: nominal,
      jenis: _jenis,
    );
    if (galat != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(galat)));
      return;
    }
    Navigator.of(context).pop(widget.viewModel.transaksiTerakhir);
  }

  String? _validasiKeterangan(String? nilai) {
    final teks = (nilai ?? '').trim();
    if (teks.isEmpty) return KasViewModel.pesanKeteranganKosong;
    if (teks.length > 60) return 'Maksimal 60 karakter';
    return null;
  }

  String? _validasiNominal(String? nilai) {
    final teks = (nilai ?? '').trim();
    if (teks.isEmpty) return 'Nominal wajib diisi';
    final angka = int.tryParse(teks);
    if (angka == null) return 'Nominal harus berupa angka';
    return widget.viewModel.validasiNominal(angka, _jenis);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GlassIconButton(
                      key: const Key('tombolKembali'),
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Tambah transaksi',
                        style: teks.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                GlassCard(
                  radius: 26,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  colors: [
                    AppColors.tealLight.withValues(alpha: 0.85),
                    Colors.white.withValues(alpha: 0.38),
                  ],
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: AppColors.tealDeep,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Saldo saat ini',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: teks.bodyMedium?.copyWith(
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            formatRupiah(widget.viewModel.saldo),
                            key: const Key('teksSaldoForm'),
                            style: teks.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  radius: 32,
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jenis transaksi',
                          style: teks.labelLarge?.copyWith(
                            color: AppColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PilihJenis(
                          key: const Key('fieldJenis'),
                          terpilih: _jenis,
                          onChanged: (j) => setState(() => _jenis = j),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          key: const Key('fieldKeterangan'),
                          controller: _keteranganC,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: dekorasiKaca(
                            label: 'Keterangan',
                            hint: 'cth: Iuran anggota Desember',
                            ikon: Icons.edit_note_rounded,
                          ),
                          validator: _validasiKeterangan,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('fieldNominal'),
                          controller: _nominalC,
                          keyboardType: TextInputType.number,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: dekorasiKaca(
                            label: 'Nominal',
                            hint: 'cth: 50000',
                            ikon: Icons.payments_outlined,
                            prefixText: 'Rp ',
                          ),
                          validator: _validasiNominal,
                          onFieldSubmitted: (_) => _simpan(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                GlassButton(
                  key: const Key('tombolSimpan'),
                  label: 'Simpan',
                  icon: Icons.check_rounded,
                  onPressed: _simpan,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PilihJenis extends StatelessWidget {
  const _PilihJenis({
    super.key,
    required this.terpilih,
    required this.onChanged,
  });

  final JenisTransaksi terpilih;
  final ValueChanged<JenisTransaksi> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _OpsiJenis(
              key: const Key('jenisPemasukan'),
              label: 'Pemasukan',
              ikon: Icons.south_west_rounded,
              warna: AppColors.pemasukan,
              aktif: terpilih == JenisTransaksi.pemasukan,
              onTap: () => onChanged(JenisTransaksi.pemasukan),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _OpsiJenis(
              key: const Key('jenisPengeluaran'),
              label: 'Pengeluaran',
              ikon: Icons.north_east_rounded,
              warna: AppColors.pengeluaran,
              aktif: terpilih == JenisTransaksi.pengeluaran,
              onTap: () => onChanged(JenisTransaksi.pengeluaran),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpsiJenis extends StatelessWidget {
  const _OpsiJenis({
    super.key,
    required this.label,
    required this.ikon,
    required this.warna,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final IconData ikon;
  final Color warna;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: aktif ? Colors.white.withValues(alpha: 0.95) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: aktif
              ? [
                  BoxShadow(
                    color: warna.withValues(alpha: 0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : const [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ikon, size: 18, color: aktif ? warna : AppColors.inkSoft),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: aktif ? AppColors.ink : AppColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}