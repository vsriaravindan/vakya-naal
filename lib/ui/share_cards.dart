import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import '../core/dinam_controller.dart';
import '../core/festivals.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/name_letters.dart';
import '../core/tithi.dart';
import '../core/names.dart';
import 'display.dart';
import 'kit.dart';
import 'palette.dart';
import 'txt.dart';
import 'widgets.dart';

enum ShareKind { jathagam, month }

Future<void> showShareCardSheet(
  BuildContext context,
  DinamController c, {
  required ShareKind kind,
  int? year,
  int? month,
}) {
  return showSheet<void>(
    context,
    builder: (ctx) => _ShareCardSheet(controller: c, kind: kind, year: year, month: month),
  );
}

class _ShareCardSheet extends StatefulWidget {
  const _ShareCardSheet({required this.controller, required this.kind, this.year, this.month});
  final DinamController controller;
  final ShareKind kind;
  final int? year;
  final int? month;

  @override
  State<_ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<_ShareCardSheet> {
  final GlobalKey _boundary = GlobalKey();
  bool _busy = false;

  Future<void> _share({required bool pdf}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final boundary = _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('card not ready');
      final image = await boundary.toImage(pixelRatio: 2.2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('no image data');
      final dir = await widget.controller.filesDir();
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final name = widget.kind == ShareKind.jathagam ? 'jathagam_$stamp.png' : 'panchangam_$stamp.png';
      final f = File('$dir/share/$name');
      await f.parent.create(recursive: true);
      await f.writeAsBytes(data.buffer.asUint8List(), flush: true);
      final msg = await widget.controller.platform.shareCard(f.path, asPdf: pdf);
      if (mounted && msg.isNotEmpty) showToast(context, tr(msg));
    } catch (_) {
      if (mounted) showToast(context, tr('Could not create the card'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isJath = widget.kind == ShareKind.jathagam;
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92, maxWidth: 540),
          decoration: const BoxDecoration(
            color: Color(0xFFEFE6D5),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Txt(
                        isJath ? 'Share jathagam' : 'Share month panchangam',
                        style: displayStyle(24, color: Palette.light.ink, height: 1.05),
                      ),
                    ),
                    GhostButton('Close', dense: true, onTap: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                  child: Center(
                    child: RepaintBoundary(
                      key: _boundary,
                      child: isJath
                          ? _JathagamCard(controller: c)
                          : _MonthCard(controller: c, year: widget.year!, month: widget.month!),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('share_card_image'),
                        onPressed: _busy ? null : () => _share(pdf: false),
                        icon: const Icon(Icons.image_rounded, size: 18),
                        label: Txt('Share image'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('share_card_pdf'),
                        onPressed: _busy ? null : () => _share(pdf: true),
                        icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                        label: Txt('Share PDF'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- jathagam card

class _JathagamCard extends StatelessWidget {
  const _JathagamCard({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = Palette.light;
    final chart = c.birthChart;
    if (chart == null) {
      return Container(width: 340, padding: const EdgeInsets.all(20), color: p.paper, child: Txt('Add birth details first', style: sansStyle(14, color: p.ink)));
    }
    final nowMs = c.nowMs;
    final tree = chart.dasha;
    final active = tree.activeAt(nowMs);
    final moon = chart.planets[1];
    final lagnaLord = rasiLords[chart.lagna.sign];
    final letters = [for (var i = 0; i < 4; i++) nameLetterFor(chart.nakshatra, i + 1, tamil: L10n.isTa)].join(' · ');
    final chosen = nameLetterFor(chart.nakshatra, moon.pada, tamil: L10n.isTa);
    final dateTxt = c.prefs.birthDate.trim().isEmpty ? dateDMonY(chart.birthMs) : fmtDateIso(c.prefs.birthDate);
    final timeTxt = c.prefs.birthTime.trim().isEmpty ? timeHHmm(chart.birthMs) : fmtTime12(c.prefs.birthTime);
    final chartLabels = chart.rasiChart();

    return Container(
      width: 360,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(color: const Color(0xFFFFFCF6), borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt('Vakya Naal', style: displayStyle(26, color: p.ink, height: 1.0)),
                    Txt('வாக்கிய நாள் · Jathagam card', style: tamilStyle(11, color: p.goldDeep, weight: FontWeight.w700)),
                  ],
                ),
              ),
              Txt(trArgs('Nakshatra: {nak}', {'nak': lNak(chart.nakshatra)}), style: sansStyle(11, color: p.inkSoft, weight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: p.line),
          const SizedBox(height: 10),
          Txt(lDefault(c.prefs.birthName), style: displayStyle(24, color: p.ink, height: 1.05)),
          const SizedBox(height: 2),
          Txt('$dateTxt · $timeTxt · ${c.prefs.birthPlace.isEmpty ? lDefault('Custom') : c.prefs.birthPlace}', style: sansStyle(11.5, color: p.inkSoft)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: _MiniSouthChart(labels: chartLabels, lagnaSign: chart.lagna.sign, title: 'Rasi · D1', p: p),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Kv('Lagna', '${lRasi(chart.lagna.sign)} ${chart.lagna.degreeText}', p: p),
                    _Kv('Lagna lord', lLord(lagnaLord), p: p),
                    _Kv('Chandra', '${moon.rasi} ${moon.degreeText}', p: p),
                    _Kv('Nakshatra', '${lNak(chart.nakshatra)} · ${lPada(moon.pada)}', p: p),
                    _Kv('Name letter', chosen, p: p),
                    _Kv('All four', letters, p: p),
                    _Kv('Dasha', '${lLord(active[0].lord)} · ${lLord(active[1].lord)}', p: p),
                    _Kv('Tithi', chart.tithiName, p: p),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: p.line),
          const SizedBox(height: 8),
          Txt('Grahas', style: sansStyle(12, color: p.ink, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          for (final g in chart.planets)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.5),
              child: Row(
                children: [
                  SizedBox(width: 70, child: Txt(lLord(g.name), style: sansStyle(10.5, color: p.ink, weight: FontWeight.w700))),
                  Expanded(child: Txt('${g.rasi} ${g.degreeText}', style: sansStyle(10, color: p.inkSoft))),
                  Expanded(child: Txt('${lNak(g.nakshatra)} · ${lPada(g.pada)}', style: sansStyle(10, color: p.inkSoft))),
                  SizedBox(width: 42, child: Txt(L10n.isTa ? '${g.house}-ம் வீடு' : 'H${g.house}', style: sansStyle(9.5, color: p.inkSoft), textAlign: TextAlign.right)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Container(height: 1, color: p.line),
          const SizedBox(height: 6),
          Txt('Generated offline by Vakya Naal · github.com/vsriaravindan/vakya-naal', style: sansStyle(8.5, color: p.inkSoft)),
        ],
      ),
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv(this.k, this.v, {required this.p});
  final String k;
  final String v;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 66, child: Txt(k, style: sansStyle(9.5, color: p.inkSoft, weight: FontWeight.w600))),
          Expanded(child: Txt(v, style: sansStyle(10.5, color: p.ink, weight: FontWeight.w700, height: 1.25))),
        ],
      ),
    );
  }
}

class _MiniSouthChart extends StatelessWidget {
  const _MiniSouthChart({required this.labels, required this.lagnaSign, required this.title, required this.p});
  final List<List<String>> labels;
  final int lagnaSign;
  final String title;
  final Palette p;

  static const List<int> _layout = [
    11, 0, 1, 2,
    10, -1, -1, 3,
    9, -1, -1, 4,
    8, 7, 6, 5,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: p.night, borderRadius: BorderRadius.circular(12)),
      child: Stack(
        children: [
          Column(
            children: [
              for (var r = 0; r < 4; r++)
                Expanded(
                  child: Row(
                    children: [
                      for (var c = 0; c < 4; c++)
                        Expanded(child: _cell(_layout[r * 4 + c])),
                    ],
                  ),
                ),
            ],
          ),
          Center(
            child: Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Color(0xFF121831)),
              child: Txt(title, style: sansStyle(10, color: p.onNight, weight: FontWeight.w700), textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(int sign) {
    if (sign < 0) return const SizedBox.shrink();
    final names = labels[sign];
    return Container(
      margin: const EdgeInsets.all(1),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: sign == lagnaSign ? p.onNight.withValues(alpha: 0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: sign == lagnaSign ? p.saffron : p.onNight.withValues(alpha: 0.14), width: 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Txt(lRasi(sign).substring(0, lRasi(sign).length > 2 ? 2 : lRasi(sign).length), style: sansStyle(6.5, color: sign == lagnaSign ? p.saffron : p.nightSoft, weight: FontWeight.w600)),
          Expanded(
            child: Wrap(
              spacing: 2,
              children: [
                for (final n in names)
                  Txt(grahaLetter(n), style: sansStyle(8, color: n == 'Lagna' ? p.saffron : p.onNight, weight: FontWeight.w700, height: 1.15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- month card

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.controller, required this.year, required this.month});
  final DinamController controller;
  final int year;
  final int month; // 0-based

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = Palette.light;
    final t = Tithi.instance;
    final days = DateTime.utc(year, month + 2, 0).day;
    final firstMs = Tithi.utcMs(year, month + 1, 1, 0, 0) - istOffsetMs;
    final lastMs = firstMs + (days - 1) * 86400000;
    final smStart = t.monthAt(t.sunriseFor(firstMs, c.lat, c.lon));
    final smEnd = t.monthAt(t.sunriseFor(lastMs, c.lat, c.lon));
    final solar = smStart == smEnd ? lTamilMonth(smStart) : '${lTamilMonth(smStart)} – ${lTamilMonth(smEnd)}';

    return Container(
      width: 360,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(color: const Color(0xFFFFFCF6), borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Txt('${L10n.isTa ? 'வாக்கிய நாள்' : 'Vakya Naal'} · ${lGregMonth(month)} $year', style: displayStyle(22, color: p.ink, height: 1.0)),
                    const SizedBox(height: 2),
                    Txt('$solar · ${tr('Tamil panchangam')}', style: tamilStyle(11, color: p.goldDeep, weight: FontWeight.w700)),
                  ],
                ),
              ),
              Txt('வாக்கிய நாள்', style: tamilStyle(14, color: p.goldDeep, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: p.line),
          for (var d = 1; d <= days; d++)
            _dayRow(p, t, c, firstMs + (d - 1) * 86400000, d),
          const SizedBox(height: 6),
          Container(height: 1, color: p.line),
          const SizedBox(height: 5),
          Txt('Generated offline by Vakya Naal · github.com/vsriaravindan/vakya-naal', style: sansStyle(8.5, color: p.inkSoft)),
        ],
      ),
    );
  }

  Widget _dayRow(Palette p, Tithi t, DinamController c, int ms, int day) {
    final local = Tithi.local(ms);
    final sunrise = t.sunriseFor(ms, c.lat, c.lon);
    final sunset = t.sunsetFor(ms, c.lat, c.lon);
    final tithi = t.at(sunset)[0];
    final nak = t.nakshatraAt(sunrise);
    final marks = Festivals.instance.forDay(ms, c.lat, c.lon, sunset);
    final isSunday = local.weekday % 7 == 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Txt(
              '$day ${lWeekdayShortSun(local.weekday % 7)}',
              style: sansStyle(8.5, color: isSunday ? p.vermilion : p.ink, weight: FontWeight.w700),
            ),
          ),
          SizedBox(width: 58, child: Txt(tithiShort(tithi), style: sansStyle(8.5, color: p.ink, weight: FontWeight.w600))),
          SizedBox(width: 72, child: Txt(lNak(nak), style: sansStyle(8.5, color: p.inkSoft))),
          Expanded(
            child: Txt(
              marks.map((m) => tr(m.name)).join(', '),
              style: sansStyle(8.5, color: p.goldDeep, weight: FontWeight.w600, height: 1.15),
            ),
          ),
        ],
      ),
    );
  }
}
