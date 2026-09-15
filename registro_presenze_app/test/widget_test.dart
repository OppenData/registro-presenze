import 'package:flutter_test/flutter_test.dart';
import 'package:registro_presenze_app/main.dart';

void main() {
  testWidgets('mostra la schermata di login', (WidgetTester tester) async {
    await tester.pumpWidget(const RegistroPresenzeApp());

    expect(find.text('Accesso'), findsOneWidget);
    expect(find.text('Registro Presenze'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
