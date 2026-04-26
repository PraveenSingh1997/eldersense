import 'package:eldersense/domain/entities/user_profile.dart';

extension UserProfileMapper on UserProfile {
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'photo_url': photoUrl,
        'family_contact_ids': familyContactIds,
      };

  static UserProfile fromRow(Map<String, dynamic> row) {
    return UserProfile(
      id: row['id'] as String,
      name: row['name'] as String? ?? 'ElderSense User',
      phone: row['phone'] as String?,
      photoUrl: row['photo_url'] as String?,
      familyContactIds:
          (row['family_contact_ids'] as List?)?.cast<String>() ?? const [],
    );
  }
}
