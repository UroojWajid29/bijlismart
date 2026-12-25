import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_providers.dart';

DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
    FirebaseFirestore.instance.collection('users').doc(uid);

class Settings {
  Settings(this.map);
  final Map<String, dynamic> map;
  double _n(String k) => (map[k] as num?)?.toDouble() ?? 0;
  double get budget => _n('budget');
  double get fixed => _n('fixed');
  double get perUnit => _n('perUnit');
  double get tax => _n('tax');
  int get method => _n('method').toInt();
  String get slabText => map['slabs'] as String? ?? '';

  /// "100:20, 200:30" means up to 100 units at 20, up to 200 at 30.
  static List<(double, double)> parse(String text) {
    final out = <(double, double)>[];
    for (final part in text.split(',')) {
      final p = part.split(':');
      if (p.length != 2) return [];
      final upTo = double.tryParse(p[0].trim()), rate = double.tryParse(p[1].trim());
      if (upTo == null || rate == null || upTo <= 0 || rate < 0) return [];
      out.add((upTo, rate));
    }
    return out..sort((a, b) => a.$1.compareTo(b.$1));
  }

  /// Null until a tariff is entered. Units above the last slab use its rate.
  double? bill(double units) {
    final s = parse(slabText);
    if (s.isEmpty) return null;
    var i = s.indexWhere((e) => units <= e.$1);
    if (i < 0) i = s.length - 1;
    var energy = 0.0;
    if (method == 0) {
      var prev = 0.0;
      for (var j = 0; j <= i; j++) {
        energy += (j == i ? units - prev : min(units, s[j].$1) - prev) * s[j].$2;
        prev = s[j].$1;
      }
    } else if (method == 2 && i > 0) {
      energy = s[i - 1].$1 * s[i - 1].$2 + (units - s[i - 1].$1) * s[i].$2;
    } else {
      energy = units * s[i].$2;
    }
    return (energy + units * perUnit + fixed) * (1 + tax / 100);
  }
}

String? _uid(Ref ref) => ref.watch(userProvider).value?.uid;

final settingsProvider = StreamProvider.autoDispose<Settings>((ref) {
  final uid = _uid(ref);
  if (uid == null) return Stream.value(Settings({}));
  return userDoc(uid).collection('meta').doc('settings').snapshots()
      .map((d) => Settings(d.data() ?? {}));
});

/// Oldest first. Document ids are dates (readings) or months (bills).
final recordsProvider = StreamProvider.autoDispose
    .family<List<(String, Map<String, dynamic>)>, String>((ref, name) {
  final uid = _uid(ref);
  if (uid == null) return Stream.value(const []);
  return userDoc(uid).collection(name).snapshots().map((s) =>
      [for (final d in s.docs) (d.id, d.data())]..sort((a, b) => a.$1.compareTo(b.$1)));
});

/// Average units per day between consecutive readings, labelled by end date.
List<(String, double)> dailyUse(List<(String, Map<String, dynamic>)> r) => [
      for (var i = 1; i < r.length; i++)
        (
          r[i].$1.substring(5),
          ((r[i].$2['value'] as num) - (r[i - 1].$2['value'] as num)) /
              max(1, DateTime.parse('${r[i].$1}T00:00:00Z')
                  .difference(DateTime.parse('${r[i - 1].$1}T00:00:00Z')).inDays)
        )
    ];
