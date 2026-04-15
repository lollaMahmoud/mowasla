import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  final ImagePicker _imagePicker = ImagePicker();

  final List<_DocumentItem> _documents = [
    const _DocumentItem(
      title: 'صورة البطاقة الشخصية',
      icon: Icons.badge_rounded,
    ),
    const _DocumentItem(
      title: 'رخصة القيادة',
      icon: Icons.workspace_premium_rounded,
    ),
    const _DocumentItem(
      title: 'رخصة المركبة',
      icon: Icons.directions_car_filled_rounded,
    ),
    const _DocumentItem(
      title: 'صورة شخصية',
      icon: Icons.account_circle_rounded,
    ),
  ];

  Future<void> _pickDocument(int index) async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null || !mounted) return;
    setState(() {
      _documents[index] = _documents[index].copyWith(filePath: image.path);
    });
  }

  void _previewDocument(String path) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.surface,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('رفع المستندات'),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'يرجى تحميل المستندات المطلوبة',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تأكد من أن جميع الصور واضحة وصالحة للمتابعة في عملية التسجيل كسائق في مواصلة.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'قائمة المستندات',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _documents.length; i++) ...[
                  _DocumentCard(
                    item: _documents[i],
                    onUpload: () => _pickDocument(i),
                    onPreview: _documents[i].filePath == null
                        ? null
                        : () => _previewDocument(_documents[i].filePath!),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.info_rounded,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'نصيحة للتصوير',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'يرجى التأكد من وجود إضاءة جيدة عند تصوير المستندات وعدم وجود انعكاسات ضوئية تحجب البيانات.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم إرسال المستندات'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('إرسال للمراجعة'),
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

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.item,
    required this.onUpload,
    this.onPreview,
  });

  final _DocumentItem item;
  final VoidCallback onUpload;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUploaded = item.filePath != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Column(
            children: [
              _SquareActionButton(
                icon: isUploaded ? Icons.edit_rounded : Icons.upload_rounded,
                onTap: onUpload,
              ),
              if (onPreview != null) ...[
                const SizedBox(height: 8),
                _SquareActionButton(
                  icon: Icons.visibility_rounded,
                  onTap: onPreview!,
                  dark: true,
                ),
              ],
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'الحالة: ${isUploaded ? 'تم الرفع' : 'مطلوب'}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isUploaded
                            ? const Color(0xFF44D17A)
                            : const Color(0xFFD94141),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF2B2615),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: AppColors.accent, size: 20),
          ),
        ],
      ),
    );
  }
}

class _SquareActionButton extends StatelessWidget {
  const _SquareActionButton({
    required this.icon,
    required this.onTap,
    this.dark = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: dark ? AppColors.surfaceHigh : AppColors.accent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: dark ? AppColors.textPrimary : AppColors.background,
        ),
      ),
    );
  }
}

class _DocumentItem {
  const _DocumentItem({
    required this.title,
    required this.icon,
    this.filePath,
  });

  final String title;
  final IconData icon;
  final String? filePath;

  _DocumentItem copyWith({
    String? title,
    IconData? icon,
    String? filePath,
  }) {
    return _DocumentItem(
      title: title ?? this.title,
      icon: icon ?? this.icon,
      filePath: filePath ?? this.filePath,
    );
  }
}
