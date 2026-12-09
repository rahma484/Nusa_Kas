# NusaKas

Aplikasi Flutter sederhana untuk mencatat pemasukan dan pengeluaran kas himpunan, dengan tampilan **liquid glass** bertema terang (kartu kaca blur, tepi bercahaya, latar gradien teal-lavender-peach) dan ilustrasi garis yang digambar dengan `CustomPaint`.

## Fitur

- **Home Screen**: saldo, total pemasukan, total pengeluaran, dan daftar transaksi (`ListView`). Geser transaksi ke kiri untuk menghapus (`Dismissible`).
- **Tambah Transaksi Screen**: form keterangan, nominal, dan jenis transaksi dengan validasi `GlobalKey<FormState>`. Setelah disimpan muncul bukti transaksi (bottom sheet kaca).
- **Aturan**: nominal nol atau negatif ditolak; pengeluaran yang melebihi saldo ditolak (pengeluaran yang tepat sama dengan saldo diterima). Pemasukan tidak bisa dihapus bila membuat saldo negatif.
- Penyimpanan di memori (data hilang saat aplikasi ditutup).

## Struktur folder

```
lib/
├── main.dart
├── domain/
│   ├── kas_calculator.dart
│   └── models/transaksi.dart
├── data/repositories/transaksi_repository.dart
└── ui/
    ├── core/            # tema, widget kaca, ilustrasi, format rupiah
    └── kas/
        ├── kas_view_model.dart
        ├── home_screen.dart
        └── tambah_transaksi_screen.dart
test/
├── unit/                # KasCalculator + KasViewModel
└── widget/              # Tambah Transaksi + Home
integration_test/app_test.dart
```

## Menjalankan

```bash
flutter pub get
flutter run
```

Membutuhkan Flutter 3.27 atau lebih baru.

## Pengujian

```bash
flutter test                         # unit test + widget test
flutter test integration_test        # integration test (emulator / HP tersambung)
```

## Screenshot

| Home (kosong) | Home (ada transaksi) |
|---|---|
| ![Home kosong](docs/screenshots/home_kosong.png) | ![Home](docs/screenshots/home.png) |

| Tambah Transaksi | Bukti Transaksi |
|---|---|
| ![Tambah](docs/screenshots/tambah.png) | ![Bukti](docs/screenshots/bukti.png) |

### Hasil test

![flutter test](docs/screenshots/flutter_test.png)

![integration test](docs/screenshots/integration_test.png)
