import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import 'kit.dart';
import 'logo.dart';
import 'palette.dart';
import 'txt.dart';
import 'widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BackHeader(title: 'About Vakya Naal', subtitle: 'Version 1.2.0 · Tamil Vakya panchangam', onBack: c.closeOverlay),
        NightPanel(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const VakyaMark(size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Txt('Vakya Naal', style: displayStyle(46, color: p.onNight, height: 0.95)),
                        ),
                        Txt('வாக்கிய நாள்', style: tamilStyle(20, color: p.saffron, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Txt(
                'A Tamil panchangam and jyotish companion built on the traditional Vakya (Vakyakarana) method — Kali ahargana, the Vakya tables, Vakya sunrise and udayamana Lagna, all computed on your phone.',
                style: sansStyle(13.5, color: p.onNight, height: 1.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill('Offline · no INTERNET permission', tone: 'night', filled: false, icon: Icons.lock_outline_rounded, fontSize: 11.5),
                  Pill('Vakya model · Kali ahargana', tone: 'night', filled: false, icon: Icons.menu_book_rounded, fontSize: 11.5),
                ],
              ),
              const SizedBox(height: 10),
              Txt(
                'INDEPENDENT BUILD · built by Sri Aravindan on the Vakyakarana rules. Not affiliated with or endorsed by any traditional panchangam publisher.',
                style: sansStyle(11.5, color: p.nightSoft, height: 1.45),
              ),
            ],
          ),
        ),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('What is inside Vakya Naal', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 8),
              for (final line in const [
                'Porutham: marriage matching with the ten poruthams and Kuja dosha from two birth details.',
                'Muhurta finder: scan 30–90 days for a good day for a wedding, housewarming, vehicle purchase, naming ceremony, upanayanam, business opening or travel.',
                'Home-screen widget with today\'s tithi, nakshatra, sunrise/sunset, Rahu kalam and good time; optional morning panchangam and personal transit alerts (dasha, Sade Sati, peyarchi, janma nakshatra).',
                'Share jathagam and monthly panchangam cards as image or PDF; back up and restore all data as one JSON file.',
                'Elder-friendly mode with larger text, simpler Today layout and higher contrast; good-time-now banner; Today date picker; Namakaranam name letters.',
                'Full Tamil interface: switch English / தமிழ் in More → App language. Every label, reading, dialog, date and alert is translated, and the choice is remembered.',
                'Vakya panchangam: tithi, nakshatra, yoga, karana, Tamil solar month, Rahu kalam, Yamagandam, Kuligai, Abhijit, Brahma muhurta and the 16-part Gowri panchangam — read at Vakya sunrise or sunset.',
                'Jathagam: Rasi and Navamsa charts, nine grahas with degree, nakshatra pada, house and dignity, Kuja dosha and the janma nakshatra day.',
                'Vimshottari dasha in three levels from the Vakya Moon, using the Vakya (Surya Siddhanta) year of 365.2587565 days.',
                'Gochara for all twelve rasis on any day, Sade Sati, Chandra Ashtamam, and full Sarva and Bhinna Ashtakavarga from Vakya positions.',
                'Muhurta windows, a month calendar, vratham wallpapers, shraddha dates and 6,540 Indian places — all offline.',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.check_circle_rounded, size: 15, color: p.good),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Txt(line, style: sansStyle(12.5, color: p.ink, height: 1.42))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('Where the numbers come from', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 6),
              LedgerRow(
                label: 'Vakya model',
                value: 'Vakyakarana with Laghuprakasika by Sundararaja',
                sub: 'Kuppanna Sastri & Sarma, Kuppanna Sastri Research Institute, Madras, 1962. Kali ahargana; Sun\'s Bhupajna table; Moon\'s 248-row table; star-planet Mandala/Cycle tables; Vakya precession, Cara and Rasimanas. Not Drik / Swiss Ephemeris.',
                icon: Icons.menu_book_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Cross-check',
                value: 'PyJHora 5.0.8.5 · vakya_panchanga',
                sub: 'Open-source implementation (AGPL-3.0-or-later) that passes all 68 worked-example checks of the book. Vakya Naal\'s Dart port is tested against those book examples and PyJHora on 13 panchanga cases, 3 birth charts, dasha, BAV/SAV, sunrise and Lagna across 1900–2149.',
                icon: Icons.fact_check_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Ashtakavarga',
                value: 'Parashara benefic tables via PyJHora',
                sub: 'The same 8×12 benefic-place tables in the Vedic Astrology tradition, applied to Vakya signs.',
                icon: Icons.grid_on_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Places',
                value: 'GeoNames · CC BY 4.0',
                sub: 'Indian town and district list via PyJHora\'s GeoNames extract plus the Tamil Nadu places from the original list.',
                icon: Icons.place_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Type',
                value: 'Instrument Serif · SIL OFL 1.1',
                sub: 'Display typeface under the SIL Open Font License; the Vakya Naal mark is part of this project.',
                icon: Icons.text_fields_rounded,
                dense: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('Vakya is not Drik', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 6),
              Txt(
                'Vakya panchangams are traditional arithmetic almanacs, so they can differ from Drik (modern ephemeris) panchangams by hours in tithi and nakshatra and by a day on festivals. Here Vakya Makara Sankranti is at 00:53 IST on 15 Jan 2027 and, under the Tamil Nadu sunset rule, Thai 1 is 15 Jan; Drik\'s sankranti moment is 21:07 IST on 14 Jan and its Thai 1 is also 15 Jan. On 27 Dec 2026 the Vakya tithi at sunrise and sunset is Krsna Chaturthi where Drik reads Panchami. Vakya Naal uses no Swiss Ephemeris positions: all nine grahas, sunrise/sunset and Lagna come from the Vakya rules.',
                style: sansStyle(12.5, color: p.inkSoft, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('Your data stays here', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 6),
              Txt(
                'Location, birth details, observances, shraddha records and wallpaper state live only in the app\'s private storage. Nothing is uploaded, and the app does not ask for INTERNET. Clearing data removes all of it, including the saved wallpaper copy.',
                style: sansStyle(12.5, color: p.inkSoft, height: 1.45),
              ),
              const SizedBox(height: 12),
              GhostButton(
                'Clear all my data',
                key: const ValueKey('about_clear'),
                icon: Icons.delete_outline_rounded,
                tone: p.vermilion,
                onTap: () {
                  showNoticeDialog(
                    context,
                    title: 'Clear all my data?',
                    message: 'This removes your location, birth details, shraddha records and observances from this phone. It cannot be undone.',
                    action: 'Clear',
                    onAction: () async {
                      await c.wipeAll();
                    },
                  );
                },
              ),
            ],
          ),
        ),
        InfoNote(
          'Built by Sri Aravindan. Source code: github.com/vsriaravindan/vakya-naal · AGPL-3.0-or-later. Vakya tables and reference checks derive from PyJHora (AGPL) and the Vakyakarana text; the source is public so the same terms can be honoured.',
          margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        ),
      ],
    );
  }
}
