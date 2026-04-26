import 'package:equatable/equatable.dart';

/// A family member configured to receive alerts.
class FamilyContact extends Equatable {
  const FamilyContact({
    required this.id,
    required this.name,
    required this.phone,
    this.fcmToken,
    this.relation,
    this.notifyOnSos = true,
    this.notifyOnFall = true,
    this.notifyOnInactivity = true,
  });

  final String id;
  final String name;
  final String phone;
  final String? fcmToken;
  final String? relation;
  final bool notifyOnSos;
  final bool notifyOnFall;
  final bool notifyOnInactivity;

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        fcmToken,
        relation,
        notifyOnSos,
        notifyOnFall,
        notifyOnInactivity,
      ];
}
