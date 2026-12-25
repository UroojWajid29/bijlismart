import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_providers.dart';
import 'appliance.dart';

CollectionReference<Map<String, dynamic>> appliancesRef(String uid) =>
    FirebaseFirestore.instance.collection('users').doc(uid).collection('appliances');

final appliancesProvider = StreamProvider.autoDispose<List<Appliance>>((ref) {
  final uid = ref.watch(userProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return appliancesRef(uid).snapshots(includeMetadataChanges: true).map((snap) =>
      snap.docs.map(Appliance.fromDoc).toList()
        ..sort((a, b) => b.dailyKwh.compareTo(a.dailyKwh)));
});
