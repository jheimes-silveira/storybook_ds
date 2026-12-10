// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/src/device_preview/state/state.dart';
import 'package:storybook_ds/src/device_preview/views/theme.dart';

void main() {
  group('DevicePreview ThemeData cache', () {
    test(
      'CT-001: asThemeData returns cached identical ThemeData instances per variant',
      () {
        for (final variant in DevicePreviewBackgroundThemeData.values) {
          final first = variant.asThemeData();
          final second = variant.asThemeData();
          expect(identical(first, second), isTrue);
        }

        final bgDark = DevicePreviewBackgroundThemeData.dark.asThemeData();
        final bgLight = DevicePreviewBackgroundThemeData.light.asThemeData();
        expect(identical(bgDark, bgLight), isFalse);
        expect(bgDark.brightness, Brightness.dark);
        expect(bgLight.brightness, Brightness.light);

        for (final variant in DevicePreviewToolBarThemeData.values) {
          final first = variant.asThemeData();
          final second = variant.asThemeData();
          expect(identical(first, second), isTrue);
        }

        final toolbarDark = DevicePreviewToolBarThemeData.dark.asThemeData();
        final toolbarLight = DevicePreviewToolBarThemeData.light.asThemeData();
        expect(identical(toolbarDark, toolbarLight), isFalse);
        expect(toolbarDark.brightness, Brightness.dark);
        expect(toolbarLight.brightness, Brightness.light);
      },
    );
  });
}
