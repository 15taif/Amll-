import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/content.dart';
import 'screens/adhkar_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/glossary_screen.dart';
import 'screens/home_screen.dart';
import 'screens/journeys_screen.dart';
import 'screens/learn_more_screen.dart';
import 'services/content_loader.dart';
import 'services/progress_service.dart';
import 'theme/appearance.dart';
import 'theme/brand.dart';
import 'widgets/glass.dart';
import 'widgets/opening_moments.dart';

class DiscoverIslamApp extends StatelessWidget {
  const DiscoverIslamApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Appearance (phase 7) rebuilds the theme live as Marco slides
    // dawn→night, softness and warmth in the appearance panel.
    return ValueListenableBuilder<int>(
      valueListenable: ProgressService.instance.appearanceRevision,
      builder: (context, _, __) {
        final palette = ProgressService.instance.appearancePalette;
        return MaterialApp(
            title: 'اكتشف الإسلام',
            debugShowCheckedModeBanner: false,
            // Arabic first (RTL). Add locales here as their content files are
            // translated and reviewed; see SPEC.md for the language plan.
            locale: const Locale('ar'),
            supportedLocales: const <Locale>[Locale('ar')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            theme: _buildTheme(Brightness.light, palette),
            darkTheme: _buildTheme(Brightness.dark, palette),
            themeMode: ThemeMode.system,
            home: const _ContentGate(),
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness, AppearancePalette palette) {
    // Brand identity matching the app icon: deep teal + warm gold + cream.
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.teal,
      brightness: brightness,
    ).copyWith(
      secondary: Color.lerp(palette.accent, Brand.tealDark, 0.32),
      onSecondary: Colors.white,
      secondaryContainer: brightness == Brightness.light
          ? const Color(0xFFF3E5C3)
          : const Color(0xFF4A3A17),
      onSecondaryContainer: brightness == Brightness.light
          ? const Color(0xFF4A3A17)
          : Brand.goldLight,
      tertiary: Brand.tealLight,
    );
    // Markazi Text reads a little smaller than the system font at the
    // same point size, so body text is scaled up slightly and heading
    // sizes sit a touch larger than Material defaults.
    final baseText = ThemeData(colorScheme: scheme, useMaterial3: true)
        .textTheme
        .apply(fontFamily: BrandFonts.family, fontSizeFactor: 1.08);
    TextStyle heading(TextStyle? style, double size) =>
        (style ?? const TextStyle()).copyWith(
          fontFamily: BrandFonts.heading,
          fontSize: size,
          fontWeight: FontWeight.w700,
          height: 1.5,
        );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: BrandFonts.ui,
      textTheme: baseText.copyWith(
        displayLarge: heading(baseText.displayLarge, 46),
        displayMedium: heading(baseText.displayMedium, 40),
        displaySmall: heading(baseText.displaySmall, 36),
        headlineLarge: heading(baseText.headlineLarge, 33),
        headlineMedium: heading(baseText.headlineMedium, 30),
        headlineSmall: heading(baseText.headlineSmall, 27),
        titleLarge: heading(baseText.titleLarge, 25),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.5,
        ),
      ),
      scaffoldBackgroundColor:
          brightness == Brightness.light ? Brand.cream : const Color(0xFF0A1F1B),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: palette.accentLight.withAlpha(110)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      // Glass system (phase 6): soft large corners everywhere, frosted
      // chips/search/sheets; real blur lives in GlassSurface chrome.
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(color: Brand.goldLight.withAlpha(110)),
        ),
        backgroundColor: brightness == Brightness.light
            ? Colors.white.withAlpha(120)
            : Colors.white.withAlpha(24),
        selectedColor: palette.accent.withAlpha(170),
        showCheckmark: false,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(
          brightness == Brightness.light
              ? Colors.white.withAlpha(150)
              : Colors.white.withAlpha(26),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: BorderSide(color: Brand.goldLight.withAlpha(120)),
          ),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: palette.accent.withAlpha(90),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: BrandFonts.ui,
            fontSize: 13.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Loads the bundled Arabic content, then shows the app shell.
class _ContentGate extends StatefulWidget {
  const _ContentGate();

  @override
  State<_ContentGate> createState() => _ContentGateState();
}

class _ContentGateState extends State<_ContentGate> {
  late final Future<AppContent> _contentFuture;
  bool _introDone = false;

  @override
  void initState() {
    super.initState();
    _contentFuture = () async {
      // Local progress (journeys, favourites, dhikr counts) loads with
      // the content; it never leaves the device.
      await ProgressService.instance.init();
      return ContentLoader.load('ar');
    }();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppContent>(
      future: _contentFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          // Phase 4 opening moment: a mushaf floating above the clouds,
          // once per launch, tap to skip, reduced-motion aware.
          if (!_introDone) {
            return Scaffold(
              backgroundColor: Brand.nightDeep,
              body: FloatingQuranIntro(
                onDone: () {
                  if (mounted) setState(() => _introDone = true);
                },
              ),
            );
          }
          return _AppShell(content: snapshot.data!);
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'تعذّر تحميل المحتوى. أعد فتح التطبيق وحاول مرة أخرى.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.9,
                      ),
                ),
              ),
            ),
          );
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.content});

  final AppContent content;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    final ui = content.ui;
    final pages = <Widget>[
      HomeScreen(
        content: content,
        onOpenAdhkar: () => setState(() => _index = 2),
        onOpenLearnMore: () => setState(() => _index = 5),
      ),
      JourneysScreen(content: content),
      AdhkarScreen(content: content),
      FaqScreen(content: content),
      GlossaryScreen(content: content),
      LearnMoreScreen(content: content),
    ];

    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        children: [
          // Ambient backdrop so the glass surfaces have light and
          // colour to refract: a calm teal-gold wash with soft orbs.
          Positioned.fill(
            child: _AmbientBackdrop(
              dark: dark,
              palette: ProgressService.instance.appearancePalette,
            ),
          ),
          SafeArea(
            bottom: false,
            // Pages crossfade with a slight settle on tab change while
            // IndexedStack keeps each page's state and scroll position.
            // List screens carry enough bottom padding to clear the
            // floating glass capsule.
            child: IndexedStack(
              index: _index,
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedOpacity(
                    opacity: i == _index ? 1 : 0,
                    duration: const Duration(milliseconds: 460),
                    curve: Curves.easeOutCubic,
                    child: AnimatedScale(
                      scale: i == _index ? 1 : 0.99,
                      duration: const Duration(milliseconds: 460),
                      curve: Curves.easeOutCubic,
                      child: pages[i],
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: GlassNavBar(
                index: _index,
                onSelected: (index) => setState(() => _index = index),
                destinations: [
                  GlassNavDestination(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                    label: ui.navHome,
                  ),
                  GlassNavDestination(
                    icon: Icons.route_outlined,
                    selectedIcon: Icons.route,
                    label: ui.navJourneys,
                  ),
                  GlassNavDestination(
                    icon: Icons.blur_circular_outlined,
                    selectedIcon: Icons.blur_circular,
                    label: ui.navAdhkar,
                  ),
                  GlassNavDestination(
                    icon: Icons.help_outline,
                    selectedIcon: Icons.help,
                    label: ui.navFaq,
                  ),
                  GlassNavDestination(
                    icon: Icons.menu_book_outlined,
                    selectedIcon: Icons.menu_book,
                    label: ui.navGlossary,
                  ),
                  GlassNavDestination(
                    icon: Icons.explore_outlined,
                    selectedIcon: Icons.explore,
                    label: ui.navLearnMore,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calm ambient wash behind the shell: deep teal night or warm cream,
/// with two soft gold/teal orbs so frosted glass has something to
/// refract. Painted once; no animation cost.
class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop({required this.dark, required this.palette});

  final bool dark;
  final AppearancePalette palette;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: dark ? palette.ambientDark : palette.ambientLight,
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -70,
              child: _orb(260, palette.accent.withAlpha(dark ? 44 : 64)),
            ),
            Positioned(
              bottom: 60,
              left: -110,
              child: _orb(300, Brand.tealLight.withAlpha(dark ? 52 : 58)),
            ),
            Positioned(
              top: 320,
              left: -60,
              child: _orb(180, Brand.teal.withAlpha(dark ? 36 : 40)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withAlpha(0)],
        ),
      ),
    );
  }
}
