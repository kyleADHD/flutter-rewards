import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String title;
  final int amount;
  final DateTime time;
  final bool isCredit;

  Transaction({
    required this.title,
    required this.amount,
    required this.time,
    required this.isCredit,
  });

  String get formattedAmount =>
      '${isCredit ? "+" : "-"}${amount.abs()} pts';

  String get timeAgo {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return 'Last week';
  }

  String toStorageString() =>
      '$title|$amount|${time.millisecondsSinceEpoch}|$isCredit';

  factory Transaction.fromStorageString(String s) {
    final parts = s.split('|');
    return Transaction(
      title: parts[0],
      amount: int.parse(parts[1]),
      time: DateTime.fromMillisecondsSinceEpoch(int.parse(parts[2])),
      isCredit: parts[3] == 'true',
    );
  }
}

const _prizes = [
  _Prize('5GB Data', 500, true),
  _Prize('R50 Airtime', 300, true),
  _Prize('Free Night Data', 200, true),
  _Prize('R100 Cash', 800, true),
  _Prize('2GB Data', 250, true),
  _Prize('R20 Airtime', 120, true),
  _Prize('JACKPOT!', 2000, true),
  _Prize('Try Again', 0, false),
];

class _Prize {
  final String label;
  final int points;
  final bool isWin;
  const _Prize(this.label, this.points, this.isWin);
}

class RewardsState extends ChangeNotifier {
  late SharedPreferences _prefs;

  int _points = 0;
  int _totalEarned = 0;
  int _totalSpent = 0;
  int _streak = 0;
  int _spinsToday = 0;
  String _lastSpinDate = '';
  List<Transaction> _transactions = [];
  bool _initialized = false;

  int get points => _points;
  int get totalEarned => _totalEarned;
  int get totalSpent => _totalSpent;
  int get streak => _streak;
  int get spinsToday => _spinsToday;
  bool get canSpin => _spinsToday < 3;
  int get spinsRemaining => 3 - _spinsToday;
  bool get initialized => _initialized;
  List<Transaction> get transactions => List.unmodifiable(_transactions);

  double get cashEquivalent => _points / 100.0;

  double get tierProgress {
    if (_totalEarned >= 10000) return 1.0;
    if (_totalEarned >= 5000) return (_totalEarned - 5000) / 5000.0;
    if (_totalEarned >= 2000) return (_totalEarned - 2000) / 3000.0;
    return _totalEarned / 2000.0;
  }

  String get tierName {
    if (_totalEarned >= 10000) return 'Platinum';
    if (_totalEarned >= 5000) return 'Gold';
    if (_totalEarned >= 2000) return 'Silver';
    return 'Bronze';
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _points = _prefs.getInt('points') ?? 1000;
    _totalEarned = _prefs.getInt('totalEarned') ?? 1000;
    _totalSpent = _prefs.getInt('totalSpent') ?? 0;
    _streak = _prefs.getInt('streak') ?? 0;
    _spinsToday = _prefs.getInt('spinsToday') ?? 0;
    _lastSpinDate = _prefs.getString('lastSpinDate') ?? '';

    final today = _todayStr();
    if (_lastSpinDate != today) {
      final yesterday = _dateStr(DateTime.now().subtract(const Duration(days: 1)));
      if (_lastSpinDate == yesterday) {
      } else if (_lastSpinDate.isNotEmpty) {
        _streak = 0;
      }
      _spinsToday = 0;
    }

    final stored = _prefs.getStringList('transactions') ?? [];
    _transactions = stored.map((s) => Transaction.fromStorageString(s)).toList();

    if (_transactions.isEmpty) {
      _transactions = [
        Transaction(title: 'Welcome Bonus', amount: 500, time: DateTime.now().subtract(const Duration(hours: 2)), isCredit: true),
        Transaction(title: 'Sign-up Reward', amount: 500, time: DateTime.now().subtract(const Duration(hours: 3)), isCredit: true),
      ];
    }

    _initialized = true;
    notifyListeners();
  }

  Future<SpinResult> spin() async {
    if (!canSpin) {
      return SpinResult(prize: 'No spins left', points: 0, isWin: false, index: 7);
    }

    final rng = math.Random();
    final weights = [12, 15, 18, 5, 15, 18, 2, 15];
    final total = weights.reduce((a, b) => a + b);
    var roll = rng.nextInt(total);
    int idx = 0;
    for (int i = 0; i < weights.length; i++) {
      roll -= weights[i];
      if (roll < 0) { idx = i; break; }
    }

    final prize = _prizes[idx];

    if (prize.isWin && prize.points > 0) {
      _points += prize.points;
      _totalEarned += prize.points;
      _transactions.insert(0, Transaction(
        title: 'Spin & Win — ${prize.label}',
        amount: prize.points,
        time: DateTime.now(),
        isCredit: true,
      ));
    } else {
      _transactions.insert(0, Transaction(
        title: 'Spin — ${prize.label}',
        amount: 0,
        time: DateTime.now(),
        isCredit: true,
      ));
    }

    _spinsToday++;
    final today = _todayStr();
    if (_lastSpinDate != today) {
      _streak++;
      _lastSpinDate = today;
    }

    if (_transactions.length > 50) {
      _transactions = _transactions.sublist(0, 50);
    }

    await _save();
    notifyListeners();

    return SpinResult(
      prize: prize.label,
      points: prize.points,
      isWin: prize.isWin,
      index: idx,
    );
  }

  Future<bool> redeem(String name, int cost) async {
    if (_points < cost) return false;
    _points -= cost;
    _totalSpent += cost;
    _transactions.insert(0, Transaction(
      title: '$name Redeemed',
      amount: cost,
      time: DateTime.now(),
      isCredit: false,
    ));
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> _save() async {
    await _prefs.setInt('points', _points);
    await _prefs.setInt('totalEarned', _totalEarned);
    await _prefs.setInt('totalSpent', _totalSpent);
    await _prefs.setInt('streak', _streak);
    await _prefs.setInt('spinsToday', _spinsToday);
    await _prefs.setString('lastSpinDate', _lastSpinDate);
    await _prefs.setStringList(
      'transactions',
      _transactions.map((t) => t.toStorageString()).toList(),
    );
  }

  String _todayStr() => _dateStr(DateTime.now());
  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class SpinResult {
  final String prize;
  final int points;
  final bool isWin;
  final int index;
  SpinResult({required this.prize, required this.points, required this.isWin, required this.index});
}
