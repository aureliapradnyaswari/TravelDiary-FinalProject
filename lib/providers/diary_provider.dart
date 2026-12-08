import 'package:flutter/foundation.dart';
import '../data/diary_repository.dart';
import '../models/diary.dart';

class DiaryProvider extends ChangeNotifier {
  final DiaryRepository repository;
  DiaryProvider(this.repository);
  List<Diary> _items = [];
  List<Diary> get items => List.unmodifiable(_items);
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _items = await repository.getAll();
    } catch (_) {
      error = 'Could not load your diaries. Please try again.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> save(Diary diary) async {
    await repository.save(diary);
    await load();
  }

  Future<void> delete(int id) async {
    await repository.delete(id);
    await load();
  }

  List<Diary> search(String query, String category) {
    final q = query.trim().toLowerCase();
    return _items
        .where((d) =>
            (category == 'All' || d.category == category) &&
            '${d.title} ${d.destination} ${d.description}'
                .toLowerCase()
                .contains(q))
        .toList();
  }
}
