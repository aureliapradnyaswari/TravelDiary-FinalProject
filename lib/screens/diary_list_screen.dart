import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/diary_provider.dart';
import '../widgets/diary_card.dart';
import 'diary_detail_screen.dart';
import 'diary_form_screen.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('My Diaries')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DiaryFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New diary'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search your memories',
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: ['All', ...categories]
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: category == c,
                        onSelected: (_) => setState(() => category = c),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                ? Center(child: Text(state.error!))
                : items.isEmpty
                ? const EmptyDiaries(message: 'No diaries match your search.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
                    itemCount: items.length,
                    itemBuilder: (context, i) => DiaryCard(
                      diary: items[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DiaryDetailScreen(id: items[i].id!),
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
