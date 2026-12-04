import 'package:country_state_city_pro_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo app starts with the basic picker', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await tester.pump();
    expect(find.text('Country State City Pro'), findsOneWidget);
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('State'), findsOneWidget);
    expect(find.text('City'), findsOneWidget);
  });
}
