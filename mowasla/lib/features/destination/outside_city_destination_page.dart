import 'package:flutter/material.dart';

import 'destination_page.dart';

class OutsideCityDestinationPage extends StatelessWidget {
  const OutsideCityDestinationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DestinationBrowserPage(
      scope: 'outside',
      title: 'اختيار وجهة خارج المدينة',
    );
  }
}
