import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'explore_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Card(
              child: SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Change application appearance'),
                  value: theme.dark,
                  onChanged: (v) async {
                    try {
                      await theme.setDark(v);
                    } catch (_) {
                      if (context.mounted)
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Could not save preference.')));
                    }
                  })),
          Card(
              child: ListTile(
                  leading: const Icon(Icons.public),
                  title: const Text('Explore Destination'),
                  subtitle: const Text('Find geographic information online'),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ExploreScreen())))),
          const Card(
              child: ListTile(
                  leading: Icon(Icons.lock_outline),
                  title: Text('Local storage'),
                  subtitle: Text(
                      'Your diaries are stored on this device. Uninstalling may remove them.'))),
          const Card(
              child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('About TravelDiary'),
                  subtitle: Text('Version 1.0.0 • Personal travel journal'))),
        ]));
  }
}
