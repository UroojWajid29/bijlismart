import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chart.dart';
import 'data.dart';

class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  Future<double?> _ask(BuildContext context, String title) {
    var text = '';
    return showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (v) => text = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(c, double.tryParse(text)), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = userDoc(FirebaseAuth.instance.currentUser!.uid);
    final readings = ref.watch(recordsProvider('readings')).value ?? [];
    final bills = ref.watch(recordsProvider('bills')).value ?? [];
    final settings = ref.watch(settingsProvider).value ?? Settings({});
    final today = DateTime.now().toIso8601String().substring(0, 10);
    void say(String m) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }

    Future<void> addReading() async {
      final v = await _ask(context, "Today's meter reading");
      if (v == null || v < 0) return;
      final earlier = readings.where((r) => r.$1.compareTo(today) < 0);
      if (earlier.isNotEmpty && v < (earlier.last.$2['value'] as num)) {
        return say('Reading cannot be lower than the previous one.');
      }
      doc.collection('readings').doc(today).set({'value': v});
    }

    Future<void> calculate() async {
      final units = await _ask(context, 'Units for this month');
      if (units == null || units < 0 || !context.mounted) return;
      final total = settings.bill(units);
      if (total == null) return say('Add your tariff in Settings first.');
      final save = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Rs ${total.round()}'),
          content: const Text('Estimate. Save it for this month?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save bill')),
          ],
        ),
      );
      if (save == true) {
        doc.collection('bills').doc(today.substring(0, 7)).set({'units': units, 'total': total});
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Readings and bills')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 12, children: [
          FilledButton(onPressed: addReading, child: const Text('Add reading')),
          OutlinedButton(onPressed: calculate, child: const Text('Calculate bill')),
        ]),
        Bars('Monthly expense (Rs)', [
          for (final b in lastN(bills, 6)) (b.$1, (b.$2['total'] as num).toDouble())
        ]),
        for (var i = bills.length - 1; i >= 0; i--)
          ListTile(
            title: Text('${bills[i].$1}: Rs ${(bills[i].$2['total'] as num).round()}'),
            subtitle: Text('${bills[i].$2['units']} units'
                '${i > 0 ? ', ${((bills[i].$2['total'] as num) - (bills[i - 1].$2['total'] as num)).round()} Rs vs previous' : ''}'),
          ),
        const Divider(),
        for (final r in readings.reversed.take(10))
          ListTile(
            title: Text('${r.$2['value']}'),
            subtitle: Text(r.$1),
            trailing: IconButton(
                tooltip: 'Delete reading',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => doc.collection('readings').doc(r.$1).delete()),
          ),
      ]),
    );
  }
}
