import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/diary_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/diary_card.dart';
import '../widgets/glass_container.dart';
import 'diary_form_screen.dart';

class DiaryDetailScreen extends StatefulWidget {
  final int id;
  const DiaryDetailScreen({super.key, required this.id});

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  double _fontSize = 16.0;
  bool _menuOpen = false;

  Future<void> _confirmDelete(DiaryProvider state) async {
    setState(() => _menuOpen = false);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this memory?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB31A15),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await state.delete(widget.id);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to delete diary.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final matches = state.items.where((d) => d.id == widget.id);

    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Diary')),
        body: const Center(
          child: EmptyDiaries(message: 'Diary not found.'),
        ),
      );
    }

    final d = matches.first;
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryAccent =
        tokens?.accentForCategory(d.category) ?? const Color(0xFFFA9203);
    final gradientColors = tokens?.gradientForCategory(d.category) ??
        const [Color(0xFF462969), Color(0xFF6D0E4E), Color(0xFFE14F08)];

    final dateRange = DateUtils.isSameDay(d.start, d.end)
        ? DateFormat.yMMMd().format(d.start)
        : '${DateFormat.yMMMd().format(d.start)} – ${DateFormat.yMMMd().format(d.end)}';

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121316) : const Color(0xFFFFFFFF),
      body: Stack(
        children: [
          // Main Scrollable Editorial Read View
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Edge-to-Edge Hero Photo with Bottom Fade Gradient
                SizedBox(
                  height: 360,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DiaryPhoto(
                        path: d.imagePath,
                        height: 360,
                        fallbackColors: gradientColors,
                        borderRadius: BorderRadius.zero,
                      ),
                      // Top subtle scrim + heavy bottom fade gradient
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.0, 0.28, 0.64, 1.0],
                            colors: [
                              Colors.black.withValues(alpha: 0.34),
                              Colors.transparent,
                              const Color(0xFF121316).withValues(alpha: 0.78),
                              const Color(0xFF121316).withValues(alpha: 0.98),
                            ],
                          ),
                        ),
                      ),
                      // Bottom-aligned Title, Destination | Category, Rating & Date
                      Positioned(
                        left: 22,
                        right: 22,
                        bottom: 22,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              d.title.toUpperCase(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '${d.destination}  |  ${d.category}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.84),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: categoryAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ...List.generate(
                                      5,
                                      (i) => Icon(
                                        i < d.rating
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        color: tokens?.pizazz ??
                                            const Color(0xFFFA9203),
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${d.rating}.0',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                GlassContainer(
                                  borderRadius: 99,
                                  blur: 10,
                                  tintColor:
                                      Colors.white.withValues(alpha: 0.12),
                                  borderColor:
                                      Colors.white.withValues(alpha: 0.2),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  boxShadow: const [],
                                  child: Text(
                                    dateRange,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Clean Neutral Editorial Story Body
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 18,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  tokens?.trinidad ?? const Color(0xFFE14F08),
                                  tokens?.roseBudCherry ??
                                      const Color(0xFF6D0E4E),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Story',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SelectableText(
                        d.description,
                        style: TextStyle(
                          height: 1.68,
                          fontSize: _fontSize,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. Pinned Floating Glass Top Bar ('<' Back & '≡' Menu)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _FloatingGlassCircleButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Back',
                    onTap: () => Navigator.pop(context),
                  ),
                  _FloatingGlassCircleButton(
                    icon: _menuOpen ? Icons.close_rounded : Icons.menu_rounded,
                    tooltip: 'Options',
                    onTap: () => setState(() => _menuOpen = !_menuOpen),
                  ),
                ],
              ),
            ),
          ),

          // 4. Dismissible Frosted Glass Popover Menu (Edit Diary, Font Size, Delete)
          if (_menuOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => setState(() => _menuOpen = false),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 60,
              right: 18,
              child: GlassContainer(
                borderRadius: 20,
                blur: 18,
                tintColor: isDark
                    ? const Color(0xFF1C1E24).withValues(alpha: 0.90)
                    : Colors.white.withValues(alpha: 0.90),
                borderColor: isDark
                    ? Colors.white.withValues(alpha: 0.16)
                    : Colors.black.withValues(alpha: 0.08),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                child: SizedBox(
                  width: 232,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Edit Diary
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() => _menuOpen = false);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DiaryFormScreen(diary: d),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color:
                                    tokens?.victoria ?? const Color(0xFF4A4F9E),
                              ),
                              const SizedBox(width: 10),
                              const Flexible(
                                child: Text(
                                  'Edit Diary',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Font Size Stepper
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.format_size_rounded,
                                    size: 18,
                                    color: tokens?.trinidad ??
                                        const Color(0xFFE14F08),
                                  ),
                                  const SizedBox(width: 10),
                                  const Flexible(
                                    child: Text(
                                      'Font Size',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _FontStepButton(
                                  label: '-',
                                  enabled: _fontSize > 13,
                                  onTap: () => setState(() => _fontSize -= 1),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    '${_fontSize.toInt()}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                _FontStepButton(
                                  label: '+',
                                  enabled: _fontSize < 22,
                                  onTap: () => setState(() => _fontSize += 1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      Divider(
                        height: 10,
                        thickness: 1,
                        color: tokens?.subtleBorder ?? Colors.black12,
                      ),

                      // Delete Diary
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _confirmDelete(state),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: tokens?.thunderbird ??
                                    const Color(0xFFB31A15),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'Delete Diary',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: tokens?.thunderbird ??
                                        const Color(0xFFB31A15),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FloatingGlassCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _FloatingGlassCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: GlassContainer(
          borderRadius: 99,
          blur: 14,
          tintColor: const Color(0xFF141519).withValues(alpha: 0.48),
          borderColor: Colors.white.withValues(alpha: 0.26),
          padding: EdgeInsets.zero,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }
}

class _FontStepButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _FontStepButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: enabled ? onTap : null,
      child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: enabled ? 0.12 : 0.04)
              : Colors.black.withValues(alpha: enabled ? 0.07 : 0.03),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: enabled
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}