import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/diary_provider.dart';
import '../widgets/diary_card.dart';
import 'diary_form_screen.dart';

class DiaryDetailScreen extends StatelessWidget {
  final int id;
  const DiaryDetailScreen({super.key, required this.id});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiaryProvider>();
    final matches = state.items.where((d) => d.id == id);
    if (matches.isEmpty)
      return Scaffold(
        appBar: AppBar(title: const Text('Diary')),
        body: const Center(child: Text('Diary not found.')),
      );
    final d = matches.first;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary detail'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DiaryFormScreen(diary: d)),
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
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
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (yes != true || !context.mounted) return;
              try {
                await state.delete(id);
                if (context.mounted) Navigator.pop(context);
              } catch (_) {
                if (context.mounted)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Unable to delete diary.')),
                  );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DiaryPhoto(path: d.imagePath, height: 240),
          const SizedBox(height: 18),
          Text(
            d.title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('📍 ${d.destination}'),
          const SizedBox(height: 8),
          Text(
            '${DateFormat.yMMMd().format(d.start)} – ${DateFormat.yMMMd().format(d.end)}',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(d.category)),
              Chip(
                avatar: const Icon(Icons.star, color: Colors.amber),
                label: Text('${d.rating}/5'),
              ),
            ],
          ),
          const Divider(height: 32),
          Text('The story', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          SelectableText(
            d.description,
            style: const TextStyle(height: 1.6, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
