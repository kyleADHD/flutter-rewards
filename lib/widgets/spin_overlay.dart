import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../state/rewards_state.dart';

const _prizeLabels = [
  '5GB Data',
  'R50 Airtime',
  'Free Night',
  'R100 Cash',
  '2GB Data',
  'R20 Airtime',
  'JACKPOT!',
  'Try Again',
];

const _segColors = [
  Color(0xFF0e0b1a),
  Color(0xFF0a0d16),
  Color(0xFF0e0b1a),
  Color(0xFF6C47FF),
  Color(0xFF0e0b1a),
  Color(0xFF0a0d16),
  Color(0xFF1a0e2e),
  Color(0xFF080810),
];

class SpinOverlay extends StatefulWidget {
  const SpinOverlay({super.key});

  @override
  State<SpinOverlay> createState() => _SpinOverlayState();
}

class _SpinOverlayState extends State<SpinOverlay>
    with TickerProviderStateMixin {
  late AnimationController _spinCtrl;
  late Animation<double> _angle;
  late AnimationController _confettiCtrl;

  bool _hasSpun = false;
  bool _spinning = false;
  SpinResult? _result;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4400),
    );
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _angle = const AlwaysStoppedAnimation(0);
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  void _spin() async {
    if (_spinning || _hasSpun) return;

    final state = RewardsProvider.of(context);
    if (!state.canSpin) {
      Navigator.pop(context);
      return;
    }

    setState(() => _spinning = true);
    HapticFeedback.heavyImpact();

    final result = await state.spin();

    final arc = (2 * math.pi) / _prizeLabels.length;
    final extra = 5 * 2 * math.pi;
    final dest = extra + (result.index * arc + arc / 2);

    _angle = Tween<double>(begin: 0, end: dest).animate(
      CurvedAnimation(parent: _spinCtrl, curve: Curves.easeOutQuint),
    );

    _spinCtrl.forward().then((_) {
      HapticFeedback.mediumImpact();
      setState(() {
        _spinning = false;
        _hasSpun = true;
        _result = result;
      });
      if (result.isWin && result.points > 0) {
        _confettiCtrl.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = RewardsProvider.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF08080F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: Color(0xFF1E1E38), width: 1)),
      ),
      padding: EdgeInsets.only(
        top: 24, left: 24, right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 40,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 36, height: 3, color: const Color(0xFF2a2a3a)),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'DAILY SPIN',
                style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w700,
                  letterSpacing: 3, color: Color(0xFF6C47FF),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C47FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: const Color(0xFF6C47FF).withOpacity(0.2)),
                ),
                child: Text(
                  '${state.spinsRemaining} left',
                  style: const TextStyle(
                    fontSize: 9, fontWeight: FontWeight.w700,
                    color: Color(0xFF9B7AFF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 280, height: 280,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 0,
                  child: CustomPaint(
                    size: const Size(20, 24),
                    painter: _PointerPainter(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AnimatedBuilder(
                    animation: _spinCtrl,
                    builder: (_, __) {
                      final a = _hasSpun || _spinning ? _angle.value : 0.0;
                      return CustomPaint(
                        size: const Size(256, 256),
                        painter: _WheelPainter(a),
                      );
                    },
                  ),
                ),
                if (_result != null && _result!.isWin)
                  AnimatedBuilder(
                    animation: _confettiCtrl,
                    builder: (_, __) => CustomPaint(
                      size: const Size(280, 280),
                      painter: _ConfettiPainter(_confettiCtrl.value),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (_result != null) ...[
            Text(
              _result!.prize,
              style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w700,
                letterSpacing: -0.5, color: Color(0xFFEDE8F8),
              ),
            ),
            if (_result!.points > 0) ...[
              const SizedBox(height: 4),
              Text(
                '+${_result!.points} points',
                style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: Color(0xFF6C47FF),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _result!.isWin ? 'Added to your account' : 'Better luck next time!',
              style: const TextStyle(fontSize: 12, color: Color(0xFF4A4668)),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity, height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF6C47FF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                alignment: Alignment.center,
                child: Text(
                  _result!.isWin ? 'COLLECT' : 'CLOSE',
                  style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    letterSpacing: 2.2, color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else ...[
            GestureDetector(
              onTap: state.canSpin ? _spin : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity, height: 52,
                decoration: BoxDecoration(
                  color: !state.canSpin
                      ? const Color(0xFF2a2a3a)
                      : _spinning
                          ? const Color(0xFF4a2fcc)
                          : const Color(0xFF6C47FF),
                  borderRadius: BorderRadius.circular(9999),
                ),
                alignment: Alignment.center,
                child: Text(
                  !state.canSpin
                      ? 'NO SPINS LEFT'
                      : _spinning
                          ? 'SPINNING...'
                          : 'SPIN NOW',
                  style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    letterSpacing: 2.2, color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  _ConfettiPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final rng = math.Random(42);
    const count = 40;
    final colors = [
      const Color(0xFF6C47FF),
      const Color(0xFF9B7AFF),
      const Color(0xFFC9A84C),
      const Color(0xFF0EA5E9),
      const Color(0xFF059669),
    ];

    for (int i = 0; i < count; i++) {
      final angle = rng.nextDouble() * math.pi * 2;
      final speed = 40 + rng.nextDouble() * 100;
      final x = size.width / 2 + math.cos(angle) * speed * t;
      final y = size.height / 2 + math.sin(angle) * speed * t + 40 * t * t;
      final opacity = (1.0 - t).clamp(0.0, 1.0);
      final color = colors[i % colors.length].withOpacity(opacity);
      final w = 3 + rng.nextDouble() * 5;
      final h = 2 + rng.nextDouble() * 3;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rng.nextDouble() * math.pi * 2 * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: h), const Radius.circular(1)),
        Paint()..color = color,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

class _WheelPainter extends CustomPainter {
  final double angle;
  _WheelPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r = size.width / 2 - 4;
    final arc = (2 * math.pi) / _prizeLabels.length;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle - math.pi / 2 - arc / 2);
    canvas.translate(-cx, -cy);

    for (int i = 0; i < _prizeLabels.length; i++) {
      final start = i * arc;
      final paint = Paint()..color = _segColors[i];
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        start, arc, true, paint,
      );

      final divPaint = Paint()
        ..color = const Color(0xFF6C47FF).withOpacity(0.2)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + math.cos(start) * r, cy + math.sin(start) * r),
        divPaint,
      );

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(start + arc / 2);
      final textPainter = TextPainter(
        text: TextSpan(
          text: _prizeLabels[i],
          style: const TextStyle(
            color: Color(0xFFAA99DD), fontSize: 9,
            fontWeight: FontWeight.w700, letterSpacing: 0.3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(r - textPainter.width - 12, -textPainter.height / 2));
      canvas.restore();
    }
    canvas.restore();

    final rimPaint = Paint()
      ..color = const Color(0xFF6C47FF)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(cx, cy), r, rimPaint);

    final hubGrad = RadialGradient(colors: [
      const Color(0xFF9B7AFF),
      const Color(0xFF4a2fcc),
    ]).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 20));
    canvas.drawCircle(Offset(cx, cy), 20, Paint()..shader = hubGrad);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.angle != angle;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF6C47FF));
  }

  @override
  bool shouldRepaint(_PointerPainter old) => false;
}
