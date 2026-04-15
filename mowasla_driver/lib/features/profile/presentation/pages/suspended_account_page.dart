import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';

class SuspendedAccountPage extends StatefulWidget {
  const SuspendedAccountPage({super.key});

  @override
  State<SuspendedAccountPage> createState() => _SuspendedAccountPageState();
}

class _SuspendedAccountPageState extends State<SuspendedAccountPage> {
  final ImagePicker _imagePicker = ImagePicker();
  _PaymentMethod _selectedMethod = _PaymentMethod.vodafoneCash;
  XFile? _receiptImage;

  Future<void> _pickReceiptImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null || !mounted) return;
    setState(() => _receiptImage = image);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
  
    return Directionality(
      textDirection: TextDirection.rtl,  
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('حساب السائق'),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 118,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                        ),
                        child: Stack(
                          children: [
                            const Center(
                              child: Icon(
                                Icons.account_circle_rounded,
                                size: 72,
                                color: Color(0xFF666666),
                              ),
                            ),
                            PositionedDirectional(
                              top: 12,
                              end: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD94141),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'موقوف مؤقتًا',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                        child: Column(
                          children: [
                            Text(
                              'حسابك موقوف مؤقتًا',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'يرجى سداد المبلغ المستحق لتتمكن من استقبال طلبات الرحلات من جديد وتفعيل حسابك.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B220C),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF5B4515)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المبالغ المتأخرة',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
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
                            '150.00',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'طرق الدفع المتاحة',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                _PaymentMethodCard(
                  title: 'فودافون كاش',
                  subtitle: '01012345678',
                  leadingIcon: Icons.account_balance_wallet_rounded,
                  trailingIcon: Icons.phone_android_rounded,
                  selected: _selectedMethod == _PaymentMethod.vodafoneCash,
                  onTap: () {
                    setState(() => _selectedMethod = _PaymentMethod.vodafoneCash);
                  },
                ),
                const SizedBox(height: 10),
                _PaymentMethodCard(
                  title: 'إنستا باي',
                  subtitle: 'mowasla@instapay',
                  leadingIcon: Icons.account_balance_wallet_rounded,
                  trailingIcon: Icons.bolt_rounded,
                  selected: _selectedMethod == _PaymentMethod.instapay,
                  onTap: () {
                    setState(() => _selectedMethod = _PaymentMethod.instapay);
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'تأكيد الدفع',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: _pickReceiptImage,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _receiptImage == null
                            ? AppColors.border
                            : AppColors.accent,
                      ),
                    ),
                    child: Column(
                      children: [
                        if (_receiptImage == null) ...[
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B2615),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.accent,
                              size: 26,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ارفع إيصال السداد',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اضغط هنا لفتح معرض الصور واختيار صورة واضحة لإيصال السداد.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ] else ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              File(_receiptImage!.path),
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'تم اختيار الإيصال بنجاح',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اضغط مرة أخرى لتغيير الصورة المختارة.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _receiptImage == null
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('إرسال الإيصال'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _PaymentMethod { vodafoneCash, instapay }

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.title,
    required this.subtitle,
    required this.leadingIcon,
    required this.trailingIcon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData leadingIcon;
  final IconData trailingIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF2B2615),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(leadingIcon, color: AppColors.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.accent.withValues(alpha: 0.18)
                      : const Color(0xFF24192A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  selected ? Icons.radio_button_checked_rounded : trailingIcon,
                  color: selected ? AppColors.accent : const Color(0xFFE65AC2),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
