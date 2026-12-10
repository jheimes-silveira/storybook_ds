
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/views/theme.dart';

import '../model/tools_panel_model.dart';
import '../state/store.dart';
import 'tool_panel/tool_panel.dart';

/// The tool layout when the screen is large.
class DevicePreviewLargeLayout extends StatelessWidget {
  const DevicePreviewLargeLayout({
    super.key,
    required this.tools,
    required this.isRight,
  });

  final ToolsPanelModel tools;
  final bool isRight;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final toolbarTheme = context.select(
      (DevicePreviewStore store) => store.settings.toolbarTheme,
    );
    return Theme(
      data: toolbarTheme.asThemeData(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Localizations(
          locale: const Locale('en', 'US'),
          delegates: const [
            // ignore: deprecated_member_use
            GlobalMaterialLocalizations.delegate,
            // ignore: deprecated_member_use
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          child: SizedBox.expand(
            child: MediaQuery(
              data: mediaQuery.copyWith(
                padding: mediaQuery.padding.copyWith(left: 0, right: 0),
              ),
              child: ToolPanel(
                slivers: tools.tools,
                isRight: isRight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
