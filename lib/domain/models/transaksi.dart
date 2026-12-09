/// Jenis transaksi kas: uang masuk atau uang keluar.
enum JenisTransaksi {
  pemasukan,
  pengeluaran;

  String get label =>
      this == JenisTransaksi.pemasukan ? 'Pemasukan' : 'Pengeluaran';
}

/// Satu catatan transaksi kas himpunan.
///
/// [nominal] disimpan dalam rupiah penuh (tanpa desimal) dan selalu positif;
/// arah uang ditentukan oleh [jenis].
class Transaksi {
  const Transaksi({
    required this.id,
    required this.keterangan,
    required this.nominal,
    required this.jenis,
    required this.tanggal,
  });

  final String id;
  final String keterangan;
  final int nominal;
  final JenisTransaksi jenis;
  final DateTime tanggal;
}
