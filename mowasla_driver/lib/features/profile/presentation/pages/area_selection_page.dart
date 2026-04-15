import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import 'area_selection_store.dart';
import 'profile_account_store.dart';

class AreaSelectionPage extends StatefulWidget {
  const AreaSelectionPage({super.key});

  @override
  State<AreaSelectionPage> createState() => _AreaSelectionPageState();
}

class _AreaSelectionPageState extends State<AreaSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCity;

  static const List<_AreaGroup> _groups = [
    _AreaGroup(
      title: 'أماكن طبيعية مشهورة',
      cities: [
        _AreaCity(name: 'بحيرة قارون', subtitle: 'من أكبر البحيرات الطبيعية ومكان مشهور للغروب'),
        _AreaCity(name: 'وادي الريان', subtitle: 'شلالات ومناظر طبيعية من أشهر أماكن الفيوم'),
        _AreaCity(name: 'وادي الحيتان', subtitle: 'موقع تراث عالمي وفيه حفريات حيتان قديمة'),
        _AreaCity(name: 'محمية وادي الريان', subtitle: 'محمية طبيعية فيها طيور وحيوانات نادرة'),
        _AreaCity(name: 'جبل المدورة', subtitle: 'مكان تصوير رائع بجوار وادي الريان'),
      ],
    ),
    _AreaGroup(
      title: 'أماكن أثرية وتاريخية',
      cities: [
        _AreaCity(name: 'هرم هوارة', subtitle: 'من آثار الفراعنة القديمة في الفيوم'),
        _AreaCity(name: 'هرم اللاهون', subtitle: 'هرم تاريخي مهم جدًا'),
        _AreaCity(name: 'قصر قارون', subtitle: 'معبد أثري قديم جدًا'),
        _AreaCity(name: 'مدينة كرانيس الأثرية', subtitle: 'مدينة رومانية قديمة'),
      ],
    ),
    _AreaGroup(
      title: 'أماكن فسح وخروج',
      cities: [
        _AreaCity(name: 'قرية تونس', subtitle: 'فنون وخزف وكافيهات ومناظر طبيعية جميلة'),
        _AreaCity(name: 'حديقة الحيوان بالفيوم', subtitle: 'مناسبة للعائلات والأطفال'),
        _AreaCity(name: 'سواقي الفيوم', subtitle: 'رمز مشهور في وسط المدينة'),
      ],
    ),
    _AreaGroup(
      title: 'أماكن مميزة للتصوير والهدوء',
      cities: [
        _AreaCity(name: 'شواطئ بحيرة قارون', subtitle: 'هدوء وإطلالات جميلة على البحيرة'),
        _AreaCity(name: 'الكثبان الرملية في وادي الريان', subtitle: 'منطقة مميزة للتصوير والاسترخاء'),
        _AreaCity(name: 'الطرق الزراعية حول قرية تونس', subtitle: 'مناظر هادئة وطبيعة مفتوحة'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCity = AreaSelectionStore.notifier.value;
  }

  List<_AreaGroup> get _filteredGroups {
    final query = _searchController.text.trim();
    if (query.isEmpty) return _groups;

    return _groups
        .map((group) {
          final filteredCities = group.cities.where((city) {
            return city.name.contains(query) || city.subtitle.contains(query);
          }).toList();

          return _AreaGroup(title: group.title, cities: filteredCities);
        })
        .where((group) => group.cities.isNotEmpty)
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _saveSelection() {
    AreaSelectionStore.notifier.value = _selectedCity;
    ProfileAccountStore.notifier.value = ProfileAccountStore.notifier.value
        .copyWith(city: _selectedCity);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredGroups = _filteredGroups;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('اختيار المنطقة'),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن مدينة أو منطقة',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
                  children: [
                    for (final group in filteredGroups) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          group.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      for (final city in group.cities) ...[
                        _AreaTile(
                          city: city,
                          selected: _selectedCity == city.name,
                          onTap: () => setState(() => _selectedCity = city.name),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saveSelection,
                    child: const Text('حفظ التغييرات'),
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

class _AreaTile extends StatelessWidget {
  const _AreaTile({
    required this.city,
    required this.selected,
    required this.onTap,
  });

  final _AreaCity city;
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
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.accent : AppColors.textSecondary,
                    width: 1.5,
                  ),
                  color: selected
                      ? AppColors.accent.withValues(alpha: 0.14)
                      : Colors.transparent,
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      city.subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaGroup {
  const _AreaGroup({
    required this.title,
    required this.cities,
  });

  final String title;
  final List<_AreaCity> cities;
}

class _AreaCity {
  const _AreaCity({
    required this.name,
    required this.subtitle,
  });

  final String name;
  final String subtitle;
}
