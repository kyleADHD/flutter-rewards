import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import 'spin_overlay.dart';

class SpinButton extends StatefulWidget {
  const SpinButton({super.key});

  @override
  State<SpinButton> createState() => _SpinButtonState();
}

class _SpinButtonState extends State<SpinButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _idle;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _idle, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SpinOverlay(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = RewardsProvider.of(context);

    return ScaleTransition(
      scale: _pulse,
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          height: 56,
          width: 220,
          decoration: BoxDecoration(
            color: state.canSpin
                ? const Color(0xFF6C47FF)
                : const Color(0xFF2a2a3a),
            borderRadius: BorderRadius.circular(9999),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (state.canSpin)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _idle,
                    builder: (_, __) => CustomPaint(
                      painter: _GlintPainter(_idle.value),
                    ),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    state.canSpin ? Icons.autorenew_rounded : Icons.lock_outline_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    state.canSpin
                        ? 'DAILY SPIN (${state.spinsRemaining})'
                        : 'NO SPINS LEFT',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlintPainter extends CustomPainter {
  final double t;
  _GlintPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final x = -size.width * 0.3 + size.width * 1.6 * t;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.white.withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(x - 30, 0, 60, size.height));
    canvas.drawRect(Rect.fromLTWH(x - 30, 0, 60, size.height), paint);
  }

  @override
  bool shouldRepaint(_GlintPainter old) => old.t != t;
}
