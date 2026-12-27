import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'vakya.dart';

/// Facade over the Vakya (Vakyakarana) model: nirayana longitudes, Vakya
/// sunrise/sunset and the udayamana Lagna. See [VakyaModel] for the method
/// and its source (Vakyakarana with Laghuprakasika by Sundararaja, 1962;
/// ported from PyJHora's vakya_panchanga).
class Ephemeris {
  Ephemeris._();
  static final Ephemeris instance = Ephemeris._();

  bool loaded = false;

  Future<void> load([AssetBundle? bundle]) async {
    if (loaded) return;
    final raw = await (bundle ?? rootBundle).loadString('assets/data/vakya_tables.json');
    VakyaModel.instance.loadJson(raw);
    loaded = true;
  }

  /// Synchronous loader used by tests and the data tools.
  void loadFromJson(String raw) {
    VakyaModel.instance.loadJson(raw);
    loaded = true;
  }

  VakyaModel get model => VakyaModel.instance;

  /// Nirayana longitude in degrees [0, 360) of [planet] (0 Sun .. 8 Ketu) at
  /// UT Julian day [jdUt].
  double longitude(int planet, double jdUt) => VakyaModel.instance.siderealLongitude(planet, jdUt);

  /// Vakya sunrise as a local civil Julian day for the civil date of [jdLocalCivil].
  double sunriseJdLocal(double jdLocalCivil, double lat, double lon) =>
      VakyaModel.instance.sunriseJdLocal(jdLocalCivil, lat, lon);

  /// Vakya sunset as a local civil Julian day for the civil date of [jdLocalCivil].
  double sunsetJdLocal(double jdLocalCivil, double lat, double lon) =>
      VakyaModel.instance.sunsetJdLocal(jdLocalCivil, lat, lon);

  /// Nirayana Lagna (degrees) by the Vakya udayamana method at UT Julian day
  /// [jdUt] for latitude [lat] and longitude [lon] (IST civil time).
  double ascendant(double jdUt, double lat, double lon) =>
      VakyaModel.instance.ascendantLongitude(jdUt + VakyaModel.timezone / 24.0, lat, lon);

  /// Vakya precession (ayanamsa) at UT Julian day [jdUt].
  double ayanamsa(double jdUt) => VakyaModel.instance.ayanamsaAtJdUtc(jdUt);

  static const double _jdUnixEpoch = 2440587.5;

  /// Julian Day (UT) for Unix epoch milliseconds.
  static double jdFromMs(int ms) => ms / 86400000.0 + _jdUnixEpoch;

  /// Unix epoch milliseconds for a Julian Day (UT).
  static int msFromJd(double jd) => ((jd - _jdUnixEpoch) * 86400000.0).round();
}
