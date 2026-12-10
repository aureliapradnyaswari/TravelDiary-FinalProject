import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/diary_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/diary_card.dart';
import '../widgets/glass_container.dart';
import 'diary_detail_screen.dart';
import 'diary_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PageController _pageController;
  double _currentPage = 0.0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.72);
    _pageController.addListener(() {
      if (_pageController.hasClients &&
          _pageController.position.hasContentDimensions) {
        setState(() {
          _currentPage = _pageController.page ?? 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final items = state.items;
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    final uniqueDestinations =
        items.map((d) => d.destination.trim().toLowerCase()).toSet().length;
    final averageRating = items.isEmpty
        ? 0.0
        : items.fold<int>(0, (s, d) => s + d.rating) / items.length;
    final recentItems = items.take(5).toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: state.load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 110),
          children: [
            // 1. Top Scenic Banner + Overlapping Monthly Travel Statistics Glass Card
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 245,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        tokens?.steelBlue ?? const Color(0xFF4F7ABB),
                        tokens?.victoria ?? const Color(0xFF4A4F9E),
                        tokens?.roseBudCherry ?? const Color(0xFF6D0E4E),
                        tokens?.trinidad ?? const Color(0xFFE14F08),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Decorative scenic sun/mountain glow shapes
                      Positioned(
                        right: -30,
                        top: 20,
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                (tokens?.pizazz ?? const Color(0xFFFA9203))
                                    .withValues(alpha: 0.65),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Smooth bottom fade into scaffold background
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.55, 1.0],
                              colors: [
                                Colors.black.withValues(alpha: 0.15),
                                Colors.transparent,
                                scaffoldBg,
                              ],
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Travel Diary',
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
                                'Collect memories, not just miles.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Monthly Travel Statistics Dark Frosted Glass Card
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 132, 20, 0),
                  child: GlassContainer(
                    borderRadius: 24,
                    blur: 18,
                    tintColor: const Color(0xFF181A20).withValues(alpha: 0.86),
                    borderColor: Colors.white.withValues(alpha: 0.16),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Monthly Travel Statistics',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Overview',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            // Left: Smooth curved line chart
                            Expanded(
                              flex: 6,
                              child: SizedBox(
                                height: 96,
                                child: CustomPaint(
                                  painter: _MonthlyTrendPainter(
                                    items: items,
                                    lineColor: tokens?.pizazz ??
                                        const Color(0xFFFA9203),
                                    secondaryColor: tokens?.steelBlue ??
                                        const Color(0xFF4F7ABB),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Right: Stacked compact stat counters
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _MiniStatRow(
                                    icon: Icons.auto_stories_rounded,
                                    accent: tokens?.pizazz ??
                                        const Color(0xFFFA9203),
                                    value: '${items.length}',
                                    label: 'Memories',
                                  ),
                                  const SizedBox(height: 9),
                                  _MiniStatRow(
                                    icon: Icons.place_rounded,
                                    accent: tokens?.trinidad ??
                                        const Color(0xFFE14F08),
                                    value: '$uniqueDestinations',
                                    label: 'Places',
                                  ),
                                  const SizedBox(height: 9),
                                  _MiniStatRow(
                                    icon: Icons.star_rounded,
                                    accent: tokens?.steelBlue ??
                                        const Color(0xFF4F7ABB),
                                    value: averageRating.toStringAsFixed(1),
                                    label: 'Rating',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 2. "Where to next?" Dark Glass Action Banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DiaryFormScreen(),
                  ),
                ),
                child: GlassContainer(
                  borderRadius: 22,
                  blur: 16,
                  tintColor: const Color(0xFF181A20).withValues(alpha: 0.88),
                  borderColor: Colors.white.withValues(alpha: 0.14),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Where to next?',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Add your day!',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.flight_takeoff_rounded,
                          color: Color(0xFF141519),
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // 3. "Recent Adventure" Center-Focused Carousel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Adventure',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                  ),
                  if (recentItems.isNotEmpty)
                    Text(
                      '${recentItems.length} featured',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (state.loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(state.error!),
              )
            else if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: EmptyDiaries(
                  message: 'No memories yet. Start with your first adventure!',
                ),
              )
            else
              SizedBox(
                height: 272,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: recentItems.length,
                  itemBuilder: (context, index) {
                    final d = recentItems[index];
                    final delta = (_currentPage - index).abs().clamp(0.0, 1.0);
                    final scale = 1.0 - (delta * 0.09);
                    final opacity = 1.0 - (delta * 0.24);

                    return Transform.scale(
                      scale: scale,
                      child: Opacity(
                        opacity: opacity,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: DiaryCard(
                            diary: d,
                            height: 260,
                            actionLabel: 'Read Diary',
                            centerAction: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DiaryDetailScreen(id: d.id!),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatRow extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String value;
  final String label;

  const _MiniStatRow({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, color: accent, size: 14),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.62),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyTrendPainter extends CustomPainter {
  final List<Diary> items;
  final Color lineColor;
  final Color secondaryColor;

  _MonthlyTrendPainter({
    required this.items,
    required this.lineColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    for (var i = 1; i <= 3; i++) {
      final y = (size.height / 4) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Aggregate last 6 months activity
    final now = DateTime.now();
    final counts = List<double>.filled(6, 0);
    for (final d in items) {
      final diffMonths =
          (now.year - d.start.year) * 12 + (now.month - d.start.month);
      if (diffMonths >= 0 && diffMonths < 6) {
        counts[5 - diffMonths] += 1;
      }
    }

    final maxVal = counts.reduce(math.max);
    final normalized = maxVal == 0
        ? [0.22, 0.35, 0.28, 0.52, 0.48, 0.72]
        : counts.map((c) => 0.18 + (c / maxVal) * 0.68).toList();

    final points = <Offset>[];
    final stepX = size.width / (normalized.length - 1);
    for (var i = 0; i < normalized.length; i++) {
      final x = stepX * i;
      final y = size.height - (normalized[i] * size.height);
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final midX = (points[i].dx + points[i + 1].dx) / 2;
      path.cubicTo(
        midX,
        points[i].dy,
        midX,
        points[i + 1].dy,
        points[i + 1].dx,
        points[i + 1].dy,
      );
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.32),
          secondaryColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..shader = LinearGradient(
        colors: [secondaryColor, lineColor],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);

    final dotPaint = Paint()..color = Colors.white;
    final last = points.last;
    canvas.drawCircle(last, 4, dotPaint);
    canvas.drawCircle(
      last,
      7,
      Paint()..color = lineColor.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _MonthlyTrendPainter oldDelegate) =>
      oldDelegate.items != items ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.secondaryColor != secondaryColor;
}