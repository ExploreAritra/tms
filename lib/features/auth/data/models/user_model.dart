import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends User {
  const UserModel({
    required String id,
    required String email,
    required String name,
    required String userType,
    String? companyName,
    String? phone,
    DateTime? createdAt,
  }) : super(
          id: id,
          email: email,
          name: name,
          userType: userType,
          companyName: companyName,
          phone: phone,
          createdAt: createdAt,
        );

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      name: user.name,
      userType: user.userType,
      companyName: user.companyName,
      phone: user.phone,
      createdAt: user.createdAt,
    );
  }
}

// Note: Run `flutter pub run build_runner build` to generate the .g.dart file
