import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/diary_provider.dart';
import '../widgets/diary_card.dart';
import 'diary_detail_screen.dart';
import 'diary_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final items = state.items;
    return Scaffold(
      appBar: AppBar(title: const Text('TravelDiary')),
      body: RefreshIndicator(
        onRefresh: state.load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Your story starts here.',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Collect memories, not just miles.'),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF214E3A), Color(0xFF4E8264)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.flight_takeoff,
                    color: Colors.white,
                    size: 34,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Where to next?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${items.length} memories • ${items.map((d) => d.destination.trim().toLowerCase()).toSet().length} destinations',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DiaryFormScreen(),
                      ),
                    ),
                    child: const Text('Write a diary'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Recent adventures',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (state.loading)
              const Center(child: CircularProgressIndicator())
            else if (state.error != null)
              Text(state.error!)
            else if (items.isEmpty)
              const EmptyDiaries(
                message: 'No memories yet. Start with your first adventure!',
              )
            else
              ...items
                  .take(3)
                  .map(
                    (d) => DiaryCard(
                      diary: d,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DiaryDetailScreen(id: d.id!),
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
