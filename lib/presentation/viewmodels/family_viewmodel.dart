import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eldersense/domain/entities/family_contact.dart';

class FamilyNotifier extends StateNotifier<List<FamilyContact>> {
  FamilyNotifier() : super(const []);

  void add(FamilyContact contact) {
    state = [...state, contact];
  }

  void remove(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}

final familyProvider =
    StateNotifierProvider<FamilyNotifier, List<FamilyContact>>(
  (_) => FamilyNotifier(),
);
