import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/delivery_item.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/simple_city_map.dart';
import '../../../auth/data/driver_session_store.dart';

class DeliveryRequestsPage extends StatefulWidget {
  const DeliveryRequestsPage({super.key});

  @override
  State<DeliveryRequestsPage> createState() => _DeliveryRequestsPageState();
}

class _DeliveryRequestsPageState extends State<DeliveryRequestsPage> {
  final ApiClient _apiClient = ApiClient();
  final TextEditingController _searchController = TextEditingController();

  int _selectedTab = 0;
  bool _isLoading = true;
  String? _errorMessage;
  List<DeliveryItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _loadDeliveries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDeliveries() async {
    final token = await DriverSessionStore.token();
    if (token == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'لا توجد جلسة سائق';
      });
      return;
    }

    final status = switch (_selectedTab) {
      0 => 'available',
      1 => 'in_progress',
      _ => 'completed',
    };

    try {
      final response = await _apiClient.get(
        '/deliveries',
        token: token,
        query: {
          'status': status,
          if (_searchController.text.trim().isNotEmpty)
            'query': _searchController.text.trim(),
        },
      );

      setState(() {
        _items = (response['deliveries'] as List<dynamic>)
            .map((item) => DeliveryItem.fromJson(item as Map<String, dynamic>))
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('طلبات التوصيل')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              Expanded(child: _Tab(title: 'المتاحة', selected: _selectedTab == 0, onTap: () {
                setState(() => _selectedTab = 0);
                _loadDeliveries();
              })),
              Expanded(child: _Tab(title: 'قيد التنفيذ', selected: _selectedTab == 1, onTap: () {
                setState(() => _selectedTab = 1);
                _loadDeliveries();
              })),
              Expanded(child: _Tab(title: 'المكتملة', selected: _selectedTab == 2, onTap: () {
                setState(() => _selectedTab = 2);
                _loadDeliveries();
              })),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (_) => _loadDeliveries(),
            decoration: const InputDecoration(
              hintText: 'ابحث عن طلب توصيل...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 14),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Center(child: Text(_errorMessage!))
          else if (_items.isEmpty)
            const Center(child: Text('لا توجد طلبات توصيل في هذا التصنيف'))
          else
            ..._items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (item.status == 'completed') ...[
                        SimpleCityMap(
                          height: 140,
                          points: const [
                            SimpleMapPoint(
                              x: 0.28,
                              y: 0.36,
                              color: Colors.green,
                              icon: Icons.inventory_2_rounded,
                            ),
                            SimpleMapPoint(
                              x: 0.74,
                              y: 0.62,
                              color: Colors.redAccent,
                              icon: Icons.location_on_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('من: ${item.pickupName}', textAlign: TextAlign.right),
                      const SizedBox(height: 6),
                      Text('إلى: ${item.dropoffName}', textAlign: TextAlign.right),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: Text(item.weightText)),
                          Text(
                            '${item.price.toStringAsFixed(0)} جنيه',
                            style: const TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {},
                        child: const Text('تقديم عرض سعر'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? AppColors.accent : AppColors.textSecondary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
