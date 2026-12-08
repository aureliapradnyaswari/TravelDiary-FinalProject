import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/diary_list_screen.dart';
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
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: index,
      children: const [
        HomeScreen(),
        DiaryListScreen(),
        StatisticsScreen(),
        SettingsScreen(),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (i) => setState(() => index = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Diaries',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          label: 'Stats',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Settings',
        ),
      ],
    ),
  );
}
