/// User model for the AI Study Coach app
class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String planType;
  final int aiCreditsUsed;
  final int aiCreditsLimit;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.planType = 'free',
    this.aiCreditsUsed = 0,
    this.aiCreditsLimit = 10,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String? ?? 'Student',
      avatarUrl: json['avatar_url'] as String?,
      planType: json['plan_type'] as String? ?? 'free',
      aiCreditsUsed: json['ai_credits_used'] as int? ?? 0,
      aiCreditsLimit: json['ai_credits_limit'] as int? ?? 10,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'plan_type': planType,
      'ai_credits_used': aiCreditsUsed,
      'ai_credits_limit': aiCreditsLimit,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? planType,
    int? aiCreditsUsed,
    int? aiCreditsLimit,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      planType: planType ?? this.planType,
      aiCreditsUsed: aiCreditsUsed ?? this.aiCreditsUsed,
      aiCreditsLimit: aiCreditsLimit ?? this.aiCreditsLimit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isPremium => planType == 'premium';
  bool get hasCredits => aiCreditsUsed < aiCreditsLimit;
  int get remainingCredits => aiCreditsLimit - aiCreditsUsed;
  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
}
