import 'package:equatable/equatable.dart';

/// The signed-in elderly user.
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    this.phone,
    this.photoUrl,
    this.familyContactIds = const [],
  });

  final String id;
  final String name;
  final String? phone;
  final String? photoUrl;
  final List<String> familyContactIds;

  UserProfile copyWith({
    String? name,
    String? phone,
    String? photoUrl,
    List<String>? familyContactIds,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      familyContactIds: familyContactIds ?? this.familyContactIds,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, photoUrl, familyContactIds];
}
