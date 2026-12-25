import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../billing/data.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ref.watch(settingsProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load: $e')),
              data: (s) => _SettingsForm(s),
            ),
      );
}

class _SettingsForm extends StatefulWidget {
  const _SettingsForm(this.settings);
  final Settings settings;
  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  static const labels = {
    'budget': 'Monthly budget (Rs)',
    'slabs': 'Slabs as limit:rate, e.g. 100:20, 200:30',
    'fixed': 'Fixed charges (Rs)',
    'perUnit': 'Extra charge per unit (Rs)',
    'tax': 'Taxes (%)',
  };
  late final fields = {
    for (final k in labels.keys)
      k: TextEditingController(text: '${widget.settings.map[k] ?? ''}')
  };
  late int method = widget.settings.method;

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void save() {
    final data = <String, dynamic>{'method': method};
    for (final e in fields.entries) {
      final text = e.value.text.trim();
      final n = double.tryParse(text.isEmpty ? '0' : text);
      final ok = e.key == 'slabs' ? Settings.parse(text).isNotEmpty : n != null && n >= 0;
      if (!ok) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Check: ${labels[e.key]}')));
        return;
      }
      data[e.key] = e.key == 'slabs' ? text : n;
    }
    userDoc(FirebaseAuth.instance.currentUser!.uid).collection('meta').doc('settings').set(data);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(FirebaseAuth.instance.currentUser?.email ?? ''),
        for (final e in labels.entries)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextField(
                controller: fields[e.key], decoration: InputDecoration(labelText: e.value)),
          ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: method,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Billing method'),
          items: const [
            DropdownMenuItem(value: 0, child: Text('Each slab at its own rate')),
            DropdownMenuItem(value: 1, child: Text('All units at the reached rate')),
            DropdownMenuItem(value: 2, child: Text('One previous slab benefit')),
          ],
          onChanged: (v) => method = v!,
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: save, child: const Text('Save settings')),
        TextButton(
            onPressed: () => FirebaseAuth.instance.signOut(), child: const Text('Log out')),
      ]);
}
