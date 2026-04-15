import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _selectedTab = 0;

  static const List<_NotificationItem> _items = [
    _NotificationItem(
      title: 'طلب رحلة جديد',
      message: 'يوجد راكب قريب منك يطلب رحلة إلى حي التحرير، قم بالموافقة لبدء الرحلة.',
      timeLabel: 'الآن',
      isUnread: true,
      icon: Icons.local_taxi_rounded,
      iconBackground: Color(0xFF2B2615),
      iconColor: AppColors.accent,
    ),
    _NotificationItem(
      title: 'تم إيداع الأرباح',
      message: 'تم تحويل مبلغ 450 جنيه إلى حسابك البنكي بنجاح، شكرًا لمجهودك.',
      timeLabel: 'منذ ساعتين',
      isUnread: true,
      icon: Icons.account_balance_wallet_rounded,
      iconBackground: Color(0xFF162A20),
      iconColor: Color(0xFF41D97A),
    ),
    _NotificationItem(
      title: 'تحديث أمني',
      message: 'يرجى تحديث بيانات الهوية الوطنية الخاصة بك لتجنب توقف الحساب المؤقت.',
      timeLabel: 'أمس',
      isUnread: false,
      icon: Icons.error_rounded,
      iconBackground: Color(0xFF2A1717),
      iconColor: Color(0xFFFF7A7A),
    ),
    _NotificationItem(
      title: 'تقييم جديد ممتاز',
      message: 'حصلت على تقييم 5 نجوم من رحلتك الأخيرة، استمر بهذا الأداء الرائع.',
      timeLabel: 'أمس',
      isUnread: false,
      icon: Icons.star_rounded,
      iconBackground: Color(0xFF2B2615),
      iconColor: AppColors.accent,
    ),
  ];

  List<_NotificationItem> get _filteredItems {
    if (_selectedTab == 0) return _items;
    return _items.where((item) => !item.isUnread).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('التنبيهات'),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _NotificationsTab(
                        title: 'الكل',
                        isSelected: _selectedTab == 0,
                        onTap: () => setState(() => _selectedTab = 0),
                      ),
                    ),
                    Expanded(
                      child: _NotificationsTab(
                        title: 'غير مقروء',
                        isSelected: _selectedTab == 1,
                        onTap: () => setState(() => _selectedTab = 1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: _filteredItems.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _NotificationCard(item: _filteredItems[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsTab extends StatelessWidget {
  const _NotificationsTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 14,
            color: isSelected ? AppColors.accent : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final _NotificationItem item;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.timeLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (item.isUnread) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.message,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.isUnread,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
  });

  final String title;
  final String message;
  final String timeLabel;
  final bool isUnread;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
}
