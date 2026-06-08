import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';

class BalanceCard extends StatefulWidget {
  const BalanceCard({super.key});

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _ring;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _ring = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = RewardsProvider.of(context);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final ringVal = _ring.value * state.tierProgress;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'REWARD POINTS',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.4,
                            color: Color(0xFF3a3558),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: state.points),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return Text(
                              value.toString(),
                              style: const TextStyle(
                                fontSize: 72,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -4,
                                height: 0.9,
                                color: Color(0xFFEDE8F8),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 5, height: 5,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6C47FF),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'R${state.cashEquivalent.toStringAsFixed(2)} equivalent',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF4A4668),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 80, height: 80,
                    child: CustomPaint(
                      painter: _RingPainter(ringVal),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(state.tierProgress * 100).toInt()}%',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFEDE8F8),
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              state.tierName,
                              style: const TextStyle(
                                fontSize: 8,
                                color: Color(0xFF3a3558),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (state.streak > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFC9A84C).withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFC9A84C).withOpacity(0.04),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${state.streak}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC9A84C),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'DAY STREAK',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: Color(0xFFC9A84C),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ...List.generate(
                        math.min(state.streak, 7),
                        (_) => const Padding(
                          padding: EdgeInsets.only(left: 2),
                          child: Icon(Icons.local_fire_department_rounded, size: 12, color: Color(0xFFC9A84C)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Container(height: 1, color: const Color(0xFF14142A)),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _Pill(
                    label: 'Earned',
                    value: '${state.totalEarned}',
                    color: const Color(0xFF6C47FF),
                  ),
                  const SizedBox(width: 8),
                  _Pill(
                    label: 'Spent',
                    value: '${state.totalSpent}',
                    color: const Color(0xFF0EA5E9),
                  ),
                  const SizedBox(width: 8),
                  _Pill(
                    label: 'Spins Left',
                    value: '${state.spinsRemaining}',
                    color: const Color(0xFFC9A84C),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Pill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.18), width: 1),
        borderRadius: BorderRadius.circular(9999),
        color: color.withOpacity(0.04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: color.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;

    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFF14142A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    if (progress > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        progress * 2 * math.pi,
        false,
        Paint()
          ..color = const Color(0xFF6C47FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
