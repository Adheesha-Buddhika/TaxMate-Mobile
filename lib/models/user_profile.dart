
import 'dart:typed_data';

class UserProfile {
  final String fullName;
  final String nicNumber;
  final String tin;
  final String email;
  final String phone;
  final String address;

  // Profile image
  final Uint8List? profileImageBytes;

  const UserProfile({
    required this.fullName,
    required this.nicNumber,
    required this.tin,
    required this.email,
    required this.phone,
    required this.address,
    this.profileImageBytes,
  });

  String get firstName {
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty ? parts.first : fullName;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(' ')
        .where((p) => p.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? nicNumber,
    String? tin,
    String? email,
    String? phone,
    String? address,
    Uint8List? profileImageBytes,
    bool removeProfileImage = false,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      nicNumber: nicNumber ?? this.nicNumber,
      tin: tin ?? this.tin,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profileImageBytes: removeProfileImage
          ? null
          : profileImageBytes ?? this.profileImageBytes,
    );
  }
}
