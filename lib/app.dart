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
import 'widgets/opening_moments.dart';

class DiscoverIslamApp extends StatelessWidget {
  const DiscoverIslamApp({super.key});

  @override
  Widget build(BuildContext context) {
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
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const _ContentGate(),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    // Brand identity matching the app icon: deep teal + warm gold + cream.
    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.teal,
      brightness: brightness,
    ).copyWith(
      secondary: Brand.goldDark,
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
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: Brand.gold.withAlpha(90),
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

    return Scaffold(
      body: SafeArea(
        // Pages crossfade with a slight settle on tab change while
        // IndexedStack keeps each page's state and scroll position.
        child: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < pages.length; i++)
              AnimatedOpacity(
                opacity: i == _index ? 1 : 0,
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                child: AnimatedScale(
                  scale: i == _index ? 1 : 0.992,
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  child: pages[i],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: ui.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.route_outlined),
            selectedIcon: const Icon(Icons.route),
            label: ui.navJourneys,
          ),
          NavigationDestination(
            icon: const Icon(Icons.blur_circular_outlined),
            selectedIcon: const Icon(Icons.blur_circular),
            label: ui.navAdhkar,
          ),
          NavigationDestination(
            icon: const Icon(Icons.help_outline),
            selectedIcon: const Icon(Icons.help),
            label: ui.navFaq,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: ui.navGlossary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: ui.navLearnMore,
          ),
        ],
      ),
    );
  }
}
