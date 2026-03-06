class UserModel {
  final String id;
  final String name;
  final String email;
  final bool fingerprintEnabled;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.fingerprintEnabled,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      fingerprintEnabled: json['fingerprintEnabled'] ?? false,
    );
  }

  UserModel copyWith({bool? fingerprintEnabled}) {
    return UserModel(
      id: id,
      name: name,
      email: email,
      fingerprintEnabled: fingerprintEnabled ?? this.fingerprintEnabled,
    );
  }
}
