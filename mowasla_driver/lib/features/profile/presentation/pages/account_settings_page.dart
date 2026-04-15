import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import 'profile_account_store.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _nationalIdController;
  late final TextEditingController _cityController;

  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final data = ProfileAccountStore.notifier.value;
    _nameController = TextEditingController(text: data.name);
    _phoneController = TextEditingController(text: data.phone);
    _emailController = TextEditingController(text: data.email);
    _nationalIdController = TextEditingController(text: data.nationalId);
    _cityController = TextEditingController(text: data.city);
    _imagePath = data.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nationalIdController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null || !mounted) return;
    setState(() => _imagePath = image.path);
  }

  void _saveChanges() {
    ProfileAccountStore.notifier.value = ProfileAccountStore.notifier.value
        .copyWith(
          name: _nameController.text.trim().isEmpty
              ? ProfileAccountStore.notifier.value.name
              : _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          nationalId: _nationalIdController.text.trim(),
          city: _cityController.text.trim(),
          imagePath: _imagePath,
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
          title: const Text('إعدادات حسابي'),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 108,
                        height: 108,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.accent, width: 2.5),
                        ),
                        child: ClipOval(
                          child: _imagePath == null
                              ? Container(
                                  color: const Color(0xFFF2EEE6),
                                  child: const Icon(
                                    Icons.person_rounded,
                                    size: 52,
                                    color: Color(0xFF7C715D),
                                  ),
                                )
                              : Image.file(
                                  File(_imagePath!),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: InkWell(
                          onTap: _pickProfileImage,
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 28,
                            height: 28,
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
                              size: 14,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _pickProfileImage,
                  child: const Text('تعديل الصورة'),
                ),
                const SizedBox(height: 8),
                _FormLabel(title: 'الاسم الكامل'),
                const SizedBox(height: 8),
                TextField(controller: _nameController),
                const SizedBox(height: 16),
                _FormLabel(title: 'رقم الهاتف'),
                const SizedBox(height: 8),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _FormLabel(title: 'البريد الإلكتروني'),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                _FormLabel(title: 'الرقم القومي'),
                const SizedBox(height: 8),
                TextField(
                  controller: _nationalIdController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _FormLabel(title: 'المدينة'),
                const SizedBox(height: 8),
                TextField(controller: _cityController),
                const SizedBox(height: 22),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saveChanges,
                    child: const Text('حفظ التعديلات'),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'يمكنك تعديل بياناتك وصورتك الشخصية في أي وقت، وسيتم تحديثها مباشرة في الملف الشخصي.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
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

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
