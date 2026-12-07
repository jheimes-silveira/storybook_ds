// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:ui' as ui;

import 'package:device_frame/device_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:storybook_ds/ds/resizable/tr_resizable.dart';
import 'package:storybook_ds/ds/resizable/tr_resizable_controller.dart';
import 'package:storybook_ds/ds/resizable/tr_resizable_style.dart';
import 'package:storybook_ds/src/models/storybook_panels_config.dart';
import 'package:storybook_ds/src/device_preview/model/tools_panel_model.dart';
import 'package:storybook_ds/src/device_preview/state/store.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';
import 'package:storybook_ds/src/device_preview/utilities/assert_inherited_media_query.dart';
import 'package:storybook_ds/src/device_preview/utilities/media_query_observer.dart';
import 'package:storybook_ds/src/device_preview/views/theme.dart';

import 'locales/default_locales.dart';
import 'state/state.dart';
import 'utilities/screenshot.dart';
import 'views/large.dart';
import 'views/small.dart';
import 'views/tool_panel/sections/accessibility.dart';
import 'views/tool_panel/sections/device.dart';
import 'views/tool_panel/sections/settings.dart';
import 'views/tool_panel/sections/system.dart';

/// Simulates how the result of [builder] would render on different
/// devices.
///
/// {@tool snippet}
///
/// This sample shows how to define an app with a plugin.
///
/// ```dart
/// DevicePreview(
///   builder: (context) => MaterialApp(
///      useInheritedMediaQuery: true,
///      locale: DevicePreview.locale(context),
///      builder: DevicePreview.appBuilder,
///      theme: ThemeData.light(),
///      darkTheme: ThemeData.dark(),
///      home: const Home(),
///    ),
/// )
/// ```
/// {@end-tool}
///
/// See also :
/// * [Devices] has a set of predefined common devices.
class DevicePreview extends StatefulWidget {
  /// Create a new [DevicePreview].
  const DevicePreview({
    super.key,
    required this.builder,
    this.devices,
    this.data,
    this.isToolbarVisible = true,
    this.availableLocales,
    this.defaultDevice,
    @Deprecated(
      'Use toolsLeft and toolsRight instead. '
      'This variable will be removed in a future release. ',
    )
    this.tools = defaultTools,
    this.toolsPanelLeft,
    this.toolsPanelRight,
    this.storage,
    this.enabled = true,
    this.backgroundColor,
    this.panelsConfig,
  });

  /// Configuration of the resizable panels (screens >= 700px).
  ///
  /// When `null`, `const StorybookPanelsConfig()` is used.
  final StorybookPanelsConfig? panelsConfig;

  /// If not [enabled], the [child] is used directly.
  final bool enabled;

  /// Indicates whether the tool bar should be visible or not.
  final bool isToolbarVisible;

  /// The configuration. If not precised, it is loaded from preferences.
  final DevicePreviewData? data;

  /// The previewed widget.
  ///
  /// It is common to give the root application widget.
  final WidgetBuilder builder;

  /// The background color of the canvas
  ///
  /// Overrides `theme.canvasColor`
  final Color? backgroundColor;

  /// The default selected device when opening device preview for the first time.
  final DeviceInfo? defaultDevice;

  /// The available devices used for previewing.
  final List<DeviceInfo>? devices;

  @Deprecated(
    'Use toolsPanelLeft and toolsPanelRight instead. '
    'This variable will be removed in a future release.',
  )
  final List<Widget> tools;

  /// List of tools on the left side.
  ///
  /// All tools must be [Sliver]s and will be added to the left menu.
  final ToolsPanelModel? toolsPanelLeft;

  /// List of tools on the right side.
  ///
  /// All tools must be [Sliver]s and will be added to the right menu.
  final ToolsPanelModel? toolsPanelRight;

  /// The available locales.
  final List<Locale>? availableLocales;

  /// The storage used to persist preferences.
  ///
  /// By default, it saves preferences to the local device preferences.
  ///
  /// To disable settings persistence use `DevicePreviewStorage.none()`.
  final DevicePreviewStorage? storage;

  /// All the default available devices.
  static final List<DeviceInfo> defaultDevices = Devices.all;

  /// All the default tools included in the menu : [DeviceSection], [SystemSection],
  /// [AccessibilitySection] and [SettingsSection].
  static const List<Widget> defaultTools = <Widget>[
    DeviceSection(),
    SystemSection(),
    AccessibilitySection(),
    SettingsSection(),
  ];

  @override
  // ignore: library_private_types_in_public_api
  _DevicePreviewState createState() => _DevicePreviewState();

  /// The currently selected device.
  static DeviceInfo selectedDevice(BuildContext context) {
    return context.select(
      (DevicePreviewStore store) => store.deviceInfo,
    );
  }

  /// The simulated target platform for the currently selected device.
  static TargetPlatform platform(BuildContext context) {
    final platform = context.select(
      (DevicePreviewStore store) => store.deviceInfo.identifier.platform,
    );
    return platform;
  }

  /// The simulated visual density for the currently selected device.
  static VisualDensity visualDensity(BuildContext context) {
    final deviceType = context.select(
      (DevicePreviewStore store) => store.deviceInfo.identifier.type,
    );
    if (deviceType == DeviceType.desktop || deviceType == DeviceType.laptop) {
      return VisualDensity.compact;
    }
    return VisualDensity.standard;
  }

  /// Create a new [ThemeData] from the given [data], but with updated properties from
  /// the currently simulated device.
  static Widget appBuilder(BuildContext context, Widget? child) {
    if (!_isEnabled(context)) {
      return child!;
    }

    final theme = Theme.of(context);
    final isInitializedAndEnabled = context.select(
      (DevicePreviewStore store) => store.state.maybeMap(
        initialized: (initialized) => initialized.data.isEnabled,
        orElse: () => false,
      ),
    );

    if (!isInitializedAndEnabled) {
      return child!;
    }

    return Theme(
      data: theme.copyWith(
        platform: platform(context),
        visualDensity: visualDensity(context),
      ),
      child: child!,
    );
  }

  /// Indicates whether the device preview is currently enabled.
  static bool isEnabled(BuildContext context) {
    if (_isEnabled(context)) {
      return context.select(
        (DevicePreviewStore store) => store.state.maybeMap(
          initialized: (initialized) => initialized.data.isEnabled,
          orElse: () => false,
        ),
      );
    }
    return false;
  }

  static bool _isEnabled(BuildContext context) {
    final state = context.findAncestorStateOfType<_DevicePreviewState>();
    return state != null && state.widget.enabled;
  }

  /// Currently defined locale.
  static Locale? locale(BuildContext context) {
    if (!_isEnabled(context)) {
      return null;
    }

    final store = Provider.of<DevicePreviewStore>(context);
    return store.state.maybeMap(
      initialized: (state) {
        final splits = state.data.locale.split('_');
        final languageCode = splits[0];
        String? scriptCode, countryCode;
        if (splits.length > 2) {
          scriptCode = splits[1];
          countryCode = splits[2];
        } else if (splits.length > 1) {
          countryCode = splits[1];
        }
        return Locale.fromSubtags(
          languageCode: languageCode,
          scriptCode: scriptCode,
          countryCode: countryCode,
        );
      },
      orElse: () => WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  /// Make the toolbar visible to the user.
  ///
  /// If [enablePreview] is set to `true`, then the device preview is also enabled
  /// when appearing.
  static void showToolbar(
    BuildContext context, {
    bool enablePreview = true,
  }) {
    final store = Provider.of<DevicePreviewStore>(context, listen: false);
    store.data = store.data.copyWith(
      isToolbarVisibleRight: true,
      isEnabled: enablePreview,
    );
  }

  /// Hide the toolbar.
  ///
  /// If [disablePreview] is set to `false`, then the device preview stays active even
  /// if the toolbar is not visible anymore.
  static void hideToolbar(
    BuildContext context, {
    bool disablePreview = true,
  }) {
    final store = Provider.of<DevicePreviewStore>(context, listen: false);
    store.data = store.data.copyWith(
      isToolbarVisibleRight: false,
      isEnabled: !disablePreview,
    );
  }

  /// Select a device from its unique [deviceIdentifier].
  ///
  /// All the identifiers are available from [Devices].
  static void selectDevice(
    BuildContext context,
    DeviceIdentifier deviceIdentifier,
  ) {
    final store = Provider.of<DevicePreviewStore>(context, listen: false);
    store.selectDevice(deviceIdentifier);
  }

  /// The list of all available device identifiers.
  static List<DeviceIdentifier> availableDeviceIdentifiers(
    BuildContext context,
  ) {
    final store = Provider.of<DevicePreviewStore>(context, listen: false);
    return store.devices.map((info) => info.identifier).toList();
  }

  /// All available locales in the tool.
  static List<Locale> allLocales(BuildContext context) {
    if (!_isEnabled(context)) {
      return defaultAvailableLocales.map((e) => Locale(e.code)).toList();
    }
    final store = Provider.of<DevicePreviewStore>(context);
    return store.state
        .maybeMap(
          initialized: (state) => state.locales,
          orElse: () => defaultAvailableLocales,
        )
        .map((e) => Locale(e.code))
        .toList();
  }

  /// Take a screenshot.
  static Future<DeviceScreenshot> screenshot(BuildContext context) {
    final state = context.findAncestorStateOfType<_DevicePreviewState>();
    final store = context.read<DevicePreviewStore>();
    return state!.screenshot(store);
  }

  static MediaQueryData _mediaQuery(
    BuildContext context,
    _PreviewModel model,
  ) {
    var mediaQuery = DeviceFrame.mediaQuery(
      context: context,
      info: model.deviceInfo,
      orientation: model.orientation,
    );

    if (model.isVirtualKeyboardVisible) {
      mediaQuery = VirtualKeyboard.mediaQuery(mediaQuery);
    }

    return mediaQuery.copyWith(
      platformBrightness:
          model.isDarkMode ? Brightness.dark : Brightness.light,
      textScaleFactor: model.textScaleFactor,
      boldText: model.boldText,
      disableAnimations: model.disableAnimations,
      accessibleNavigation: model.accessibleNavigation,
      invertColors: model.invertColors,
    );
  }
}

/// Model class to hold preview state for Selector
class _PreviewModel {
  final DeviceInfo deviceInfo;
  final bool isFrameVisible;
  final Orientation orientation;
  final bool isVirtualKeyboardVisible;
  final bool isDarkMode;
  final bool isEnabled;
  final double textScaleFactor;
  final bool boldText;
  final bool disableAnimations;
  final bool accessibleNavigation;
  final bool invertColors;

  const _PreviewModel({
    required this.deviceInfo,
    required this.isFrameVisible,
    required this.orientation,
    required this.isVirtualKeyboardVisible,
    required this.isDarkMode,
    required this.isEnabled,
    required this.textScaleFactor,
    required this.boldText,
    required this.disableAnimations,
    required this.accessibleNavigation,
    required this.invertColors,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _PreviewModel &&
        other.deviceInfo == deviceInfo &&
        other.isFrameVisible == isFrameVisible &&
        other.orientation == orientation &&
        other.isVirtualKeyboardVisible == isVirtualKeyboardVisible &&
        other.isDarkMode == isDarkMode &&
        other.isEnabled == isEnabled &&
        other.textScaleFactor == textScaleFactor &&
        other.boldText == boldText &&
        other.disableAnimations == disableAnimations &&
        other.accessibleNavigation == accessibleNavigation &&
        other.invertColors == invertColors;
  }

  @override
  int get hashCode => Object.hash(
        deviceInfo,
        isFrameVisible,
        orientation,
        isVirtualKeyboardVisible,
        isDarkMode,
        isEnabled,
        textScaleFactor,
        boldText,
        disableAnimations,
        accessibleNavigation,
        invertColors,
      );
}

/// Model class to hold layout state for Selector
class _LayoutModel {
  final bool isInitialized;
  final bool isEnabled;
  final DevicePreviewToolBarThemeData toolbarTheme;
  final DevicePreviewBackgroundThemeData backgroundTheme;
  final bool isToolbarVisibleRight;
  final bool isToolbarVisibleLeft;

  const _LayoutModel({
    required this.isInitialized,
    required this.isEnabled,
    required this.toolbarTheme,
    required this.backgroundTheme,
    required this.isToolbarVisibleRight,
    required this.isToolbarVisibleLeft,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _LayoutModel &&
        other.isInitialized == isInitialized &&
        other.isEnabled == isEnabled &&
        other.toolbarTheme == toolbarTheme &&
        other.backgroundTheme == backgroundTheme &&
        other.isToolbarVisibleRight == isToolbarVisibleRight &&
        other.isToolbarVisibleLeft == isToolbarVisibleLeft;
  }

  @override
  int get hashCode => Object.hash(
        isInitialized,
        isEnabled,
        toolbarTheme,
        backgroundTheme,
        isToolbarVisibleRight,
        isToolbarVisibleLeft,
      );
}

const double _kCollapsedPanelWidth = 64.0;

class _DevicePreviewState extends State<DevicePreview> {
  bool _isToolPanelPopOverOpen = false;

  TrResizableController? _controller;
  ({bool left, bool right, StorybookPanelsConfig config})? _topology;
  DevicePreviewStore? _store;
  double _resizableExtent = 0;

  late ToolsPanelModel _toolsPanelLeft;
  late ToolsPanelModel _toolsPanelRight;

  late DevicePreviewStorage storage =
      widget.storage ?? DevicePreviewStorage.preferences();

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  /// Whenever the [screenshot] is called, a new value is pushed to
  /// this stream.
  Stream<DeviceScreenshot> get onScreenshot => _onScreenshot!.stream;

  /// Takes a screenshot with the current configuration.
  Future<DeviceScreenshot> screenshot(DevicePreviewStore store) async {
    final boundary =
        _repaintKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    const format = ui.ImageByteFormat.png;

    final image = await boundary.toImage(
      pixelRatio: store.deviceInfo.pixelRatio,
    );
    try {
      final byteData = await image.toByteData(
        format: format,
      );
      final bytes = byteData!.buffer.asUint8List();
      final screenshot = DeviceScreenshot(
        device: store.deviceInfo,
        bytes: bytes,
        format: format,
      );
      _onScreenshot?.add(screenshot);
      return screenshot;
    } finally {
      image.dispose();
    }
  }

  @override
  void initState() {
    _onScreenshot = StreamController<DeviceScreenshot>.broadcast();
    // `widget.tools` está deprecado mas ainda é mantido para
    // compatibilidade com consumidores que só passam `tools`.
    _toolsPanelRight = widget.toolsPanelRight ??
        // ignore: deprecated_member_use_from_same_package
        ToolsPanelModel(tools: widget.tools);
    _toolsPanelLeft = widget.toolsPanelLeft ?? ToolsPanelModel(tools: []);

    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
    _onScreenshot?.close();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DevicePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storage != widget.storage && widget.storage != null) {
      storage = widget.storage!;
    }
  }

  /// Builds the preview using a single Selector for efficiency.
  /// RN-02.2: Agrupa 8 context.select em 1 Selector
  Widget _buildPreview(BuildContext context) {
    return Selector<DevicePreviewStore, _PreviewModel>(
      selector: (_, store) {
        final isInitialized = store.state.maybeMap(
          initialized: (_) => true,
          orElse: () => false,
        );
        if (!isInitialized) {
          return _PreviewModel(
            deviceInfo: store.defaultDevice,
            isFrameVisible: false,
            orientation: Orientation.portrait,
            isVirtualKeyboardVisible: false,
            isDarkMode: false,
            isEnabled: false,
            textScaleFactor: 1.0,
            boldText: false,
            disableAnimations: false,
            accessibleNavigation: false,
            invertColors: false,
          );
        }
        final data = store.data;
        return _PreviewModel(
          deviceInfo: store.deviceInfo,
          isFrameVisible: data.isFrameVisible,
          orientation: data.orientation,
          isVirtualKeyboardVisible: data.isVirtualKeyboardVisible,
          isDarkMode: data.isDarkMode,
          isEnabled: data.isEnabled,
          textScaleFactor: data.textScaleFactor,
          boldText: data.boldText,
          disableAnimations: data.disableAnimations,
          accessibleNavigation: data.accessibleNavigation,
          invertColors: data.invertColors,
        );
      },
      shouldRebuild: (prev, next) => prev != next,
      builder: (context, model, _) {
        final theme = Theme.of(context);

        if (!model.isEnabled) return widget.builder(context);

        final mediaQuery = MediaQuery.of(context);

        return Container(
          color: widget.backgroundColor ?? theme.canvasColor,
          padding: EdgeInsets.only(
            top: 20 + mediaQuery.viewPadding.top,
            right: 20 + mediaQuery.viewPadding.right,
            left: 20 + mediaQuery.viewPadding.left,
            bottom: 20,
          ),
          child: FittedBox(
            fit: BoxFit.contain,
            child: RepaintBoundary(
              key: _repaintKey,
              child: DeviceFrame(
                device: model.deviceInfo,
                isFrameVisible: model.isFrameVisible,
                orientation: model.orientation,
                screen: VirtualKeyboard(
                  isEnabled: model.isVirtualKeyboardVisible,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      platform: model.deviceInfo.identifier.platform,
                      brightness: model.isDarkMode ? Brightness.dark : Brightness.light,
                    ),
                    child: MediaQuery(
                      data: DevicePreview._mediaQuery(context, model),
                      child: Builder(
                        key: _appKeyPreview,
                        builder: (context) {
                          final app = widget.builder(context);
                          assert(
                            isWidgetsAppUsingInheritedMediaQuery(app),
                            'Your widgets app should have its `useInheritedMediaQuery` property set to `true` in order to use DevicePreview.',
                          );
                          return app;
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return Builder(
        key: _appKeyPreview,
        builder: widget.builder,
      );
    }

    return ChangeNotifierProvider(
      create: (context) => DevicePreviewStore(
        defaultDevice: widget.defaultDevice ?? Devices.ios.iPhone13,
        devices: widget.devices,
        locales: widget.availableLocales,
        storage: storage,
      ),
      builder: (context, child) {
        // RN-02.2: Agrupa 5 context.select em 1 Selector
        return Selector<DevicePreviewStore, _LayoutModel>(
          selector: (_, store) {
            final isInitialized = store.state.maybeMap(
              initialized: (_) => true,
              orElse: () => false,
            );
            if (!isInitialized) {
              return const _LayoutModel(
                isInitialized: false,
                isEnabled: false,
                toolbarTheme: DevicePreviewToolBarThemeData.dark,
                backgroundTheme: DevicePreviewBackgroundThemeData.dark,
                isToolbarVisibleRight: false,
                isToolbarVisibleLeft: false,
              );
            }
            final isEnabled = store.data.isEnabled;
            final toolbarTheme = store.settings.toolbarTheme;
            final backgroundTheme = store.settings.backgroundTheme;
            final isToolbarVisibleRight = widget.isToolbarVisible &&
                store.data.isToolbarVisibleRight;
            final isToolbarVisibleLeft = widget.isToolbarVisible &&
                store.data.isToolbarVisibleLeft;
            return _LayoutModel(
              isInitialized: isInitialized,
              isEnabled: isEnabled,
              toolbarTheme: toolbarTheme,
              backgroundTheme: backgroundTheme,
              isToolbarVisibleRight: isToolbarVisibleRight,
              isToolbarVisibleLeft: isToolbarVisibleLeft,
            );
          },
          shouldRebuild: (prev, next) => prev != next,
          builder: (context, layoutModel, _) {
            if (!layoutModel.isInitialized) {
              return Builder(
                key: _appKeyPreview,
                builder: widget.builder,
              );
            }

            final toolbar = layoutModel.toolbarTheme.asThemeData();
            final background = layoutModel.backgroundTheme.asThemeData();
            return Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQueryObserver(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: toolbar.scaffoldBackgroundColor,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final mediaQuery = MediaQuery.of(context);
                      final isSmall = constraints.maxWidth < 700;

                      final bottomPanelOffset =
                          isSmall ? mediaQuery.padding.bottom + 52 : 0.0;
                      final previewChild = _buildPreviewContainer(
                        context,
                        background: background,
                        isEnabled: layoutModel.isEnabled,
                      );
                      return Stack(
                        children: <Widget>[
                          if (isSmall) ...[
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              bottom: bottomPanelOffset,
                              child: previewChild,
                            ),
                            Positioned(
                              key: const Key('Small'),
                              bottom: 0,
                              right: 0,
                              left: 0,
                              child: DevicePreviewSmallLayout(
                                toolsPanelRight: _toolsPanelRight,
                                toolsPanelLeft: _toolsPanelLeft,
                                maxMenuHeight: constraints.maxHeight * 0.5,
                                scaffoldKey: scaffoldKey,
                                isRight: true,
                                onMenuVisibleChanged: (isVisible) =>
                                    setState(() {
                                  _isToolPanelPopOverOpen = isVisible;
                                }),
                              ),
                            ),
                          ] else
                            Positioned.fill(
                              child: _buildLargeLayout(
                                context,
                                layoutModel: layoutModel,
                                toolbar: toolbar,
                                topPadding: mediaQuery.padding.top,
                                preview: previewChild,
                              ),
                            ),
                          if (isSmall)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              bottom: 0,
                              child: IgnorePointer(
                                ignoring: !_isToolPanelPopOverOpen,
                                child: Localizations(
                                  locale: const Locale('en', 'US'),
                                  delegates: const [
                                    GlobalMaterialLocalizations.delegate,
                                    GlobalCupertinoLocalizations.delegate,
                                    GlobalWidgetsLocalizations.delegate,
                                  ],
                                  child: Navigator(
                                    onGenerateInitialRoutes: (navigator, name) {
                                      return [
                                        MaterialPageRoute(
                                          builder: (context) => Scaffold(
                                            key: scaffoldKey,
                                            backgroundColor: Colors.transparent,
                                          ),
                                        ),
                                      ];
                                    },
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Container of the preview (theme, background and clipping).
  Widget _buildPreviewContainer(
    BuildContext context, {
    required ThemeData background,
    required bool isEnabled,
  }) {
    return Theme(
      data: background,
      child: Container(
        key: const Key('preview'),
        decoration: BoxDecoration(
          color: background.scaffoldBackgroundColor,
        ),
        child: ClipRect(
          child: isEnabled
              ? _buildPreview(context)
              : Builder(
                  key: _appKeyDisabled,
                  builder: widget.builder,
                ),
        ),
      ),
    );
  }

  StorybookPanelsConfig get _config =>
      widget.panelsConfig ?? const StorybookPanelsConfig();

  /// Large layout (>= 700px): collapsed strips on the edges and a
  /// [TrResizable] holding the visible panels plus the preview.
  Widget _buildLargeLayout(
    BuildContext context, {
    required _LayoutModel layoutModel,
    required ThemeData toolbar,
    required double topPadding,
    required Widget preview,
  }) {
    final hasLeft = _toolsPanelLeft.tools.isNotEmpty;
    final hasRight = _toolsPanelRight.tools.isNotEmpty;
    final leftVisible = hasLeft && layoutModel.isToolbarVisibleLeft;
    final rightVisible = hasRight && layoutModel.isToolbarVisibleRight;

    final Widget center;
    if (!leftVisible && !rightVisible) {
      _disposeController();
      center = preview;
    } else {
      center = LayoutBuilder(
        builder: (context, constraints) {
          final controller = _controllerFor(
            context,
            left: leftVisible,
            right: rightVisible,
            total: constraints.maxWidth,
          );
          final config = _config;
          final minExtents = <double>[
            if (leftVisible) config.leftPanelMinWidth,
            config.centerPreviewMinWidth,
            if (rightVisible) config.rightPanelMinWidth,
          ];
          return TrResizable(
            key: ValueKey<String>('resizable-$leftVisible-$rightVisible'),
            axis: Axis.horizontal,
            controller: controller,
            minExtents: minExtents,
            maxExtents: _maxExtents(leftVisible, rightVisible),
            style: TrResizableStyle.inherit(toolbar),
            handleSemanticsLabelBuilder: (index) =>
                leftVisible && index == 0
                    ? 'Redimensionar painel esquerdo'
                    : 'Redimensionar painel direito',
            onHandleDoubleTap: (_) => _resetRatios(),
            onResizeEnd: _persistRatios,
            children: <Widget>[
              if (leftVisible)
                DevicePreviewLargeLayout(
                  key: const Key('Large-toolsPanelLeft'),
                  tools: _toolsPanelLeft,
                  isRight: false,
                ),
              preview,
              if (rightVisible)
                DevicePreviewLargeLayout(
                  key: const Key('Large-toolsPanelRight'),
                  tools: _toolsPanelRight,
                  isRight: true,
                ),
            ],
          );
        },
      );
    }

    return Row(
      children: <Widget>[
        if (hasLeft && !leftVisible)
          _buildCollapsedStrip(context, isRight: false, topPadding: topPadding),
        Expanded(child: center),
        if (hasRight && !rightVisible)
          _buildCollapsedStrip(context, isRight: true, topPadding: topPadding),
      ],
    );
  }

  Widget _buildCollapsedStrip(
    BuildContext context, {
    required bool isRight,
    required double topPadding,
  }) {
    return SizedBox(
      width: _kCollapsedPanelWidth,
      child: Padding(
        padding: EdgeInsets.only(top: topPadding + 8),
        child: Align(
          alignment: Alignment.topCenter,
          child: _CollapseToggleButton(
            isRight: isRight,
            value: false,
            onChanged: (v) {
              final store = context.read<DevicePreviewStore>();
              store.data = isRight
                  ? store.data.copyWith(isToolbarVisibleRight: v)
                  : store.data.copyWith(isToolbarVisibleLeft: v);
            },
          ),
        ),
      ),
    );
  }

  List<double>? _maxExtents(bool left, bool right) {
    final config = _config;
    if (config.fullScreen) return null;
    final leftMax = config.leftPanelMaxWidth;
    final rightMax = config.rightPanelMaxWidth;
    if ((!left || leftMax == null) && (!right || rightMax == null)) {
      return null;
    }
    return <double>[
      if (left) leftMax ?? double.maxFinite,
      double.maxFinite,
      if (right) rightMax ?? double.maxFinite,
    ];
  }

  /// Returns the controller for the current topology, recreating it only
  /// when the visible panels or the [StorybookPanelsConfig] change.
  TrResizableController _controllerFor(
    BuildContext context, {
    required bool left,
    required bool right,
    required double total,
  }) {
    _resizableExtent = total;
    final topology = (left: left, right: right, config: _config);
    final existing = _controller;
    if (existing != null && _topology == topology) return existing;

    _disposeController();
    _store = context.read<DevicePreviewStore>();
    _topology = topology;
    return _controller = TrResizableController(
      initialRatios: _panelRatios(useCache: true),
    );
  }

  void _disposeController() {
    final controller = _controller;
    if (controller == null) return;
    _controller = null;
    _topology = null;
    // Disposed after the frame: the old `TrResizable` may still be attached.
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  /// Ratios `[left?, center, right?]` for the current topology, relative to
  /// the extent of the [TrResizable].
  List<double> _panelRatios({required bool useCache}) {
    final topology = _topology!;
    final config = topology.config;
    final total = _resizableExtent;
    final data = _store!.data;

    double width(
      double? cached,
      double? initialRatio,
      double base,
      double min,
      double? max,
    ) {
      var w = base;
      if (useCache && cached != null) {
        w = cached * total;
      } else if (!config.fullScreen && initialRatio != null) {
        w = initialRatio * total;
      }
      final upper = config.fullScreen ? null : max;
      w = w < min ? min : w;
      return upper != null && w > upper ? upper : w;
    }

    var leftWidth = topology.left
        ? width(
            data.leftPanelRatio,
            config.leftPanelInitialRatio,
            _toolsPanelLeft.panelWidth,
            config.leftPanelMinWidth,
            config.leftPanelMaxWidth,
          )
        : 0.0;
    var rightWidth = topology.right
        ? width(
            data.rightPanelRatio,
            config.rightPanelInitialRatio,
            _toolsPanelRight.panelWidth,
            config.rightPanelMinWidth,
            config.rightPanelMaxWidth,
          )
        : 0.0;

    // Keeps the preview above its minimum by shrinking the side panels.
    final excess =
        leftWidth + rightWidth - (total - config.centerPreviewMinWidth);
    if (excess > 0) {
      final leftSlack =
          topology.left ? leftWidth - config.leftPanelMinWidth : 0.0;
      final rightSlack =
          topology.right ? rightWidth - config.rightPanelMinWidth : 0.0;
      final slack = leftSlack + rightSlack;
      if (slack > 0) {
        final factor = excess >= slack ? 1.0 : excess / slack;
        leftWidth -= leftSlack * factor;
        rightWidth -= rightSlack * factor;
      }
    }

    final leftRatio = leftWidth / total;
    final rightRatio = rightWidth / total;
    return <double>[
      if (topology.left) leftRatio,
      1.0 - leftRatio - rightRatio,
      if (topology.right) rightRatio,
    ];
  }

  /// Saves the ratios of the visible panels, preserving the last saved ratio
  /// of a collapsed one. The store debounces the storage write.
  void _persistRatios() {
    final controller = _controller;
    final store = _store;
    final topology = _topology;
    if (controller == null || store == null || topology == null) return;
    final ratios = controller.ratios;
    store.updatePanelRatiosSilent(
      leftPanelRatio: topology.left ? ratios.first : null,
      rightPanelRatio: topology.right ? ratios.last : null,
    );
  }

  /// Restores the default ratios of the visible panels only.
  void _resetRatios() {
    final controller = _controller;
    if (controller == null || _topology == null) return;
    controller.setRatios(_panelRatios(useCache: false));
    _persistRatios();
  }

  /// The repaint key used for rendering screenshots.
  final _repaintKey = GlobalKey();

  /// A stream that sends a new value each time the user takes
  /// a new screenshot.
  StreamController<DeviceScreenshot>? _onScreenshot;

  /// RN-03.3: Keys separadas para cada Builder
  final GlobalKey _appKeyPreview = GlobalKey();
  final GlobalKey _appKeyDisabled = GlobalKey();
}

/// Selector (switch) mostrado no canto da tela quando o painel
/// lateral está colapsado. Mantém o mesmo "seletor" usado pelo
/// `ToolPanel` quando expandido (vide `tool_panel.dart`), trocando
/// apenas o estado `isToolbarVisible*` correspondente: ligado = painel
/// visível, desligado = painel oculto.
class _CollapseToggleButton extends StatelessWidget {
  const _CollapseToggleButton({
    required this.isRight,
    required this.value,
    required this.onChanged,
  });

  final bool isRight;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // Cores fixas (não dependem do `Theme.of(context)`) para que a
    // aparência do switch **nunca mude**, independentemente do estado
    // (ativado/desativado) ou de qualquer re-renderização do contexto
    // (expandir/colapsar o painel lateral pode alterar o `Theme`
    // herdado do app pré-visualizado). Assim o switch apenas alterna
    // o thumb entre ligado e desligado, sem mudança visual.
    const trackColor = Color(0xFFB0B0B0);
    const thumbColor = Color(0xFFE0E0E0);
    const outlineColor = Color(0xFF8A8A8A);
    return Material(
      color: const Color(0xFF2A2A2A),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: thumbColor,
          activeTrackColor: trackColor,
          inactiveThumbColor: thumbColor,
          inactiveTrackColor: trackColor,
          trackOutlineColor: const WidgetStatePropertyAll(outlineColor),
        ),
      ),
    );
  }
}
