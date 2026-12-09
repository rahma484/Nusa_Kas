import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nusa_kas/main.dart';
import 'package:nusa_kas/ui/core/format.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('menambah dua transaksi lalu memeriksa saldo', (tester) async {
    await tester.pumpWidget(const NusaKasApp());
    await tester.pumpAndSettle();

    Future<void> tambah({
      required String keterangan,
      required int nominal,
      bool pengeluaran = false,
    }) async {
      await tester.tap(find.byKey(const Key('tombolTambah')));
      await tester.pumpAndSettle();

      if (pengeluaran) {
        await tester.tap(find.byKey(const Key('jenisPengeluaran')));
        await tester.pumpAndSettle();
      }
      await tester.enterText(
        find.byKey(const Key('fieldKeterangan')),
        keterangan,
      );
      await tester.enterText(
        find.byKey(const Key('fieldNominal')),
        nominal.toString(),
      );
      await tester.ensureVisible(find.byKey(const Key('tombolSimpan')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tombolSimpan')));
      await tester.pumpAndSettle();

      // Bukti transaksi muncul; tutup dengan "Selesai".
      await tester.tap(find.byKey(const Key('tombolSelesai')));
      await tester.pumpAndSettle();
    }

    String teksDari(String kunci) =>
        tester.widget<Text>(find.byKey(Key(kunci))).data!;

    expect(teksDari('teksSaldo'), formatRupiah(0));

    await tambah(keterangan: 'Iuran anggota', nominal: 100000);
    expect(teksDari('teksSaldo'), formatRupiah(100000));

    await tambah(keterangan: 'Beli konsumsi', nominal: 30000, pengeluaran: true);
    expect(teksDari('teksSaldo'), formatRupiah(70000));
    expect(teksDari('teksPemasukan'), formatRupiah(100000));
    expect(teksDari('teksPengeluaran'), formatRupiah(30000));
  });
}
