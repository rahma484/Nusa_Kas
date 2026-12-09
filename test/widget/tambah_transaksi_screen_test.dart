import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';
import 'package:nusa_kas/ui/core/app_theme.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';
import 'package:nusa_kas/ui/kas/tambah_transaksi_screen.dart';

void gunakanLayarPonsel(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Membuka layar tambah transaksi dari sebuah tombol, supaya `pop` aman.
Future<void> bukaLayar(WidgetTester tester, KasViewModel vm) async {
  gunakanLayarPonsel(tester);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              key: const Key('buka'),
              onPressed: () => Navigator.of(context).push<Transaksi>(
                MaterialPageRoute<Transaksi>(
                  builder: (_) => TambahTransaksiScreen(viewModel: vm),
                ),
              ),
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('buka')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan semua kolom dan tombol Simpan', (tester) async {
    await bukaLayar(tester, KasViewModel());

    expect(find.byKey(const Key('fieldKeterangan')), findsOneWidget);
    expect(find.byKey(const Key('fieldNominal')), findsOneWidget);
    expect(find.byKey(const Key('fieldJenis')), findsOneWidget);
    expect(find.byKey(const Key('tombolSimpan')), findsOneWidget);
  });

  testWidgets('form kosong menampilkan pesan validasi', (tester) async {
    await bukaLayar(tester, KasViewModel());

    await tester.tap(find.byKey(const Key('tombolSimpan')));
    await tester.pumpAndSettle();

    expect(find.text(KasViewModel.pesanKeteranganKosong), findsOneWidget);
    expect(find.text('Nominal wajib diisi'), findsOneWidget);
  });

  testWidgets('menolak nominal nol', (tester) async {
    await bukaLayar(tester, KasViewModel());

    await tester.enterText(find.byKey(const Key('fieldKeterangan')), 'Iuran');
    await tester.enterText(find.byKey(const Key('fieldNominal')), '0');
    await tester.tap(find.byKey(const Key('tombolSimpan')));
    await tester.pumpAndSettle();

    expect(find.text(KasCalculator.pesanNominalTidakValid), findsOneWidget);
    expect(find.byType(TambahTransaksiScreen), findsOneWidget);
  });

  testWidgets('menolak pengeluaran yang melebihi saldo', (tester) async {
    final vm = KasViewModel();
    vm.tambah(
      keterangan: 'Iuran',
      nominal: 10000,
      jenis: JenisTransaksi.pemasukan,
    );
    await bukaLayar(tester, vm);

    await tester.tap(find.byKey(const Key('jenisPengeluaran')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('fieldKeterangan')),
      'Beli spanduk',
    );
    await tester.enterText(find.byKey(const Key('fieldNominal')), '20000');
    await tester.tap(find.byKey(const Key('tombolSimpan')));
    await tester.pumpAndSettle();

    expect(find.text(KasCalculator.pesanSaldoTidakCukup), findsOneWidget);
    expect(vm.daftar.length, 1);
  });

  testWidgets('menyimpan transaksi valid lalu menutup layar', (tester) async {
    final vm = KasViewModel();
    await bukaLayar(tester, vm);

    await tester.enterText(
      find.byKey(const Key('fieldKeterangan')),
      'Iuran anggota',
    );
    await tester.enterText(find.byKey(const Key('fieldNominal')), '50000');
    await tester.tap(find.byKey(const Key('tombolSimpan')));
    await tester.pumpAndSettle();

    expect(vm.daftar.length, 1);
    expect(vm.saldo, 50000);
    expect(find.byType(TambahTransaksiScreen), findsNothing);
  });
}
