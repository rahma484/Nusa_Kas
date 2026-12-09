import 'package:flutter/foundation.dart';

import '../../data/repositories/transaksi_repository.dart';
import '../../domain/kas_calculator.dart';
import '../../domain/models/transaksi.dart';

/// Penghubung antara UI dan logika kas.
class KasViewModel extends ChangeNotifier {
  KasViewModel({
    TransaksiRepository? repository,
    KasCalculator calculator = const KasCalculator(),
    DateTime Function()? sekarang,
  })  : _repository = repository ?? TransaksiRepository(),
        _calculator = calculator,
        _sekarang = sekarang ?? DateTime.now;

  static const String pesanKeteranganKosong = 'Keterangan wajib diisi';
  static const String pesanTidakBisaHapus =
      'Tidak bisa dihapus: saldo akan menjadi negatif';
  static const String pesanTidakDitemukan = 'Transaksi tidak ditemukan';

  final TransaksiRepository _repository;
  final KasCalculator _calculator;
  final DateTime Function() _sekarang;

  int _urutan = 0;
  Transaksi? _transaksiTerakhir;

  /// Daftar transaksi, yang terbaru di paling atas.
  List<Transaksi> get daftar => _repository.ambilSemua().reversed.toList();

  int get saldo => _calculator.hitungSaldo(_repository.ambilSemua());

  int get totalPemasukan =>
      _calculator.totalPemasukan(_repository.ambilSemua());

  int get totalPengeluaran =>
      _calculator.totalPengeluaran(_repository.ambilSemua());

  /// Transaksi yang paling akhir berhasil disimpan (untuk bukti transaksi).
  Transaksi? get transaksiTerakhir => _transaksiTerakhir;

  /// Pesan kesalahan untuk nominal + jenis tertentu, atau `null` bila valid.
  String? validasiNominal(int nominal, JenisTransaksi jenis) {
    return _calculator.validasiTransaksi(
      daftar: _repository.ambilSemua(),
      nominal: nominal,
      jenis: jenis,
    );
  }

  /// Menyimpan transaksi baru. Mengembalikan pesan kesalahan, atau `null`
  /// bila berhasil.
  String? tambah({
    required String keterangan,
    required int nominal,
    required JenisTransaksi jenis,
  }) {
    final ket = keterangan.trim();
    if (ket.isEmpty) return pesanKeteranganKosong;

    final galat = validasiNominal(nominal, jenis);
    if (galat != null) return galat;

    final sekarang = _sekarang();
    _urutan++;
    final transaksi = Transaksi(
      id: 'TRX-${sekarang.millisecondsSinceEpoch}-$_urutan',
      keterangan: ket,
      nominal: nominal,
      jenis: jenis,
      tanggal: sekarang,
    );
    _repository.tambah(transaksi);
    _transaksiTerakhir = transaksi;
    notifyListeners();
    return null;
  }

  /// Menghapus pemasukan tidak boleh membuat saldo menjadi negatif.
  bool bisaHapus(Transaksi transaksi) {
    if (transaksi.jenis == JenisTransaksi.pengeluaran) return true;
    return saldo - transaksi.nominal >= 0;
  }

  /// Menghapus transaksi. Mengembalikan pesan kesalahan, atau `null` bila berhasil.
  String? hapus(String id) {
    final target =
        _repository.ambilSemua().where((t) => t.id == id).firstOrNull;
    if (target == null) return pesanTidakDitemukan;
    if (!bisaHapus(target)) return pesanTidakBisaHapus;
    _repository.hapus(id);
    notifyListeners();
    return null;
  }
}
