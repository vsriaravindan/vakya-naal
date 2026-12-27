import 'package:material_ui/material_ui.dart';

import '../core/festivals.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import '../core/tithi.dart';
import 'palette.dart';
import 'txt.dart';

const List<String> tithiShortNames = [
  'Prat', 'Dwit', 'Trit', 'Chat', 'Panch', 'Shash', 'Sapt', 'Asht', 'Nava',
  'Das', 'Ekad', 'Dwad', 'Tray', 'Chatur', 'Purn', 'Prat', 'Dwit', 'Trit',
  'Chat', 'Panch', 'Shash', 'Sapt', 'Asht', 'Nava', 'Das', 'Ekad', 'Dwad',
  'Tray', 'Chatur', 'Amav',
];

const List<String> tithiShortTa = [
  'பிர', 'துவி', 'திரு', 'சது', 'பஞ்', 'சஷ்', 'சப்', 'அஷ்', 'நவ',
  'தச', 'ஏகா', 'துவா', 'திரயோ', 'சதுர்', 'பௌ', 'பிர', 'துவி', 'திரு',
  'சது', 'பஞ்', 'சஷ்', 'சப்', 'அஷ்', 'நவ', 'தச', 'ஏகா', 'துவா',
  'திரயோ', 'சதுர்', 'அமா',
];

String tithiShort(int n) => L10n.isTa
    ? tithiShortTa[(n - 1).clamp(0, 29)]
    : tithiShortNames[(n - 1).clamp(0, 29)];

/// Short paksha tag for a tithi: `S` (Sukla) or `K` (Krsna).
String pakshaLetter(int n) => n <= 15 ? 'S' : 'K';

String pakshaName(int n) => lPaksha(n);
String pakshaTamilName(int n) => lPakshaTamil(n);
String pakshaEnglish(int n) => L10n.isTa ? lPakshaTamil(n) : (n <= 15 ? 'Valarpirai' : 'Theipirai');

String hm(int ms) => timeHmmA(ms);
String hmShort(int ms) => timeHHmm(ms);
String dateLong(int ms) => dateEeeeDMMMMY(ms);
String dateMed(int ms) => dateDMonY(ms);

String spanText(Span s) => '${hm(s.start)} – ${hm(s.end)}';

Color toneColor(Palette p, Tone t) {
  switch (t) {
    case Tone.festival:
      return p.gold;
    case Tone.fast:
      return p.patina;
    case Tone.moon:
      return p.indigo;
    case Tone.star:
      return p.vermilion;
  }
}

IconData festivalIcon(String id) {
  switch (id) {
    case 'PONGAL_POT':
      return Icons.rice_bowl_rounded;
    case 'COW':
      return Icons.agriculture_rounded;
    case 'WAVE':
      return Icons.water_rounded;
    case 'DEEPAM':
    case 'DEEPAM_ROW':
      return Icons.local_fire_department_rounded;
    case 'MODAK':
      return Icons.spa_rounded;
    case 'VEL':
      return Icons.bolt_rounded;
    case 'KALASH':
      return Icons.water_drop_rounded;
    case 'TRISHUL':
      return Icons.change_history_rounded;
    case 'KOLAM':
      return Icons.auto_awesome_rounded;
    case 'VEENA':
      return Icons.music_note_rounded;
    case 'AYUDHA':
      return Icons.handyman_rounded;
    case 'BOW':
      return Icons.emoji_events_rounded;
    case 'BULL':
      return Icons.pets_rounded;
    case 'EKADASI':
      return Icons.nightlight_round;
    case 'MOON_FULL':
      return Icons.radio_button_checked;
    case 'MOON_NEW':
      return Icons.radio_button_unchecked;
    case 'NAMAM':
      return Icons.vertical_align_bottom_rounded;
    case 'KIRUTHIGAI':
      return Icons.star_rounded;
    case 'PUTHANDU':
      return Icons.wb_twilight_rounded;
    case 'CHITRA_POURNAMI':
    case 'VAIKASI_VISAKAM':
    case 'THAI_POOSAM':
      return Icons.local_fire_department_rounded;
    case 'AADI_POORAM':
    case 'AADI_VELLI':
    case 'THIRUVATHIRAI':
      return Icons.local_florist_rounded;
    case 'THAI_AMAVASAI':
      return Icons.dark_mode_rounded;
    case 'PURATTASI_SATURDAY':
    case 'KARTHIGAI_SOMAVARAM':
      return Icons.self_improvement_rounded;
    case 'VAIKUNTA_EKADASI':
      return Icons.temple_hindu_rounded;
    case 'HANUMAN_JAYANTHI':
      return Icons.auto_awesome_rounded;
    default:
      return Icons.event_rounded;
  }
}

/// A consistent avatar circle for planets / grahas, coloured by nature.
class GrahaBadge extends StatelessWidget {
  const GrahaBadge({super.key, required this.letter, this.size = 34, this.tone = 'gold', this.script});

  final String letter;
  final double size;
  final String tone;
  final String? script;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.softFor(tone),
        shape: BoxShape.circle,
      ),
      child: Txt(
        letter,
        style: sansStyle(size * 0.42, weight: FontWeight.w700, color: p.strongFor(tone), height: 1.0),
      ),
    );
  }
}

String grahaLetter(String name) {
  if (L10n.isTa) {
    switch (name) {
      case 'Suryan':
        return 'சூ';
      case 'Chandran':
        return 'சந்';
      case 'Sevvai':
        return 'செ';
      case 'Budhan':
        return 'பு';
      case 'Guru':
        return 'கு';
      case 'Sukran':
        return 'வெ';
      case 'Sani':
        return 'சனி';
      case 'Rahu':
        return 'ரா';
      case 'Ketu':
        return 'கே';
      case 'Lagna':
        return 'ல';
      default:
        return name.isEmpty ? '?' : name.substring(0, 1);
    }
  }
  switch (name) {
    case 'Suryan':
      return 'Su';
    case 'Chandran':
      return 'Ch';
    case 'Sevvai':
      return 'Se';
    case 'Budhan':
      return 'Bu';
    case 'Guru':
      return 'Gu';
    case 'Sukran':
      return 'Sk';
    case 'Sani':
      return 'Sa';
    case 'Rahu':
      return 'Ra';
    case 'Ketu':
      return 'Ke';
    default:
      return name.isEmpty ? '?' : name.substring(0, 1);
  }
}
