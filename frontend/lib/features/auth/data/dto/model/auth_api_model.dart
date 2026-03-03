import '../../../domain/entity/auth_entity.dart';

class AuthApiModel extends AuthEntity {
  const AuthApiModel({
    required super.id,
    required super.name,
    required super.email,
    required super.token,
  });

  factory AuthApiModel.fromJson(Map<String, dynamic> json) {
    return AuthApiModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      token: json['token'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'token': token};
  }
}
