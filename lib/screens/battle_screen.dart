import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:thakaa_arena/screens/victory_screen.dart';
import 'package:thakaa_arena/theme.dart';

// ─────────────────────────── Question Model ───────────────────────────

class _Question {
  const _Question({
    required this.question,
    required this.answers,
    required this.correctIndex,
  });
  final String question;
  final List<String> answers;
  final int correctIndex;
}

const _questions = [
  _Question(
    question: 'What does the "S" in SOLID stand for?',
    answers: [
      'Single Responsibility',
      'Service Oriented',
      'Structured Programming',
      'System Design',
    ],
    correctIndex: 0,
  ),
  _Question(
    question: 'Which process model delivers software in incremental releases?',
    answers: [
      'Waterfall',
      'Big Bang',
      'Agile / Scrum',
      'V-Model',
    ],
    correctIndex: 2,
  ),
  _Question(
    question: 'What is the purpose of a UML Class Diagram?',
    answers: [
      'Track project budget',
      'Model system structure & relationships',
      'Write test cases',
      'Deploy to production',
    ],
    correctIndex: 1,
  ),
];

// ─────────────────────────── Battle Screen ────────────────────────────

class BattleScreen extends StatefulWidget {
  const BattleScreen({super.key});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with TickerProviderStateMixin {
  int _currentQ = 0;
  double _playerHP = 1.0; // 0..1
  double _monsterHP = 1.0;
  int _xpGained = 0;
  bool _answered = false;
  int? _selectedAnswer;
  bool _showDefeat = false;

  // Animation keys — rebuilt to re-trigger
  Key _monsterKey = UniqueKey();
  Key _playerKey = UniqueKey();
  Key _xpKey = UniqueKey();
  bool _showXpFloat = false;
  bool _monsterHit = false;
  bool _playerHit = false;
  bool _screenShake = false;

  void _answer(int index) {
    if (_answered) return;
    HapticFeedback.mediumImpact();

    final correct = _questions[_currentQ].correctIndex == index;

    setState(() {
      _answered = true;
      _selectedAnswer = index;

      if (correct) {
        _monsterHP = (_monsterHP - 0.34).clamp(0.0, 1.0);
        _xpGained += 100;
        _monsterHit = true;
        _showXpFloat = true;
        _monsterKey = UniqueKey();
        _xpKey = UniqueKey();
      } else {
        _playerHP = (_playerHP - 0.35).clamp(0.0, 1.0);
        _playerHit = true;
        _playerKey = UniqueKey();
      }
      _screenShake = true;
    });

    // Reset shake
    Future.delayed(400.ms, () {
      if (!mounted) return;
      setState(() {
        _screenShake = false;
        _monsterHit = false;
        _playerHit = false;
      });
    });

    // Advance or end
    Future.delayed(1200.ms, () {
      if (!mounted) return;
      if (_monsterHP <= 0.01) {
        _navigateToVictory();
        return;
      } else if (_playerHP <= 0.01) {
        setState(() => _showDefeat = true);
      } else if (_currentQ < _questions.length - 1) {
        setState(() {
          _currentQ++;
          _answered = false;
          _selectedAnswer = null;
          _showXpFloat = false;
        });
      } else {
        // All questions answered, monster still alive -> victory anyway for demo
        _navigateToVictory();
      }
    });
  }

  void _navigateToVictory() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => VictoryScreen(xpEarned: _xpGained),
      ),
    );
  }

  void _restart() {
    setState(() {
      _currentQ = 0;
      _playerHP = 1.0;
      _monsterHP = 1.0;
      _xpGained = 0;
      _answered = false;
      _selectedAnswer = null;
      _showDefeat = false;
      _showXpFloat = false;
      _monsterHit = false;
      _playerHit = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQ];

    return Scaffold(
      body: Stack(
        children: [
          // ── Background gradient ──
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1E1042), Color(0xFF0F0A26)],
              ),
            ),
          ),

          // ── Main content ──
          SafeArea(
            child: AnimatedContainer(
              duration: 80.ms,
              transform: _screenShake
                  ? (Matrix4.identity()
                    ..translateByDouble(
                        (Random().nextDouble() - 0.5) * 12,
                        (Random().nextDouble() - 0.5) * 12,
                        0,
                        1))
                  : Matrix4.identity(),
              child: Column(
                children: [
                  // ── Top bar ──
                  _buildTopBar(context),

                  const SizedBox(height: 12),

                  // ── VS Arena ──
                  _buildVSArena()
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.2, end: 0, duration: 500.ms),

                  const SizedBox(height: 20),

                  // ── Question card ──
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildQuestionCard(question)
                              .animate()
                              .fadeIn(duration: 500.ms, delay: 200.ms)
                              .slideY(
                                  begin: 0.2,
                                  end: 0,
                                  duration: 500.ms,
                                  delay: 200.ms),
                          const SizedBox(height: 20),
                          // ── Answer buttons ──
                          ...List.generate(question.answers.length, (i) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildAnswerButton(i, question),
                            )
                                .animate()
                                .fadeIn(
                                    duration: 400.ms,
                                    delay: (300 + i * 80).ms)
                                .slideX(
                                    begin: i.isEven ? -0.15 : 0.15,
                                    end: 0,
                                    duration: 400.ms,
                                    delay: (300 + i * 80).ms);
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Floating XP ──
          if (_showXpFloat)
            Positioned(
              top: 200,
              left: 0,
              right: 0,
              child: Center(
                key: _xpKey,
                child: const Text(
                  '+100 XP',
                  style: TextStyle(
                    color: Color(0xFF4ADE80),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .slideY(begin: 0, end: -0.8, duration: 800.ms)
                    .then()
                    .fadeOut(duration: 300.ms),
              ),
            ),

          // ── Defeat overlay ──
          if (_showDefeat)
            _DefeatOverlay(onRetry: _restart),
        ],
      ),
    );
  }

  // ────────────────── Top bar ──────────────────

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: FaIcon(FontAwesomeIcons.arrowLeft,
                    color: Colors.white, size: 16),
              ),
            ),
          ),
          const Spacer(),
          // Question counter
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Q${_currentQ + 1} / ${_questions.length}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const Spacer(),
          // XP badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF4ADE80).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FaIcon(FontAwesomeIcons.bolt,
                    color: Color(0xFF4ADE80), size: 12),
                const SizedBox(width: 6),
                Text(
                  '$_xpGained XP',
                  style: const TextStyle(
                    color: Color(0xFF4ADE80),
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────── VS Arena ──────────────────

  Widget _buildVSArena() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Player side
          Expanded(child: _buildFighter(
            key: _playerKey,
            emoji: '🥷',
            name: 'You',
            hp: _playerHP,
            hpColor: const Color(0xFF4ADE80),
            isHit: _playerHit,
            alignment: CrossAxisAlignment.start,
          )),
          // VS badge
          Container(
            width: 48,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 16,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                '⚔️',
                style: TextStyle(fontSize: 22),
              ),
            ),
          ),
          // Monster side
          Expanded(child: _buildFighter(
            key: _monsterKey,
            emoji: '👾',
            name: 'Bug Boss',
            hp: _monsterHP,
            hpColor: const Color(0xFFEF4444),
            isHit: _monsterHit,
            alignment: CrossAxisAlignment.end,
          )),
        ],
      ),
    );
  }

  Widget _buildFighter({
    required Key key,
    required String emoji,
    required String name,
    required double hp,
    required Color hpColor,
    required bool isHit,
    required CrossAxisAlignment alignment,
  }) {
    Widget avatar = Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isHit
              ? const Color(0xFFEF4444)
              : Colors.white.withValues(alpha: 0.15),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 36)),
      ),
    );

    if (isHit) {
      avatar = avatar
          .animate(key: key)
          .shakeX(hz: 6, amount: 6, duration: 400.ms)
          .tint(color: Colors.red.withValues(alpha: 0.3), duration: 200.ms)
          .then()
          .tint(color: Colors.transparent, duration: 200.ms);
    }

    return Column(
      crossAxisAlignment: alignment,
      children: [
        avatar,
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        // HP Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 10,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                AnimatedFractionallySizedBox(
                  duration: 600.ms,
                  curve: Curves.easeOutCubic,
                  widthFactor: hp.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: hpColor,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: hpColor.withValues(alpha: 0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(hp * 100).round()}%',
          style: TextStyle(
            color: hpColor,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ────────────────── Question Card ──────────────────

  Widget _buildQuestionCard(_Question question) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.secondary.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: AppRadius.defaultRadius,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(FontAwesomeIcons.scrollTorah,
                    color: Colors.white70, size: 12),
                SizedBox(width: 6),
                Text(
                  'Knowledge Scroll',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            question.question,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────── Answer Button ──────────────────

  Widget _buildAnswerButton(int index, _Question question) {
    final isSelected = _selectedAnswer == index;
    final isCorrect = question.correctIndex == index;
    final showResult = _answered;

    Color bgColor;
    Color borderColor;
    Color textColor;

    if (!showResult) {
      bgColor = Colors.white.withValues(alpha: 0.07);
      borderColor = Colors.white.withValues(alpha: 0.15);
      textColor = Colors.white;
    } else if (isCorrect) {
      bgColor = const Color(0xFF4ADE80).withValues(alpha: 0.15);
      borderColor = const Color(0xFF4ADE80);
      textColor = const Color(0xFF4ADE80);
    } else if (isSelected && !isCorrect) {
      bgColor = const Color(0xFFEF4444).withValues(alpha: 0.15);
      borderColor = const Color(0xFFEF4444);
      textColor = const Color(0xFFEF4444);
    } else {
      bgColor = Colors.white.withValues(alpha: 0.04);
      borderColor = Colors.white.withValues(alpha: 0.08);
      textColor = Colors.white38;
    }

    final labels = ['A', 'B', 'C', 'D'];

    return GestureDetector(
      onTap: () => _answer(index),
      child: AnimatedContainer(
        duration: 300.ms,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.defaultRadius,
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  labels[index],
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                question.answers[index],
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            if (showResult && isCorrect)
              const FaIcon(FontAwesomeIcons.circleCheck,
                  color: Color(0xFF4ADE80), size: 18),
            if (showResult && isSelected && !isCorrect)
              const FaIcon(FontAwesomeIcons.circleXmark,
                  color: Color(0xFFEF4444), size: 18),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────── Animated HP Bar Helper ──────────────────────────

class AnimatedFractionallySizedBox extends ImplicitlyAnimatedWidget {
  const AnimatedFractionallySizedBox({
    super.key,
    required super.duration,
    super.curve,
    required this.widthFactor,
    required this.child,
  });
  final double widthFactor;
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedFractionallySizedBox> createState() =>
      _AnimatedFractionallySizedBoxState();
}

class _AnimatedFractionallySizedBoxState
    extends AnimatedWidgetBaseState<AnimatedFractionallySizedBox> {
  Tween<double>? _widthFactor;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _widthFactor = visitor(
      _widthFactor,
      widget.widthFactor,
      (dynamic v) => Tween<double>(begin: v as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: _widthFactor?.evaluate(animation) ?? widget.widthFactor,
      child: widget.child,
    );
  }
}

// ─────────────────────────── Defeat Overlay ───────────────────────────

class _DefeatOverlay extends StatelessWidget {
  const _DefeatOverlay({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1042),
            borderRadius: AppRadius.defaultRadius,
            border: Border.all(
              color: const Color(0xFFEF4444).withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('💀', style: TextStyle(fontSize: 64))
                  .animate()
                  .shakeX(duration: 600.ms),
              const SizedBox(height: 16),
              const Text(
                'DEFEATED',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
              const SizedBox(height: 8),
              Text(
                'The boss was too strong...\nStudy more and try again!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: AppRadius.defaultRadius,
                  ),
                  child: const Center(
                    child: Text(
                      'Try Again',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 800.ms, duration: 400.ms),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 400.ms)
            .scale(
                begin: const Offset(0.85, 0.85),
                end: const Offset(1, 1),
                duration: 500.ms,
                curve: Curves.easeOutBack),
      ),
    );
  }
}
