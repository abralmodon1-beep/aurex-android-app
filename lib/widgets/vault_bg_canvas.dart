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
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF070C18), Color(0xFF0B1324), Color(0xFF060A13)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final phase = t * 2 * pi;
    final orb1 = Offset(
      size.width * (0.25 + 0.16 * sin(phase)),
      size.height * (0.20 + 0.08 * cos(phase)),
    );
    final orb2 = Offset(
      size.width * (0.75 + 0.16 * cos(phase)),
      size.height * (0.55 + 0.10 * sin(phase)),
    );

    canvas.drawCircle(
      orb1,
      150,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.emeraldMint.withValues(alpha: 0.09), Colors.transparent],
        ).createShader(Rect.fromCircle(center: orb1, radius: 150)),
    );

    canvas.drawCircle(
      orb2,
      170,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.royalGold.withValues(alpha: 0.08), Colors.transparent],
        ).createShader(Rect.fromCircle(center: orb2, radius: 170)),
    );

    final wavePaint = Paint()
      ..color = AppColors.emeraldMint.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int w = 0; w < 3; w++) {
      final path = Path();
      final baseY = size.height * (0.25 + w * 0.25);
      for (double x = 0; x <= size.width; x += 12) {
        final y = baseY + sin((x / size.width * 2 * pi) + phase + w) * 18;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VaultWavePainter old) => old.t != t;
}
