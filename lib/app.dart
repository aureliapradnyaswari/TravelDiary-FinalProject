import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/glass_container.dart';
import 'screens/home_screen.dart';
import 'screens/diary_list_screen.dart';
import 'screens/diary_form_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/settings_screen.dart';

class TravelDiaryApp extends StatelessWidget {
  const TravelDiaryApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TravelDiary',
    debugShowCheckedModeBanner: false,
    theme: travelTheme(Brightness.light),
    darkTheme: travelTheme(Brightness.dark),
    themeMode: context.watch<ThemeProvider>().dark
        ? ThemeMode.dark
        : ThemeMode.light,
    home: const MainShell(),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: index,
        children: const [
          HomeScreen(),
          DiaryListScreen(),
          StatisticsScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            height: 74,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                GlassContainer(
                  borderRadius: 28,
                  blur: 18,
                  tintColor: const Color(0xFF141519).withValues(alpha: 0.90),
                  borderColor: Colors.white.withValues(alpha: 0.14),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: SizedBox(
                    height: 62,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _NavIconItem(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: 'Home',
                          selected: index == 0,
                          accent: tokens?.pizazz ?? const Color(0xFFFA9203),
                          onTap: () => setState(() => index = 0),
                        ),
                        _NavIconItem(
                          icon: Icons.menu_book_outlined,
                          activeIcon: Icons.menu_book_rounded,
                          label: 'Diaries',
                          selected: index == 1,
                          accent: tokens?.trinidad ?? const Color(0xFFE14F08),
                          onTap: () => setState(() => index = 1),
                        ),
                        const SizedBox(width: 56),
                        _NavIconItem(
                          icon: Icons.bar_chart_outlined,
                          activeIcon: Icons.bar_chart_rounded,
                          label: 'Stats',
                          selected: index == 2,
                          accent: tokens?.victoria ?? const Color(0xFF4A4F9E),
                          onTap: () => setState(() => index = 2),
                        ),
                        _NavIconItem(
                          icon: Icons.settings_outlined,
                          activeIcon: Icons.settings_rounded,
                          label: 'Settings',
                          selected: index == 3,
                          accent: tokens?.steelBlue ?? const Color(0xFF4F7ABB),
                          onTap: () => setState(() => index = 3),
                        ),
                      ],
                    ),
                  ),
                ),
                // Center circular '+' button matching reference wireframe
                Positioned(
                  top: 0,
                  child: Tooltip(
                    message: 'Add diary',
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DiaryFormScreen(),
                        ),
                      ),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF252830)
                                : const Color(0xFF141519),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  (tokens?.trinidad ?? const Color(0xFFE14F08))
                                      .withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Color(0xFF141519),
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIconItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _NavIconItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? activeIcon : icon,
                  color: selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.55),
                  size: 23,
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: selected ? 14 : 4,
                  height: 3,
                  decoration: BoxDecoration(
                    color: selected ? accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}