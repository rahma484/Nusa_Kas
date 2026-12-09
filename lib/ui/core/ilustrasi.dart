import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

// ---------------------------------------------------------------------------
// Alat gambar bersama: gaya garis tipis ala ilustrasi referensi.
// ---------------------------------------------------------------------------

Paint _garis([double lebar = 1.6, Color? warna]) => Paint()
  ..color = warna ?? AppColors.ink
  ..style = PaintingStyle.stroke
  ..strokeWidth = lebar
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _isi(Color warna) => Paint()
  ..color = warna
  ..style = PaintingStyle.fill;

void _bentuk(Canvas c, Path p, Color isi) {
  c.drawPath(p, _isi(isi));
  c.drawPath(p, _garis());
}

void _rrect(Canvas c, RRect r, Color isi) {
  c.drawRRect(r, _isi(isi));
  c.drawRRect(r, _garis());
}

void _teks(Canvas c, String s, Offset tengah, double ukuran) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        color: AppColors.ink,
        fontSize: ukuran,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, tengah - Offset(tp.width / 2, tp.height / 2));
}

void _koin(Canvas c, Offset o, double r, Color isi, {String? teks}) {
  c.drawCircle(o, r, _isi(isi));
  c.drawCircle(o, r, _garis());
  c.drawCircle(o, r * 0.68, _garis(1.0, AppColors.ink.withValues(alpha: 0.45)));
  if (teks != null) _teks(c, teks, o, r * 0.7);
}

void _kilau(Canvas c, Offset o, double r, Color isi) {
  final p = Path()
    ..moveTo(o.dx, o.dy - r)
    ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
    ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
    ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
    ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
    ..close();
  _bentuk(c, p, isi);
}

void _titik(Canvas c, Offset o, double r, Color isi) {
  c.drawCircle(o, r, _isi(isi));
  c.drawCircle(o, r, _garis(1.0));
}

/// Animasi masuk sekali jalan (tidak berulang, aman untuk pumpAndSettle).
class _Masuk extends StatelessWidget {
  const _Masuk({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, nilai, anak) => Opacity(
        opacity: nilai,
        child: Transform.translate(
          offset: Offset(0, (1 - nilai) * 14),
          child: anak,
        ),
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Dompet dengan koin (kartu saldo).
// ---------------------------------------------------------------------------

class IlustrasiDompet extends StatelessWidget {
  const IlustrasiDompet({super.key, this.width = 150});

  final double width;

  @override
  Widget build(BuildContext context) {
    return _Masuk(
      child: CustomPaint(
        size: Size(width, width * 110 / 160),
        painter: const _DompetPainter(),
      ),
    );
  }
}

class _DompetPainter extends CustomPainter {
  const _DompetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 110);

    // bayangan tanah
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(76, 102), width: 112, height: 9),
      _isi(AppColors.ink.withValues(alpha: 0.08)),
    );

    // koin keluar dari dompet
    _koin(canvas, const Offset(58, 34), 15, AppColors.peach, teks: 'Rp');
    _koin(canvas, const Offset(92, 28), 10.5, AppColors.cream);

    // lipatan belakang dan badan dompet
    _rrect(
      canvas,
      RRect.fromLTRBR(20, 34, 112, 62, const Radius.circular(10)),
      AppColors.tealLight,
    );
    _rrect(
      canvas,
      RRect.fromLTRBR(12, 44, 130, 98, const Radius.circular(15)),
      AppColors.teal,
    );

    // kilau dan jahitan
    canvas.drawLine(
      const Offset(24, 55),
      const Offset(58, 55),
      _garis(2.2, Colors.white.withValues(alpha: 0.65)),
    );
    for (double x = 26; x < 96; x += 9) {
      canvas.drawLine(
        Offset(x, 89),
        Offset(x + 4.5, 89),
        _garis(1.2, Colors.white.withValues(alpha: 0.6)),
      );
    }

    // kancing
    _rrect(
      canvas,
      RRect.fromLTRBR(104, 62, 144, 84, const Radius.circular(11)),
      AppColors.cream,
    );
    canvas.drawCircle(const Offset(119, 73), 3.4, _isi(AppColors.ink));

    // hiasan
    _kilau(canvas, const Offset(26, 18), 7, Colors.white);
    _kilau(canvas, const Offset(138, 30), 5.5, AppColors.peach);
    _titik(canvas, const Offset(120, 12), 2.4, Colors.white);
    _titik(canvas, const Offset(148, 96), 2.6, AppColors.mint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// 2. Buku kas terbuka + awan lucu (keadaan kosong).
// ---------------------------------------------------------------------------

class IlustrasiKosong extends StatelessWidget {
  const IlustrasiKosong({super.key, this.width = 190});

  final double width;

  @override
  Widget build(BuildContext context) {
    return _Masuk(
      child: CustomPaint(
        size: Size(width, width * 120 / 160),
        painter: const _KosongPainter(),
      ),
    );
  }
}

class _KosongPainter extends CustomPainter {
  const _KosongPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 120);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(80, 113), width: 130, height: 8),
      _isi(AppColors.ink.withValues(alpha: 0.08)),
    );

    // awan berwajah
    final awan = Path.combine(
      PathOperation.union,
      Path.combine(
        PathOperation.union,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(26, 38), radius: 9)),
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(38, 31), radius: 12)),
      ),
      Path.combine(
        PathOperation.union,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(52, 38), radius: 9)),
        Path()
          ..addRRect(
            RRect.fromLTRBR(20, 38, 58, 47, const Radius.circular(4.5)),
          ),
      ),
    );
    _bentuk(canvas, awan, Colors.white.withValues(alpha: 0.95));
    canvas.drawCircle(const Offset(34, 38), 1.4, _isi(AppColors.ink));
    canvas.drawCircle(const Offset(44, 38), 1.4, _isi(AppColors.ink));
    canvas.drawPath(
      Path()
        ..moveTo(36, 42)
        ..quadraticBezierTo(39, 45, 42, 42),
      _garis(1.2),
    );

    // sampul buku
    final sampul = Path()
      ..moveTo(80, 108)
      ..quadraticBezierTo(46, 96, 10, 104)
      ..lineTo(10, 64)
      ..quadraticBezierTo(46, 54, 80, 66)
      ..quadraticBezierTo(114, 54, 150, 64)
      ..lineTo(150, 104)
      ..quadraticBezierTo(114, 96, 80, 108)
      ..close();
    _bentuk(canvas, sampul, AppColors.teal);

    // halaman kiri dan kanan
    final kiri = Path()
      ..moveTo(80, 62)
      ..quadraticBezierTo(48, 48, 18, 58)
      ..lineTo(18, 94)
      ..quadraticBezierTo(48, 84, 80, 98)
      ..close();
    final kanan = Path()
      ..moveTo(80, 62)
      ..quadraticBezierTo(112, 48, 142, 58)
      ..lineTo(142, 94)
      ..quadraticBezierTo(112, 84, 80, 98)
      ..close();
    _bentuk(canvas, kiri, AppColors.cream);
    _bentuk(canvas, kanan, const Color(0xFFFFFDF7));

    final garisHalaman = _garis(1.2, AppColors.ink.withValues(alpha: 0.35));
    canvas.drawLine(const Offset(28, 68), const Offset(70, 70), garisHalaman);
    canvas.drawLine(const Offset(28, 76), const Offset(70, 79), garisHalaman);
    canvas.drawLine(const Offset(28, 84), const Offset(54, 86), garisHalaman);
    canvas.drawLine(const Offset(90, 70), const Offset(132, 68), garisHalaman);
    canvas.drawLine(const Offset(90, 79), const Offset(132, 76), garisHalaman);
    canvas.drawLine(const Offset(106, 87), const Offset(132, 84), garisHalaman);

    // koin melayang
    _koin(canvas, const Offset(80, 32), 13, AppColors.peach, teks: 'Rp');
    canvas.drawLine(const Offset(80, 49), const Offset(80, 55), _garis(1.4));

    // hiasan
    _kilau(canvas, const Offset(112, 20), 7, Colors.white);
    _kilau(canvas, const Offset(132, 44), 4.5, AppColors.peach);
    _kilau(canvas, const Offset(52, 14), 5, AppColors.mint);
    _titik(canvas, const Offset(144, 24), 2.4, AppColors.lavender);
    _titik(canvas, const Offset(10, 54), 2.2, AppColors.peach);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// 3. Koin centang + konfeti (bukti transaksi).
// ---------------------------------------------------------------------------

class IlustrasiSukses extends StatelessWidget {
  const IlustrasiSukses({super.key, this.width = 170});

  final double width;

  @override
  Widget build(BuildContext context) {
    return _Masuk(
      child: CustomPaint(
        size: Size(width, width * 120 / 160),
        painter: const _SuksesPainter(),
      ),
    );
  }
}

class _SuksesPainter extends CustomPainter {
  const _SuksesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 120);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(80, 112), width: 90, height: 8),
      _isi(AppColors.ink.withValues(alpha: 0.08)),
    );

    // konfeti
    final konfeti = <(double, double, double, Color)>[
      (22.0, 34.0, 0.6, AppColors.peach),
      (36.0, 14.0, -0.5, AppColors.mint),
      (120.0, 16.0, 0.4, AppColors.lavender),
      (138.0, 40.0, -0.7, AppColors.peach),
      (18.0, 78.0, -0.3, AppColors.lavender),
      (142.0, 84.0, 0.8, AppColors.mint),
      (56.0, 106.0, 0.5, AppColors.peach),
      (108.0, 104.0, -0.4, AppColors.tealLight),
    ];
    for (final (x, y, rot, warna) in konfeti) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      _rrect(
        canvas,
        RRect.fromLTRBR(-5, -2.5, 5, 2.5, const Radius.circular(1.8)),
        warna,
      );
      canvas.restore();
    }

    // koin besar
    const pusat = Offset(80, 62);
    canvas.drawCircle(pusat, 38, _isi(AppColors.teal));
    canvas.drawCircle(pusat, 38, _garis());
    canvas.drawCircle(
      pusat,
      30,
      _garis(1.4, Colors.white.withValues(alpha: 0.5)),
    );
    canvas.drawArc(
      Rect.fromCircle(center: pusat, radius: 34),
      math.pi * 1.05,
      math.pi * 0.45,
      false,
      _garis(2.4, Colors.white.withValues(alpha: 0.6)),
    );

    // centang bergaris tepi
    final centang = Path()
      ..moveTo(64, 63)
      ..lineTo(76, 75)
      ..lineTo(97, 50);
    canvas.drawPath(centang, _garis(9.5));
    canvas.drawPath(centang, _garis(6, Colors.white));

    // hiasan
    _kilau(canvas, const Offset(128, 62), 6, Colors.white);
    _kilau(canvas, const Offset(32, 58), 5, AppColors.peach);
    _kilau(canvas, const Offset(100, 12), 4.5, Colors.white);
    _titik(canvas, const Offset(50, 24), 2.4, Colors.white);
    _titik(canvas, const Offset(132, 100), 2.4, AppColors.peach);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
