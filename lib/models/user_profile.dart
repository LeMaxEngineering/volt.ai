class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.isPro,
  });

  final String id;
  final String email;
  final String? displayName;
  final bool isPro;

  factory UserProfile.fromJson(String id, Map<String, dynamic> json) {
    return UserProfile(
      id: id,
      email: (json['email'] as String?) ?? '',
      displayName: json['display_name'] as String?,
      isPro: json['is_pro'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'display_name': displayName,
        'is_pro': isPro,
      };

  UserProfile copyWith({bool? isPro}) {
    return UserProfile(
      id: id,
      email: email,
      displayName: displayName,
      isPro: isPro ?? this.isPro,
    );
  }
}
