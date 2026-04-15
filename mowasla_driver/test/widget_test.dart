import 'package:flutter_test/flutter_test.dart';
import 'package:mowasla_driver/app/app.dart';

void main() {
  testWidgets('shows splash content', (WidgetTester tester) async {
    await tester.pumpWidget(const MowaslaDriverApp());

    expect(find.text('...جاري التحميل'), findsOneWidget);
    expect(find.text('تجربه نقل فاخره في انتظارك'), findsOneWidget);
  });
}
