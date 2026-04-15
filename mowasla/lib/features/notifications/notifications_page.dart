import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const List<_OfferCardData> _offers = [
    _OfferCardData(
      tag: 'خصم اليوم',
      title: 'خصم 35% على أول رحلة صباحية',
      subtitle: 'استخدم العرض قبل الساعة 11 صباحًا واستمتع برحلة أوفر داخل المدينة.',
      accent: Color(0xFFFF8A2B),
      icon: Icons.wb_sunny_rounded,
    ),
    _OfferCardData(
      tag: 'عرض الأسبوع',
      title: 'رحلتان بسعر رحلة ونصف',
      subtitle: 'عند حجز رحلتين في نفس اليوم، يتم تطبيق خصم إضافي تلقائي على الثانية.',
      accent: Color(0xFFF59E0B),
      icon: Icons.local_offer_rounded,
    ),
    _OfferCardData(
      tag: 'حصري',
      title: 'كاش باك لمحفظتك بعد كل 5 رحلات',
      subtitle: 'كل خمس رحلات مكتملة تضيف لك رصيدًا مباشرًا داخل المحفظة في التطبيق.',
      accent: Color(0xFFEAB308),
      icon: Icons.account_balance_wallet_rounded,
    ),
    _OfferCardData(
      tag: 'خارج المدينة',
      title: 'تخفيض خاص على الرحلات الطويلة',
      subtitle: 'خصم ثابت على الوجهات خارج المدينة لفترة محدودة مع أولوية في الحجز.',
      accent: Color(0xFFD97706),
      icon: Icons.map_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020202),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              centerTitle: true,
              title: const Text(
                'الإشعارات والعروض',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF332400), Color(0xFF141414)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0x22FF8A2B)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'عروض مختارة لك',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Color(0xFFFF8A2B),
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'تابع أحدث التخفيضات والتنبيهات المهمة الخاصة برحلاتك ومزايا التطبيق.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Color(0xFFB8B8B8),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ..._offers.map((offer) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _OfferCard(offer: offer),
                )),
          ],
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
  });

  final _OfferCardData offer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF252525)),
        boxShadow: [
          BoxShadow(
            color: offer.accent.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: offer.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                offer.icon,
                color: offer.accent,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: offer.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      offer.tag,
                      style: TextStyle(
                        color: offer.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    offer.title,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    offer.subtitle,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Color(0xFFB7B7B7),
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferCardData {
  const _OfferCardData({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
  });

  final String tag;
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
}

