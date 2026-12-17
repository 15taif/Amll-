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
import 'theme/brand.dart';
import 'widgets/glass.dart';
import 'widgets/mesh_backdrop.dart';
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
            theme: _buildTheme(),
            darkTheme: _buildTheme(),
            // Phase 12 Apple gallery is always light; appearance
            // dawn→night tints the framed scenes and glass only.
            themeMode: ThemeMode.light,
            home: const _ContentGate(),
        );
      },
    );
  }

  ThemeData _buildTheme() {
    // Apple gallery (phase 12): white canvas, #F5F5F7 bands, one
    // saturated blue for compact filled actions, link blue for
    // text links, flat shadowless cards, 28px media frames.
    const scheme = ColorScheme.light(
      primary: Brand.primaryBlue,
      onPrimary: Colors.white,
      secondary: Brand.linkBlue,
      onSecondary: Colors.white,
      secondaryContainer: Brand.band,
      onSecondaryContainer: Brand.textInk,
      tertiary: Brand.linkBlue,
      surface: Brand.gallery,
      onSurface: Brand.textInk,
      surfaceContainerHighest: Brand.band,
      onSurfaceVariant: Brand.textSecondary,
      outline: Color(0xFFD2D2D7),
      outlineVariant: Brand.hairline,
    );
    final baseText = ThemeData(colorScheme: scheme, useMaterial3: true)
        .textTheme
        .apply(
          fontFamily: BrandFonts.family,
          bodyColor: Brand.textInk,
          displayColor: Brand.textInk,
        );
    // Apple editorial scale: hero up to 72/600, section headings
    // 40/600, body 17/400. Markazi reads small, so sizes sit
    // above Material defaults; no letter-spacing (it would break
    // Arabic letter joining) — tightness comes from size/leading.
    TextStyle heading(TextStyle? style, double size) =>
        (style ?? const TextStyle()).copyWith(
          fontFamily: BrandFonts.heading,
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: Brand.textInk,
        );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: BrandFonts.ui,
      textTheme: baseText.copyWith(
        displayLarge: heading(baseText.displayLarge, 72),
        displayMedium: heading(baseText.displayMedium, 56),
        displaySmall: heading(baseText.displaySmall, 44),
        headlineLarge: heading(baseText.headlineLarge, 40),
        headlineMedium: heading(baseText.headlineMedium, 36),
        headlineSmall: heading(baseText.headlineSmall, 30),
        titleLarge: heading(baseText.titleLarge, 24),
        titleMedium: baseText.titleMedium?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          height: 1.45,
          color: Brand.textInk,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w400,
          height: 1.65,
          color: Brand.textInk,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          height: 1.6,
          color: Brand.textSecondary,
        ),
        bodySmall: baseText.bodySmall?.copyWith(
          fontSize: 15,
          height: 1.55,
          color: Brand.textSecondary,
        ),
        labelLarge: baseText.labelLarge?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Brand.textInk,
        ),
      ),
      scaffoldBackgroundColor: Brand.gallery,
      appBarTheme: const AppBarTheme(
        backgroundColor: Brand.gallery,
        foregroundColor: Brand.textInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: Brand.band,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.cardRadius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Brand.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: const BorderSide(color: Brand.hairline),
        ),
        backgroundColor: Brand.band,
        selectedColor: Brand.primaryBlue,
        labelStyle: const TextStyle(
          fontFamily: BrandFonts.ui,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Brand.textInk,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: BrandFonts.ui,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        showCheckmark: false,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: const WidgetStatePropertyAll(Brand.band),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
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
        backgroundColor: Brand.gallery,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.cardRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Brand.linkBlue,
          side: const BorderSide(color: Color(0xFFD2D2D7)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Brand.linkBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: Brand.primaryBlue.withAlpha(36),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: BrandFonts.ui,
            fontSize: 13.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? Brand.primaryBlue
                : Brand.textSecondary,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: Brand.primaryBlue,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Brand.primaryBlue
              : const Color(0xFFD2D2D7),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: Brand.primaryBlue,
        thumbColor: Colors.white,
        inactiveTrackColor: Color(0xFFD2D2D7),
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
              backgroundColor: Brand.gallery,
              body: ClipRRect(
                  borderRadius: BorderRadius.zero,
                child: FloatingQuranIntro(
                  onDone: () {
                    if (mounted) setState(() => _introDone = true);
                  },
                ),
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

    return Scaffold(
      body: Stack(
        children: [
          // Apple white gallery canvas; the liquid-glass nav floats
          // over it and blurs content scrolling beneath.
          Positioned.fill(
            child: const _AmbientBackdrop(),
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

/// Apple gallery backdrop (phase 12) behind browsing screens.
/// The floating liquid-glass nav blurs content scrolling beneath.
class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop();

  @override
  Widget build(BuildContext context) {
    return const MeshBackdrop();
  }
}
