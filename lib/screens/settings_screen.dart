import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'explore_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final tokens = Theme.of(context).extension<TravelColorTokens>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              secondary: _AccentIconBadge(
                icon: Icons.dark_mode_outlined,
                color: tokens?.jacarta ?? const Color(0xFF462969),
              ),
              title: const Text(
                'Dark mode',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Change application appearance'),
              activeThumbColor: Colors.white,
              activeTrackColor: tokens?.victoria ?? const Color(0xFF4A4F9E),
              value: theme.dark,
              onChanged: (v) async {
                try {
                  await theme.setDark(v);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not save preference.'),
                      ),
                    );
                  }
                }
              },
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: _AccentIconBadge(
                icon: Icons.public_rounded,
                color: tokens?.trinidad ?? const Color(0xFFE14F08),
              ),
              title: const Text(
                'Explore Destination',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Find geographic information online'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExploreScreen()),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: _AccentIconBadge(
                icon: Icons.lock_outline_rounded,
                color: tokens?.roseBudCherry ?? const Color(0xFF6D0E4E),
              ),
              title: const Text(
                'Local storage',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Your diaries are stored on this device. Uninstalling may remove them.',
              ),
            ),
          ),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: _AccentIconBadge(
                icon: Icons.info_outline_rounded,
                color: tokens?.steelBlue ?? const Color(0xFF4F7ABB),
              ),
              title: const Text(
                'About TravelDiary',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Version 1.0.0 • Personal travel journal'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _AccentIconBadge({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}