import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'profil_style.dart';

class ProfilHeader extends StatelessWidget {
  const ProfilHeader({
    super.key,
    required this.nama,
    required this.email,
    required this.avatar,
  });

  final String nama;
  final String email;
  final Widget avatar;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: _HiasanBunga())),
        ),
        SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const SizedBox(height: 8),
              avatar,
              const SizedBox(height: 18),
              Text(
                nama.isEmpty ? '-' : nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ProfilStyle.maroon,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const _Peran(),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.mail_outline_rounded,
                      size: 15,
                      color: ProfilStyle.muted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ProfilStyle.muted,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 4),
            ],
          ),
        ),
      ],
    );
  }
}

class _Peran extends StatelessWidget {
  const _Peran();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ProfilStyle.cincin),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_florist_rounded, size: 14, color: ProfilStyle.rose),
          SizedBox(width: 6),
          Text(
            'Karyawan',
            style: TextStyle(
              color: ProfilStyle.maroon,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HiasanBunga extends CustomPainter {
  const _HiasanBunga();

  @override
  void paint(Canvas canvas, Size size) {
    _bunga(canvas, Offset(size.width * 0.08, 50), 34, 0.13);
    _bunga(canvas, Offset(size.width * 0.93, 96), 44, 0.11);
    _bunga(canvas, Offset(size.width * 0.80, 20), 16, 0.16);
    _bunga(canvas, Offset(size.width * 0.05, 175), 20, 0.10);
  }

  void _bunga(Canvas canvas, Offset pusat, double panjang, double alpha) {
    final cat = Paint()..color = ProfilStyle.rose.withValues(alpha: alpha);
    final kelopak = Path()
      ..cubicTo(
        panjang * 0.25,
        -panjang * 0.42,
        panjang * 0.85,
        -panjang * 0.42,
        panjang,
        0,
      )
      ..cubicTo(
        panjang * 0.85,
        panjang * 0.42,
        panjang * 0.25,
        panjang * 0.42,
        0,
        0,
      )
      ..close();

    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.translate(pusat.dx, pusat.dy);
      canvas.rotate(i * 2 * math.pi / 5 + 0.3);
      canvas.drawPath(kelopak, cat);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
