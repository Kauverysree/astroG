class LoginResponse {
  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userRole,
    required this.tenantId,
    this.languagePref = 'en',
  });

  final String accessToken;
  final String refreshToken;
  final String userRole;
  final String tenantId;
  final String languagePref;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken:  json['access_token']  as String,
        refreshToken: json['refresh_token'] as String,
        userRole:     json['user_role']     as String? ?? 'astrologer',
        tenantId:     json['tenant_id']     as String,
        languagePref: json['language_pref'] as String? ?? 'en',
      );
}

enum UserRole { astrologer, assistant, masterAdmin }

extension UserRoleExt on String {
  UserRole toUserRole() => switch (this) {
    'master_admin' => UserRole.masterAdmin,
    'assistant'    => UserRole.assistant,
    _              => UserRole.astrologer,
  };
}
