import 'package:flutter/material.dart';

@immutable
class WalletData {
  const WalletData({
    required this.balance,
  });

  final double balance;

  WalletData copyWith({
    double? balance,
  }) {
    return WalletData(
      balance: balance ?? this.balance,
    );
  }
}

abstract final class WalletStore {
  static final ValueNotifier<WalletData> notifier =
      ValueNotifier<WalletData>(
        const WalletData(balance: 350.50),
      );
}
