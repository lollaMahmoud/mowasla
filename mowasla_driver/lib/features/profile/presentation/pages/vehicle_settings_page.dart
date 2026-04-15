import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import 'vehicle_settings_store.dart';

class VehicleSettingsPage extends StatefulWidget {
  const VehicleSettingsPage({super.key});

  @override
  State<VehicleSettingsPage> createState() => _VehicleSettingsPageState();
}

class _VehicleSettingsPageState extends State<VehicleSettingsPage> {
  final ImagePicker _imagePicker = ImagePicker();

  late int _vehicleTypeIndex;
  late int _serviceRangeIndex;
  late final TextEditingController _plateController;
  late final TextEditingController _modelController;
  late final TextEditingController _colorController;

  String? _vehicleFrontImagePath;
  String? _vehicleBackImagePath;
  String? _vehicleLicenseImagePath;

  @override
  void initState() {
    super.initState();
    final data = VehicleSettingsStore.notifier.value;
    _vehicleTypeIndex = data.vehicleTypeIndex;
    _serviceRangeIndex = data.serviceRangeIndex;
    _plateController = TextEditingController(text: data.plateNumber);
    _modelController = TextEditingController(text: data.model);
    _colorController = TextEditingController(text: data.color);
    _vehicleFrontImagePath = data.vehicleFrontImagePath;
    _vehicleBackImagePath = data.vehicleBackImagePath;
    _vehicleLicenseImagePath = data.vehicleLicenseImagePath;
  }

  @override
  void dispose() {
    _plateController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(_VehicleUploadType type) async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null || !mounted) return;

    setState(() {
      switch (type) {
        case _VehicleUploadType.front:
          _vehicleFrontImagePath = image.path;
          break;
        case _VehicleUploadType.back:
          _vehicleBackImagePath = image.path;
          break;
        case _VehicleUploadType.license:
          _vehicleLicenseImagePath = image.path;
          break;
      }
    });
  }

  void _saveChanges() {
    VehicleSettingsStore.notifier.value =
        VehicleSettingsStore.notifier.value.copyWith(
          vehicleTypeIndex: _vehicleTypeIndex,
          serviceRangeIndex: _serviceRangeIndex,
          plateNumber: _plateController.text.trim(),
          model: _modelController.text.trim(),
          color: _colorController.text.trim(),
          vehicleFrontImagePath: _vehicleFrontImagePath,
          vehicleBackImagePath: _vehicleBackImagePath,
          vehicleLicenseImagePath: _vehicleLicenseImagePath,
        );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('إعداد المركبة'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            children: [
              Text(
                'نوع المركبة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              _SegmentedSelector(
                items: const ['ملاكي', 'سكوتر'],
                selectedIndex: _vehicleTypeIndex,
                onChanged: (index) {
                  setState(() => _vehicleTypeIndex = index);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'رقم اللوحة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _plateController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.confirmation_number_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'موديل المركبة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _modelController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.directions_car_filled_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'لون المركبة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _colorController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.palette_rounded),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'صور المركبة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              _UploadImageCard(
                title: 'صورة المركبة من الأمام',
                subtitle: 'ارفع صورة واضحة لواجهة المركبة.',
                icon: Icons.directions_car_filled_rounded,
                imagePath: _vehicleFrontImagePath,
                onTap: () => _pickImage(_VehicleUploadType.front),
              ),
              const SizedBox(height: 10),
              _UploadImageCard(
                title: 'صورة المركبة من الخلف',
                subtitle: 'ارفع صورة واضحة لخلفية المركبة.',
                icon: Icons.directions_car_rounded,
                imagePath: _vehicleBackImagePath,
                onTap: () => _pickImage(_VehicleUploadType.back),
              ),
              const SizedBox(height: 10),
              _UploadImageCard(
                title: 'صورة رخصة المركبة',
                subtitle: 'ارفع صورة واضحة لرخصة المركبة.',
                icon: Icons.description_rounded,
                imagePath: _vehicleLicenseImagePath,
                onTap: () => _pickImage(_VehicleUploadType.license),
              ),
              const SizedBox(height: 18),
              Text(
                'نطاق الخدمة',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _RangeOptionCard(
                      title: 'خارج المدينة',
                      icon: Icons.location_on_outlined,
                      selected: _serviceRangeIndex == 0,
                      onTap: () => setState(() => _serviceRangeIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _RangeOptionCard(
                      title: 'داخل المدينة',
                      icon: Icons.location_city_rounded,
                      selected: _serviceRangeIndex == 1,
                      onTap: () => setState(() => _serviceRangeIndex = 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  child: const Text('حفظ البيانات'),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'بالضغط على حفظ سيتم تحديث بيانات المركبة وصورها داخل حسابك.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _VehicleUploadType { front, back, license }

class _SegmentedSelector extends StatelessWidget {
  const _SegmentedSelector({
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final selected = selectedIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(index),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: selected ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  items[index],
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: selected
                        ? AppColors.background
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _UploadImageCard extends StatelessWidget {
  const _UploadImageCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? imagePath;
  final VoidCallback onTap;

  bool get _hasValidImage {
    if (imagePath == null || imagePath!.trim().isEmpty) {
      return false;
    }

    return File(imagePath!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = _hasValidImage;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 82,
                  height: 82,
                  color: const Color(0xFF2B2615),
                  child: hasImage
                      ? Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return Icon(
                              icon,
                              color: AppColors.accent,
                              size: 30,
                            );
                          },
                        )
                      : Icon(
                          icon,
                          color: AppColors.accent,
                          size: 30,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hasImage ? 'تم اختيار الصورة' : 'لم يتم رفع صورة بعد',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: hasImage
                            ? const Color(0xFF44D17A)
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(
                hasImage ? Icons.edit_rounded : Icons.upload_rounded,
                size: 18,
              ),
              label: Text(hasImage ? 'تعديل الصورة' : 'رفع صورة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeOptionCard extends StatelessWidget {
  const _RangeOptionCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.accent
                            : AppColors.textSecondary,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.accent,
                            size: 20,
                          )
                        : null,
                  ),
                  const Spacer(),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2615),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: AppColors.accent, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
