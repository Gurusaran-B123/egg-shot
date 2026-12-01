import 'package:flutter/material.dart';

import '../models/shot_levels.dart';
import '../widgets/ui_bits.dart';

/// Loader shown when the app opens: app name, bar and a few seconds of loading
/// while the pictures are prepared.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.next});
  final WidgetBuilder next;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );
  bool _preloaded = false;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((st) {
      if (st == AnimationStatus.completed) _go();
    });
    _c.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preloaded) return;
    _preloaded = true;
    _preload();
  }

  Future<void> _preload() async {
    final names = <String>[
      'icon', 'nest', 'bg_meadow', 'bg_farm',
      for (final c in kPalette) 'egg_$c',
      'egg_bomb', 'egg_snake', 'animal_chick',
    ];
    for (final n in names) {
      final file = n.startsWith('bg_') ? '$n.jpg' : '$n.png';
      try {
        await precacheImage(AssetImage('assets/images/$file'), context);
      } catch (_) {}
    }
  }

  void _go() {
    if (_gone || !mounted) return;
    _gone = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, a, b) => widget.next(context),
        transitionsBuilder: (context, a, b, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E7D32),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/bg_meadow.jpg',
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: const Color(0xFF66BB6A)),
          ),
          Container(color: const Color(0x66000000)),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                ScaleTransition(
                  scale: CurvedAnimation(parent: _c, curve: const Interval(0, 0.35, curve: Curves.elasticOut)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.asset(
                      'assets/images/icon.png',
                      width: 130,
                      height: 130,
                      errorBuilder: (c, e, s) => const Icon(Icons.egg_rounded, size: 110, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('EGG SHOT', style: fancyText(54, color: const Color(0xFFFFEB3B), letter: 2)),
                const SizedBox(height: 4),
                Text('Match eggs · hatch babies!', style: fancyText(18)),
                const Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      final dots = '.' * (1 + (_c.value * 12).floor() % 3);
                      return Column(
                        children: [
                          Container(
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0x66000000),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _c.value.clamp(0.02, 1.0).toDouble(),
                              child: Container(color: const Color(0xFFFFB300)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Loading$dots', style: fancyText(16)),
                        ],
                      );
                    },
                  ),
                ),
                const Spacer(),
                Text('A Deplofree creation', style: fancyText(14, color: Colors.white70)),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
