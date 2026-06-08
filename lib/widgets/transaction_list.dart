import 'package:flutter/material.dart';
import '../main.dart';
import '../state/rewards_state.dart';

class TransactionList extends StatefulWidget {
  const TransactionList({super.key});

  @override
  State<TransactionList> createState() => _TransactionListState();
}

class _TransactionListState extends State<TransactionList>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    Future.delayed(const Duration(milliseconds: 600), () {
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
    final txs = state.transactions.take(8).toList();

    if (txs.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Center(
          child: Text(
            'No activity yet — spin the wheel!',
            style: TextStyle(fontSize: 12, color: Color(0xFF4A4668)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: List.generate(txs.length, (i) {
          final start = i * 0.1;
          final end = start + 0.5;
          final anim = CurvedAnimation(
            parent: _ctrl,
            curve: Interval(start.clamp(0, 1), end.clamp(0, 1), curve: Curves.easeOutCubic),
          );
          return AnimatedBuilder(
            animation: anim,
            builder: (context, _) {
              return Opacity(
                opacity: anim.value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - anim.value)),
                  child: _TxTile(tx: txs[i]),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  final Transaction tx;
  const _TxTile({required this.tx});

  Color get _color {
    if (tx.isCredit && tx.amount > 0) return const Color(0xFF7C3AED);
    return const Color(0xFF4A4668);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F1E),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(14),
          bottomLeft: Radius.circular(14),
        ),
        border: Border.all(color: const Color(0xFF14142A), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                tx.isCredit ? '↑' : '↓',
                style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700,
                  color: tx.isCredit ? const Color(0xFF059669) : const Color(0xFF6B6490),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: Color(0xFFCDC8E8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tx.timeAgo,
                  style: const TextStyle(
                    fontSize: 10, color: Color(0xFF4A4668), letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          if (tx.amount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tx.isCredit
                    ? const Color(0xFF7C3AED).withOpacity(0.1)
                    : const Color(0xFF4A4668).withOpacity(0.08),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                tx.formattedAmount,
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: -0.2,
                  color: tx.isCredit ? const Color(0xFF9B7AFF) : const Color(0xFF4A4668),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
