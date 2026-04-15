import 'dart:io';

import 'package:flutter/material.dart';

class ProfileState extends ChangeNotifier {
  ProfileState._();

  static final ProfileState instance = ProfileState._();

  String _name = 'user';
  String _phone = '+20 5XXXXXXXX';
  String _email = 'user@mowsla.app';
  String _city = 'الفيوم';
  String? _imagePath;
  double _walletBalance = 150.00;

  String get name => _name;
  String get phone => _phone;
  String get email => _email;
  String get city => _city;
  String? get imagePath => _imagePath;
  File? get imageFile => _imagePath == null ? null : File(_imagePath!);
  double get walletBalance => _walletBalance;

  void updateFromApi(Map<String, dynamic> user) {
    _name = (user['name'] as String?)?.trim().isNotEmpty == true
        ? user['name'] as String
        : _name;
    _phone = (user['phone'] as String?)?.trim().isNotEmpty == true
        ? user['phone'] as String
        : _phone;
    _email = (user['email'] as String?)?.trim().isNotEmpty == true
        ? user['email'] as String
        : _email;
    _city = (user['city'] as String?)?.trim().isNotEmpty == true
        ? user['city'] as String
        : _city;
    _walletBalance = (user['wallet_balance'] as num?)?.toDouble() ?? _walletBalance;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String phone,
    required String email,
    required String city,
  }) {
    _name = name.trim().isEmpty ? 'user' : name.trim();
    _phone = phone.trim().isEmpty ? '+20 5XXXXXXXX' : phone.trim();
    _email = email.trim().isEmpty ? 'user@mowsla.app' : email.trim();
    _city = city.trim().isEmpty ? 'الفيوم' : city.trim();
    notifyListeners();
  }

  void updateImage(String path) {
    _imagePath = path;
    notifyListeners();
  }

  void addToWallet(double amount) {
    if (amount <= 0) {
      return;
    }

    _walletBalance += amount;
    notifyListeners();
  }

  bool deductFromWallet(double amount) {
    if (amount <= 0 || _walletBalance < amount) {
      return false;
    }

    _walletBalance -= amount;
    notifyListeners();
    return true;
  }
}

