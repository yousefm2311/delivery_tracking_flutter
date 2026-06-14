import 'package:delivery_tracking_flutter/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tracking screen renders shipment details', (tester) async {
    await tester.pumpWidget(const DeliveryTrackingApp());

    expect(find.text('H314315796'), findsOneWidget);
    expect(find.text('Diriyah, Riyadh'), findsOneWidget);
    expect(find.text('Jawhra, Jeddah'), findsOneWidget);
    expect(find.text('DailyFlutterUI'), findsOneWidget);
  });
}
