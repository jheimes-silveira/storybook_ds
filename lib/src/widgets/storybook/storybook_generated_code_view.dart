// ignore: deprecated_member_use
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/theme/storybook_spacing.dart';
import 'package:storybook_ds/src/widgets/storybook/material_ui_localizations_scope.dart';
import 'package:storybook_ds/src/widgets/storybook/storybook_component/storybook_component.dart';
import 'package:trama_json_view/trama_json_view.dart';

import '../../models/model/attribute_model.dart';

/// Visualização do código gerado com debounce e [TrJsonView].
class StorybookGeneratedCodeView extends StatefulWidget {
  const StorybookGeneratedCodeView({
    super.key,
    required this.controller,
    required this.nameObjectInDisplay,
    required this.updatePreviewCode,
    this.showHeading = true,
    this.padding = const EdgeInsets.all(StorybookSpacing.lg),
  });

  final StoryBookComponentController controller;
  final String nameObjectInDisplay;
  final String Function(
    List<AttributeModel> attributes, {
    required String selectedConstructor,
    String? newNameClass,
    int level,
  }) updatePreviewCode;

  /// Título acima do editor (aba dedicada). No painel lateral, use `false`.
  final bool showHeading;

  final EdgeInsets padding;

  @override
  State<StorybookGeneratedCodeView> createState() =>
      _StorybookGeneratedCodeViewState();
}

class _StorybookGeneratedCodeViewState
    extends State<StorybookGeneratedCodeView> {
  static const _codeDebounce = Duration(milliseconds: 200);

  late String _cachedCode;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _cachedCode = _generateCode();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(StorybookGeneratedCodeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _cachedCode = _generateCode();
    } else if (widget.nameObjectInDisplay != oldWidget.nameObjectInDisplay) {
      _cachedCode = _generateCode();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_codeDebounce, _applyPendingCode);
  }

  void _applyPendingCode() {
    if (!mounted) return;
    final nextCode = _generateCode();
    if (nextCode == _cachedCode) return;
    setState(() => _cachedCode = nextCode);
  }

  String _generateCode() {
    return widget.updatePreviewCode(
      widget.controller.attributes,
      selectedConstructor: widget.controller.selectedConstructor ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final parentTheme = Theme.of(context);
    final jsonTheme = parentTheme.brightness == Brightness.dark
        ? TrJsonViewTheme.dark()
        : TrJsonViewTheme.light();

    final heading = widget.showHeading
        ? 'Código gerado — ${widget.nameObjectInDisplay}'
        : widget.nameObjectInDisplay;

    return Padding(
      padding: widget.padding,
      child: Column(
        key: const ValueKey('story-generated-code-view'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showHeading)
            Padding(
              padding: const EdgeInsets.only(bottom: StorybookSpacing.sm),
              child: Text(
                heading,
                style: parentTheme.textTheme.titleMedium,
              ),
            ),
          Expanded(
            child: MaterialUiLocalizationsScope(
              child: TrJsonView.code(
                code: _cachedCode,
                language: 'dart',
                title: widget.nameObjectInDisplay,
                showToolbar: true,
                showLineNumbers: true,
                enableBlockCopy: true,
                semanticsLabel: 'Código gerado do componente',
                theme: jsonTheme,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sliver do painel direito quando o código é exibido ao lado do preview.
class GeneratedCodeSidePanelSliver extends StatelessWidget {
  const GeneratedCodeSidePanelSliver({
    super.key,
    required this.controller,
    required this.nameObjectInDisplay,
    required this.updatePreviewCode,
  });

  final StoryBookComponentController controller;
  final String nameObjectInDisplay;
  final String Function(
    List<AttributeModel> attributes, {
    required String selectedConstructor,
    String? newNameClass,
    int level,
  }) updatePreviewCode;

  @override
  Widget build(BuildContext context) {
    // [SliverFillRemaining] + [LayoutBuilder] (dentro do TrJsonView) quebra intrínsecos.
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.remainingPaintExtent;
        if (!height.isFinite || height <= 0) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: SizedBox(
            height: height,
            child: StorybookGeneratedCodeView(
              controller: controller,
              nameObjectInDisplay: nameObjectInDisplay,
              updatePreviewCode: updatePreviewCode,
              showHeading: false,
              padding: const EdgeInsets.fromLTRB(
                StorybookSpacing.md,
                StorybookSpacing.sm,
                StorybookSpacing.md,
                StorybookSpacing.md,
              ),
            ),
          ),
        );
      },
    );
  }
}
