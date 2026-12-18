import 'package:material_ui/material_ui.dart';

/// Teclado virtual visual para o device preview, com layout responsivo e
/// contraste alto. Preserva semântica de insets do [VirtualKeyboard] do
/// `device_frame`.
class StorybookVirtualKeyboard extends StatelessWidget {
  const StorybookVirtualKeyboard({
    super.key,
    required this.child,
    this.isEnabled = false,
    this.isDarkMode = false,
    this.transitionDuration = const Duration(milliseconds: 400),
  });

  static const double minHeight = 214;

  static MediaQueryData mediaQuery(MediaQueryData mediaQuery) {
    final insets = EdgeInsets.only(
      bottom: minHeight + mediaQuery.padding.bottom,
    );
    return mediaQuery.copyWith(
      viewInsets: insets,
      viewPadding: mediaQuery.viewPadding,
      padding: mediaQuery.padding.copyWith(bottom: 0),
    );
  }

  final bool isEnabled;
  final Widget child;
  final bool isDarkMode;
  final Duration transitionDuration;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: MediaQuery(
            data: !isEnabled
                ? mediaQuery
                : StorybookVirtualKeyboard.mediaQuery(mediaQuery),
            child: child,
          ),
        ),
        Positioned(
          bottom: -1,
          left: -1,
          right: -1,
          child: AnimatedCrossFade(
            firstChild: const SizedBox(),
            secondChild: _StorybookKeyboardBody(
              height: minHeight,
              isDarkMode: isDarkMode,
            ),
            crossFadeState: isEnabled
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: transitionDuration,
          ),
        ),
      ],
    );
  }
}

class _StorybookKeyboardBody extends StatelessWidget {
  const _StorybookKeyboardBody({
    required this.height,
    required this.isDarkMode,
  });

  final double height;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final width = mediaQuery.size.width;
    final hPad = _clamp(width * 0.02, 6, 12);
    final radius = _clamp(width * 0.018, 6, 8);
    final iconSize = _clamp(width * 0.048, 18, 20);

    final colors = isDarkMode
        ? const _KeyboardColors(
            background: Color(0xFF202124),
            letterKey: Color(0xFF3C4043),
            letterText: Color(0xFFFFFFFF),
            functionKey: Color(0xFF2B2D30),
            functionText: Color(0xFFE8EAED),
          )
        : const _KeyboardColors(
            background: Color(0xFFE5E7EB),
            letterKey: Color(0xFFFFFFFF),
            letterText: Color(0xFF111827),
            functionKey: Color(0xFF9CA3AF),
            functionText: Color(0xFF111827),
          );

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Container(
          height: height + mediaQuery.padding.bottom,
          padding: EdgeInsets.only(
            left: mediaQuery.padding.left + hPad,
            right: mediaQuery.padding.right + hPad,
            bottom: mediaQuery.padding.bottom,
          ),
          color: colors.background,
          clipBehavior: Clip.none,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxH = constraints.maxHeight;
              var rowGap = _clamp(width * 0.01, 5, 8);
              var keyHeight = _clamp(width * 0.085, 34, 42);
              const rowCount = 4;
              const gapCount = 3;

              while (keyHeight * rowCount + rowGap * gapCount > maxH &&
                  keyHeight > 30) {
                keyHeight -= 1;
              }
              while (keyHeight * rowCount + rowGap * gapCount > maxH &&
                  rowGap > 3) {
                rowGap -= 1;
              }
              if (keyHeight * rowCount + rowGap * gapCount > maxH) {
                keyHeight = ((maxH - rowGap * gapCount) / rowCount).clamp(
                  28.0,
                  42.0,
                );
              }

              final fontSize = _clamp(keyHeight * 0.42, 14, 18);
              final keyGap = _clamp(width * 0.012, 3, 7);

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _letterRow(
                    letters: const [
                      'Q',
                      'W',
                      'E',
                      'R',
                      'T',
                      'Y',
                      'U',
                      'I',
                      'O',
                      'P',
                    ],
                    keyGap: keyGap,
                    keyHeight: keyHeight,
                    radius: radius,
                    fontSize: fontSize,
                    colors: colors,
                  ),
                  SizedBox(height: rowGap),
                  _letterRow(
                    letters: const [
                      'A',
                      'S',
                      'D',
                      'F',
                      'G',
                      'H',
                      'J',
                      'K',
                      'L',
                    ],
                    keyGap: keyGap,
                    keyHeight: keyHeight,
                    radius: radius,
                    fontSize: fontSize,
                    colors: colors,
                    sideInsetFlex: 5,
                  ),
                  SizedBox(height: rowGap),
                  _thirdRow(
                    keyGap: keyGap,
                    keyHeight: keyHeight,
                    radius: radius,
                    fontSize: fontSize,
                    iconSize: iconSize,
                    colors: colors,
                  ),
                  SizedBox(height: rowGap),
                  _bottomRow(
                    gap: keyGap,
                    keyHeight: keyHeight,
                    radius: radius,
                    fontSize: fontSize,
                    iconSize: iconSize,
                    colors: colors,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _letterRow({
    required List<String> letters,
    required double keyGap,
    required double keyHeight,
    required double radius,
    required double fontSize,
    required _KeyboardColors colors,
    int sideInsetFlex = 0,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (sideInsetFlex > 0) SizedBox(width: keyHeight * 0.35),
        for (var i = 0; i < letters.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: i < letters.length - 1 ? keyGap : 0,
              ),
              child: _letterKey(
                letters[i],
                keyHeight,
                radius,
                fontSize,
                colors,
              ),
            ),
          ),
        if (sideInsetFlex > 0) SizedBox(width: keyHeight * 0.35),
      ],
    );
  }

  Widget _thirdRow({
    required double keyGap,
    required double keyHeight,
    required double radius,
    required double fontSize,
    required double iconSize,
    required _KeyboardColors colors,
  }) {
    const letters = ['Z', 'X', 'C', 'V', 'B', 'N', 'M'];
    return Row(
      children: [
        Expanded(
          flex: 13,
          child: Padding(
            padding: EdgeInsets.only(right: keyGap),
            child: _functionKey(
              Icon(Icons.keyboard_capslock, size: iconSize),
              keyHeight,
              radius,
              colors,
            ),
          ),
        ),
        for (var i = 0; i < letters.length; i++)
          Expanded(
            flex: 10,
            child: Padding(
              padding: EdgeInsets.only(
                right: i < letters.length - 1 ? keyGap : 0,
              ),
              child: _letterKey(
                letters[i],
                keyHeight,
                radius,
                fontSize,
                colors,
              ),
            ),
          ),
        Expanded(
          flex: 13,
          child: _functionKey(
            Icon(Icons.backspace, size: iconSize),
            keyHeight,
            radius,
            colors,
          ),
        ),
      ],
    );
  }

  Widget _bottomRow({
    required double gap,
    required double keyHeight,
    required double radius,
    required double fontSize,
    required double iconSize,
    required _KeyboardColors colors,
  }) {
    Widget flexKey(int flex, Widget child, {bool padRight = true}) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: EdgeInsets.only(right: padRight ? gap : 0),
          child: _functionKey(child, keyHeight, radius, colors),
        ),
      );
    }

    return Row(
      children: [
        flexKey(2, _functionLabel('123', fontSize, colors.functionText)),
        flexKey(
          2,
          Icon(
            Icons.insert_emoticon,
            size: iconSize,
            color: colors.functionText,
          ),
        ),
        flexKey(5, _functionLabel('space', fontSize, colors.functionText)),
        flexKey(
          3,
          _functionLabel('return', fontSize, colors.functionText),
          padRight: false,
        ),
      ],
    );
  }

  Widget _functionLabel(String text, double fontSize, Color color) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _letterKey(
    String label,
    double height,
    double radius,
    double fontSize,
    _KeyboardColors colors,
  ) {
    return _keyContainer(
      height: height,
      radius: radius,
      background: colors.letterKey,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: colors.letterText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _functionKey(
    Widget child,
    double height,
    double radius,
    _KeyboardColors colors,
  ) {
    return _keyContainer(
      height: height,
      radius: radius,
      background: colors.functionKey,
      child: Center(child: child),
    );
  }

  Widget _keyContainer({
    required double height,
    required double radius,
    required Color background,
    required Widget child,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 1,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SizedBox(height: height, child: child),
    );
  }

  double _clamp(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}

class _KeyboardColors {
  const _KeyboardColors({
    required this.background,
    required this.letterKey,
    required this.letterText,
    required this.functionKey,
    required this.functionText,
  });

  final Color background;
  final Color letterKey;
  final Color letterText;
  final Color functionKey;
  final Color functionText;
}
