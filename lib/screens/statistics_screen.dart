import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/diary_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final items = state.items;
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    final average = items.isEmpty
        ? 0.0
        : items.fold<int>(0, (s, d) => s + d.rating) / items.length;
    final uniquePlaces =
        items.map((d) => d.destination.trim().toLowerCase()).toSet().length;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          // Top Cool Indigo-Purple Gradient Banner
          Container(
            height: 175,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens?.jacarta ?? const Color(0xFF462969),
                  tokens?.victoria ?? const Color(0xFF4A4F9E),
                  tokens?.steelBlue ?? const Color(0xFF4F7ABB),
                ],
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.65, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.12),
                    Colors.transparent,
                    scaffoldBg,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Travel Statistics',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your journey in numbers',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3 KPI Glass Cards
                Row(
                  children: [
                    Expanded(
                      child: _KpiGlassCard(
                        icon: Icons.book_outlined,
                        accent: tokens?.pizazz ?? const Color(0xFFFA9203),
                        value: '${items.length}',
                        label: 'Total diaries',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiGlassCard(
                        icon: Icons.place_outlined,
                        accent:
                            tokens?.roseBudCherry ?? const Color(0xFF6D0E4E),
                        value: '$uniquePlaces',
                        label: 'Destinations',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiGlassCard(
                        icon: Icons.star_outline_rounded,
                        accent: tokens?.steelBlue ?? const Color(0xFF4F7ABB),
                        value: average.toStringAsFixed(1),
                        label: 'Avg rating',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Text(
                  'Trips by category',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                ),
                const SizedBox(height: 12),

                if (state.loading) const LinearProgressIndicator(),
                if (state.error != null) Text(state.error!),

                GlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      ...List.generate(categories.length, (idx) {
                        final c = categories[idx];
                        final count =
                            items.where((d) => d.category == c).length;
                        final barColor = tokens?.accentForIndex(idx) ??
                            const Color(0xFF4A4F9E);

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: idx == categories.length - 1 ? 0 : 16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: barColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        c,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '$count',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: barColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value:
                                      items.isEmpty ? 0 : count / items.length,
                                  minHeight: 10,
                                  color: barColor,
                                  backgroundColor:
                                      barColor.withValues(alpha: 0.14),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (items.isEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Add a diary to see your travel statistics.',
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiGlassCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String value;
  final String label;

  const _KpiGlassCard({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}