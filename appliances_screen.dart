import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'appliance.dart';
import 'appliance_form.dart';
import 'appliance_repository.dart';

class AppliancesScreen extends ConsumerWidget {
  const AppliancesScreen({super.key});

  void _edit(BuildContext context, [Appliance? item]) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => ApplianceForm(uid: FirebaseAuth.instance.currentUser!.uid, item: item),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: const Text('My appliances'), actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.add),
          label: const Text('Add appliance'),
        ),
        body: ref.watch(appliancesProvider).when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load appliances: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const Center(child: Text('Add your first appliance to see its units.'));
                }
                final total = items.fold<double>(0, (sum, a) => sum + a.monthlyKwh());
                return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), children: [
                  Card(
                    child: ListTile(
                      title: Text('${total.toStringAsFixed(1)} units',
                          style: Theme.of(context).textTheme.headlineMedium),
                      subtitle: const Text('Estimated for 30 days, not a meter reading'),
                    ),
                  ),
                  for (final a in items)
                    Card(
                      child: ListTile(
                        onTap: () => _edit(context, a),
                        title: Text(a.name),
                        subtitle: Text('${a.quantity} × ${a.watts.round()} W, ${a.hours} h/day'
                            '${a.pending ? '\nWaiting to sync' : ''}'),
                        trailing: Text('${a.monthlyKwh().toStringAsFixed(1)} units'),
                      ),
                    ),
                ]);
              },
            ),
      );
}
