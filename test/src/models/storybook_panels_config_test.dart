import 'package:flutter_test/flutter_test.dart';
import 'package:storybook_ds/storybook_ds.dart';

void main() {
  group('StorybookPanelsConfig', () {
    test(
      'CT-001: uses expected default values when imported from public barrel',
      () {
        const config = StorybookPanelsConfig();

        expect(config.fullScreen, isTrue);
        expect(config.leftPanelMinWidth, 200.0);
        expect(config.centerPreviewMinWidth, 240.0);
        expect(config.rightPanelMinWidth, 200.0);
        expect(config.leftPanelInitialRatio, isNull);
        expect(config.rightPanelInitialRatio, isNull);
        expect(config.leftPanelMaxWidth, isNull);
        expect(config.rightPanelMaxWidth, isNull);
        expect(config.leftPanelPreferredWidth, 360.0);
        expect(config.autoCollapseRightBelowWidth, 900.0);
      },
    );

    test('CT-002: copyWith updates provided fields and preserves structural equality', () {
      StorybookPanelsConfig buildBase(double leftMaxWidth) {
        return StorybookPanelsConfig(
          fullScreen: false,
          leftPanelInitialRatio: 0.22,
          rightPanelInitialRatio: 0.28,
          leftPanelMinWidth: 210.0,
          centerPreviewMinWidth: 260.0,
          rightPanelMinWidth: 220.0,
          leftPanelMaxWidth: leftMaxWidth,
          rightPanelMaxWidth: 420.0,
        );
      }

      final a = buildBase(400.0);
      final b = buildBase(400.0);

      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);

      final updated = a.copyWith(fullScreen: true, leftPanelMaxWidth: 450.0);

      expect(updated.fullScreen, isTrue);
      expect(updated.leftPanelMaxWidth, 450.0);
      expect(updated.leftPanelInitialRatio, 0.22);
      expect(updated.rightPanelInitialRatio, 0.28);
      expect(updated.leftPanelMinWidth, 210.0);
      expect(updated.centerPreviewMinWidth, 260.0);
      expect(updated.rightPanelMinWidth, 220.0);
      expect(updated.rightPanelMaxWidth, 420.0);
      expect(a == updated, isFalse);
    });

    test(
      'CT-003: accepts valid inclusive and strict boundary configurations',
      () {
        final cases =
            <
              ({
                String label,
                double leftMin,
                double centerMin,
                double rightMin,
                double? leftMax,
                double? rightMax,
                double? leftRatio,
                double? rightRatio,
              })
            >[
              (
                label: 'all min and max widths at 0.0',
                leftMin: 0.0,
                centerMin: 0.0,
                rightMin: 0.0,
                leftMax: 0.0,
                rightMax: 0.0,
                leftRatio: null,
                rightRatio: null,
              ),
              (
                label: 'maxWidth equal to minWidth on both sides',
                leftMin: 200.0,
                centerMin: 240.0,
                rightMin: 250.0,
                leftMax: 200.0,
                rightMax: 250.0,
                leftRatio: null,
                rightRatio: null,
              ),
              (
                label: 'initial ratios summing to 0.99',
                leftMin: 200.0,
                centerMin: 240.0,
                rightMin: 200.0,
                leftMax: null,
                rightMax: null,
                leftRatio: 0.49,
                rightRatio: 0.50,
              ),
              (
                label: 'only leftPanelInitialRatio at 0.99',
                leftMin: 200.0,
                centerMin: 240.0,
                rightMin: 200.0,
                leftMax: null,
                rightMax: null,
                leftRatio: 0.99,
                rightRatio: null,
              ),
              (
                label: 'only rightPanelInitialRatio at 0.01',
                leftMin: 200.0,
                centerMin: 240.0,
                rightMin: 200.0,
                leftMax: null,
                rightMax: null,
                leftRatio: null,
                rightRatio: 0.01,
              ),
            ];

        for (final testCase in cases) {
          final config = StorybookPanelsConfig(
            leftPanelMinWidth: testCase.leftMin,
            centerPreviewMinWidth: testCase.centerMin,
            rightPanelMinWidth: testCase.rightMin,
            leftPanelMaxWidth: testCase.leftMax,
            rightPanelMaxWidth: testCase.rightMax,
            leftPanelInitialRatio: testCase.leftRatio,
            rightPanelInitialRatio: testCase.rightRatio,
          );

          expect(
            config.leftPanelMinWidth,
            testCase.leftMin,
            reason: testCase.label,
          );
          expect(
            config.centerPreviewMinWidth,
            testCase.centerMin,
            reason: testCase.label,
          );
          expect(
            config.rightPanelMinWidth,
            testCase.rightMin,
            reason: testCase.label,
          );
          expect(
            config.leftPanelMaxWidth,
            testCase.leftMax,
            reason: testCase.label,
          );
          expect(
            config.rightPanelMaxWidth,
            testCase.rightMax,
            reason: testCase.label,
          );
          expect(
            config.leftPanelInitialRatio,
            testCase.leftRatio,
            reason: testCase.label,
          );
          expect(
            config.rightPanelInitialRatio,
            testCase.rightRatio,
            reason: testCase.label,
          );
        }
      },
    );

    test(
      'CT-004: rejects invalid constructor arguments with AssertionError',
      () {
        final invalidCases =
            <({String label, StorybookPanelsConfig Function() build})>[
              (
                label: 'negative leftPanelMinWidth',
                build: () => StorybookPanelsConfig(leftPanelMinWidth: -1.0),
              ),
              (
                label: 'negative centerPreviewMinWidth',
                build: () => StorybookPanelsConfig(centerPreviewMinWidth: -0.1),
              ),
              (
                label: 'NaN rightPanelMinWidth',
                build: () =>
                    StorybookPanelsConfig(rightPanelMinWidth: double.nan),
              ),
              (
                label: 'infinite leftPanelMinWidth',
                build: () =>
                    StorybookPanelsConfig(leftPanelMinWidth: double.infinity),
              ),
              (
                label: 'leftPanelMaxWidth smaller than leftPanelMinWidth',
                build: () => StorybookPanelsConfig(
                  leftPanelMinWidth: 200.0,
                  leftPanelMaxWidth: 199.9,
                ),
              ),
              (
                label: 'rightPanelMaxWidth smaller than rightPanelMinWidth',
                build: () => StorybookPanelsConfig(
                  rightPanelMinWidth: 200.0,
                  rightPanelMaxWidth: 150.0,
                ),
              ),
              (
                label: 'infinite leftPanelMaxWidth',
                build: () =>
                    StorybookPanelsConfig(leftPanelMaxWidth: double.infinity),
              ),
              (
                label: 'leftPanelInitialRatio equal to 0.0',
                build: () => StorybookPanelsConfig(leftPanelInitialRatio: 0.0),
              ),
              (
                label: 'leftPanelInitialRatio equal to 1.0',
                build: () => StorybookPanelsConfig(leftPanelInitialRatio: 1.0),
              ),
              (
                label: 'negative rightPanelInitialRatio',
                build: () =>
                    StorybookPanelsConfig(rightPanelInitialRatio: -0.2),
              ),
              (
                label: 'sum of initial ratios equal to 1.0',
                build: () => StorybookPanelsConfig(
                  leftPanelInitialRatio: 0.5,
                  rightPanelInitialRatio: 0.5,
                ),
              ),
              (
                label: 'sum of initial ratios greater than 1.0',
                build: () => StorybookPanelsConfig(
                  leftPanelInitialRatio: 0.6,
                  rightPanelInitialRatio: 0.5,
                ),
              ),
            ];

        for (final invalidCase in invalidCases) {
          expect(
            invalidCase.build,
            throwsA(isA<AssertionError>()),
            reason: invalidCase.label,
          );
        }
      },
    );

    test(
      'CT-005: copyWith rejects invalid combined state with AssertionError',
      () {
        const base = StorybookPanelsConfig(
          leftPanelMinWidth: 200.0,
          leftPanelMaxWidth: 300.0,
          leftPanelInitialRatio: 0.4,
          rightPanelInitialRatio: 0.3,
        );

        expect(
          () => base.copyWith(leftPanelMinWidth: 350.0),
          throwsA(isA<AssertionError>()),
        );
        expect(
          () => base.copyWith(rightPanelInitialRatio: 0.6),
          throwsA(isA<AssertionError>()),
        );
      },
    );
  });
}
