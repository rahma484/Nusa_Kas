import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';

Transaksi buat(JenisTransaksi jenis, int nominal) => Transaksi(
      id: '${jenis.name}-$nominal',
      keterangan: 'tes',
      nominal: nominal,
      jenis: jenis,
      tanggal: DateTime(2026, 12, 9),
    );

void main() {
  const kalkulator = KasCalculator();

  group('perhitungan', () {
    test('daftar kosong: saldo, pemasukan, dan pengeluaran bernilai 0', () {
      expect(kalkulator.hitungSaldo([]), 0);
      expect(kalkulator.totalPemasukan([]), 0);
      expect(kalkulator.totalPengeluaran([]), 0);
    });

    test('totalPemasukan hanya menjumlahkan transaksi pemasukan', () {
      final daftar = [
        buat(JenisTransaksi.pemasukan, 100000),
        buat(JenisTransaksi.pemasukan, 50000),
        buat(JenisTransaksi.pengeluaran, 30000),
      ];
      expect(kalkulator.totalPemasukan(daftar), 150000);
    });

    test('totalPengeluaran hanya menjumlahkan transaksi pengeluaran', () {
      final daftar = [
        buat(JenisTransaksi.pemasukan, 100000),
        buat(JenisTransaksi.pengeluaran, 30000),
        buat(JenisTransaksi.pengeluaran, 20000),
      ];
      expect(kalkulator.totalPengeluaran(daftar), 50000);
    });

    test('hitungSaldo = pemasukan - pengeluaran', () {
      final daftar = [
        buat(JenisTransaksi.pemasukan, 200000),
        buat(JenisTransaksi.pengeluaran, 75000),
      ];
      expect(kalkulator.hitungSaldo(daftar), 125000);
    });

    test('saldo tepat 0 saat pengeluaran sama dengan pemasukan', () {
      final daftar = [
        buat(JenisTransaksi.pemasukan, 80000),
        buat(JenisTransaksi.pengeluaran, 80000),
      ];
      expect(kalkulator.hitungSaldo(daftar), 0);
    });

    test('hanya pemasukan: saldo sama dengan total pemasukan', () {
      final daftar = [buat(JenisTransaksi.pemasukan, 12345)];
      expect(kalkulator.hitungSaldo(daftar), 12345);
      expect(kalkulator.totalPengeluaran(daftar), 0);
    });
  });

  group('validasi transaksi', () {
    final saldo100 = [buat(JenisTransaksi.pemasukan, 100000)];

    test('menolak nominal nol', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: saldo100,
          nominal: 0,
          jenis: JenisTransaksi.pemasukan,
        ),
        KasCalculator.pesanNominalTidakValid,
      );
    });

    test('menolak nominal negatif', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: saldo100,
          nominal: -5000,
          jenis: JenisTransaksi.pengeluaran,
        ),
        KasCalculator.pesanNominalTidakValid,
      );
    });

    test('menolak pengeluaran yang melebihi saldo', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: saldo100,
          nominal: 150000,
          jenis: JenisTransaksi.pengeluaran,
        ),
        KasCalculator.pesanSaldoTidakCukup,
      );
    });

    test('batas: pengeluaran tepat sama dengan saldo diterima', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: saldo100,
          nominal: 100000,
          jenis: JenisTransaksi.pengeluaran,
        ),
        isNull,
      );
    });

    test('batas: pengeluaran saldo + 1 ditolak', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: saldo100,
          nominal: 100001,
          jenis: JenisTransaksi.pengeluaran,
        ),
        KasCalculator.pesanSaldoTidakCukup,
      );
    });

    test('daftar kosong: pengeluaran apa pun ditolak', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: [],
          nominal: 1,
          jenis: JenisTransaksi.pengeluaran,
        ),
        KasCalculator.pesanSaldoTidakCukup,
      );
    });

    test('pemasukan positif selalu diterima, termasuk saat daftar kosong', () {
      expect(
        kalkulator.validasiTransaksi(
          daftar: [],
          nominal: 1,
          jenis: JenisTransaksi.pemasukan,
        ),
        isNull,
      );
    });
  });
}
