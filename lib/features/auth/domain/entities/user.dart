import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String userType; // OEM or SUPPLIER
  final String? companyName;
  final String? phone;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.userType,
    this.companyName,
    this.phone,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        userType,
        companyName,
        phone,
        createdAt,
      ];
}
