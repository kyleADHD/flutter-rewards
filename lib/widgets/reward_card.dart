import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';

class _Reward {
  final String title, badge;
  final int cost;
  final Color color;
  const _Reward(this.title, this.cost, this.color, this.badge);

  String get costLabel {
    if (cost >= 1000) return '${(cost / 1000).toStringAsFixed(cost % 1000 == 0 ? 0 : 1)}k pts';
    return '$cost pts';
  }
}

const _kRewards = [
  _Reward('5GB Data Bundle', 1200, Color(0xFF0EA5E9), '5GB'),
  _Reward('R50 Airtime Top-Up', 800, Color(0xFF6C47FF), 'R50'),
  _Reward('Free Night Data', 500, Color(0xFF059669), '∞'),
  _Reward('Jackpot Draw Entry', 2000, Color(0xFFC9A84C), '★'),
];

class RewardCardRow extends StatelessWidget {
  const RewardCardRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _kRewards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => _TiltCard(reward: _kRewards[i], index: i),
      ),
    );
  }
}

class _TiltCard extends StatefulWidget {
  final _Reward reward;
  final int index;
  const _TiltCard({required this.reward, required this.index});

  @override
  State<_TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<_TiltCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  double _tiltX = 0, _tiltY = 0;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0.25, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(Duration(milliseconds: 300 + widget.index * 70), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onPan(DragUpdateDetails d) {
    setState(() {
      _tiltY = ((d.localPosition.dx / 176) - 0.5) * 0.16;
      _tiltX = -((d.localPosition.dy / 172) - 0.5) * 0.16;
    });
  }

  void _onRedeem() async {
    final state = RewardsProvider.of(context);
    final r = widget.reward;

    if (state.points < r.cost) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Not enough points — need ${r.cost - state.points} more'),
          backgroundColor: const Color(0xFF1a1a2e),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    final success = await state.redeem(r.title, r.cost);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${r.title} redeemed!'),
          backgroundColor: const Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reward;
    final state = RewardsProvider.of(context);
    final canAfford = state.points >= r.cost;

    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: GestureDetector(
          onPanUpdate: _onPan,
          onPanEnd: (_) => setState(() { _tiltX = 0; _tiltY = 0; _pressed = false; }),
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            _onRedeem();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(_tiltX)
              ..rotateY(_tiltY)
              ..scale(_pressed ? 0.95 : 1.0),
            width: 176,
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A18),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(4),
              ),
              border: Border.all(
                color: canAfford ? r.color.withOpacity(0.2) : r.color.withOpacity(0.08),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: canAfford ? 1.0 : 0.45,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          color: r.color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(r.badge,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: r.color)),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: r.color.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(color: r.color.withOpacity(0.25), width: 1),
                        ),
                        child: Text(r.costLabel,
                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700,
                              letterSpacing: 0.4, color: r.color)),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(r.title,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: Color(0xFFEDE8F8), height: 1.3)),
                  const SizedBox(height: 10),
                  Container(height: 1, color: r.color.withOpacity(0.15)),
                  const SizedBox(height: 8),
                  Text(canAfford ? 'REDEEM →' : 'LOCKED',
                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700,
                        letterSpacing: 1.4, color: r.color.withOpacity(canAfford ? 0.6 : 0.3))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
