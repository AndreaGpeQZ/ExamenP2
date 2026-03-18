import 'package:flutter_test/flutter_test.dart';

import 'package:loginsupa/main.dart';

void main() {
  testWidgets('Muestra pantalla de configuracion sin llaves',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Configura Supabase para iniciar'), findsOneWidget);
    expect(find.textContaining('flutter run --dart-define'), findsOneWidget);
  });
}
