import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/models/driver_offer.dart';
import '../../core/models/place.dart';
import '../../core/models/ride_summary.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/primary_action_button.dart';
import '../auth/data/rider_session_store.dart';
import '../destination/destination_page.dart';
import '../destination/outside_city_destination_page.dart';
import '../nav_bar/rider_bottom_nav_bar.dart';
import '../news/news_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import 'ride_request_flow_page.dart';

class RiderHomePage extends StatefulWidget {
  const RiderHomePage({super.key});

  @override
  State<RiderHomePage> createState() => _RiderHomePageState();
}

class _RiderHomePageState extends State<RiderHomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeTab(),
      const NewsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                child: KeyedSubtree(
                  key: ValueKey(_currentIndex),
                  child: pages[_currentIndex],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: RiderBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

enum _TripTypeOption {
  oneWay('ذهاب فقط'),
  roundTrip('ذهاب وعودة'),
  multiStop('اكثر من جهه');

  const _TripTypeOption(this.label);

  final String label;
}

class _HomeTabState extends State<_HomeTab> {
  final ApiClient _apiClient = ApiClient();
  final TextEditingController _tripDetailsController = TextEditingController();

  bool _insideCity = true;
  bool _payWithWallet = false;
  bool _isGettingCurrentLocation = false;
  bool _isSubmittingRide = false;
  int _vehicleType = 1;
  _TripTypeOption _selectedTripType = _TripTypeOption.oneWay;
  Place? _selectedDestination;
  String? _currentLocationLabel;
  double? _pickupLat;
  double? _pickupLng;

  @override
  void dispose() {
    _tripDetailsController.dispose();
    super.dispose();
  }

  Future<void> _pickDestination() async {
    final selectedPlace = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => _insideCity
            ? const DestinationPage()
            : const OutsideCityDestinationPage(),
      ),
    );

    if (selectedPlace != null && mounted) {
      setState(() => _selectedDestination = selectedPlace);
    }
  }

  Future<void> _handleCurrentLocationTap() async {
    if (_isGettingCurrentLocation) {
      return;
    }

    setState(() => _isGettingCurrentLocation = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('فعلي خدمة الموقع من الجهاز أولاً');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage('تم رفض صلاحية الموقع');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage('صلاحية الموقع مرفوضة نهائيًا من إعدادات الجهاز');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      _pickupLat = position.latitude;
      _pickupLng = position.longitude;

      String label =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final parts = <String>[
            if ((place.street ?? '').trim().isNotEmpty) place.street!.trim(),
            if ((place.subLocality ?? '').trim().isNotEmpty)
              place.subLocality!.trim(),
            if ((place.locality ?? '').trim().isNotEmpty)
              place.locality!.trim(),
          ];

          if (parts.isNotEmpty) {
            label = parts.join('، ');
          }
        }
      } catch (_) {}

      if (!mounted) {
        return;
      }

      setState(() => _currentLocationLabel = label);
    } catch (_) {
      _showMessage('ماقدرناش نحدد موقعك الحالي دلوقتي');
    } finally {
      if (mounted) {
        setState(() => _isGettingCurrentLocation = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _searchForRide() async {
    final pickup = _currentLocationLabel?.trim();
    final token = await RiderSessionStore.token();

    if (token == null || token.isEmpty) {
      _showMessage('سجل الدخول أولاً');
      return;
    }
    if (pickup == null || pickup.isEmpty || _pickupLat == null || _pickupLng == null) {
      _showMessage('حدد موقعك الحالي الأول');
      return;
    }
    if (_selectedDestination == null) {
      _showMessage('حدد وجهتك أولاً');
      return;
    }

    setState(() => _isSubmittingRide = true);

    try {
      final response = await _apiClient.post(
        '/rides',
        token: token,
        body: {
          'pickup_name': pickup,
          'pickup_lat': _pickupLat,
          'pickup_lng': _pickupLng,
          'destination_name': _selectedDestination!.name,
          'destination_lat': _selectedDestination!.latitude,
          'destination_lng': _selectedDestination!.longitude,
          'inside_city': _insideCity,
          'trip_type': _selectedTripType.label,
          'vehicle_type': _vehicleType == 1 ? 'ملاكي' : 'سكوتر',
          'payment_method': _payWithWallet ? 'المحفظة' : 'كاش',
          'trip_details': _tripDetailsController.text.trim(),
        },
      );

      final requestData = RideRequestData(
        ride: RideSummary.fromJson(response['ride'] as Map<String, dynamic>),
        pickup: pickup,
        destination: _selectedDestination!.name,
        tripDetails: _tripDetailsController.text.trim(),
        insideCity: _insideCity,
        oneWay: _selectedTripType == _TripTypeOption.oneWay,
        tripTypeLabel: _selectedTripType.label,
        vehicleLabel: _vehicleType == 1 ? 'ملاكي' : 'سكوتر',
        paymentLabel: _payWithWallet ? 'المحفظة' : 'كاش',
        driverOffers: (response['driver_offers'] as List<dynamic>)
            .map((item) => DriverOffer.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

      if (!mounted) {
        return;
      }

      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => RideRequestFlowPage(requestData: requestData),
        ),
      );
    } on ApiException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmittingRide = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
      children: [
        AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const Text(
            'مواصلة',
            style: TextStyle(
              color: Color(0xFFFF8A2B),
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsPage(),
                  ),
                );
              },
              child: _circleIcon(Icons.notifications_rounded),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: _circleIcon(Icons.menu_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF161616),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x22FF8A2B)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _toggleButton(
                  label: 'خارج المدينة',
                  selected: !_insideCity,
                  onTap: () => setState(() {
                    _insideCity = false;
                    _selectedDestination = null;
                  }),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _toggleButton(
                  label: 'داخل المدينة',
                  selected: _insideCity,
                  onTap: () => setState(() {
                    _insideCity = true;
                    _selectedDestination = null;
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'نوع المركبة',
            style: TextStyle(
              color: Color(0xFFFF8A2B),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _vehicleCard(
                label: 'سكوتر',
                icon: Icons.two_wheeler_rounded,
                selected: _vehicleType == 0,
                onTap: () => setState(() => _vehicleType = 0),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _vehicleCard(
                label: 'ملاكي',
                icon: Icons.directions_car_filled_rounded,
                selected: _vehicleType == 1,
                onTap: () => setState(() => _vehicleType = 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'طريقة الدفع',
            style: TextStyle(
              color: Color(0xFFFF8A2B),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _vehicleCard(
                label: 'الدفع كاش',
                icon: Icons.payments_rounded,
                selected: !_payWithWallet,
                onTap: () => setState(() => _payWithWallet = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _vehicleCard(
                label: 'الدفع من المحفظة',
                icon: Icons.account_balance_wallet_rounded,
                selected: _payWithWallet,
                onTap: () => setState(() => _payWithWallet = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              _tripType(
                label: 'ذهاب فقط',
                selected: _selectedTripType == _TripTypeOption.oneWay,
                onTap: () => setState(
                  () => _selectedTripType = _TripTypeOption.oneWay,
                ),
              ),
              const SizedBox(width: 16),
              _tripType(
                label: 'ذهاب وعودة',
                selected: _selectedTripType == _TripTypeOption.roundTrip,
                onTap: () => setState(
                  () => _selectedTripType = _TripTypeOption.roundTrip,
                ),
              ),
              const SizedBox(width: 16),
              _tripType(
                label: 'اكثر من وجهه',
                selected: _selectedTripType == _TripTypeOption.multiStop,
                onTap: () => setState(
                  () => _selectedTripType = _TripTypeOption.multiStop,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _LocationInput(
          icon: Icons.my_location_rounded,
          hint: _currentLocationLabel ?? 'موقعك الحالي',
          isLoading: _isGettingCurrentLocation,
          onTap: _handleCurrentLocationTap,
        ),
        const SizedBox(height: 12),
        _LocationInput(
          icon: Icons.location_on_rounded,
          hint: _selectedDestination?.name ?? 'وجهتك؟',
          onTap: _pickDestination,
        ),
        const SizedBox(height: 12),
        _EditableLocationInput(
          icon: Icons.segment_rounded,
          hint: 'إضافة تفاصيل الرحلة (اختياري)',
          controller: _tripDetailsController,
        ),
        const SizedBox(height: 22),
        PrimaryActionButton(
          label: _isSubmittingRide ? 'جارٍ إنشاء الطلب...' : 'ابحث عن مواصلة',
          icon: Icons.search_rounded,
          expanded: true,
          onPressed: _isSubmittingRide ? () {} : () => _searchForRide(),
        ),
      ],
    );
  }

  Widget _toggleButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFF8A2B) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.black : const Color(0xFFB7B7B7),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _vehicleCard({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2A1708) : const Color(0xFF181818),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFFFF8A2B)
                : const Color(0xFF2A2A2A),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: selected
                  ? const Color(0xFFFF8A2B)
                  : const Color(0xFF7C7C7C),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFFB7B7B7),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tripType({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected
                  ? const Color(0xFFFF8A2B)
                  : const Color(0xFF232323),
              border: Border.all(
                color: selected
                    ? const Color(0xFFFF8A2B)
                    : const Color(0xFF4B4B4B),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: selected ? 1 : 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B1B),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x22FF8A2B)),
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }
}

class _LocationInput extends StatelessWidget {
  const _LocationInput({
    required this.icon,
    required this.hint,
    this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String hint;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF181818),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF2A2A2A)),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFFF8A2B)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hint,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF7E7E7E),
                    fontSize: 16,
                  ),
                ),
              ),
              if (isLoading) ...[
                const SizedBox(width: 10),
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFFF8A2B),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EditableLocationInput extends StatelessWidget {
  const _EditableLocationInput({
    required this.icon,
    required this.hint,
    required this.controller,
  });

  final IconData icon;
  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF181818),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFF8A2B)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Color(0xFF7E7E7E),
                  fontSize: 16,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
