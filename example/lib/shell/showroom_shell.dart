import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:trama_ui/trama_ui.dart';

import '../stories/showroom_story_registry.dart';
import '../theme/showroom_theme_picker_dialog.dart';
import '../theme/showroom_theme_preset.dart';

/// Largura mínima (em pixels lógicos) para exibir a [TrSidebar] fixa.
const double kShowroomSidebarBreakpoint = 700.0;

/// Shell principal do showroom com [AppBar] contendo os controles de
/// visibilidade do menu lateral, seletor de temas ([ShowroomThemePickerDialog])
/// e alternância direta Claro/Escuro, além da [TrSidebar] responsiva.
class ShowroomShell extends StatelessWidget {
  const ShowroomShell({
    super.key,
    required this.selectedStoryId,
    required this.selectedPreset,
    required this.brightness,
    required this.isSidebarVisible,
    required this.onStorySelected,
    required this.onSidebarVisibilityChanged,
    required this.onPresetChanged,
    required this.onBrightnessChanged,
  });

  final String selectedStoryId;
  final ShowroomThemePreset selectedPreset;
  final Brightness brightness;
  final bool isSidebarVisible;
  final ValueChanged<String> onStorySelected;
  final ValueChanged<bool> onSidebarVisibilityChanged;
  final ValueChanged<ShowroomThemePreset> onPresetChanged;
  final ValueChanged<Brightness> onBrightnessChanged;

  void _openThemePicker(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ShowroomThemePickerDialog(
        initialPreset: selectedPreset,
        initialBrightness: brightness,
        onPresetChanged: onPresetChanged,
        onBrightnessChanged: onBrightnessChanged,
      ),
    );
  }

  List<TrSidebarGroup> _buildSidebarGroups(
    BuildContext context, {
    required String activeStoryId,
    required bool closeDrawerOnSelect,
  }) {
    return [
      for (final group in ShowroomStoryGroup.values)
        TrSidebarGroup(
          id: group.id,
          label: group.label,
          initiallyExpanded: true,
          children: [
            for (final entry in showroomStories.where((e) => e.group == group))
              TrSidebarItem(
                label: entry.label,
                selected: entry.id == activeStoryId,
                onPress: () {
                  onStorySelected(entry.id);
                  if (closeDrawerOnSelect) {
                    Navigator.of(context).pop();
                  }
                },
              ),
          ],
        ),
    ];
  }

  Widget _buildSidebar(
    BuildContext context, {
    required String activeStoryId,
    required bool isWide,
  }) {
    final colors = TrTheme.of(context).colors;

    return TrSidebar(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Componentes',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'Trama UI · Storybook DS',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
      groups: _buildSidebarGroups(
        context,
        activeStoryId: activeStoryId,
        closeDrawerOnSelect: !isWide,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context, {
    required ShowroomStoryEntry activeStory,
    required bool isWide,
  }) {
    final colors = TrTheme.of(context).colors;
    final isDark = brightness == Brightness.dark;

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
              tooltip: isSidebarVisible
                  ? 'Ocultar barra lateral'
                  : 'Abrir barra lateral',
              icon: Icon(
                isSidebarVisible ? Icons.menu_open : Icons.menu,
                color: colors.onSurface,
              ),
              onPressed: () => onSidebarVisibilityChanged(!isSidebarVisible),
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
                    horizontal: 10,
                    vertical: 6,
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
                          color: selectedPreset.swatchFor(brightness),
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.outline),
                        ),
                      ),
                      if (isWide) ...[
                        const SizedBox(width: 8),
                        Text(
                          selectedPreset.label,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(width: 6),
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
          tooltip: isDark
              ? 'Alternar para modo claro'
              : 'Alternar para modo escuro',
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: colors.onSurface,
          ),
          onPressed: () => onBrightnessChanged(
            isDark ? Brightness.light : Brightness.dark,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeStory = resolveShowroomStory(selectedStoryId);
    final storyContent = _StoryTransitionHost(story: activeStory);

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
                if (isSidebarVisible) ...[
                  SizedBox(
                    width: 220,
                    child: _buildSidebar(
                      context,
                      activeStoryId: activeStory.id,
                      isWide: true,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: colors.outlineVariant,
                  ),
                ],
                Expanded(child: storyContent),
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
            width: 280,
            child: SafeArea(
              child: _buildSidebar(
                context,
                activeStoryId: activeStory.id,
                isWide: false,
              ),
            ),
          ),
          body: storyContent,
        );
      },
    );
  }
}

/// Gerencia a transição de stories com cache lazy ([IndexedStack]) e loading
/// fluido: na primeira visita a um componente, pinta o indicador antes de
/// montar a árvore pesada do `Storybook`/`DevicePreview`; visitas seguintes
/// reaproveitam a instância já montada de forma instantânea.
class _StoryTransitionHost extends StatefulWidget {
  const _StoryTransitionHost({required this.story});

  final ShowroomStoryEntry story;

  @override
  State<_StoryTransitionHost> createState() => _StoryTransitionHostState();
}

class _StoryTransitionHostState extends State<_StoryTransitionHost> {
  static const Duration _kMountYieldDelay = Duration(milliseconds: 40);
  static const Duration _kRevealDelay = Duration(milliseconds: 120);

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

  void _ensureStoryCached(ShowroomStoryEntry entry) {
    if (_cachedStories.containsKey(entry.id)) return;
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
