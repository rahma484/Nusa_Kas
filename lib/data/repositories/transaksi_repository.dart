import '../../domain/models/transaksi.dart';

/// Penyimpanan transaksi di memori. Data hilang saat aplikasi ditutup,
/// sehingga test selalu mulai dari kondisi bersih.
class TransaksiRepository {
  TransaksiRepository([List<Transaksi> awal = const []])
      : _data = List<Transaksi>.of(awal);

  final List<Transaksi> _data;

  /// Seluruh transaksi, urut dari yang paling lama ke yang paling baru.
  List<Transaksi> ambilSemua() => List<Transaksi>.unmodifiable(_data);

  void tambah(Transaksi transaksi) => _data.add(transaksi);

  /// Menghapus transaksi dengan [id]. Mengembalikan `true` bila ada yang terhapus.
  bool hapus(String id) {
    final sebelum = _data.length;
    _data.removeWhere((t) => t.id == id);
    return _data.length < sebelum;
  }
}
