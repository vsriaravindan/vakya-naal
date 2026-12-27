import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where the preferences JSON lives. File-backed on device, memory in tests.
abstract class PrefsStore {
  Future<String?> read();
  Future<void> write(String data);
  Future<String> filesDir();
  Future<void> wipeFiles();
}

class FilePrefsStore implements PrefsStore {
  Directory? _dir;

  Future<Directory> _dirObj() async {
    final d = _dir ?? await getApplicationSupportDirectory();
    _dir = d;
    return d;
  }

  Future<File> _file() async => File('${(await _dirObj()).path}/vakyanaal_prefs.json');

  @override
  Future<String?> read() async {
    final f = await _file();
    if (!await f.exists()) return null;
    return f.readAsString();
  }

  @override
  Future<void> write(String data) async {
    final f = await _file();
    await f.parent.create(recursive: true);
    // Write then rename so a crash mid-write never truncates the prefs.
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(data, flush: true);
    await tmp.rename(f.path);
  }

  @override
  Future<String> filesDir() async => (await _dirObj()).path;

  @override
  Future<void> wipeFiles() async {
    final d = await _dirObj();
    if (!await d.exists()) return;
    await for (final e in d.list()) {
      try {
        await e.delete(recursive: true);
      } catch (_) {}
    }
  }
}

class MemoryPrefsStore implements PrefsStore {
  String? data;
  MemoryPrefsStore([this.data]);
  final List<String> keptFiles = [];

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String data) async => this.data = data;

  @override
  Future<String> filesDir() async => '/tmp/vakyanaal-test-files';

  @override
  Future<void> wipeFiles() async {
    data = null;
    keptFiles.clear();
  }
}
