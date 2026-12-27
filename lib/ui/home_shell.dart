import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/dinam_controller.dart';
import '../core/l10n.dart';
import 'about_screen.dart';
import 'calendar_tab.dart';
import 'jathagam_tab.dart';
import 'kit.dart';
import 'more_tab.dart';
import 'muhurta_finder_screen.dart';
import 'muhurta_screen.dart';
import 'porutham_screen.dart';
import 'palette.dart';
import 'rasi_phala_screen.dart';
import 'shraddham_tab.dart';
import 'splash_overlay.dart';
import 'today_tab.dart';
import 'vratham_tab.dart';
import 'txt.dart';

class DinamApp extends StatelessWidget {
  const DinamApp({super.key, required this.controller});
  final DinamController controller;

  ThemeData _theme(Palette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.indigo,
      brightness: p.dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      surface: p.cardBg,
      onSurface: p.ink,
      primary: p.ink,
      onPrimary: p.paper,
      secondary: p.gold,
      onSecondary: p.onGold,
      error: p.bad,
      outline: p.lineStrong,
      outlineVariant: p.line,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: p.dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.paper,
      canvasColor: p.cardBg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      dividerColor: p.line,
      fontFamily: null,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.gold,
        selectionColor: p.gold.withValues(alpha: 0.3),
        selectionHandleColor: p.gold,
      ),
      dialogTheme: DialogThemeData(backgroundColor: p.cardBg),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.cardBg, surfaceTintColor: Colors.transparent),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.night,
        contentTextStyle: sansStyle(13.5, color: p.onNight),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.gold, linearTrackColor: p.paperDeep),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final mode = controller.prefs.themeMode;
        return MaterialApp(
          title: L10n.isTa ? 'வாக்கிய நாள்' : 'Vakya Naal',
          debugShowCheckedModeBanner: false,
          theme: _theme(Palette.light),
          darkTheme: _theme(Palette.darkPalette),
          themeMode: mode == 'light'
              ? ThemeMode.light
              : (mode == 'dark' ? ThemeMode.dark : ThemeMode.system),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final baseScale = mq.textScaler.scale(1.0);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(baseScale * (controller.prefs.elderMode ? 1.16 : 1.0)),
                highContrast: controller.prefs.elderMode || mq.highContrast,
              ),
              child: child!,
            );
          },
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});
  final DinamController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with SingleTickerProviderStateMixin {
  late final AnimationController _tabAnim;
  final ScrollController _scroll = ScrollController();
  bool _splashDone = false;
  bool _revealed = false;
  String _navSig = '';

  DinamController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _tabAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 220), value: 1.0);
    c.addListener(_onController);
    if (c.loaded) {
      _onLoaded();
    } else {
      c.load().then((_) => _onLoaded());
    }
  }

  void _onController() {
    if (mounted) setState(() {});
  }

  void _onLoaded() {
    if (!mounted) return;
    _tryReveal();
  }

  void _tryReveal() {
    if (_splashDone && c.loaded && !_revealed) {
      setState(() {
        _revealed = true;
        c.contentReady = true;
      });
    }
  }

  @override
  void dispose() {
    c.removeListener(_onController);
    _tabAnim.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onTabTap(int i) {
    final dir = i > c.tab ? 1 : (i < c.tab ? -1 : 0);
    c.setTab(i);
    if (dir != 0 && !MediaQuery.disableAnimationsOf(context)) {
      _tabAnim.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: p.dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: p.dark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: p.paper,
      systemNavigationBarIconBrightness: p.dark ? Brightness.light : Brightness.dark,
    );

    Widget content;
    if (!c.loaded) {
      content = const SizedBox.shrink();
    } else if (c.overlay == 'rasi') {
      content = RasiPhalaScreen(controller: c);
    } else if (c.overlay == 'about') {
      content = AboutScreen(controller: c);
    } else if (c.overlay == 'shraddham') {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          BackHeader(
            title: 'Shraddham',
            subtitle: 'Shraddha dates for any year · vriddhi and kshaya rules',
            onBack: c.closeOverlay,
          ),
          ShraddhamTab(controller: c),
        ],
      );
    } else if (c.overlay == 'muhurta') {
      content = MuhurtaScreen(controller: c);
    } else if (c.overlay == 'muhurta_finder') {
      content = MuhurtaFinderScreen(controller: c);
    } else if (c.overlay == 'porutham') {
      content = PoruthamScreen(controller: c);
    } else {
      switch (c.tab) {
        case 0:
          content = TodayTab(controller: c);
        case 1:
          content = CalendarTab(controller: c);
        case 2:
          content = JathagamTab(controller: c);
        case 3:
          content = VrathamTab(controller: c);
        default:
          content = MoreTab(controller: c);
      }
    }

    final sig = '${c.tab}|${c.overlay}|${c.calYear}|${c.calMonth}';
    if (sig != _navSig) {
      _navSig = sig;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }

    final showNav = c.loaded && c.overlay.isEmpty;

    final page = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: AnimatedBuilder(
        animation: _tabAnim,
        builder: (context, child) {
          final v = Curves.easeOut.transform(_tabAnim.value);
          final dir = c.tabDirection;
          final dx = dir == 0 || c.overlay.isNotEmpty ? 0.0 : (dir > 0 ? 14.0 : -14.0) * (1 - v);
          return Opacity(
            opacity: dir == 0 || c.overlay.isNotEmpty || _tabAnim.value >= 1.0 ? 1.0 : v,
            child: Transform.translate(offset: Offset(dx, 0), child: child),
          );
        },
        child: c.overlay.isEmpty && !_revealed && c.loaded
            ? _RevealWrapper(key: const ValueKey('reveal'), child: content)
            : KeyedSubtree(key: ValueKey('content_${c.overlay}_${c.tab}'), child: content),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.paper,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(18, 10, 18, showNav ? 16 : 28),
                      child: Center(child: page),
                    ),
                  ),
                  if (showNav) _BottomBar(current: c.tab, onTap: _onTabTap, p: p),
                ],
              ),
            ),
            if (!_splashDone)
              SplashOverlay(
                palette: p,
                onDone: () {
                  if (!mounted) return;
                  setState(() => _splashDone = true);
                  _tryReveal();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.current, required this.onTap, required this.p});
  final int current;
  final ValueChanged<int> onTap;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Today', Icons.wb_twilight_rounded),
      ('Calendar', Icons.calendar_month_rounded),
      ('Jathagam', Icons.grid_view_rounded),
      ('Vratham', Icons.wallpaper_rounded),
      ('More', Icons.menu_rounded),
    ];
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 2, 14, 10),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: p.line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.dark ? 0.28 : 0.07),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  key: ValueKey('tab_$i'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    decoration: BoxDecoration(
                      color: i == current ? p.night : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(items[i].$2, size: 20, color: i == current ? p.onNight : p.inkSoft),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Txt(
                            items[i].$1,
                            maxLines: 1,
                            style: sansStyle(
                              10.5,
                              weight: i == current ? FontWeight.w700 : FontWeight.w600,
                              color: i == current ? p.onNight : p.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RevealWrapper extends StatefulWidget {
  const _RevealWrapper({super.key, required this.child});
  final Widget child;

  @override
  State<_RevealWrapper> createState() => _RevealWrapperState();
}

class _RevealWrapperState extends State<_RevealWrapper> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final v = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
        );
      },
      child: widget.child,
    );
  }
}
