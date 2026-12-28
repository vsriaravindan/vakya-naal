import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Device capabilities used by the app. The real implementation is a thin
/// Kotlin MethodChannel; tests use [FakeDinamPlatform].
abstract class DinamPlatform {
  /// Returns a human message: "Wallpaper applied" / "Could not open …" etc.
  Future<String> applyWallpaper(String path, {required bool manual});
  Future<bool> captureWallpaper();
  Future<String> restoreWallpaper(String fallbackPath);
  Future<void> scheduleJobs();
  Future<void> evaluateNow();
  Future<void> checkChandraNow();
  Future<void> syncState(String stateJson);
  Future<bool> requestNotificationPermission();
  Future<String?> pickImageFile(String filesDir);

  /// Shares a rendered card as image or converts it to a one-page PDF first.
  Future<String> shareCard(String path, {bool asPdf = false});

  /// Writes the backup JSON to a file and opens the share sheet.
  Future<String> exportBackup(String json);

  /// Opens the system document picker and returns the chosen backup text.
  Future<String?> importBackup();

  /// Asks the launcher to pin the panchangam widget to the home screen.
  Future<bool> pinWidget();
}

class NativeDinamPlatform implements DinamPlatform {
  static const MethodChannel _ch = MethodChannel('app.vakyanaal/native');
  final ImagePicker _picker = ImagePicker();

  Future<String> _str(String method, [Map<String, Object?>? args]) async {
    try {
      final r = await _ch.invokeMethod<String>(method, args);
      return r ?? '';
    } on MissingPluginException {
      return '';
    } on PlatformException catch (e) {
      return e.message ?? 'Failed';
    }
  }

  @override
  Future<String> applyWallpaper(String path, {required bool manual}) =>
      _str('applyWallpaper', {'path': path, 'manual': manual});

  @override
  Future<bool> captureWallpaper() async {
    try {
      return await _ch.invokeMethod<bool>('captureWallpaper') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<String> restoreWallpaper(String fallbackPath) =>
      _str('restoreWallpaper', {'fallback': fallbackPath});

  @override
  Future<void> scheduleJobs() async {
    try {
      await _ch.invokeMethod<void>('scheduleJobs');
    } catch (_) {}
  }

  @override
  Future<void> evaluateNow() async {
    try {
      await _ch.invokeMethod<void>('evaluateNow');
    } catch (_) {}
  }

  @override
  Future<void> checkChandraNow() async {
    try {
      await _ch.invokeMethod<void>('checkChandraNow');
    } catch (_) {}
  }

  @override
  Future<void> syncState(String stateJson) async {
    try {
      await _ch.invokeMethod<void>('syncState', {'state': stateJson});
    } catch (_) {}
  }

  @override
  Future<bool> requestNotificationPermission() async {
    try {
      return await _ch.invokeMethod<bool>('requestNotificationPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> shareCard(String path, {bool asPdf = false}) =>
      _str('shareCard', {'path': path, 'pdf': asPdf});

  @override
  Future<String> exportBackup(String json) =>
      _str('exportBackup', {'json': json});

  @override
  Future<String?> importBackup() async {
    try {
      return await _ch.invokeMethod<String>('importBackup');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> pinWidget() async {
    try {
      return await _ch.invokeMethod<bool>('pinWidget') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<String?> pickImageFile(String filesDir) async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 90,
      requestFullMetadata: false,
    );
    if (picked == null) return null;
    try {
      final name = 'wall_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final dst = File('$filesDir/$name');
      await dst.parent.create(recursive: true);
      await File(picked.path).copy(dst.path);
      return dst.path;
    } catch (_) {
      return null;
    }
  }
}

class FakeDinamPlatform implements DinamPlatform {
  String applyResult = 'Wallpaper applied';
  String restoreResult = 'Wallpaper restored';
  bool captureResult = true;
  final List<String> applied = [];
  final List<String> restored = [];
  final List<String> syncedStates = [];
  int schedules = 0;
  int evaluates = 0;
  int chandraChecks = 0;
  bool permissionGranted = true;
  String? nextPickedImage;
  final List<String> sharedCards = [];
  final List<bool> sharedAsPdf = [];
  String exportedBackup = '';
  String? nextBackupImport;
  bool pinWidgetResult = true;
  int widgetPins = 0;

  @override
  Future<String> applyWallpaper(String path, {required bool manual}) async {
    applied.add('${manual ? 'manual' : 'auto'}:$path');
    return applyResult;
  }

  @override
  Future<bool> captureWallpaper() async => captureResult;

  @override
  Future<String> restoreWallpaper(String fallbackPath) async {
    restored.add(fallbackPath);
    return restoreResult;
  }

  @override
  Future<void> scheduleJobs() async => schedules++;

  @override
  Future<void> evaluateNow() async => evaluates++;

  @override
  Future<void> checkChandraNow() async => chandraChecks++;

  @override
  Future<void> syncState(String stateJson) async => syncedStates.add(stateJson);

  @override
  Future<bool> requestNotificationPermission() async => permissionGranted;

  @override
  Future<String?> pickImageFile(String filesDir) async => nextPickedImage;

  @override
  Future<String> shareCard(String path, {bool asPdf = false}) async {
    sharedCards.add(path);
    sharedAsPdf.add(asPdf);
    return 'Shared';
  }

  @override
  Future<String> exportBackup(String json) async {
    exportedBackup = json;
    return 'Backup ready';
  }

  @override
  Future<String?> importBackup() async => nextBackupImport;

  @override
  Future<bool> pinWidget() async {
    widgetPins++;
    return pinWidgetResult;
  }
}
