import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:thakaa_arena/theme.dart';

class VictoryScreen extends StatefulWidget {
  const VictoryScreen({super.key, required this.xpEarned});
  final int xpEarned;

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen>
    with TickerProviderStateMixin {
  // XP counter animation
  late final AnimationController _xpCountController;
  late final Animation<int> _xpCount;

  // Level bar animation
  late final AnimationController _levelBarController;
  late final Animation<double> _levelProgress;

  // Previous XP / Level (mock data)
  static const int _previousXP = 350;
  static const int _xpPerLevel = 500;
  static const int _currentLevel = 5;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();

    // XP counting animation: 0 → earned
    _xpCountController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _xpCount = IntTween(begin: 0, end: widget.xpEarned).animate(
      CurvedAnimation(parent: _xpCountController, curve: Curves.easeOutCubic),
    );

    // Level progress bar: old progress → new progress
    final oldProgress = _previousXP / _xpPerLevel;
    final newProgress =
        ((_previousXP + widget.xpEarned) % _xpPerLevel) / _xpPerLevel;
    _levelBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _levelProgress = Tween<double>(
      begin: oldProgress,
      end: newProgress > oldProgress ? newProgress : 1.0,
    ).animate(
      CurvedAnimation(
          parent: _levelBarController, curve: Curves.easeInOutCubic),
    );

    // Start animations with staggered delays
    Future.delayed(800.ms, () {
      if (mounted) _xpCountController.forward();
    });
    Future.delayed(1400.ms, () {
      if (mounted) {
        _levelBarController.forward();
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    _xpCountController.dispose();
    _levelBarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final levelsGained =
        (_previousXP + widget.xpEarned) ~/ _xpPerLevel;
    final newLevel = _currentLevel + (levelsGained > 0 ? levelsGained : 0);
    final didLevelUp = (_previousXP + widget.xpEarned) >= _xpPerLevel;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Dark background ──
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1E1042), Color(0xFF0F0A26)],
              ),
            ),
          ),

          // ── Confetti particles ──
          const _ConfettiOverlay(),

          // ── Radial glow behind trophy ──
          Positioned(
            top: MediaQuery.of(context).size.height * 0.12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.25),
                      AppColors.secondary.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .scale(
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1, 1),
                    duration: 1200.ms,
                    curve: Curves.easeOut),
          ),

          // ── Main content ──
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),

                // ── Trophy ──
                const Text('🏆', style: TextStyle(fontSize: 80))
                    .animate()
                    .scale(
                        begin: const Offset(0, 0),
                        end: const Offset(1, 1),
                        duration: 800.ms,
                        curve: Curves.elasticOut)
                    .then(delay: 200.ms)
                    .shimmer(
                        duration: 1500.ms,
                        color: const Color(0xFFFFD700).withValues(alpha: 0.4)),

                const SizedBox(height: 16),

                // ── VICTORY text ──
                const Text(
                  'VICTORY!',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 500.ms)
                    .slideY(
                        begin: 0.3,
                        end: 0,
                        delay: 300.ms,
                        duration: 500.ms,
                        curve: Curves.easeOutBack)
                    .then(delay: 400.ms)
                    .shimmer(
                        duration: 1800.ms,
                        color: Colors.white.withValues(alpha: 0.3)),

                const SizedBox(height: 6),

                Text(
                  'Bug Boss Defeated!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 400.ms),

                const SizedBox(height: 40),

                // ── Stats Card ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: AppRadius.defaultRadius,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        // XP Earned
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4ADE80)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const FaIcon(FontAwesomeIcons.bolt,
                                  color: Color(0xFF4ADE80), size: 20),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'XP Earned',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                AnimatedBuilder(
                                  listenable: _xpCount,
                                  builder: (_, __) => Text(
                                    '+${_xpCount.value}',
                                    style: const TextStyle(
                                      color: Color(0xFF4ADE80),
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Divider
                        Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),

                        const SizedBox(height: 24),

                        // Level progress
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const FaIcon(FontAwesomeIcons.arrowUp,
                                  color: Colors.white, size: 16),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Level $_currentLevel',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (didLevelUp)
                                        Text(
                                          'Level $newLevel!',
                                          style: const TextStyle(
                                            color: Color(0xFFFFD700),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Animated level bar
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      height: 14,
                                      child: Stack(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.1),
                                            ),
                                          ),
                                          AnimatedBuilder(
                                            listenable: _levelProgress,
                                            builder: (_, __) =>
                                                FractionallySizedBox(
                                              alignment: Alignment.centerLeft,
                                              widthFactor: _levelProgress.value
                                                  .clamp(0.0, 1.0),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      const LinearGradient(
                                                    colors: [
                                                      AppColors.primary,
                                                      AppColors.secondary,
                                                    ],
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppColors.primary
                                                          .withValues(
                                                              alpha: 0.5),
                                                      blurRadius: 8,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${_previousXP + widget.xpEarned} / ${_xpPerLevel * (didLevelUp ? ((_previousXP + widget.xpEarned) ~/ _xpPerLevel + 1) : 1)} XP',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.4),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 500.ms)
                    .slideY(
                        begin: 0.2,
                        end: 0,
                        delay: 700.ms,
                        duration: 500.ms),

                const SizedBox(height: 20),

                // ── Level Up badge ──
                if (didLevelUp)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FaIcon(FontAwesomeIcons.star,
                            color: Color(0xFFFFD700), size: 18),
                        const SizedBox(width: 10),
                        Text(
                          'LEVEL UP!  Lv.$newLevel',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 2000.ms, duration: 500.ms)
                      .scale(
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1, 1),
                          delay: 2000.ms,
                          duration: 600.ms,
                          curve: Curves.elasticOut)
                      .shimmer(
                          delay: 2800.ms,
                          duration: 1500.ms,
                          color: Colors.white.withValues(alpha: 0.25)),

                const Spacer(),

                // ── Battle stats row ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    children: [
                      _buildMiniStat(
                        icon: FontAwesomeIcons.crosshairs,
                        label: 'Accuracy',
                        value: '${((widget.xpEarned / 300) * 100).round()}%',
                        color: const Color(0xFF60A5FA),
                      ),
                      const SizedBox(width: 12),
                      _buildMiniStat(
                        icon: FontAwesomeIcons.fire,
                        label: 'Streak',
                        value: '8',
                        color: const Color(0xFFF97316),
                      ),
                      const SizedBox(width: 12),
                      _buildMiniStat(
                        icon: FontAwesomeIcons.rankingStar,
                        label: 'Rank',
                        value: '#11',
                        color: const Color(0xFFA78BFA),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1200.ms, duration: 500.ms)
                    .slideY(
                        begin: 0.2,
                        end: 0,
                        delay: 1200.ms,
                        duration: 500.ms),

                const SizedBox(height: 20),

                // ── Return button ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        borderRadius: AppRadius.defaultRadius,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FaIcon(FontAwesomeIcons.house,
                              color: Colors.white, size: 16),
                          SizedBox(width: 10),
                          Text(
                            'Return to Arena',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1500.ms, duration: 500.ms)
                    .slideY(
                        begin: 0.3,
                        end: 0,
                        delay: 1500.ms,
                        duration: 500.ms),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            FaIcon(icon, color: color, size: 16),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────── Animated builder helper ────────────────

class AnimatedBuilder extends AnimatedWidget {
  const AnimatedBuilder({
    super.key,
    required super.listenable,
    required this.builder,
  });

  Animation get animation => listenable as Animation;
  final Widget Function(BuildContext context, Widget? child) builder;

  @override
  Widget build(BuildContext context) => builder(context, null);
}

// ─────────────────────── Confetti Overlay ──────────────────────────

class _ConfettiOverlay extends StatefulWidget {
  const _ConfettiOverlay();

  @override
  State<_ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<_ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(60, (_) => _ConfettiParticle(_random));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      listenable: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
          ),
        );
      },
    );
  }
}

class _ConfettiParticle {
  _ConfettiParticle(Random r)
      : x = r.nextDouble(),
        speed = 0.3 + r.nextDouble() * 0.7,
        size = 4 + r.nextDouble() * 8,
        drift = (r.nextDouble() - 0.5) * 0.3,
        rotation = r.nextDouble() * pi * 2,
        rotationSpeed = (r.nextDouble() - 0.5) * 4,
        color = _colors[r.nextInt(_colors.length)],
        delay = r.nextDouble() * 0.3;

  final double x;
  final double speed;
  final double size;
  final double drift;
  final double rotation;
  final double rotationSpeed;
  final Color color;
  final double delay;

  static const _colors = [
    Color(0xFF8B5CF6), // purple
    Color(0xFFEC4899), // pink
    Color(0xFF4ADE80), // green
    Color(0xFFFFD700), // gold
    Color(0xFF60A5FA), // blue
    Color(0xFFF97316), // orange
    Colors.white,
  ];
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.particles, required this.progress});
  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = ((progress - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final opacity = t < 0.8 ? 1.0 : (1 - (t - 0.8) / 0.2);
      final paint = Paint()..color = p.color.withValues(alpha: opacity * 0.8);

      final px = (p.x + p.drift * t) * size.width;
      final py = -20 + t * (size.height + 40) * p.speed;
      final angle = p.rotation + p.rotationSpeed * t * pi;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.progress != progress;
}
