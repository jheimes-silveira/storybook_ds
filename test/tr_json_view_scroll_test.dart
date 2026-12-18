import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_json_view/trama_json_view.dart';

void main() {
  testWidgets(
    'TrJsonView.code inside flutter MaterialApp SingleChildScrollView',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(
                    height: 400,
                    child: ColoredBox(color: Colors.blue),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: TrJsonView.code(
                      code: "CustomCard(title: 'x')",
                      language: 'dart',
                      title: 'CustomCard',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(TrJsonView), findsOneWidget);
    },
  );
}
