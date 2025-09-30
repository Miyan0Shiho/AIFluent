// This file defines the User model for the AI chat application.
// It includes classes for representing user information and authentication data.

/// Represents a user in the application
class User {
  final String id;
  final String username;
  final String email;
  final String? phoneNumber;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String subscriptionPlan;
  final DateTime subscriptionExpiry;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.phoneNumber,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.subscriptionPlan,
    required this.subscriptionExpiry,
  });

  /// Creates a User instance from a JSON map
  factory User.fromJson(Map<String, dynamic> json) {
    // Handle both backend API response format and local storage format
    final id = json['id'] as String? ?? json['user_id'] as String;
    final createdAt = json['created_at'] is String 
        ? DateTime.parse(json['created_at'] as String)
        : json['created_at'] as DateTime;
    final updatedAt = json['updated_at'] is String 
        ? DateTime.parse(json['updated_at'] as String)
        : DateTime.now(); // Default to now if not provided
    final subscriptionExpiry = json['subscription_expiry'] is String 
        ? DateTime.parse(json['subscription_expiry'] as String)
        : DateTime.now().add(Duration(days: 365)); // Default to 1 year from now
    
    return User(
      id: id,
      username: json['username'] as String,
      email: json['email'] as String,
      phoneNumber: json['phone_number'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
      subscriptionPlan: json['subscription_plan'] as String? ?? 'free',
      subscriptionExpiry: subscriptionExpiry,
    );
  }

  /// Converts a User instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'subscription_plan': subscriptionPlan,
      'subscription_expiry': subscriptionExpiry.toIso8601String(),
    };
  }

  /// Creates a copy of the user with specified attributes replaced
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? phoneNumber,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? subscriptionPlan,
    DateTime? subscriptionExpiry,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
    );
  }
}

/// Represents user authentication data
class AuthData {
  final String token;
  final DateTime expiry;
  final User user;

  AuthData({
    required this.token,
    required this.expiry,
    required this.user,
  });

  /// Creates an AuthData instance from a JSON map
  factory AuthData.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>? ?? json;
    // Handle both backend API response format and AppProvider format
    final expiry = json['expiry'] != null
        ? (json['expiry'] is String 
            ? DateTime.parse(json['expiry'] as String)
            : json['expiry'] as DateTime)
        : (json['created_at'] is String 
            ? DateTime.parse(json['created_at'] as String).add(Duration(hours: 24))
            : (json['created_at'] as DateTime).add(Duration(hours: 24)));
    return AuthData(
      token: json['token'] as String,
      expiry: expiry,
      user: User.fromJson(userJson),
    );
  }

  /// Converts an AuthData instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'expiry': expiry.toIso8601String(),
      'user': user.toJson(),
    };
  }

  /// Creates a copy of the auth data with specified attributes replaced
  AuthData copyWith({
    String? token,
    DateTime? expiry,
    User? user,
  }) {
    return AuthData(
      token: token ?? this.token,
      expiry: expiry ?? this.expiry,
      user: user ?? this.user,
    );
  }
}