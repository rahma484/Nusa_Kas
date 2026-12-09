import 'models/transaksi.dart';

/// Perhitungan kas yang murni (tanpa widget, tanpa state).
class KasCalculator {
  const KasCalculator();

  static const String pesanNominalTidakValid = 'Nominal harus lebih dari nol';
  static const String pesanSaldoTidakCukup = 'Pengeluaran melebihi saldo kas';

  /// Jumlah seluruh transaksi berjenis pemasukan.
  int totalPemasukan(List<Transaksi> daftar) {
    var total = 0;
    for (final t in daftar) {
      if (t.jenis == JenisTransaksi.pemasukan) total += t.nominal;
    }
    return total;
  }

  /// Jumlah seluruh transaksi berjenis pengeluaran.
  int totalPengeluaran(List<Transaksi> daftar) {
    var total = 0;
    for (final t in daftar) {
      if (t.jenis == JenisTransaksi.pengeluaran) total += t.nominal;
    }
    return total;
  }

  /// Saldo = total pemasukan - total pengeluaran.
  int hitungSaldo(List<Transaksi> daftar) =>
      totalPemasukan(daftar) - totalPengeluaran(daftar);

  /// Mengembalikan pesan kesalahan, atau `null` bila transaksi boleh disimpan.
  ///
  /// Aturan:
  /// - nominal nol atau negatif ditolak;
  /// - pengeluaran yang melebihi saldo ditolak (pengeluaran yang tepat sama
  ///   dengan saldo masih diizinkan).
  String? validasiTransaksi({
    required List<Transaksi> daftar,
    required int nominal,
    required JenisTransaksi jenis,
  }) {
    if (nominal <= 0) return pesanNominalTidakValid;
    if (jenis == JenisTransaksi.pengeluaran && nominal > hitungSaldo(daftar)) {
      return pesanSaldoTidakCukup;
    }
    return null;
  }
}
