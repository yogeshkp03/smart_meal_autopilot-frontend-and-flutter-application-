class User {
  final int? id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? password;
  final String loginMethod; // "OTP" or "PASSWORD"
  final bool isActive;
  final DateTime? sessionExpiryTime;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.password,
    required this.loginMethod,
    this.isActive = true,
    this.sessionExpiryTime,
    this.createdAt,
    this.lastLogin,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      loginMethod: json['loginMethod'] as String? ?? 'OTP',
      isActive: json['isActive'] as bool? ?? true,
      sessionExpiryTime: json['sessionExpiryTime'] != null
          ? DateTime.parse(json['sessionExpiryTime'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'password': password,
      'loginMethod': loginMethod,
      'isActive': isActive,
      'sessionExpiryTime': sessionExpiryTime?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }

  bool isSessionValid() {
    if (sessionExpiryTime == null) return false;
    return DateTime.now().isBefore(sessionExpiryTime!);
  }
}
