import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/diary.dart';

class DiaryPhoto extends StatelessWidget {
  final String? path;
  final double height;
  const DiaryPhoto({super.key, this.path, this.height = 150});
  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF214E3A), Color(0xFF85A98D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(
        Icons.landscape_outlined,
        color: Colors.white,
        size: 64,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: path == null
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
  const DiaryCard({super.key, required this.diary, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.only(bottom: 14),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DiaryPhoto(path: diary.imagePath, height: 145),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    diary.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.star_rounded, color: Colors.amber),
                Text('${diary.rating}/5'),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${diary.destination} • ${DateFormat.yMMMd().format(diary.start)}',
            ),
            const SizedBox(height: 6),
            Text(
              diary.category,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class EmptyDiaries extends StatelessWidget {
  final String message;
  const EmptyDiaries({super.key, required this.message});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(30),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.explore_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
