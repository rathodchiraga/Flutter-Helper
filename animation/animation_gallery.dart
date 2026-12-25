import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(
  const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: AnimationGallery(),
  ),
);

class AnimationGallery extends StatelessWidget {
  const AnimationGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter animations')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(12),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _tile(
            'Progress ring',
            Looper(
              builder: (t) {
                return CustomPaint(
                  size: const Size(90, 90),
                  painter: RingPainter(t),
                  child: SizedBox.square(
                    dimension: 90,
                    child: Center(child: Text('${(t * 100).round()}%')),
                  ),
                );
              },
            ),
          ),
          _tile(
            'Bouncing dots',
            Looper(
              builder: (t) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    final lift = max(0.0, sin((t - i * 0.15) * 2 * pi));
                    return Transform.translate(
                      offset: Offset(0, -24 * lift),
                      child: const _Dot(),
                    );
                  }),
                );
              },
            ),
          ),
          _tile(
            'Ripple pulse',
            Looper(
              builder: (t) {
                return CustomPaint(
                  size: const Size(110, 110),
                  painter: RipplePainter(t),
                );
              },
            ),
          ),
          _tile(
            'Equalizer bars',
            Looper(
              builder: (t) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(5, (i) {
                    return Container(
                      width: 10,
                      height: 20 + 60 * sin((t + i * 0.2) * pi).abs(),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      color: Colors.teal,
                    );
                  }),
                );
              },
            ),
          ),
          _tile(
            'Shimmer text',
            Looper(
              builder: (t) {
                return ShaderMask(
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment(-3 + 4 * t, 0),
                    end: Alignment(-1 + 4 * t, 0),
                    colors: const [Colors.grey, Colors.white, Colors.grey],
                  ).createShader(rect),
                  child: const Text(
                    'Loading...',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),
          _tile('Flip card (tap)', const FlipCard()),
          _tile('Morph shape (tap)', const MorphBox()),
          _tile(
            'Orbit',
            Looper(
              builder: (t) {
                final a = t * 2 * pi;
                return SizedBox.square(
                  dimension: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.wb_sunny,
                        size: 36,
                        color: Colors.orange,
                      ),
                      Transform.translate(
                        offset: Offset(cos(a) * 40, sin(a) * 40),
                        child: const _Dot(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(String title, Widget child) {
    return Card(
      child: Column(
        children: [
          Expanded(child: Center(child: child)),
          Padding(padding: const EdgeInsets.all(8), child: Text(title)),
        ],
      ),
    );
  }
}

/// Repeats 0 → 1 forever and rebuilds with the current value.
class Looper extends StatefulWidget {
  final Widget Function(double t) builder;

  const Looper({super.key, required this.builder});

  @override
  State<Looper> createState() => _LooperState();
}

class _LooperState extends State<Looper> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => widget.builder(_c.value),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.blueAccent,
        shape: BoxShape.circle,
      ),
    );
  }
}

class RingPainter extends CustomPainter {
  final double progress;

  RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = Colors.black12;

    canvas.drawOval(rect, paint);
    paint.color = Colors.deepPurple;
    canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(RingPainter old) => old.progress != progress;
}

class RipplePainter extends CustomPainter {
  final double t;

  RipplePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      canvas.drawCircle(
        center,
        p * size.width / 2,
        Paint()..color = Colors.pink.withAlpha(((1 - p) * 150).round()),
      );
    }
  }

  @override
  bool shouldRepaint(RipplePainter old) => old.t != t;
}

class FlipCard extends StatefulWidget {
  const FlipCard({super.key});

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> {
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _flipped = !_flipped),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _flipped ? pi : 0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        builder: (_, angle, __) {
          final back = angle > pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: Container(
              width: 80,
              height: 100,
              alignment: Alignment.center,
              color: back ? Colors.indigo : Colors.amber,
              // Counter-rotate so the back text is not mirrored.
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(back ? pi : 0),
                child: Text(
                  back ? 'Back' : 'Front',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class MorphBox extends StatefulWidget {
  const MorphBox({super.key});

  @override
  State<MorphBox> createState() => _MorphBoxState();
}

class _MorphBoxState extends State<MorphBox> {
  bool _round = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _round = !_round),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        width: _round ? 100 : 70,
        height: _round ? 100 : 70,
        decoration: BoxDecoration(
          color: _round ? Colors.green : Colors.redAccent,
          borderRadius: BorderRadius.circular(_round ? 50 : 8),
        ),
      ),
    );
  }
}
