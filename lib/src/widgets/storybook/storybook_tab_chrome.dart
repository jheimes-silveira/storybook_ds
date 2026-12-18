import 'package:material_ui/material_ui.dart';
import 'package:storybook_ds/src/l10n/storybook_strings.dart';
import 'package:storybook_ds/src/theme/storybook_breakpoints.dart';

/// Barra superior com abas Preview / Código e o toggle de código ao lado do preview.
class StorybookTabChrome extends StatefulWidget {
  const StorybookTabChrome({
    super.key,
    required this.preview,
    required this.codeView,
    required this.splitCodeBesidePreview,
    required this.onSplitCodeBesidePreviewChanged,
  });

  final Widget preview;
  final Widget codeView;
  final bool splitCodeBesidePreview;
  final ValueChanged<bool> onSplitCodeBesidePreviewChanged;

  @override
  State<StorybookTabChrome> createState() => _StorybookTabChromeState();
}

class _StorybookTabChromeState extends State<StorybookTabChrome>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _suppressTabListener = false;

  bool get _splitCodeBesidePreview => widget.splitCodeBesidePreview;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_suppressTabListener) return;
    if (!_splitCodeBesidePreview) return;
    if (_tabController.indexIsChanging) return;
    if (_tabController.index != 1) return;
    _suppressTabListener = true;
    _tabController.index = 0;
    _suppressTabListener = false;
  }

  void _toggleSplitCodeBesidePreview() {
    final next = !_splitCodeBesidePreview;
    if (next && _tabController.index != 0) {
      _tabController.index = 0;
    }
    widget.onSplitCodeBesidePreviewChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final isCompact =
        MediaQuery.sizeOf(context).width < StorybookBreakpoints.compact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: _tabController,
                  onTap: (index) {
                    if (_splitCodeBesidePreview && index == 1) {
                      _suppressTabListener = true;
                      _tabController.index = 0;
                      _suppressTabListener = false;
                    }
                  },
                  tabs: [
                    _storybookTab(
                      context,
                      icon: Icons.smartphone_outlined,
                      label: StorybookStrings.previewTab(context),
                      iconOnly: isCompact,
                    ),
                    _storybookTab(
                      context,
                      icon: Icons.code,
                      label: StorybookStrings.codeTab(context),
                      iconOnly: isCompact,
                      enabled: !_splitCodeBesidePreview,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: _splitCodeBesidePreview
                    ? StorybookStrings.splitCodePanelClose(context)
                    : StorybookStrings.splitCodePanelOpen(context),
                icon: Icon(
                  _splitCodeBesidePreview ? Icons.code : Icons.code_off,
                ),
                onPressed: _toggleSplitCodeBesidePreview,
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: _splitCodeBesidePreview
                ? const NeverScrollableScrollPhysics()
                : null,
            children: [
              widget.preview,
              widget.codeView,
            ],
          ),
        ),
      ],
    );
  }

  static Widget _storybookTab(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool iconOnly,
    bool enabled = true,
  }) {
    final theme = Theme.of(context);
    final color =
        enabled ? null : theme.colorScheme.onSurface.withValues(alpha: 0.38);

    if (iconOnly) {
      return Tab(
        height: 48,
        icon: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: Icon(icon, size: 22, color: color),
        ),
      );
    }

    return Tab(
      height: 48,
      icon: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Icon(icon, size: 18, color: color),
      ),
      text: label,
    );
  }
}
