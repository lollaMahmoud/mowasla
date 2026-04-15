import 'package:flutter/material.dart';

@immutable
class ProfileAccountData {
  const ProfileAccountData({
    required this.name,
    required this.phone,
    required this.email,
    required this.nationalId,
    required this.city,
    this.imagePath,
  });

  final String name;
  final String phone;
  final String email;
  final String nationalId;
  final String city;
  final String? imagePath;

  ProfileAccountData copyWith({
    String? name,
    String? phone,
    String? email,
    String? nationalId,
    String? city,
    String? imagePath,
  }) {
    return ProfileAccountData(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      nationalId: nationalId ?? this.nationalId,
      city: city ?? this.city,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

abstract final class ProfileAccountStore {
  static final ValueNotifier<ProfileAccountData> notifier =
      ValueNotifier<ProfileAccountData>(
        const ProfileAccountData(
          name: 'أحمد محمد',
          phone: '01012345678',
          email: 'ahmed.driver@mowasla.com',
          nationalId: '29801011234567',
          city: 'القاهرة',
        ),
      );

  static void updateFromApi(Map<String, dynamic> user) {
    notifier.value = notifier.value.copyWith(
      name: user['name']?.toString(),
      phone: user['phone']?.toString(),
      email: user['email']?.toString(),
      city: user['city']?.toString(),
    );
  }
}
