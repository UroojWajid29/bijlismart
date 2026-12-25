import 'package:flutter/material.dart';
import 'appliance.dart';
import 'appliance_repository.dart';

const categories = ['Cooling', 'Heating', 'Lighting', 'Kitchen', 'Laundry', 'Electronics', 'Other'];

class ApplianceForm extends StatefulWidget {
  const ApplianceForm({super.key, required this.uid, this.item});
  final String uid;
  final Appliance? item;
  @override
  State<ApplianceForm> createState() => _ApplianceFormState();
}

class _ApplianceFormState extends State<ApplianceForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _watts = TextEditingController(text: widget.item?.watts.toString());
  late final _qty = TextEditingController(text: '${widget.item?.quantity ?? 1}');
  late final _hours = TextEditingController(text: widget.item?.hours.toString());
  late String _category = widget.item?.category ?? categories.first;
  late double _load = widget.item?.loadFactor ?? 1;

  @override
  void dispose() {
    for (final c in [_name, _watts, _qty, _hours]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _number(TextEditingController c, String label, num min, num max, {bool whole = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextFormField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          validator: (v) {
            final n = whole ? int.tryParse(v ?? '') : double.tryParse(v ?? '');
            return n == null || !(n >= min && n <= max) ? 'Enter $min to $max' : null;
          },
        ),
      );

  // Writes are not awaited: offline, they complete only after reconnecting.
  void _close(Future<void> write) {
    final messenger = ScaffoldMessenger.of(context);
    write.catchError((Object e) {
      messenger.showSnackBar(SnackBar(content: Text('Not saved: $e')));
    });
    Navigator.pop(context);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final item = Appliance(
      name: _name.text.trim(), category: _category, watts: double.parse(_watts.text),
      quantity: int.parse(_qty.text), hours: double.parse(_hours.text), loadFactor: _load,
    );
    _close(appliancesRef(widget.uid).doc(widget.item?.id).set(item.toMap()));
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: _name,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Appliance name'),
              validator: (v) => v!.trim().isEmpty ? 'Enter a name' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => _category = v!,
            ),
            _number(_watts, 'Watts', 1, 20000),
            _number(_qty, 'Quantity', 1, 100, whole: true),
            _number(_hours, 'Hours used per day', 0, 24),
            const SizedBox(height: 12),
            Text('Load factor: ${(_load * 100).round()}%'),
            Slider(value: _load, min: 0.05, max: 1, divisions: 19,
                onChanged: (v) => setState(() => _load = v)),
            FilledButton(onPressed: _save, child: const Text('Save appliance')),
            if (widget.item != null)
              TextButton(
                onPressed: () => _close(appliancesRef(widget.uid).doc(widget.item!.id).delete()),
                child: const Text('Delete appliance'),
              ),
          ]),
        ),
      );
}
