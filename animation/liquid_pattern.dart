import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen()),
);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _progress = 0.3;
  final List<Timer> _timers = [];

  @override
  void initState() {
    super.initState();
    // Demo progress. Replace with your real loading progress.
    _timers.add(Timer(const Duration(seconds: 4), () => _set(0.8)));
    _timers.add(Timer(const Duration(seconds: 7), () => _set(1)));
  }

  void _set(double value) => setState(() => _progress = value);

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidLoading(
        loadDuration: const Duration(seconds: 2),
        loadUntil: _progress,
      ),
    );
  }
}

class LiquidLoading extends StatefulWidget {
  final Duration loadDuration;
  final Duration waveDuration;
  final double loadUntil;

  const LiquidLoading({
    super.key,
    this.loadDuration = const Duration(seconds: 6),
    this.waveDuration = const Duration(seconds: 2),
    this.loadUntil = 1.0,
  }) : assert(loadUntil >= 0 && loadUntil <= 1);

  @override
  State<LiquidLoading> createState() => _LiquidLoadingState();
}

class _LiquidLoadingState extends State<LiquidLoading>
    with TickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: widget.waveDuration,
  );
  late final AnimationController _level = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _animateToTarget();
  }

  @override
  void didUpdateWidget(covariant LiquidLoading oldWidget) {
    super.didUpdateWidget(oldWidget);
    final speedChanged = oldWidget.waveDuration != widget.waveDuration;
    if (speedChanged) {
      _wave.duration = widget.waveDuration;
      if (_wave.isAnimating) _wave.repeat();
    }
    if (oldWidget.loadUntil != widget.loadUntil) _animateToTarget();
  }

  void _animateToTarget() {
    if (!_wave.isAnimating) _wave.repeat();
    _level
        .animateTo(
          widget.loadUntil,
          duration: widget.loadDuration,
          curve: Curves.easeInOutCubic,
        )
        .then((_) {
          // Runs only if the animation finished without being interrupted.
          if (mounted && widget.loadUntil == 1) _wave.stop();
        });
  }

  @override
  void dispose() {
    _wave.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_level, _wave]),
        builder: (context, _) {
          final level = _level.value;
          return CustomPaint(
            painter: _WavePainter(phase: _wave.value, level: level),
            child: Center(
              child: Text(
                '${(level * 100).round()}%',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  // Turns white once the liquid covers the text.
                  color: level > 0.5 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double phase;
  final double level;

  _WavePainter({required this.phase, required this.level});

  @override
  void paint(Canvas canvas, Size size) {
    // Back wave (light), then front wave (gradient).
    _drawWave(
      canvas,
      size,
      shift: 0.5,
      paint: Paint()..color = Colors.cyan.withAlpha(90),
    );
    _drawWave(
      canvas,
      size,
      shift: 0,
      paint: Paint()
        ..shader = const LinearGradient(
          colors: [Colors.blueAccent, Colors.cyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Offset.zero & size),
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required double shift,
    required Paint paint,
  }) {
    // The wave flattens smoothly near 0% and 100%, so there is no sudden jump.
    final amplitude = 14 * min(1.0, min(level, 1 - level) * 8);
    final surface = size.height * (1 - level);
    final path = Path()..moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      final angle = 2 * pi * (x / size.width + phase + shift);
      path.lineTo(x, surface + sin(angle) * amplitude);
    }

    path
      ..lineTo(size.width, surface)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.phase != phase || old.level != level;
}
