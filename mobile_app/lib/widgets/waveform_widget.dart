import 'dart:math';
import 'package:flutter/material.dart';

/// Animated voice waveform — shown while listening.
class WaveformWidget extends StatefulWidget {
  const WaveformWidget({super.key});
  @override
  State<WaveformWidget> createState() => _WaveformWidgetState();
}

class _WaveformWidgetState extends State<WaveformWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (ctx, _) => CustomPaint(
          painter: _WavePainter(_ctrl.value),
          size: const Size(double.infinity, 40),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double t;
  _WavePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF5A36)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const barCount = 20;
    final barW     = size.width / (barCount * 2);
    final rng      = Random(42);

    for (int i = 0; i < barCount; i++) {
      final seed  = rng.nextDouble();
      final phase = (t + seed) % 1.0;
      final h     = (sin(phase * 2 * pi) * 0.5 + 0.5) * size.height * 0.8 + 4;
      final x     = barW + i * barW * 2;
      final yTop  = (size.height - h) / 2;
      canvas.drawLine(Offset(x, yTop), Offset(x, yTop + h), paint);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t;
}
