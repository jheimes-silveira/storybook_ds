import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../state/state.dart';
import '../storage.dart';

/// A storage that keeps all preferences stored as json in the
/// preference entry with the [preferenceKey] key.
class PreferencesDevicePreviewStorage extends DevicePreviewStorage {
  PreferencesDevicePreviewStorage({
    this.preferenceKey = defaultPreferencesKey,
  });

  /// The preferences key used to save the user configuration.
  final String preferenceKey;

  /// The default preferences key used to save the user configuration.
  static const String defaultPreferencesKey = 'device_preview.settings';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Load the last saved preferences.
  @override
  Future<DevicePreviewData?> load() async {
    final shared = await _getPrefs();
    final json = shared.getString(preferenceKey);
    if (json == null || json.isEmpty) return null;
    return DevicePreviewData.fromJson(jsonDecode(json));
  }

  /// Save the current preferences.
  @override
  Future<void> save(DevicePreviewData data) async {
    final shared = await _getPrefs();
    await shared.setString(preferenceKey, jsonEncode(data.toJson()));
  }
}
