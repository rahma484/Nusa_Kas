import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kas/domain/kas_calculator.dart';
import 'package:nusa_kas/domain/models/transaksi.dart';
import 'package:nusa_kas/ui/kas/kas_view_model.dart';

void main() {
  test('tambah menyimpan transaksi, memperbarui saldo, dan memberi tahu listener',
      () {
    final vm = KasViewModel();
    var dipanggil = 0;
    vm.addListener(() => dipanggil++);

    final galat = vm.tambah(
      keterangan: 'Iuran',
      nominal: 50000,
      jenis: JenisTransaksi.pemasukan,
    );

    expect(galat, isNull);
    expect(vm.daftar.length, 1);
    expect(vm.saldo, 50000);
    expect(vm.transaksiTerakhir?.keterangan, 'Iuran');
    expect(dipanggil, 1);
  });

  test('tambah menolak keterangan kosong dan pengeluaran melebihi saldo', () {
    final vm = KasViewModel();

    expect(
      vm.tambah(
        keterangan: '   ',
        nominal: 1000,
        jenis: JenisTransaksi.pemasukan,
      ),
      KasViewModel.pesanKeteranganKosong,
    );
    expect(
      vm.tambah(
        keterangan: 'Beli spidol',
        nominal: 1000,
        jenis: JenisTransaksi.pengeluaran,
      ),
      KasCalculator.pesanSaldoTidakCukup,
    );
    expect(vm.daftar, isEmpty);
  });

  test('hapus pemasukan ditolak bila saldo akan menjadi negatif', () {
    final vm = KasViewModel();
    vm.tambah(
      keterangan: 'Iuran',
      nominal: 50000,
      jenis: JenisTransaksi.pemasukan,
    );
    vm.tambah(
      keterangan: 'Konsumsi',
      nominal: 20000,
      jenis: JenisTransaksi.pengeluaran,
    );
    final pemasukan = vm.daftar.last;

    expect(vm.hapus(pemasukan.id), KasViewModel.pesanTidakBisaHapus);
    expect(vm.daftar.length, 2);
  });

  test('hapus pengeluaran mengembalikan saldo', () {
    final vm = KasViewModel();
    vm.tambah(
      keterangan: 'Iuran',
      nominal: 50000,
      jenis: JenisTransaksi.pemasukan,
    );
    vm.tambah(
      keterangan: 'Konsumsi',
      nominal: 20000,
      jenis: JenisTransaksi.pengeluaran,
    );
    final pengeluaran = vm.daftar.first;

    expect(vm.hapus(pengeluaran.id), isNull);
    expect(vm.saldo, 50000);
    expect(vm.daftar.length, 1);
  });
}
