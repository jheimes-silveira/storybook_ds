import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/src/models/model/attribute_model.dart';
import 'package:storybook_ds/storybook_ds.dart';

/// Monta um [Storybook] completo com [DevicePreview] (largura desktop).
Future<FullStorybookHarnessState> pumpFullStorybook(
  WidgetTester tester, {
  required List<AttributeModel> attributes,
  VoidCallback? onBuildComponent,
}) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  late FullStorybookHarnessState capturedState;
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pt', 'BR'), Locale('en')],
      locale: const Locale('pt', 'BR'),
      home: FullStorybookHarness(
        attributes: attributes,
        onBuildComponent: onBuildComponent,
        onStateReady: (state) => capturedState = state,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return capturedState;
}

/// Abre a aba de código do Storybook (layout com [TabBar]).
Future<void> openStorybookCodeTab(WidgetTester tester) async {
  final codeTab = find.descendant(
    of: find.byType(TabBar),
    matching: find.text('Código gerado'),
  );
  if (codeTab.evaluate().isNotEmpty) {
    await tester.tap(codeTab);
  } else {
    await tester.tap(find.byType(Tab).at(1));
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

class FullStorybookHarness extends StatefulWidget {
  const FullStorybookHarness({
    super.key,
    required this.attributes,
    this.onBuildComponent,
    this.onStateReady,
  });

  final List<AttributeModel> attributes;
  final VoidCallback? onBuildComponent;
  final void Function(FullStorybookHarnessState state)? onStateReady;

  @override
  FullStorybookHarnessState createState() => FullStorybookHarnessState();
}

class FullStorybookHarnessState extends Storybook<FullStorybookHarness> {
  @override
  void initState() {
    super.initState();
    widget.onStateReady?.call(this);
  }

  @override
  String get title => 'Full Storybook Test';

  @override
  String get nameObjectInDisplay => 'TestComponent';

  @override
  List<AttributeModel> get attributes => widget.attributes;

  @override
  OnBuildExtraAttributesConfigCustom? get extraAttributesConfigCustom => null;

  @override
  Widget buildComponentWidget(BuildContext context) {
    widget.onBuildComponent?.call();
    final titleVal = getWhereAttribut('title');
    return Scaffold(
      body: Center(
        child: Text('title=$titleVal'),
      ),
    );
  }
}
