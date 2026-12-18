import 'package:material_ui/material_ui.dart';
import 'package:example/main.dart';
import 'package:example/shell/showroom_shell.dart';
import 'package:example/stories/showroom_story_registry.dart';
// ignore: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:trama_ui/trama_ui.dart';

void main() {
  testWidgets(
    'Showroom navega por mais de 3 stories sem exceção (cache LRU descarta antigas)',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const StorybookDemoApp());
      await tester.pumpAndSettle();

      final labels = showroomStories
          .where((e) => e.id != showroomStories.first.id)
          .map((e) => e.label)
          .toList();

      for (final label in labels) {
        final item = find.descendant(
          of: find.byType(TrSidebar),
          matching: find.text(label),
        );
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      }

      expect(find.byType(ShowroomShell), findsOneWidget);
    },
  );
}
