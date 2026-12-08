import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/diary.dart';
import '../providers/diary_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final items = state.items;
    final average = items.isEmpty
        ? 0.0
        : items.fold<int>(0, (s, d) => s + d.rating) / items.length;
    return Scaffold(
        appBar: AppBar(title: const Text('Travel statistics')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Text('Your journey in numbers',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Card(
              child: ListTile(
                  leading: const Icon(Icons.book_outlined),
                  title: const Text('Total diaries'),
                  trailing: Text('${items.length}'))),
          Card(
              child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: const Text('Unique destinations'),
                  trailing: Text(
                      '${items.map((d) => d.destination.trim().toLowerCase()).toSet().length}'))),
          Card(
              child: ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: const Text('Average rating'),
                  trailing: Text(average.toStringAsFixed(1)))),
          const SizedBox(height: 24),
          Text('Trips by category',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          if (state.loading) const LinearProgressIndicator(),
          if (state.error != null) Text(state.error!),
          ...categories.map((c) {
            final count = items.where((d) => d.category == c).length;
            return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [Text(c), Text('$count')]),
                      const SizedBox(height: 6),
                      ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                              value: items.isEmpty ? 0 : count / items.length,
                              minHeight: 12))
                    ]));
          }),
          if (items.isEmpty)
            const Text('Add a diary to see your travel statistics.'),
        ]));
  }
}
