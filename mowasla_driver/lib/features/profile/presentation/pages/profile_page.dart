import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../auth/presentation/pages/login_page.dart';
import 'account_settings_page.dart';
import 'area_selection_page.dart';
import 'documents_page.dart';
import 'invoices_page.dart';
import 'offers_rewards_page.dart';
import 'profile_account_store.dart';
import 'support_page.dart';
import 'vehicle_settings_page.dart';
import 'wallet_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notificationsExpanded = false;
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        title: Text(
          'الملف الشخصي',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValueListenableBuilder<ProfileAccountData>(
                valueListenable: ProfileAccountStore.notifier,
                builder: (context, profileData, _) {
                  return Center(
                    child: Stack(
                      children: [
                        Container(
                          width: 98,
                          height: 98,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.accent,
                              width: 2.5,
                            ),
                          ),
                          child: ClipOval(
                            child: profileData.imagePath == null
                                ? Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFFF2EEE6),
                                          Color(0xFFC6BB9E),
                                        ],
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.park_rounded,
                                      size: 44,
                                      color: Color(0xFF4D5C3B),
                                    ),
                                  )
                                : Image.file(
                                    File(profileData.imagePath!),
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 13,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<ProfileAccountData>(
                valueListenable: ProfileAccountStore.notifier,
                builder: (context, profileData, _) {
                  return Text(
                    profileData.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2214),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '4.8 تقييم السائق',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  Expanded(
                    child: _ProfileStatCard(
                      value: '1,234',
                      label: 'رحلة',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      value: '4.8',
                      label: 'التقييم',
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      value: '298',
                      label: 'عميل',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SectionTitle(title: 'إعدادات الحساب'),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'إعدادات حسابي',
                icon: Icons.person_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const AccountSettingsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'بيانات المركبة',
                icon: Icons.directions_car_filled_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const VehicleSettingsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'المستندات',
                icon: Icons.description_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const DocumentsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'الفواتير',
                icon: Icons.receipt_long_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const InvoicesPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _SectionTitle(title: 'التطبيقات والنظام'),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'المنطقة',
                icon: Icons.map_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const AreaSelectionPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'إعدادات الإشعارات',
                icon: Icons.notifications_rounded,
                trailing: Icon(
                  _notificationsExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                ),
                onTap: () {
                  setState(
                    () => _notificationsExpanded = !_notificationsExpanded,
                  );
                },
              ),
              if (_notificationsExpanded) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تفعيل الإشعارات',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _notificationsEnabled
                                  ? 'سيصلك تنبيه عند وجود طلبات أو تحديثات جديدة'
                                  : 'لن تصلك أي إشعارات حتى تعيد تشغيلها',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Switch(
                        value: _notificationsEnabled,
                        activeThumbColor: AppColors.background,
                        activeTrackColor: AppColors.accent,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: AppColors.border,
                        onChanged: (value) {
                          setState(() => _notificationsEnabled = value);
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'المحفظة',
                icon: Icons.account_balance_wallet_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const WalletPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _SectionTitle(title: 'الدعم والقانونية'),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'الدعم الفني',
                icon: Icons.headset_mic_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const SupportPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ProfileMenuTile(
                title: 'العروض والمكافآت',
                icon: Icons.card_giftcard_rounded,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const OffersRewardsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final shouldLogout = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: const Text('تأكيد تسجيل الخروج'),
                          content: const Text('هل تريد تسجيل الخروج؟'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('إلغاء'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('تسجيل الخروج'),
                            ),
                          ],
                        );
                      },
                    );

                    if (shouldLogout != true) return;
                    if (!context.mounted) return;

                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute<void>(
                        builder: (context) => const LoginPage(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  label: Text(
                    'تسجيل الخروج',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(0xFFFF6A6A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A1010),
                    foregroundColor: const Color(0xFFFF6A6A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        textAlign: TextAlign.start,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary.withValues(alpha: 0.75),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.title,
    required this.icon,
    this.trailing,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: AppColors.background,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              trailing ??
                  const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
