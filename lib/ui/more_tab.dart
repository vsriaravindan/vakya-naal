import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/l10n.dart';
import 'dialogs_extra.dart';
import 'kit.dart';
import 'palette.dart';
import 'txt.dart';
import 'widgets.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const PageTitle(title: 'More', subtitle: 'Tools, preferences and sources'),
        const SectionHead(title: 'Tools', padding: EdgeInsets.fromLTRB(4, 0, 4, 8)),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              _MenuRow(
                key: const ValueKey('more_shraddham'),
                icon: Icons.local_florist_rounded,
                tone: 'teal',
                title: 'Shraddham dates',
                subtitle: 'Annual shraddha date for any year, with vriddhi and kshaya rules',
                onTap: () => c.openOverlay('shraddham'),
              ),
              _line(p),
              _MenuRow(
                key: const ValueKey('more_muhurta'),
                icon: Icons.wb_sunny_rounded,
                tone: 'gold',
                title: 'Muhurta',
                subtitle: 'Auspicious windows for today, with Rahu kalam cut out',
                onTap: () => c.openOverlay('muhurta'),
              ),
              _line(p),
              _MenuRow(
                key: const ValueKey('more_muhurta_finder'),
                icon: Icons.event_available_rounded,
                tone: 'teal',
                title: 'Muhurta finder',
                subtitle: 'Find good days for a wedding, housewarming, vehicle or travel',
                onTap: () => c.openOverlay('muhurta_finder'),
              ),
              _line(p),
              _MenuRow(
                key: const ValueKey('more_porutham'),
                icon: Icons.favorite_rounded,
                tone: 'bad',
                title: 'Porutham (marriage matching)',
                subtitle: 'Ten poruthams and Kuja dosha from two birth details',
                onTap: () => c.openOverlay('porutham'),
              ),
              _line(p),
              _MenuRow(
                key: const ValueKey('more_gochara'),
                icon: Icons.auto_awesome_rounded,
                tone: 'indigo',
                title: 'Gochara for all rasis',
                subtitle: 'Computed transit reading for the twelve rasis, any day',
                onTap: () => c.openRasi(),
              ),
              _line(p),
              _MenuRow(
                key: const ValueKey('more_vratham'),
                icon: Icons.wallpaper_rounded,
                tone: 'bad',
                title: 'Vratham wallpapers',
                subtitle: 'Swap your wallpaper on Pradosham, Ekadasi and more',
                onTap: () => c.setTab(3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SectionHead(title: 'Preferences', padding: EdgeInsets.fromLTRB(4, 0, 4, 8)),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PrefHeader(icon: Icons.place_rounded, title: 'Location', subtitle: '${c.prefs.locName} · ${c.lat.toStringAsFixed(3)}°, ${c.lon.toStringAsFixed(3)}°'),
              Align(
                alignment: Alignment.centerLeft,
                child: GhostButton('Change location', key: const ValueKey('more_location'), dense: true, icon: Icons.edit_location_alt_rounded, onTap: () => showLocationDialog(context, c)),
              ),
              _line(p),
              _PrefHeader(icon: Icons.schedule_rounded, title: 'Panchangam basis', subtitle: 'When the tithi and nakshatra are read for the day'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _Choice(
                      label: 'Sunrise',
                      selected: c.prefs.tithiBasis == 'sunrise',
                      key: const ValueKey('basis_sunrise'),
                      onTap: () => c.setBasis('sunrise'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Choice(
                      label: 'Sunset',
                      selected: c.prefs.tithiBasis != 'sunrise',
                      key: const ValueKey('basis_sunset'),
                      onTap: () => c.setBasis('sunset'),
                    ),
                  ),
                ],
              ),
              _line(p),
              _PrefHeader(icon: Icons.palette_rounded, title: 'Appearance', subtitle: 'Auto follows the phone\'s light or dark setting'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _Choice(label: 'Auto', selected: c.prefs.themeMode == 'system', key: const ValueKey('theme_auto'), onTap: () => c.setThemeMode('system'))),
                  const SizedBox(width: 8),
                  Expanded(child: _Choice(label: 'Light', selected: c.prefs.themeMode == 'light', key: const ValueKey('theme_light'), onTap: () => c.setThemeMode('light'))),
                  const SizedBox(width: 8),
                  Expanded(child: _Choice(label: 'Dark', selected: c.prefs.themeMode == 'dark', key: const ValueKey('theme_dark'), onTap: () => c.setThemeMode('dark'))),
                ],
              ),
              const SizedBox(height: 10),
              _SwitchRow(
                switchKey: const ValueKey('elder_mode_switch'),
                title: 'Elder-friendly mode',
                subtitle: 'Larger text, simpler Today layout and higher contrast',
                value: c.prefs.elderMode,
                onChanged: (v) => c.setElderMode(v),
              ),
              _line(p),
              _PrefHeader(icon: Icons.translate_rounded, title: 'App language', subtitle: 'Choose the language used across the app'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _Choice(
                      label: 'English',
                      selected: c.prefs.lang != 'ta',
                      key: const ValueKey('lang_en'),
                      onTap: () => c.setLang('en'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Choice(
                      label: 'தமிழ்',
                      selected: c.prefs.lang == 'ta',
                      key: const ValueKey('lang_ta'),
                      onTap: () => c.setLang('ta'),
                    ),
                  ),
                ],
              ),
              _line(p),
              _PrefHeader(
                icon: Icons.widgets_rounded,
                title: 'Home-screen widget',
                subtitle: 'Today\'s tithi, nakshatra, sunrise–sunset, Rahu kalam and the first good time on your home screen.',
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: GhostButton(
                  'Add widget to home screen',
                  key: const ValueKey('pin_widget'),
                  dense: true,
                  icon: Icons.add_to_home_screen_rounded,
                  onTap: () async {
                    final ok = await c.platform.pinWidget();
                    if (!context.mounted) return;
                    showToast(
                      context,
                      tr(ok
                          ? 'Widget request sent — confirm on your home screen'
                          : 'This launcher does not support widget pinning — add the widget from your launcher\'s widget list.'),
                    );
                  },
                ),
              ),
              _line(p),
              _PrefHeader(icon: Icons.notifications_active_rounded, title: 'Chandra Ashtamam alerts', subtitle: 'A daily check at 08:00 alerts you the day before and on the day when the Moon enters the 8th from your Chandra.'),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: GhostButton(
                  'Allow notifications',
                  key: const ValueKey('more_notifications'),
                  dense: true,
                  icon: Icons.notifications_none_rounded,
                  onTap: () async {
                    final ok = await c.askNotifications(force: true);
                    if (context.mounted) {
                      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                        SnackBar(content: Txt(ok ? 'Notifications allowed' : 'Notification permission was not granted')),
                      );
                    }
                  },
                ),
              ),
              _line(p),
              _SwitchRow(
                switchKey: const ValueKey('morning_alert_switch'),
                title: 'Morning panchangam alert',
                subtitle: 'Tithi, nakshatra, sunrise/sunset, Rahu kalam, good time and festivals',
                value: c.prefs.morningAlert,
                onChanged: (v) async {
                  if (v) {
                    final ok = await c.askNotifications(force: true);
                    if (!ok) {
                      if (context.mounted) {
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(content: Txt('Notification permission was not granted')),
                        );
                      }
                      return;
                    }
                  }
                  await c.setMorningAlert(v);
                },
              ),
              if (c.prefs.morningAlert)
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: GhostButton(
                      trArgs('Time · {time}', {'time': fmtTime12(c.prefs.morningAlertTime)}),
                      key: const ValueKey('morning_alert_time'),
                      dense: true,
                      icon: Icons.schedule_rounded,
                      onTap: () async {
                        final ctrl = TextEditingController(text: fmtTime12(c.prefs.morningAlertTime));
                        await showClockPicker(context, ctrl);
                        final hm = parseTime(ctrl.text);
                        ctrl.dispose();
                        final hh = hm.$1.toString().padLeft(2, '0');
                        final mm = hm.$2.toString().padLeft(2, '0');
                        await c.setMorningAlertTime('$hh:$mm');
                      },
                    ),
                  ),
                ),
              _SwitchRow(
                switchKey: const ValueKey('personal_alert_switch'),
                title: 'Personal transit alerts',
                subtitle: 'Dasha change, Sade Sati, Sani/Guru/Rahu peyarchi and janma nakshatra day at 08:05',
                value: c.prefs.personalAlerts,
                onChanged: (v) async {
                  if (v) {
                    if (!c.hasBirth) {
                      showToast(context, 'Add birth details first');
                      return;
                    }
                    final ok = await c.askNotifications(force: true);
                    if (!ok) {
                      if (context.mounted) {
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(content: Txt('Notification permission was not granted')),
                        );
                      }
                      return;
                    }
                  }
                  await c.setPersonalAlerts(v);
                },
              ),
              _line(p),
              _PrefHeader(
                icon: Icons.backup_rounded,
                title: 'Backup and restore',
                subtitle: 'Move birth details, records, vrathams and settings as one JSON file',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  GhostButton(
                    'Back up data',
                    key: const ValueKey('backup_export'),
                    dense: true,
                    icon: Icons.upload_file_rounded,
                    onTap: () async {
                      final msg = await c.platform.exportBackup(c.exportBackupJson());
                      if (context.mounted) showToast(context, tr(msg));
                    },
                  ),
                  GhostButton(
                    'Restore backup',
                    key: const ValueKey('backup_import'),
                    dense: true,
                    icon: Icons.restore_page_rounded,
                    onTap: () async {
                      final text = await c.platform.importBackup();
                      if (text == null || !context.mounted) return;
                      showNoticeDialog(
                        context,
                        title: 'Restore backup?',
                        message: 'This replaces your current data with the backup file.',
                        action: 'Restore',
                        onAction: () async {
                          final ok = await c.restoreBackupJson(text);
                          if (context.mounted) {
                            showToast(context, ok ? tr('Backup restored') : tr('Could not read that backup'));
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SectionHead(title: 'About', padding: EdgeInsets.fromLTRB(4, 0, 4, 8)),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              _MenuRow(
                key: const ValueKey('more_about'),
                icon: Icons.info_outline_rounded,
                tone: 'gold',
                title: 'About Vakya Naal & sources',
                subtitle: 'Vakyakarana model, PyJHora cross-check, licences',
                onTap: c.openAbout,
              ),
              _line(p),
              _MenuRow(
                key: const ValueKey('more_release'),
                icon: Icons.new_releases_outlined,
                tone: 'teal',
                title: 'What\'s new in 1.2',
                subtitle: 'Porutham, muhurta finder, share cards, backup, alerts, home widget, elder mode',
                onTap: c.openAbout,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Txt('Vakya Naal 1.2.0 · offline Vakya panchangam · no INTERNET permission', style: sansStyle(11, color: p.inkSoft)),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _line(Palette p) => Divider(height: 18, thickness: 1, color: p.line);
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({super.key, required this.icon, required this.tone, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String tone;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: p.softFor(tone), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, size: 20, color: p.strongFor(tone)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Txt(title, style: sansStyle(14.5, color: p.ink, weight: FontWeight.w700)),
                  const SizedBox(height: 1),
                  Txt(subtitle, style: sansStyle(11.5, color: p.inkSoft, height: 1.3)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: p.inkSoft, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.switchKey, required this.title, required this.subtitle, required this.value, required this.onChanged});
  final Key switchKey;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Txt(title, style: sansStyle(13.5, color: p.ink, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Txt(subtitle, style: sansStyle(11.5, color: p.inkSoft, height: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
            activeTrackColor: p.gold,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: p.line,
          ),
        ],
      ),
    );
  }
}

class _PrefHeader extends StatelessWidget {
  const _PrefHeader({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 18, color: p.goldDeep),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Txt(title, style: sansStyle(14, color: p.ink, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Txt(subtitle, style: sansStyle(12, color: p.inkSoft, height: 1.35)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.ink : p.paperDeep,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? p.ink : p.line),
        ),
        child: Txt(label, style: sansStyle(13, color: selected ? p.paper : p.inkSoft, weight: FontWeight.w600)),
      ),
    );
  }
}
