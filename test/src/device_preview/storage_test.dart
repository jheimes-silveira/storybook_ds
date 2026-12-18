import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:storybook_ds/src/device_preview/state/state.dart';
import 'package:storybook_ds/src/device_preview/storage/file/file.dart';
import 'package:storybook_ds/src/device_preview/storage/storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('DevicePreviewStorage', () {
    test('none factory creates NoDevicePreviewStorage', () {
      final storage = DevicePreviewStorage.none();

      expect(storage, isA<NoDevicePreviewStorage>());
    });
  });

  group('NoDevicePreviewStorage', () {
    test('load returns null', () async {
      const storage = NoDevicePreviewStorage();

      final result = await storage.load();

      expect(result, isNull);
    });

    test('save completes without error', () async {
      const storage = NoDevicePreviewStorage();
      const data = DevicePreviewData(
        locale: 'en-US',
        isDarkMode: true,
      );

      await expectLater(
        storage.save(data),
        completes,
      );
    });
  });

  group('FileDevicePreviewStorage and PreferencesDevicePreviewStorage', () {
    test(
        'storage saves immediately without 500ms delay and respects preferenceKey',
        () async {
      SharedPreferences.setMockInitialValues({});
      final tempDir = Directory.systemTemp.createTempSync(
        'device_preview_storage_test_',
      );
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      const data = DevicePreviewData(
        locale: 'pt_BR',
        isDarkMode: true,
      );

      // FileDevicePreviewStorage: immediate write and read on real filesystem
      final tempFile = File('${tempDir.path}/device_preview.json');
      final fileStorage = FileDevicePreviewStorage(filePath: tempFile.path);
      final fileStopwatch = Stopwatch()..start();
      await fileStorage.save(data);
      fileStopwatch.stop();

      expect(fileStopwatch.elapsedMilliseconds, lessThan(500));

      final loadedFromFile = await fileStorage.load();
      expect(loadedFromFile, isNotNull);
      expect(loadedFromFile!.locale, 'pt_BR');
      expect(loadedFromFile.isDarkMode, isTrue);

      // FileDevicePreviewStorage: empty file returns null
      final emptyFile = File('${tempDir.path}/empty.json')
        ..writeAsStringSync('');
      final emptyFileStorage = FileDevicePreviewStorage(
        filePath: emptyFile.path,
      );
      expect(await emptyFileStorage.load(), isNull);

      // PreferencesDevicePreviewStorage: immediate write and preferenceKey isolation
      final customPrefsStorage = DevicePreviewStorage.preferences(
        preferenceKey: 'custom.storybook.key',
      );
      final defaultPrefsStorage = DevicePreviewStorage.preferences();

      final prefsStopwatch = Stopwatch()..start();
      await customPrefsStorage.save(data);
      prefsStopwatch.stop();

      expect(prefsStopwatch.elapsedMilliseconds, lessThan(500));

      final loadedFromCustomPrefs = await customPrefsStorage.load();
      expect(loadedFromCustomPrefs, isNotNull);
      expect(loadedFromCustomPrefs!.locale, 'pt_BR');
      expect(loadedFromCustomPrefs.isDarkMode, isTrue);
      expect(await defaultPrefsStorage.load(), isNull);
    });
  });
}
