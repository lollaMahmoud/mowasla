import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/models/place.dart';
import '../../core/network/api_client.dart';

class DestinationPage extends StatelessWidget {
  const DestinationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DestinationBrowserPage(
      scope: 'inside',
      title: 'اختيار وجهة داخل المدينة',
    );
  }
}

class DestinationBrowserPage extends StatefulWidget {
  const DestinationBrowserPage({
    super.key,
    required this.scope,
    required this.title,
  });

  final String scope;
  final String title;

  @override
  State<DestinationBrowserPage> createState() => _DestinationBrowserPageState();
}

class _DestinationBrowserPageState extends State<DestinationBrowserPage> {
  final ApiClient _apiClient = ApiClient();
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _quickCategories = [
    'مطاعم',
    'كافيهات',
    'صيدليات',
    'مدارس',
    'بنوك',
    'سوبر ماركت',
    'مواقف',
    'بوابات',
  ];

  Timer? _debounce;
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedCategory;
  List<Place> _places = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rawQuery = _searchController.text.trim();
    final effectiveQuery = rawQuery.isNotEmpty ? rawQuery : _selectedCategory;

    if (effectiveQuery == null || effectiveQuery.trim().length < 2) {
      setState(() {
        _isLoading = false;
        _errorMessage = null;
        _places = const [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiClient.get(
        '',
        baseUrl: AppConfig.mapApiBaseUrl,
        query: {
          'route': 'search',
          'q': effectiveQuery,
        },
      );

      final data = response['data'];
      final results = data is Map<String, dynamic>
          ? data['results'] as List<dynamic>? ?? const []
          : const <dynamic>[];

      setState(() {
        _places = results
            .whereType<Map>()
            .map(
              (item) => Place.fromMapSearchResult(
                Map<String, dynamic>.from(item as Map),
                scope: widget.scope,
              ),
            )
            .toList();
        _isLoading = false;
      });
    } on ApiException catch (error) {
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  Future<void> _runCategorySearch(String category) async {
    setState(() {
      _selectedCategory = category;
      _searchController.text = category;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: _searchController.text.length),
      );
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final helperText = widget.scope == 'inside'
        ? 'ابحثي عن اسم مكان داخل الفيوم'
        : 'ابحثي عن وجهتك أو البوابة أو المدينة داخل نطاق الخدمة';

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020202),
        surfaceTintColor: Colors.transparent,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'ابحث عن المكان...',
                helperText: helperText,
                helperStyle: const TextStyle(color: Color(0xFF7E7E7E)),
                hintStyle: const TextStyle(color: Color(0xFF7E7E7E)),
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: const Color(0xFF181818),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0x55FF8A2B)),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _quickCategories
                  .map(
                    (category) => _CategoryChip(
                      label: category,
                      selected: _selectedCategory == category,
                      onTap: () => _runCategorySearch(category),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Builder(
              builder: (context) {
                if (_isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  );
                }

                if (_searchController.text.trim().length < 2) {
                  return Center(
                    child: Text(
                      'ابدأ بكتابة اسم الوجهة للبحث عبر خدمة الخرائط\n${AppConfig.mapApiBaseUrl}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, height: 1.6),
                    ),
                  );
                }

                if (_places.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد نتائج',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                  itemCount: _places.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final place = _places[index];
                    return InkWell(
                      onTap: () => Navigator.of(context).pop(place),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF181818),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2A2A2A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: Color(0xFFFF8A2B),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    place.name,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    place.category,
                                    style: const TextStyle(
                                      color: Color(0xFF999999),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: const Color(0xFFFF8A2B),
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: FontWeight.w700,
        ),
        backgroundColor: const Color(0xFF181818),
      ),
    );
  }
}
