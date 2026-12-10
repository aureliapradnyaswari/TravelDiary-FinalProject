import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/diary.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class DiaryPhoto extends StatelessWidget {
  final String? path;
  final double height;
  final List<Color>? fallbackColors;
  final BorderRadius? borderRadius;

  const DiaryPhoto({
    super.key,
    this.path,
    this.height = 150,
    this.fallbackColors,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final colors = fallbackColors ??
        const [
          Color(0xFF462969),
          Color(0xFF6D0E4E),
          Color(0xFFE14F08),
        ];

    final placeholder = Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -24,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Center(
            child: Icon(
              Icons.landscape_rounded,
              color: Colors.white.withValues(alpha: 0.85),
              size: 56,
            ),
          ),
        ],
      ),
    );

    final radius = borderRadius ?? BorderRadius.circular(22);

    return ClipRRect(
      borderRadius: radius,
      child: path == null || path!.isEmpty
          ? placeholder
          : Image.file(
              File(path!),
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}

class DiaryCard extends StatelessWidget {
  final Diary diary;
  final VoidCallback onTap;
  final double height;
  final String actionLabel;
  final bool centerAction;

  const DiaryCard({
    super.key,
    required this.diary,
    required this.onTap,
    this.height = 205,
    this.actionLabel = 'Read',
    this.centerAction = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final categoryAccent =
        tokens?.accentForCategory(diary.category) ?? const Color(0xFFFA9203);
    final gradientColors = tokens?.gradientForCategory(diary.category) ??
        const [Color(0xFF462969), Color(0xFF6D0E4E), Color(0xFFE14F08)];

    return Container(
      height: height,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DiaryPhoto(
                  path: diary.imagePath,
                  height: height,
                  fallbackColors: gradientColors,
                  borderRadius: BorderRadius.zero,
                ),
                // Bottom dark fade gradient for crisp white typography
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.38, 0.72, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.transparent,
                        const Color(0xFF121316).withValues(alpha: 0.74),
                        const Color(0xFF121316).withValues(alpha: 0.96),
                      ],
                    ),
                  ),
                ),
                // Subtle glass border highlight
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                      width: 1,
                    ),
                  ),
                ),
                // Top category & rating glass chips
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GlassContainer(
                        borderRadius: 99,
                        blur: 10,
                        tintColor: const Color(0xFF141519).withValues(alpha: 0.52),
                        borderColor: Colors.white.withValues(alpha: 0.2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        boxShadow: const [],
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: categoryAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              diary.category,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GlassContainer(
                        borderRadius: 99,
                        blur: 10,
                        tintColor: const Color(0xFF141519).withValues(alpha: 0.52),
                        borderColor: Colors.white.withValues(alpha: 0.2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        boxShadow: const [],
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFA9203),
                              size: 15,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${diary.rating}.0',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Bottom title, metadata & pill action button
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: centerAction
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              diary.title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${diary.destination} • ${DateFormat.yMMMd().format(diary.start)}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                actionLabel,
                                style: const TextStyle(
                                  color: Color(0xFF141519),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    diary.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${diary.destination} • ${DateFormat.yMMMd().format(diary.start)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                actionLabel,
                                style: const TextStyle(
                                  color: Color(0xFF141519),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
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

class EmptyDiaries extends StatelessWidget {
  final String message;
  const EmptyDiaries({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: GlassContainer(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    tokens?.trinidad ?? const Color(0xFFE14F08),
                    tokens?.roseBudCherry ?? const Color(0xFF6D0E4E),
                  ],
                ),
              ),
              child: const Icon(
                Icons.explore_outlined,
                size: 32,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}