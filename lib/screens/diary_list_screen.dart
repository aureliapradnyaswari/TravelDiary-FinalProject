import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/diary_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/diary_card.dart';
import '../widgets/glass_container.dart';
import 'diary_detail_screen.dart';

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({super.key});
  @override
  State<DiaryListScreen> createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  String query = '', category = 'All';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final items = state.search(query, category);
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: Column(
        children: [
          // Top Warm Sunset Atmospheric Header + Overlapping Frosted Search Bar
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 185,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tokens?.pizazz ?? const Color(0xFFFA9203),
                      tokens?.trinidad ?? const Color(0xFFE14F08),
                      tokens?.thunderbird ?? const Color(0xFFB31A15),
                      tokens?.roseBudCherry ?? const Color(0xFF6D0E4E),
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
                        Colors.black.withValues(alpha: 0.1),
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
                            'Diaries',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${items.length} saved travel stories',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 125, 20, 0),
                child: GlassContainer(
                  borderRadius: 18,
                  blur: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: TextField(
                    onChanged: (v) => setState(() => query = v),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search your memories',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Category Filter Chips using the 7-color palette
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: ['All', ...categories].map((c) {
                final selected = category == c;
                final chipAccent = c == 'All'
                    ? (tokens?.trinidad ?? const Color(0xFFE14F08))
                    : (tokens?.accentForCategory(c) ??
                        const Color(0xFF4A4F9E));

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: chipAccent,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 12.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                      side: BorderSide(
                        color: selected
                            ? chipAccent
                            : (tokens?.subtleBorder ?? Colors.black12),
                      ),
                    ),
                    onSelected: (_) => setState(() => category = c),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 6),

          // Full-bleed Fade-Gradient Diary Cards
          Expanded(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(child: Text(state.error!))
                    : items.isEmpty
                        ? const Center(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: 90),
                              child: EmptyDiaries(
                                message: 'No diaries match your search.',
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                            itemCount: items.length,
                            itemBuilder: (context, i) => DiaryCard(
                              diary: items[i],
                              height: 196,
                              actionLabel: 'Read',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DiaryDetailScreen(id: items[i].id!),
                                ),
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}