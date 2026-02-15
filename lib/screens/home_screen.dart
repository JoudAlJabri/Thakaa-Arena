import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:thakaa_arena/screens/battle_screen.dart';
import 'package:thakaa_arena/theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              const _Header()
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.3, end: 0, duration: 500.ms),

              const SizedBox(height: 24),

              // ── Hero Card ──
              _HeroCard(onPlay: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const BattleScreen()),
                );
              })
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 100.ms)
                  .slideY(begin: 0.3, end: 0, duration: 500.ms, delay: 100.ms),

              const SizedBox(height: 16),

              // ── Stats Row ──
              Row(
                children: [
                  Expanded(
                    child: const _StatCard(
                      icon: FontAwesomeIcons.fire,
                      iconColor: Color(0xFFF97316),
                      label: 'Win Streak',
                      value: '7',
                    )
                        .animate()
                        .fadeIn(duration: 500.ms, delay: 200.ms)
                        .slideY(
                            begin: 0.3, end: 0, duration: 500.ms, delay: 200.ms),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: const _StatCard(
                      icon: FontAwesomeIcons.trophy,
                      iconColor: Color(0xFFEAB308),
                      label: 'Rank',
                      value: '#12',
                    )
                        .animate()
                        .fadeIn(duration: 500.ms, delay: 300.ms)
                        .slideY(
                            begin: 0.3, end: 0, duration: 500.ms, delay: 300.ms),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Leaderboard ──
              const _LeaderboardCard()
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 400.ms)
                  .slideY(begin: 0.3, end: 0, duration: 500.ms, delay: 400.ms),

              // Extra space so content doesn't hide behind FAB
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),

      // ── Scan FAB ──
      floatingActionButton: Container(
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
        child: FloatingActionButton.large(
          onPressed: () => _showUploadSheet(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.defaultRadius),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(FontAwesomeIcons.wandMagicSparkles,
                  color: Colors.white, size: 26),
              SizedBox(height: 4),
              Text(
                'Scan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      )
          .animate()
          .fadeIn(delay: 600.ms, duration: 500.ms)
          .scale(
              begin: const Offset(0, 0),
              end: const Offset(1, 1),
              delay: 600.ms,
              duration: 500.ms,
              curve: Curves.elasticOut),
    );
  }

  void _showUploadSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _UploadBottomSheet(),
    );
  }
}

// ────────────────────────── Upload Bottom Sheet ───────────────────────────

class _UploadBottomSheet extends StatefulWidget {
  const _UploadBottomSheet();

  @override
  State<_UploadBottomSheet> createState() => _UploadBottomSheetState();
}

class _UploadBottomSheetState extends State<_UploadBottomSheet> {
  bool _loading = false;
  int _loadingStep = 0;

  static const _loadingMessages = [
    'Scanning document...',
    'Extracting key concepts...',
    'AI is generating Boss Battle...',
    'Preparing the Arena...',
  ];

  void _simulateUpload() {
    HapticFeedback.mediumImpact();
    setState(() {
      _loading = true;
      _loadingStep = 0;
    });

    // Step through loading messages
    for (var i = 1; i < _loadingMessages.length; i++) {
      Future.delayed(Duration(milliseconds: 800 * i), () {
        if (mounted && _loading) {
          setState(() => _loadingStep = i);
        }
      });
    }

    // Navigate after ~3s
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      Navigator.of(context).pop(); // close sheet
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const BattleScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const FaIcon(FontAwesomeIcons.wandMagicSparkles,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upload Material',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'AI will generate a Boss Battle',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.grey),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Upload area / Loading
          AnimatedSwitcher(
            duration: 400.ms,
            child: _loading ? _buildLoadingState() : _buildUploadArea(),
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildUploadArea() {
    return Column(
      key: const ValueKey('upload'),
      children: [
        // Drop zone
        GestureDetector(
          onTap: _simulateUpload,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.04),
              borderRadius: AppRadius.defaultRadius,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.filePdf,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tap to upload PDF',
                  style: TextStyle(
                    color: AppColors.onBackground,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lecture notes, slides, or textbook pages',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Simulate button
        GestureDetector(
          onTap: _simulateUpload,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: AppRadius.defaultRadius,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(FontAwesomeIcons.bolt, color: Colors.white, size: 16),
                SizedBox(width: 10),
                Text(
                  'Simulate Upload',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Container(
      key: const ValueKey('loading'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          // Spinning icon
          SizedBox(
            width: 64,
            height: 64,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: FaIcon(FontAwesomeIcons.brain,
                    color: Colors.white, size: 28),
              ),
            )
                .animate(onPlay: (c) => c.repeat())
                .rotate(duration: 2000.ms),
          ),

          const SizedBox(height: 24),

          // Loading message
          AnimatedSwitcher(
            duration: 300.ms,
            child: Text(
              _loadingMessages[_loadingStep],
              key: ValueKey(_loadingStep),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Progress dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) {
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= _loadingStep
                      ? AppColors.primary
                      : AppColors.grey.withValues(alpha: 0.2),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────── Header ─────────────────────────────────

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Avatar with level badge
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  '🥷',
                  style: TextStyle(fontSize: 28),
                ),
              ),
            ),
            Positioned(
              bottom: -4,
              right: -4,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: const Text(
                  'Lv.5',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        // Greeting
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, Fighter 👋',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Ready for today\'s challenge?',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.grey),
              ),
            ],
          ),
        ),
        // Notification bell
        _BounceWrapper(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.defaultRadius,
              boxShadow: softShadow,
            ),
            child: const Center(
              child: FaIcon(
                FontAwesomeIcons.bell,
                size: 18,
                color: AppColors.onBackground,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────── Hero Card ────────────────────────────────

class _HeroCard extends StatelessWidget {
  const _HeroCard({this.onPlay});
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    return _BounceWrapper(
      onTap: onPlay,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          borderRadius: AppRadius.defaultRadius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.secondary],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row with icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.gamepad,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.clock,
                        color: Colors.white,
                        size: 12,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '12h left',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Daily Boss Battle',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Defeat the boss to earn 500 XP',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            // Play Now button
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadius.defaultRadius,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Play Now',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 8),
                  FaIcon(
                    FontAwesomeIcons.arrowRight,
                    color: AppColors.primary,
                    size: 14,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────── Stat Card ────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _BounceWrapper(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.defaultRadius,
          boxShadow: softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: FaIcon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────── Leaderboard ────────────────────────────────

class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard();

  static const _leaders = [
    _LeaderData(name: 'Sara AlMutairi', score: 2850, rank: 1, emoji: '👑'),
    _LeaderData(name: 'Omar Khaled', score: 2340, rank: 2, emoji: '🥈'),
    _LeaderData(name: 'Lina Nasser', score: 2100, rank: 3, emoji: '🥉'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.defaultRadius,
        boxShadow: softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.rankingStar,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                'Top 3 Students',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              _BounceWrapper(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'See All',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Leader list
          ...List.generate(_leaders.length, (i) {
            final leader = _leaders[i];
            final isLast = i == _leaders.length - 1;
            return _LeaderTile(leader: leader, showDivider: !isLast);
          }),
        ],
      ),
    );
  }
}

class _LeaderData {
  const _LeaderData({
    required this.name,
    required this.score,
    required this.rank,
    required this.emoji,
  });
  final String name;
  final int score;
  final int rank;
  final String emoji;
}

class _LeaderTile extends StatelessWidget {
  const _LeaderTile({required this.leader, this.showDivider = true});

  final _LeaderData leader;
  final bool showDivider;

  Color get _rankBgColor {
    return switch (leader.rank) {
      1 => const Color(0xFFFEF3C7),
      2 => const Color(0xFFF3F4F6),
      3 => const Color(0xFFFED7AA),
      _ => const Color(0xFFF3F4F6),
    };
  }

  Color get _rankTextColor {
    return switch (leader.rank) {
      1 => const Color(0xFFD97706),
      2 => const Color(0xFF6B7280),
      3 => const Color(0xFFEA580C),
      _ => const Color(0xFF6B7280),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              // Rank badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _rankBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    leader.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name & score
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leader.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${leader.score} XP',
                      style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Rank number
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _rankBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '#${leader.rank}',
                  style: TextStyle(
                    color: _rankTextColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: AppColors.grey.withValues(alpha: 0.15),
          ),
      ],
    );
  }
}

// ───────────────────────────── Bounce Wrapper ──────────────────────────────

class _BounceWrapper extends StatefulWidget {
  const _BounceWrapper({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_BounceWrapper> createState() => _BounceWrapperState();
}

class _BounceWrapperState extends State<_BounceWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}
