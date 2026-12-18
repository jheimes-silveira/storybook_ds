import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/views/theme.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_actions.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/panel_rail_coordinator.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/subsections/device_model.dart';
import 'package:storybook_ds/src/device_preview/views/tool_panel/sections/subsections/locale.dart';
import 'package:storybook_ds/src/theme/storybook_theme_scope.dart';
import 'package:storybook_ds/src/theme/storybook_tool_panel_theme_scope.dart';
import 'package:storybook_ds/src/widgets/panel_rail_editor_scope.dart';

/// The panel which contains all the tools.
class ToolPanel extends StatelessWidget {
  const ToolPanel({
    super.key,
    required this.slivers,
    this.isModal = false,
    required this.isRight,
    this.coordinator,
    this.appBarTitle,
  });

  final bool isModal;
  final bool isRight;
  final List<Widget> slivers;
  final PanelSideCoordinator? coordinator;
  final String? appBarTitle;

  @override
  Widget build(BuildContext context) {
    final rootContext = context;
    // Troca de [slivers] (ex.: dispositivo → código no storybook) exige novo Navigator.
    return Navigator(
      key: ValueKey<String>(
        'tool-panel-$isRight-${appBarTitle ?? ''}-${slivers.length}',
      ),
      onGenerateInitialRoutes: (nav, name) {
        return [
          MaterialPageRoute(
            builder: (context) {
              final toolbarTheme = context.select(
                (DevicePreviewStore store) => store.settings.toolbarTheme,
              );
              return Theme(
                data: toolbarTheme.asThemeData(),
                child: _ToolPanel(
                  sections: slivers,
                  isModal: isModal,
                  isRight: isRight,
                  coordinator: coordinator,
                  appBarTitle: appBarTitle,
                  onClose: () {
                    Navigator.maybePop(rootContext);
                  },
                ),
              );
            },
          ),
        ];
      },
    );
  }
}

class _ToolPanel extends StatefulWidget {
  const _ToolPanel({
    required this.isModal,
    required this.isRight,
    required this.onClose,
    required this.sections,
    required this.coordinator,
    this.appBarTitle,
  });

  final bool isModal;
  final bool isRight;
  final VoidCallback onClose;
  final List<Widget> sections;
  final PanelSideCoordinator? coordinator;
  final String? appBarTitle;

  @override
  State<_ToolPanel> createState() => _ToolPanelState();
}

class _ToolPanelState extends State<_ToolPanel> {
  final ScrollController _scrollController = ScrollController();
  String? _lastPushedRoute;
  String? _lastEditorTarget;

  @override
  void initState() {
    super.initState();
    widget.coordinator?.addListener(_onCoordinatorChanged);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _onCoordinatorChanged(),
    );
  }

  @override
  void didUpdateWidget(covariant _ToolPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coordinator != widget.coordinator) {
      oldWidget.coordinator?.removeListener(_onCoordinatorChanged);
      widget.coordinator?.addListener(_onCoordinatorChanged);
    }
  }

  @override
  void dispose() {
    widget.coordinator?.removeListener(_onCoordinatorChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onCoordinatorChanged() {
    if (!mounted) return;
    final coordinator = widget.coordinator;
    if (coordinator == null) return;

    final navigation = coordinator.takeNavigation();
    if (navigation != null) {
      _pushNavigation(navigation);
    }

    final editor = coordinator.takeEditorTarget();
    if (editor != null) {
      _focusEditor(editor);
    }
  }

  void _pushNavigation(String route) {
    if (_lastPushedRoute == route && Navigator.canPop(context)) {
      return;
    }
    _lastPushedRoute = route;
    final theme = Theme.of(context);
    final Widget page;
    switch (route) {
      case PanelRailNavigationRoutes.deviceModel:
        page = const DeviceModelPicker();
      case PanelRailNavigationRoutes.locale:
        page = const LocalePicker();
      default:
        return;
    }
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => Theme(data: theme, child: page),
          ),
        )
        .whenComplete(() => _lastPushedRoute = null);
  }

  void _focusEditor(String target) {
    if (_lastEditorTarget == target) return;
    _lastEditorTarget = target;
    PanelRailEditorScope.notify(context, target);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = switch (target) {
        PanelRailEditorTargets.textScalingFactor => const Key(
          'text-scaling-slider',
        ),
        PanelRailEditorTargets.constructors => const Key(
          'content-constructors',
        ),
        PanelRailEditorTargets.themes => const Key('content-themes'),
        PanelRailEditorTargets.extra => const Key('content-extra'),
        _ => Key('attribute-variant-$target'),
      };
      final ctx = _findByKey(context, key);
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          alignment: 0.2,
        );
      }
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) _lastEditorTarget = null;
      });
    });
  }

  BuildContext? _findByKey(BuildContext from, Key key) {
    BuildContext? result;
    void visitor(Element element) {
      if (element.widget.key == key) {
        result = element;
        return;
      }
      element.visitChildren(visitor);
    }

    from.visitChildElements(visitor);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storybookTheme = StorybookThemeScope.of(context);
    final toolPanelTheme = StorybookToolPanelThemeScope.maybeOf(context);
    final isPanelVisible = widget.isRight
        ? context.select(
            (DevicePreviewStore store) => store.data.isToolbarVisibleRight,
          )
        : context.select(
            (DevicePreviewStore store) => store.data.isToolbarVisibleLeft,
          );

    final toggleKey = Key(
      widget.isRight ? 'panel-toggle-right' : 'panel-toggle-left',
    );

    return PanelRailEditorScope(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: theme.scaffoldBackgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: theme.iconTheme,
          leadingWidth: !widget.isRight
              ? 68.0
              : (widget.isModal ? kToolbarHeight : 68.0),
          titleSpacing: widget.isRight && !widget.isModal ? 12.0 : 8.0,
          title: Text(
            widget.appBarTitle ??
                toolPanelTheme.appBarTitle ??
                storybookTheme.appBarTitle,
            style:
                (toolPanelTheme.titleStyle ??
                        theme.textTheme.titleMedium ??
                        storybookTheme.appBarTitleStyle)
                    .copyWith(
                      color:
                          toolPanelTheme.textColor ??
                          theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            maxLines: 1,
          ),
          leading: (!widget.isRight || widget.isModal)
              ? _leading(toggleKey: toggleKey, isPanelVisible: isPanelVisible)
              : null,
          actions: [
            if (!widget.isModal && widget.isRight)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Center(
                  child: KeyedSubtree(
                    key: toggleKey,
                    child: PanelRailToggleButton(
                      isRight: widget.isRight,
                      isExpanded: isPanelVisible,
                      onPressed: () => _setPanelVisible(context, false),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: RepaintBoundary(
          child: CustomScrollView(
            controller: _scrollController,
            slivers: widget.sections,
          ),
        ),
      ),
    );
  }

  Widget _leading({required Key toggleKey, required bool isPanelVisible}) {
    if (widget.isModal) {
      return IconButton(
        icon: const Icon(Icons.close),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: widget.onClose,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Center(
        child: KeyedSubtree(
          key: toggleKey,
          child: PanelRailToggleButton(
            isRight: widget.isRight,
            isExpanded: isPanelVisible,
            onPressed: () => _setPanelVisible(context, false),
          ),
        ),
      ),
    );
  }

  void _setPanelVisible(BuildContext context, bool visible) {
    final state = context.read<DevicePreviewStore>();
    if (widget.isRight) {
      state.data = state.data.copyWith(isToolbarVisibleRight: visible);
    } else {
      state.data = state.data.copyWith(isToolbarVisibleLeft: visible);
    }
  }
}
