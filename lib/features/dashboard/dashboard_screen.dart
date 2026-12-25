import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../appliances/appliance_repository.dart';
import '../billing/chart.dart';
import '../billing/data.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(appliancesProvider).value ?? [];
    final settings = ref.watch(settingsProvider).value ?? Settings({});
    final use = dailyUse(ref.watch(recordsProvider('readings')).value ?? []);
    final recent = lastN(use, 7);
    final measured = recent.isNotEmpty;
    final units = measured
        ? recent.fold<double>(0, (s, e) => s + e.$2) / recent.length * 30
        : items.fold<double>(0, (s, a) => s + a.monthlyKwh());
    final bill = settings.bill(units);
    final budget = settings.budget;

    final alerts = <String>[
      if (bill != null && budget > 0 && bill > budget)
        'Over budget by Rs ${(bill - budget).round()}'
      else if (bill != null && budget > 0 && bill >= budget * 0.8)
        'Close to your budget',
      if (use.length > 3 &&
          use.last.$2 >
              1.25 * use.sublist(0, use.length - 1).fold<double>(0, (s, e) => s + e.$2) /
                  (use.length - 1))
        'Your latest usage is unusually high',
      for (final s in Settings.parse(settings.slabText))
        if (units <= s.$1 && s.$1 - units <= 20)
          '${(s.$1 - units).floor()} units left before the next slab',
    ];

    final tips = <(String, double)>[];
    for (final a in items) {
      final fixedUse = RegExp('fridge|freezer|refrigerator', caseSensitive: false).hasMatch(a.name);
      if (fixedUse || a.hours < 1 || bill == null) continue;
      final saved = a.watts * a.quantity * a.loadFactor * 30 / 1000;
      final after = settings.bill((units - saved).clamp(0, double.infinity))!;
      if (bill - after >= 1) tips.add((a.name, bill - after));
    }
    tips.sort((a, b) => b.$2.compareTo(a.$2));

    return Scaffold(
      appBar: AppBar(title: const Text('BijliSmart')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(bill == null ? 'Add your tariff in Settings' : 'Rs ${bill.round()}',
                  style: Theme.of(context).textTheme.headlineMedium),
              Text('${units.toStringAsFixed(1)} units per 30 days, '
                  '${measured ? 'projected from meter readings' : 'estimated from appliances'}'),
              if (bill != null && budget > 0) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(value: (bill / budget).clamp(0, 1), minHeight: 8),
                Text('${(bill / budget * 100).round()}% of Rs ${budget.round()} budget'),
              ],
            ]),
          ),
        ),
        for (final a in alerts)
          Card(child: ListTile(leading: const Icon(Icons.warning_amber_rounded), title: Text(a))),
        Bars('Units per day (from readings)', lastN(use, 7)),
        Bars('Top appliances (units per 30 days)',
            [for (final a in items.take(5)) (a.name, a.monthlyKwh())]),
        for (final t in tips.take(3))
          Card(
            child: ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: Text('Use ${t.$1} 1 hour less each day'),
              subtitle: Text('Saves about Rs ${t.$2.round()} a month'),
            ),
          ),
      ]),
    );
  }
}
