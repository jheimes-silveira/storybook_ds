import 'package:example/theme/showroom_theme_preset.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/storybook_ds.dart';
import 'package:trama_ui/trama_ui.dart';

void main() {
  group('ShowroomThemePreset e buildShowroomThemeBundle', () {
    test(
      'CT-001: buildShowroomThemeBundle gera 6 combinações completas com TrTheme, StorybookTheme e StorybookToolPanelTheme coerentes ao brightness',
      () {
        expect(ShowroomThemePreset.values.length, equals(3));

        for (final preset in ShowroomThemePreset.values) {
          for (final brightness in const [Brightness.light, Brightness.dark]) {
            final bundle = buildShowroomThemeBundle(preset, brightness);

            expect(bundle.preset, equals(preset));
            expect(bundle.brightness, equals(brightness));
            expect(bundle.themeData.brightness, equals(brightness));
            expect(bundle.themeData.extension<TrTheme>(), isNotNull);
            expect(bundle.themeData.extension<StorybookTheme>(), isNotNull);

            final bgColor = bundle.toolPanelTheme.backgroundColor;
            expect(bgColor, isNotNull);
            expect(bgColor, isNot(equals(bundle.toolPanelTheme.textColor)));

            if (brightness == Brightness.light) {
              expect(bgColor!.computeLuminance(), greaterThan(0.5));
            } else {
              expect(bgColor!.computeLuminance(), lessThan(0.5));
            }
          }
        }
      },
    );

    test(
      'CT-002: Presets possuem paletas primárias distintas entre si em modo claro e escuro e alteram cores ao trocar brightness',
      () {
        final lightPrimaries = <Color>{};
        final darkPrimaries = <Color>{};

        for (final preset in ShowroomThemePreset.values) {
          final bundleLight = buildShowroomThemeBundle(
            preset,
            Brightness.light,
          );
          final bundleDark = buildShowroomThemeBundle(preset, Brightness.dark);

          lightPrimaries.add(bundleLight.themeData.colorScheme.primary);
          darkPrimaries.add(bundleDark.themeData.colorScheme.primary);

          expect(
            bundleLight.toolPanelTheme.backgroundColor,
            isNot(equals(bundleDark.toolPanelTheme.backgroundColor)),
          );
          expect(
            bundleLight.themeData.extension<StorybookTheme>(),
            isNot(equals(bundleDark.themeData.extension<StorybookTheme>())),
          );
        }

        expect(lightPrimaries.length, equals(3));
        expect(darkPrimaries.length, equals(3));
      },
    );
  });
}
