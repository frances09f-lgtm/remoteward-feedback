/// The Google account that claimed this installation.
///
/// The brief restricts collection to the authenticated device owner, so the
/// first account that signs in is written here and every later sign-in is
/// checked against it.
class DeviceOwner {
  const DeviceOwner({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.claimedAt,
  });

  final String uid;
  final String email;
  final String? displayName;
  final DateTime claimedAt;

  String get label {
    final String? name = displayName;
    if (name == null || name.trim().isEmpty) return email;
    return '$name <$email>';
  }

  factory DeviceOwner.fromMap(Map<String, Object?> map) => DeviceOwner(
        uid: map['uid'] as String? ?? '',
        email: map['email'] as String? ?? '',
        displayName: map['display_name'] as String?,
        claimedAt: DateTime.tryParse(map['claimed_at'] as String? ?? '') ??
            DateTime.now(),
      );
}
