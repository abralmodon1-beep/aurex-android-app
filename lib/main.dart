import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_colors.dart';
import 'core/app_config.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  runApp(const AurexApp());
}

class AurexApp extends StatelessWidget {
  const AurexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bgNavy,
        cardColor: AppColors.cardDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.emeraldMint,
          secondary: AppColors.royalGold,
          surface: AppColors.cardDark,
        ),
      ),
      home: const SovereignSplashScreen(),
    );
  }
}

class SovereignSplashScreen extends StatefulWidget {
  const SovereignSplashScreen({super.key});
  @override
  State<SovereignSplashScreen> createState() => _SovereignSplashScreenState();
}

class _SovereignSplashScreenState extends State<SovereignSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();

    Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const MainShell(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
              child: child,
            ),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          final t = _ctrl.value;
          final spin = (t * 2.2).clamp(0.0, 1.0) * 2 * pi;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _CinematicVaultPainter(t)),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0015)
                        ..rotateY(spin),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1F325C), Color(0xFF0A0F1C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(color: AppColors.royalGold, width: 2.2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.royalGold.withValues(alpha: 0.45),
                              blurRadius: 28,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.account_balance,
                          color: AppColors.royalGold,
                          size: 44,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: const [Colors.white, AppColors.royalGold, Colors.white],
                        stops: [
                          (t - 0.25).clamp(0.0, 1.0),
                          t.clamp(0.0, 1.0),
                          (t + 0.25).clamp(0.0, 1.0),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'AUREX INSTITUTIONAL',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.emeraldMint,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'SOVEREIGN VAULT PROTOCOL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                            color: AppColors.emeraldMint,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 34),
                    SizedBox(
                      width: 210,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: t,
                          minHeight: 5,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation(AppColors.royalGold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
class _CinematicVaultPainter extends CustomPainter {
  final double t;
  _CinematicVaultPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 - 38);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF152547), Color(0xFF060A14)],
          radius: 0.95,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final gearPaint = Paint()
      ..color = AppColors.royalGold.withValues(alpha: 0.35)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 24; i++) {
      final a = (t * 2 * pi) + (i * pi / 12);
      final p1 = Offset(c.dx + cos(a) * 82, c.dy + sin(a) * 82);
      final p2 = Offset(c.dx + cos(a) * 94, c.dy + sin(a) * 94);
      canvas.drawLine(p1, p2, gearPaint);
    }

    final arcPaint = Paint()
      ..color = AppColors.emeraldMint.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawArc(Rect.fromCircle(center: c, radius: 108), -t * 4 * pi, pi * 0.8, false, arcPaint);
    canvas.drawArc(Rect.fromCircle(center: c, radius: 108), -t * 4 * pi + pi, pi * 0.8, false, arcPaint);

    final waveP = (t * 2.0) % 1.0;
    canvas.drawCircle(
      c,
      65 + waveP * 180,
      Paint()
        ..color = AppColors.emeraldMint.withValues(alpha: (1.0 - waveP) * 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final scanY = (size.height * 0.15) + (sin(t * 3 * pi) * 0.5 + 0.5) * (size.height * 0.7);
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.emeraldMint.withValues(alpha: 0.45),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, scanY - 1, size.width, 2))
        ..strokeWidth = 2.0,
    );

    for (int i = 0; i < 22; i++) {
      final angle = i * 1.7;
      final dist = ((t * 260 + i * 35) % 260);
      final pos = Offset(c.dx + cos(angle) * dist, c.dy + sin(angle) * dist);
      canvas.drawCircle(
        pos,
        (dist / 110).clamp(1.0, 3.0),
        Paint()
          ..color = (i.isEven ? AppColors.royalGold : AppColors.emeraldMint)
              .withValues(alpha: (dist / 260).clamp(0.1, 0.75)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CinematicVaultPainter old) => old.t != t;
}
