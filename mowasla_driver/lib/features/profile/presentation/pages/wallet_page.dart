import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import 'suspended_account_page.dart';
import 'wallet_store.dart';
import 'wallet_top_up_page.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('المحفظة'),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const NotificationsPage(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(999),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'الرصيد الحالي',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontSize: 14,
                          color: AppColors.background.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<WalletData>(
                        valueListenable: WalletStore.notifier,
                        builder: (context, walletData, _) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'جنيه',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontSize: 18,
                                  color: AppColors.background,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                walletData.balance.toStringAsFixed(2),
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: AppColors.background,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) => const WalletTopUpPage(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              label: const Text(
                                'شحن المحفظة',
                                style: TextStyle(fontSize: 13),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.background,
                                foregroundColor: AppColors.textPrimary,
                                minimumSize: const Size.fromHeight(46),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) =>
                                        const SuspendedAccountPage(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.account_balance_wallet_rounded,
                              ),
                              label: const Text('تسوية المديونية'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.background,
                                side: BorderSide(
                                  color: AppColors.background.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                                backgroundColor: AppColors.background.withValues(
                                  alpha: 0.06,
                                ),
                                minimumSize: const Size.fromHeight(46),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      'المستحقات المعلقة',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'عرض الكل',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 14,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const _WalletDueCard(),
                const SizedBox(height: 20),
                Text(
                  'آخر العمليات',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const _WalletHistoryCard(
                  amount: '150.00+',
                  title: 'شحن رصيد - مدى',
                  subtitle: '14 أكتوبر 2023، 10:30 ص',
                  status: 'مكتمل',
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: Color(0xFF44D17A),
                  iconBackground: Color(0xFF162A20),
                ),
                const SizedBox(height: 10),
                const _WalletHistoryCard(
                  amount: '12.50-',
                  title: 'رسوم الخدمة، رحلة 8765',
                  subtitle: '13 أكتوبر 2023، 09:15 ص',
                  status: 'مكتمل',
                  icon: Icons.local_taxi_rounded,
                  iconColor: Color(0xFFFF7A7A),
                  iconBackground: Color(0xFF2A1717),
                ),
                const SizedBox(height: 10),
                const _WalletHistoryCard(
                  amount: '85.00-',
                  title: 'تسوية مديونية',
                  subtitle: '12 أكتوبر 2023، 04:45 م',
                  status: 'قيد المراجعة',
                  icon: Icons.history_rounded,
                  iconColor: AppColors.textSecondary,
                  iconBackground: Color(0xFF242424),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletDueCard extends StatelessWidget {
  const _WalletDueCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF2B2615),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.watch_later_rounded,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'رحلة رقم 8821',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'منذ ساعتين',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '45.00 جنيه',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'قيد المراجعة',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletHistoryCard extends StatelessWidget {
  const _WalletHistoryCard({
    required this.amount,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String amount;
  final String title;
  final String subtitle;
  final String status;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$amount جنيه',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: status == 'مكتمل'
                      ? const Color(0xFF17311F)
                      : AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: status == 'مكتمل'
                        ? const Color(0xFF44D17A)
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
