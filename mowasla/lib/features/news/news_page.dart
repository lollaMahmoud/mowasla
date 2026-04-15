import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../notifications/notifications_page.dart';
import 'news_details_page.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  static const List<String> _filters = [
    'الكل',
    'الأخبار المحلية',
    'عروض خاصة',
    'المقالات',
  ];

  static const List<NewsArticle> _articles = [
    NewsArticle(
      title: 'تعديل مسارات الحافلات في المنطقة المركزية',
      subtitle:
          'أعلنت مواصلة عن تحديث المسارات داخل المنطقة المركزية لتسهيل الوصول وتقليل زمن الانتظار في الأوقات المزدحمة.',
      details:
          'شهدت المنطقة المركزية هذا الأسبوع إعادة تنظيم لمسارات الحافلات بهدف تخفيف الازدحام وتحسين تجربة التنقل اليومي. وتشمل التعديلات زيادة عدد نقاط التوقف القريبة من المناطق الحيوية، مع تحسين توقيتات الانطلاق والوصول. كما أوضحت مواصلة أن هذه الخطوة تأتي ضمن خطة تطوير أوسع لتسهيل الحركة داخل المدينة وتقليل وقت الرحلة للمستخدمين.',
      buttonLabel: 'اقرأ التفاصيل',
      category: 'الأخبار المحلية',
      icon: Icons.directions_bus_filled_rounded,
      imageTint: Color(0xFFB88700),
    ),
    NewsArticle(
      title: 'خصومات حصرية لمستخدمي تطبيق مواصلة',
      subtitle:
          'استمتع الآن بخصومات فورية على الرحلات اليومية داخل المدينة عند الحجز من خلال التطبيق خلال هذا الأسبوع.',
      details:
          'أطلقت مواصلة عرضًا جديدًا يمنح المستخدمين خصومات حصرية على الرحلات اليومية عند الحجز من خلال التطبيق. العرض يشمل عددًا من المسارات الأكثر استخدامًا داخل المدينة، مع إمكانية الاستفادة منه في أوقات الذروة وخارجها. وتهدف الحملة إلى تشجيع الاستخدام اليومي للتطبيق وتقديم تجربة نقل أكثر توفيرًا للمستخدمين الحاليين والجدد.',
      buttonLabel: 'اقرأ التفاصيل',
      category: 'عروض خاصة',
      icon: Icons.discount_rounded,
      imageTint: Color(0xFF6B4F00),
    ),
    NewsArticle(
      title: 'إطلاق خدمة النقل الترددي لموسم الشتاء',
      subtitle:
          'خدمة جديدة تربط المناطق السكنية بالمحاور والمواقف الحيوية لتقليل الزحام وتحسين تجربة التنقل اليومي.',
      details:
          'أعلنت مواصلة عن إطلاق خدمة النقل الترددي لموسم الشتاء لتوفير خطوط أكثر انتظامًا بين المناطق السكنية والمواقف والمحاور الرئيسية. وتم تصميم الخدمة الجديدة لتقليل فترات الانتظار وتحسين الربط بين وسائل النقل المختلفة. كما تتضمن الخطة متابعة دورية لمعدلات الاستخدام من أجل تطوير المسارات وتقديم خدمة أكثر مرونة للمستخدمين.',
      buttonLabel: 'اقرأ التفاصيل',
      category: 'المقالات',
      icon: Icons.train_rounded,
      imageTint: Color(0xFF3E3A2A),
    ),
  ];

  String _selectedFilter = _filters.first;

  List<NewsArticle> get _filteredArticles {
    if (_selectedFilter == 'الكل') {
      return _articles;
    }

    return _articles
        .where((article) => article.category == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredArticles = _filteredArticles;

    return Column(
      children: [
        AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const Text(
            'أخبار مواصلة',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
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
              child: _newsTopIcon(Icons.notifications_rounded),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: _newsTopIcon(Icons.menu_rounded),
            ),
          ],
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = _filters[index];
              final isSelected = filter == _selectedFilter;

              return GestureDetector(
                onTap: () => setState(() => _selectedFilter = filter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFF8A2B)
                        : const Color(0xFF181818),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF8A2B)
                          : const Color(0xFF2A2A2A),
                    ),
                  ),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.black : const Color(0xFFB7B7B7),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: filteredArticles.isEmpty
              ? const Center(
                  child: Text(
                    'لا توجد أخبار في هذا القسم',
                    style: TextStyle(
                      color: Color(0xFFB7B7B7),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: filteredArticles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final article = filteredArticles[index];
                    return _NewsArticleCard(article: article);
                  },
                ),
        ),
      ],
    );
  }

  Widget _newsTopIcon(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B1B),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x22FF8A2B)),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

class _NewsArticleCard extends StatelessWidget {
  const _NewsArticleCard({
    required this.article,
  });

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A2A2A)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: SizedBox(
              height: 178,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      article.imageTint.withValues(alpha: 0.55),
                      BlendMode.overlay,
                    ),
                    child: Image.asset(
                      AppAssets.mapTexture,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x11000000), Color(0x99000000)],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Icon(
                      article.icon,
                      color: const Color(0xFFFF8A2B),
                      size: 68,
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC111111),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        article.category,
                        style: const TextStyle(
                          color: Color(0xFFFF8A2B),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  article.title,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  article.subtitle,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Color(0xFFB8B8B8),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => NewsDetailsPage(article: article),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8A2B),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'اقرأ التفاصيل',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NewsArticle {
  const NewsArticle({
    required this.title,
    required this.subtitle,
    required this.details,
    required this.buttonLabel,
    required this.category,
    required this.icon,
    required this.imageTint,
  });

  final String title;
  final String subtitle;
  final String details;
  final String buttonLabel;
  final String category;
  final IconData icon;
  final Color imageTint;
}

