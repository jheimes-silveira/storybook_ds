import 'dart:convert';
import 'dart:io';
import 'package:storybook_ds/src/device_preview/state/state.dart';

import '../storage.dart';

/// A storage that saves device preview user preferences into
/// a single [file] as json content.
class FileDevicePreviewStorage extends DevicePreviewStorage {
  FileDevicePreviewStorage({
    required this.filePath,
  });

  /// The file to which the json content is saved to.
  final String filePath;

  /// Save the current preferences.
  @override
  Future<void> save(DevicePreviewData data) async {
    _saveData = data;
    _saveTask ??= _save();
    await _saveTask;
  }

  /// Load the last saved preferences.
  @override
  Future<DevicePreviewData?> load() async {
    final json = await File(filePath).readAsString();
    if (json.isEmpty) return null;
    return DevicePreviewData.fromJson(jsonDecode(json));
  }

  Future<void>? _saveTask;

  DevicePreviewData? _saveData;

  Future<void> _save() async {
    try {
      while (_saveData != null) {
        final dataToSave = _saveData!;
        _saveData = null;
        await File(filePath).writeAsString(jsonEncode(dataToSave.toJson()));
      }
    } finally {
      _saveTask = null;
    }
  }
}
