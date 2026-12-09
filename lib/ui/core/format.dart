import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// Contoh: 1500000 -> "Rp 1.500.000".
String formatRupiah(int nilai) => _rupiah.format(nilai);

const List<String> _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des', //
];

String _dua(int n) => n.toString().padLeft(2, '0');

/// Contoh: "9 Des 2026".
String formatTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Contoh: "13:05".
String formatWaktu(DateTime d) => '${_dua(d.hour)}:${_dua(d.minute)}';
