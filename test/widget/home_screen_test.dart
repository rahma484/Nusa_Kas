import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';
import 'package:nusa_kas/ui/core/app_theme.dart';
import 'package:nusa_kas/ui/core/format.dart';
import 'package:nusa_kas/ui/kas/home_screen.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';

Future<void> tampilkanHome(WidgetTester tester, KasViewModel vm) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light, home: HomeScreen(viewModel: vm)),
  );
  await tester.pumpAndSettle();
}

String teksDari(WidgetTester tester, String kunci) =>
    tester.widget<Text>(find.byKey(Key(kunci))).data!;

void main() {
  testWidgets('daftar kosong menampilkan keadaan kosong dan saldo Rp 0',
      (tester) async {
    await tampilkanHome(tester, KasViewModel());

    expect(find.text('Belum ada transaksi'), findsOneWidget);
    expect(teksDari(tester, 'teksSaldo'), formatRupiah(0));
    expect(find.byKey(const Key('tombolTambah')), findsOneWidget);
  });

  testWidgets('menggeser transaksi menghapusnya dan memperbarui saldo',
      (tester) async {
    final vm = KasViewModel();
    vm.tambah(
      keterangan: 'Iuran anggota',
      nominal: 50000,
      jenis: JenisTransaksi.pemasukan,
    );
    await tampilkanHome(tester, vm);
    expect(find.text('Iuran anggota'), findsOneWidget);
    expect(teksDari(tester, 'teksSaldo'), formatRupiah(50000));

    final id = vm.daftar.first.id;
    await tester.drag(find.byKey(Key('dismiss_$id')), const Offset(-800, 0));
    await tester.pumpAndSettle();

    expect(find.text('Iuran anggota'), findsNothing);
    expect(find.text('Belum ada transaksi'), findsOneWidget);
    expect(teksDari(tester, 'teksSaldo'), formatRupiah(0));
  });

  testWidgets('pemasukan tidak bisa dihapus bila saldo jadi negatif',
      (tester) async {
    final vm = KasViewModel();
    vm.tambah(
      keterangan: 'Iuran anggota',
      nominal: 50000,
      jenis: JenisTransaksi.pemasukan,
    );
    vm.tambah(
      keterangan: 'Konsumsi rapat',
      nominal: 20000,
      jenis: JenisTransaksi.pengeluaran,
    );
    await tampilkanHome(tester, vm);

    final idPemasukan = vm.daftar.last.id;
    await tester.drag(
      find.byKey(Key('dismiss_$idPemasukan')),
      const Offset(-800, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iuran anggota'), findsOneWidget);
    expect(find.text(KasViewModel.pesanTidakBisaHapus), findsOneWidget);
    expect(teksDari(tester, 'teksSaldo'), formatRupiah(30000));
  });
}
