class UserModel {
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? profilePhotoUrl;
  final bool isVerified;
  final DateTime registrationDate;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.profilePhotoUrl,
    required this.isVerified,
    required this.registrationDate,
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? profilePhotoUrl,
    bool? isVerified,
  }) {
    return UserModel(
      userId: this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      isVerified: isVerified ?? this.isVerified,
      registrationDate: this.registrationDate,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      profilePhotoUrl: json['profile_photo_url'],
      isVerified: json['is_verified'] ?? false,
      registrationDate: DateTime.parse(json['registration_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'profile_photo_url': profilePhotoUrl,
      'is_verified': isVerified,
      'registration_date': registrationDate.toIso8601String(),
    };
  }
}

class UserStats {
  final int completed;
  final int pending;
  final int upcoming;
  final int total;

  UserStats({
    required this.completed,
    required this.pending,
    required this.upcoming,
    required this.total,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      completed: json['completed'] ?? 0,
      pending: json['pending'] ?? 0,
      upcoming: json['upcoming'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}
