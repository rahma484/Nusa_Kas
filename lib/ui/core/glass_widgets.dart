import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Latar gradien lembut dengan gumpalan warna agar efek kaca terlihat.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE6F4F6), Color(0xFFF2F5FC), Color(0xFFF6EFF8)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _Blob(
            alignment: Alignment(1.15, -0.95),
            diameter: 340,
            color: AppColors.teal,
            opacity: 0.45,
          ),
          const _Blob(
            alignment: Alignment(-1.2, -0.25),
            diameter: 280,
            color: AppColors.lavender,
            opacity: 0.9,
          ),
          const _Blob(
            alignment: Alignment(1.2, 0.45),
            diameter: 300,
            color: AppColors.mint,
            opacity: 0.9,
          ),
          const _Blob(
            alignment: Alignment(-0.7, 1.15),
            diameter: 320,
            color: AppColors.peach,
            opacity: 0.7,
          ),
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.alignment,
    required this.diameter,
    required this.color,
    required this.opacity,
  });

  final Alignment alignment;
  final double diameter;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu kaca: blur latar, gradien tembus pandang, tepi bercahaya, dan kilau di atas.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 28,
    this.blur = 22,
    this.colors,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;
  final List<Color>? colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final warna = colors ??
        [
          Colors.white.withValues(alpha: 0.72),
          Colors.white.withValues(alpha: 0.34),
        ];

    Widget isi = Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: radius * 1.8,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.5),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(padding: padding, child: child),
      ],
    );

    if (onTap != null) {
      isi = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: isi,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDeep.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: warna,
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 1.2,
              ),
            ),
            child: isi,
          ),
        ),
      ),
    );
  }
}

/// Tombol utama berbentuk pil dengan gradien teal.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(30);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: AppColors.tealDeep.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF58A7B6), AppColors.tealDeep],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.7),
              width: 1.2,
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol ikon bulat berbahan kaca (misalnya tombol kembali).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 23,
      blur: 14,
      padding: EdgeInsets.zero,
      onTap: onPressed,
      child: SizedBox(
        width: 46,
        height: 46,
        child: Icon(icon, color: AppColors.ink),
      ),
    );
  }
}

/// Dekorasi kolom input bergaya kaca.
InputDecoration dekorasiKaca({
  required String label,
  String? hint,
  IconData? ikon,
  String? prefixText,
}) {
  OutlineInputBorder batas(Color warna, [double lebar = 1.2]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: warna, width: lebar),
    );
  }

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixText: prefixText,
    prefixIcon: ikon == null ? null : Icon(ikon, color: AppColors.tealDeep),
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.6),
    labelStyle: const TextStyle(color: AppColors.inkSoft),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    border: batas(Colors.white.withValues(alpha: 0.9)),
    enabledBorder: batas(Colors.white.withValues(alpha: 0.9)),
    focusedBorder: batas(AppColors.teal, 1.8),
    errorBorder: batas(AppColors.pengeluaran, 1.4),
    focusedErrorBorder: batas(AppColors.pengeluaran, 1.8),
  );
}
