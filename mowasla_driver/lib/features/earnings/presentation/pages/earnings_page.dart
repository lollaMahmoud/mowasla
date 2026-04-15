import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class EarningsPage extends StatefulWidget {
  const EarningsPage({
    super.key,
    this.initialTab = EarningsTab.daily,
  });

  final EarningsTab initialTab;

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  late EarningsTab _selectedTab;

  static const Map<EarningsTab, _EarningsSummary> _summaries = {
    EarningsTab.daily: _EarningsSummary(
      title: 'إجمالي أرباح اليوم',
      amount: '128.50',
      changeText: '+24% عن يوم أمس',
      tripsCount: '4 رحلة',
      workedHours: '8 ساعات',
      averagePerTrip: '32.1 جنيه',
      payoutHint: 'الرصيد المتاح للسحب: 128.50 جنيه',
    ),
    EarningsTab.weekly: _EarningsSummary(
      title: 'إجمالي أرباح الأسبوع',
      amount: '1500',
      changeText: '+18% عن الأسبوع الماضي',
      tripsCount: '42 رحلة',
      workedHours: '18 ساعة',
      averagePerTrip: '35.7 جنيه',
      payoutHint: 'الرصيد المتاح للسحب: 1500 جنيه',
    ),
    EarningsTab.monthly: _EarningsSummary(
      title: 'إجمالي أرباح الشهر',
      amount: '6200',
      changeText: '+12% عن الشهر الماضي',
      tripsCount: '168 رحلة',
      workedHours: '79 ساعة',
      averagePerTrip: '36.9 جنيه',
      payoutHint: 'الرصيد المتاح للسحب: 6200 جنيه',
    ),
  };

  static const Map<EarningsTab, List<_ActivityItem>> _activities = {
    EarningsTab.daily: [
      _ActivityItem(title: 'أرباح يوم الأحد', subtitle: '15 سبتمبر 2026 • 4 رحلات', amount: '245.00'),
      _ActivityItem(title: 'أرباح يوم السبت', subtitle: '14 سبتمبر 2026 • 3 رحلات', amount: '180.50'),
      _ActivityItem(title: 'أرباح يوم الجمعة', subtitle: '13 سبتمبر 2026 • 5 رحلات', amount: '390.00'),
    ],
    EarningsTab.weekly: [
      _ActivityItem(title: 'الأسبوع الحالي', subtitle: '10 سبتمبر 2026 • 42 رحلة', amount: '1500'),
      _ActivityItem(title: 'الأسبوع الماضي', subtitle: '3 سبتمبر 2026 • 39 رحلة', amount: '1275'),
      _ActivityItem(title: 'قبل أسبوعين', subtitle: '27 أغسطس 2026 • 35 رحلة', amount: '1180'),
    ],
    EarningsTab.monthly: [
      _ActivityItem(title: 'شهر سبتمبر', subtitle: '2026 • 168 رحلة', amount: '6200'),
      _ActivityItem(title: 'شهر أغسطس', subtitle: '2026 • 153 رحلة', amount: '5540'),
      _ActivityItem(title: 'شهر يوليو', subtitle: '2026 • 149 رحلة', amount: '5315'),
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _summaries[_selectedTab]!;
    final activities = _activities[_selectedTab]!;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('الأرباح'),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TabsBar(
                  selectedTab: _selectedTab,
                  onChanged: (tab) => setState(() => _selectedTab = tab),
                ),
                const SizedBox(height: 18),
                Text(
                  summary.title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'جنيه',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      summary.amount,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 34,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  summary.changeText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF2CCB77),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.payments_rounded,
                        iconColor: AppColors.accent,
                        value: summary.amount,
                        label: 'إجمالي الأرباح',
                        trailing: 'جنيه',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.local_taxi_rounded,
                        iconColor: AppColors.accent,
                        value: summary.tripsCount,
                        label: 'عدد الرحلات',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.schedule_rounded,
                        iconColor: AppColors.accent,
                        value: summary.workedHours,
                        label: 'ساعات العمل',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                   
                  
                    Text(
                      'النشاط الأخير',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                const Spacer(),
                     Text(
                      'عرض الكل',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...activities.map((activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ActivityCard(activity: activity),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum EarningsTab { daily, weekly, monthly }

class _TabsBar extends StatelessWidget {
  const _TabsBar({
    required this.selectedTab,
    required this.onChanged,
  });

  final EarningsTab selectedTab;
  final ValueChanged<EarningsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TabItem(
            title: 'يومي',
            isSelected: selectedTab == EarningsTab.daily,
            onTap: () => onChanged(EarningsTab.daily),
          ),
        ),
        Expanded(
          child: _TabItem(
            title: 'أسبوعي',
            isSelected: selectedTab == EarningsTab.weekly,
            onTap: () => onChanged(EarningsTab.weekly),
          ),
        ),
        Expanded(
          child: _TabItem(
            title: 'شهري',
            isSelected: selectedTab == EarningsTab.monthly,
            onTap: () => onChanged(EarningsTab.monthly),
          ),
        ),
      ],
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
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
            color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity});

  final _ActivityItem activity;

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
              color: AppColors.surfaceHigh,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_rounded,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${activity.amount} جنيه',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningsSummary {
  const _EarningsSummary({
    required this.title,
    required this.amount,
    required this.changeText,
    required this.tripsCount,
    required this.workedHours,
    required this.averagePerTrip,
    required this.payoutHint,
  });

  final String title;
  final String amount;
  final String changeText;
  final String tripsCount;
  final String workedHours;
  final String averagePerTrip;
  final String payoutHint;
}

class _ActivityItem {
  const _ActivityItem({
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  final String title;
  final String subtitle;
  final String amount;
}
