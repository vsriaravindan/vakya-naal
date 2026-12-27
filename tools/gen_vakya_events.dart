// Generates the native background-table JSONs (tithi.json, moon.json) from
// the Vakya model. These are read by the Kotlin receivers; the Flutter UI
// computes live from the same model.
//
// Run from the project root:
//   dart run tools/gen_vakya_events.dart
import 'dart:convert';
import 'dart:io';

import 'package:vakya_naal/core/vakya.dart';

const double istOffsetMs = 19800000;
const int baseMs = -631152000000; // 1950-01-01T00:00:00Z
const double epochJd = 2433282.5; // 1950-01-01 00:00 UT

double jdUtc(int ms) => ms / 86400000.0 + 2440587.5;

void main() {
  final raw = File('assets/data/vakya_tables.json').readAsStringSync();
  VakyaModel.instance.loadJson(raw);
  final m = VakyaModel.instance;

  final startMs = DateTime.utc(1899, 12, 31, 0, 0).millisecondsSinceEpoch;
  final endMs = DateTime.utc(2151, 1, 2, 0, 0).millisecondsSinceEpoch;

  double lon(int planet, int ms) => m.siderealLongitude(planet, jdUtc(ms));
  int tithiAt(int ms) {
    final e = (lon(1, ms) - lon(0, ms)) % 360.0;
    final t = (((e + 360.0) % 360.0) / 12.0).floor() + 1;
    return t > 30 ? 30 : t;
  }

  int moonSignAt(int ms) => (lon(1, ms) / 30.0).floor() % 12;

  List<List<int>> events(int Function(int) valueAt, int stepMs, bool Function(int) changed) {
    // Coarse scan + bisection to the second. The first row carries the value
    // active at the scan start so lookups before 1900 still work.
    final rows = <List<int>>[];
    var t = startMs;
    var prev = valueAt(t);
    rows.add([prev, ((jdUtc(t) - epochJd) * 1440).round() - 1]);
    var lastMinute = rows.first[1];
    while (t < endMs) {
      final next = t + stepMs;
      final v = valueAt(next);
      if (v != prev) {
        var lo = t, hi = next;
        while (hi - lo > 500) {
          final mid = (lo + hi) >> 1;
          if (valueAt(mid) == prev) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        var minute = ((jdUtc(hi) - epochJd) * 1440).round();
        if (minute <= lastMinute) minute = lastMinute + 1;
        rows.add([v, minute]);
        lastMinute = minute;
        prev = v;
      }
      t = next;
    }
    return rows;
  }

  final t0 = DateTime.now();
  final tithiRows = events(tithiAt, 20 * 60000, (v) => v != v);
  stdout.writeln('tithi rows: ${tithiRows.length} (${DateTime.now().difference(t0).inSeconds}s)');
  File('assets/data/tithi.json').writeAsStringSync(jsonEncode({'epoch': '1950-01-01T00:00:00Z', 'rows': tithiRows}));

  final t1 = DateTime.now();
  final moonRows = events(moonSignAt, 30 * 60000, (v) => v != v);
  stdout.writeln('moon rows: ${moonRows.length} (${DateTime.now().difference(t1).inSeconds}s)');
  File('assets/data/moon.json').writeAsStringSync(jsonEncode({'epoch': '1950-01-01T00:00:00Z', 'rows': moonRows}));
}
