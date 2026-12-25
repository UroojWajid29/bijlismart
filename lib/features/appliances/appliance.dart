import 'package:cloud_firestore/cloud_firestore.dart';

class Appliance {
  Appliance({this.id, required this.name, required this.category, required this.watts,
      required this.quantity, required this.hours, this.loadFactor = 1, this.pending = false});

  final String? id;
  final String name, category;
  final double watts, hours, loadFactor;
  final int quantity;
  final bool pending;

  double get dailyKwh => watts * quantity * hours * loadFactor / 1000;
  double monthlyKwh([int days = 30]) => dailyKwh * days;

  factory Appliance.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return Appliance(
      id: doc.id,
      name: d['name'] as String,
      category: d['category'] as String,
      watts: (d['watts'] as num).toDouble(),
      quantity: (d['quantity'] as num).toInt(),
      hours: (d['hours'] as num).toDouble(),
      loadFactor: (d['loadFactor'] as num).toDouble(),
      pending: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name, 'category': category, 'watts': watts,
        'quantity': quantity, 'hours': hours, 'loadFactor': loadFactor,
      };
}
