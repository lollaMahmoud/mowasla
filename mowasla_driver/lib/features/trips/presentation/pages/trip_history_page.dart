import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/driver_session_store.dart';

class TripHistoryPage extends StatefulWidget {
  const TripHistoryPage({super.key});

  @override
  State<TripHistoryPage> createState() => _TripHistoryPageState();
}

class _TripHistoryPageState extends State<TripHistoryPage> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _rides = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final token = await DriverSessionStore.token();
    if (token == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'لا توجد جلسة سائق';
      });
      return;
    }

    try {
      final response = await _apiClient.get('/rides/history', token: token);
      setState(() {
        _rides = (response['rides'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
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
      appBar: AppBar(title: const Text('سجل الرحلات')),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_errorMessage != null)
              Center(child: Text(_errorMessage!))
            else if (_rides.isEmpty)
              const Center(child: Text('لا توجد رحلات في السجل حتى الآن'))
            else
              ..._rides.map(
                (ride) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ride['status'].toString(),
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('من: ${ride['pickup_name']}', textAlign: TextAlign.right),
                        const SizedBox(height: 6),
                        Text('إلى: ${ride['destination_name']}', textAlign: TextAlign.right),
                        const SizedBox(height: 10),
                        Text(
                          '${(ride['estimated_fare'] as num).toStringAsFixed(0)} جنيه',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
