import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class VaultBgCanvas extends StatefulWidget {
  final Widget child;
  const VaultBgCanvas({super.key, required this.child});

  @override
  State<VaultBgCanvas> createState() => _VaultBgCanvasState();
}

class _VaultBgCanvasState extends State<VaultBgCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _fastCycle = true;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _fastCycle = !_fastCycle;
          _ctrl.duration = Duration(seconds: _fastCycle ? 2 : 3);
          _ctrl.forward(from: 0.0);
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => CustomPaint(painter: _VaultWavePainter(_ctrl.value)),
          ),
        ),
        widget.child,
      ],
    );
  }
}
class _VaultWavePainter extends CustomPainter {
  final double t;
  _VaultWavePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF050A16), Color(0xFF0B172E), Color(0xFF060C1A)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final phase = t * 2 * pi;

    // 1. Bright moving Gold & Emerald Aurora Orbs
    final orb1 = Offset(size.width * (0.25 + 0.28 * sin(phase)), size.height * (0.18 + 0.12 * cos(phase)));
    final orb2 = Offset(size.width * (0.75 + 0.25 * cos(phase)), size.height * (0.52 + 0.14 * sin(phase)));
    canvas.drawCircle(
      orb1,
      190,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.emeraldMint.withValues(alpha: 0.24), Colors.transparent],
        ).createShader(Rect.fromCircle(center: orb1, radius: 190)),
    );
    canvas.drawCircle(
      orb2,
      210,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.royalGold.withValues(alpha: 0.20), Colors.transparent],
        ).createShader(Rect.fromCircle(center: orb2, radius: 210)),
    );

    // 2. Moving Cyber-Institutional Grid Lines
    final gridPaint = Paint()
      ..color = AppColors.emeraldMint.withValues(alpha: 0.08)
      ..strokeWidth = 0.8;
    const step = 38.0;
    final shiftY = (t * step) % step;
    for (double y = shiftY; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // 3. Vibrant Flowing Gold & Emerald Waves
    for (int w = 0; w < 4; w++) {
      final isGold = w.isEven;
      final wavePaint = Paint()
        ..color = (isGold ? AppColors.royalGold : AppColors.emeraldMint).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;
      final path = Path();
      final baseY = size.height * (0.18 + w * 0.21);
      for (double x = 0; x <= size.width; x += 10) {
        final y = baseY + sin((x / size.width * 2.5 * pi) + phase + w * 1.2) * 26;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, wavePaint);
    }

    // 4. Rising Floating Gold & Emerald Sparks
    final sparkPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 18; i++) {
      final px = ((i * 53 + sin(phase + i) * 24) % size.width).abs();
      final py = size.height - (((t * size.height) + i * 71) % size.height);
      sparkPaint.color = (i % 2 == 0 ? AppColors.royalGold : AppColors.emeraldMint).withValues(alpha: 0.45);
      canvas.drawCircle(Offset(px, py), (i % 3) + 1.5, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VaultWavePainter old) => old.t != t;
}
