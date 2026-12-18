import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:storybook_ds/src/theme/storybook_breakpoints.dart';
import 'package:storybook_ds/src/theme/storybook_spacing.dart';

import '../stories/showroom_story_registry.dart';
import '../stories/showroom_story_shared.dart';
import 'showroom_navigation_sidebar.dart';
import 'showroom_sidebar_style.dart';
import '../theme/showroom_theme_picker_dialog.dart';
import '../theme/showroom_theme_preset.dart';

/// Largura mínima (em pixels lógicos) para exibir a [TrSidebar] fixa.
const double kShowroomSidebarBreakpoint = StorybookBreakpoints.compact;

/// Shell principal do showroom com [AppBar] contendo os controles de
/// visibilidade do menu lateral, seletor de temas ([ShowroomThemePickerDialog])
/// e alternância direta Claro/Escuro, além da [TrSidebar] responsiva.
class ShowroomShell extends StatefulWidget {
  const ShowroomShell({
    super.key,
    required this.initialStoryId,
    required this.selectedPreset,
    required this.brightness,
    required this.isSidebarVisible,
    required this.onSidebarVisibilityChanged,
    required this.onPresetChanged,
    required this.onBrightnessChanged,
  });

  final String initialStoryId;
  final ShowroomThemePreset selectedPreset;
  final Brightness brightness;
  final bool isSidebarVisible;
  final ValueChanged<bool> onSidebarVisibilityChanged;
  final ValueChanged<ShowroomThemePreset> onPresetChanged;
  final ValueChanged<Brightness> onBrightnessChanged;

  @override
  State<ShowroomShell> createState() => _ShowroomShellState();
}

class _ShowroomShellState extends State<ShowroomShell> {
  late final TrSidebarController _sidebarNavController;
  late String _selectedStoryId;

  @override
  void initState() {
    super.initState();
    _selectedStoryId = widget.initialStoryId;
    _sidebarNavController = TrSidebarController(
      expandedGroups: {
        for (final group in ShowroomStoryGroup.values) group.id,
      },
    );
  }

  Future<void> _openTramaUiPubDev() async {
    final uri = Uri.parse(kTramaUiPubDevUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o pub.dev.')),
      );
    }
  }

  void _openThemePicker(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ShowroomThemePickerDialog(
        initialPreset: widget.selectedPreset,
        initialBrightness: widget.brightness,
        onPresetChanged: widget.onPresetChanged,
        onBrightnessChanged: widget.onBrightnessChanged,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context, {
    required ShowroomStoryEntry activeStory,
    required bool isWide,
  }) {
    final colors = TrTheme.of(context).colors;
    final isDark = widget.brightness == Brightness.dark;

    return AppBar(
      toolbarHeight: 52,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      shape: Border(
        bottom: BorderSide(color: colors.outlineVariant),
      ),
      leading: isWide
          ? IconButton(
              tooltip: widget.isSidebarVisible
                  ? 'Ocultar barra lateral'
                  : 'Abrir barra lateral',
              icon: Icon(
                widget.isSidebarVisible ? Icons.menu_open : Icons.menu,
                color: colors.onSurface,
              ),
              onPressed: () =>
                  widget.onSidebarVisibilityChanged(!widget.isSidebarVisible),
            )
          : Builder(
              builder: (scaffoldContext) => IconButton(
                tooltip: 'Abrir menu',
                icon: Icon(Icons.menu, color: colors.onSurface),
                onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
              ),
            ),
      titleSpacing: 4,
      title: Row(
        children: [
          Text(
            'Storybook DS',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '/',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
          ),
          Flexible(
            child: Text(
              activeStory.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Tooltip(
            message: 'Alterar tema',
            child: Semantics(
              button: true,
              label: 'Alterar tema',
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openThemePicker(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: StorybookSpacing.sm,
                    vertical: StorybookSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: widget.selectedPreset
                              .swatchFor(widget.brightness),
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.outline),
                        ),
                      ),
                      if (isWide) ...[
                        const SizedBox(width: 8),
                        Text(
                          widget.selectedPreset.label,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(width: StorybookSpacing.sm),
                      Icon(
                        Icons.palette_outlined,
                        size: 16,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip:
              isDark ? 'Alternar para modo claro' : 'Alternar para modo escuro',
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: colors.onSurface,
          ),
          onPressed: () => widget.onBrightnessChanged(
            isDark ? Brightness.light : Brightness.dark,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  void _handleStorySelected(String storyId) {
    if (_selectedStoryId == storyId) return;
    setState(() => _selectedStoryId = storyId);
  }

  @override
  Widget build(BuildContext context) {
    final activeStory = resolveShowroomStory(_selectedStoryId);
    final storyHost = RepaintBoundary(
      child: _StoryTransitionHost(
        key: const ValueKey<String>('showroom_story_host'),
        story: activeStory,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= kShowroomSidebarBreakpoint;

        if (isWide) {
          final colors = TrTheme.of(context).colors;
          return Scaffold(
            appBar: _buildAppBar(
              context,
              activeStory: activeStory,
              isWide: true,
            ),
            body: Row(
              children: [
                if (widget.isSidebarVisible)
                  RepaintBoundary(
                    child: ShowroomSidebarLayoutSlot(
                      controller: _sidebarNavController,
                      dividerColor: colors.outlineVariant,
                      child: ShowroomNavigationSidebar(
                        controller: _sidebarNavController,
                        activeStoryId: activeStory.id,
                        closeDrawerOnSelect: false,
                        onStorySelected: _handleStorySelected,
                        onOpenTramaPubDev: _openTramaUiPubDev,
                      ),
                    ),
                  ),
                Expanded(child: storyHost),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: _buildAppBar(
            context,
            activeStory: activeStory,
            isWide: false,
          ),
          drawer: Drawer(
            width: kShowroomSidebarWidth,
            child: SafeArea(
              child: RepaintBoundary(
                child: ShowroomNavigationSidebar(
                  controller: _sidebarNavController,
                  activeStoryId: activeStory.id,
                  closeDrawerOnSelect: true,
                  onStorySelected: _handleStorySelected,
                  onOpenTramaPubDev: _openTramaUiPubDev,
                ),
              ),
            ),
          ),
          body: storyHost,
        );
      },
    );
  }
}

/// Gerencia a transição de stories com cache LRU ([IndexedStack]) e loading
/// fluido: na primeira visita a um componente, pinta o indicador antes de
/// montar a árvore pesada do `Storybook`/`DevicePreview`; visitas seguintes
/// reaproveitam a instância já montada de forma instantânea.
class _StoryTransitionHost extends StatefulWidget {
  const _StoryTransitionHost({super.key, required this.story});

  final ShowroomStoryEntry story;

  @override
  State<_StoryTransitionHost> createState() => _StoryTransitionHostState();
}

class _StoryTransitionHostState extends State<_StoryTransitionHost> {
  static const Duration _kMountYieldDelay = Duration(milliseconds: 40);
  static const Duration _kRevealDelay = Duration(milliseconds: 120);

  /// Máximo de stories montadas ao mesmo tempo (evita N× [DevicePreview]).
  static const int _kMaxCachedStories = 3;

  final List<String> _loadedStoryIds = <String>[];
  final Map<String, Widget> _cachedStories = <String, Widget>{};

  late String _activeStoryId;
  bool _isLoading = false;
  Timer? _mountTimer;
  Timer? _revealTimer;
  int _transitionToken = 0;

  @override
  void initState() {
    super.initState();
    _activeStoryId = widget.story.id;
    _ensureStoryCached(widget.story);
  }

  void _touchStoryLru(String storyId) {
    if (!_loadedStoryIds.contains(storyId)) return;
    _loadedStoryIds.remove(storyId);
    _loadedStoryIds.add(storyId);
  }

  void _evictStoriesIfNeeded({required String protectedId}) {
    while (_loadedStoryIds.length >= _kMaxCachedStories) {
      final candidate = _loadedStoryIds.first;
      if (candidate == protectedId || candidate == _activeStoryId) {
        _loadedStoryIds
          ..removeAt(0)
          ..add(candidate);
        break;
      }
      _loadedStoryIds.removeAt(0);
      _cachedStories.remove(candidate);
    }
  }

  void _ensureStoryCached(ShowroomStoryEntry entry) {
    if (_cachedStories.containsKey(entry.id)) {
      _touchStoryLru(entry.id);
      return;
    }
    _evictStoriesIfNeeded(protectedId: entry.id);
    _loadedStoryIds.add(entry.id);
    _cachedStories[entry.id] = RepaintBoundary(
      key: ValueKey<String>('story_${entry.id}'),
      child: Builder(builder: entry.builder),
    );
  }

  @override
  void didUpdateWidget(covariant _StoryTransitionHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.story.id != widget.story.id) {
      _switchToStory(widget.story);
    }
  }

  void _switchToStory(ShowroomStoryEntry nextStory) {
    _mountTimer?.cancel();
    _revealTimer?.cancel();
    final token = ++_transitionToken;

    // Story já visitada: troca instantânea via IndexedStack sem reconstruir DevicePreview.
    if (_cachedStories.containsKey(nextStory.id)) {
      _touchStoryLru(nextStory.id);
      setState(() {
        _activeStoryId = nextStory.id;
        _isLoading = false;
      });
      return;
    }

    // Primeira visita: pinta o loading primeiro e cede frames antes de montar a story.
    setState(() {
      _isLoading = true;
    });

    _mountTimer = Timer(_kMountYieldDelay, () {
      if (!mounted || token != _transitionToken) return;
      setState(() {
        _ensureStoryCached(nextStory);
        _activeStoryId = nextStory.id;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || token != _transitionToken) return;
        _revealTimer = Timer(_kRevealDelay, () {
          if (!mounted || token != _transitionToken) return;
          setState(() {
            _isLoading = false;
          });
        });
      });
    });
  }

  @override
  void dispose() {
    _mountTimer?.cancel();
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TrTheme.of(context).colors;
    final activeIndex = _loadedStoryIds.indexOf(_activeStoryId);

    return Stack(
      children: [
        Positioned.fill(
          child: IndexedStack(
            index: activeIndex < 0 ? 0 : activeIndex,
            children: [
              for (final id in _loadedStoryIds) _cachedStories[id]!,
            ],
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Semantics(
              label: 'Carregando ${widget.story.label}',
              liveRegion: true,
              child: ColoredBox(
                color: colors.surface,
                child: Center(
                  child: RepaintBoundary(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Carregando ${widget.story.label}...',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
