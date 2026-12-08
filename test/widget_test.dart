import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_diary/app.dart';
import 'package:travel_diary/models/diary.dart';
import 'package:travel_diary/data/diary_repository.dart';
import 'package:travel_diary/providers/diary_provider.dart';
import 'package:travel_diary/providers/theme_provider.dart';

class FakeRepository implements DiaryRepository {
  final List<Diary> items = [];
  int nextId = 1;
  @override
  Future<List<Diary>> getAll() async => List.of(items);
  @override
  Future<void> save(Diary d) async {
    final m = d.toMap();
    m['id'] ??= nextId++;
    final saved = Diary.fromMap(m);
    items.removeWhere((e) => e.id == saved.id);
    items.add(saved);
  }

  @override
  Future<void> delete(int id) async {
    items.removeWhere((d) => d.id == id);
  }
}

Diary sample(String title, String category, {int? id}) => Diary(
    id: id,
    title: title,
    destination: 'Bali',
    category: category,
    description: 'A wonderful trip',
    start: DateTime(2026, 1, 1),
    end: DateTime(2026, 1, 2),
    rating: 5);
void main() {
  test('Diary map round trip', () {
    final d = sample('Beach', 'Nature', id: 1);
    final restored = Diary.fromMap(d.toMap());
    expect(restored.title, d.title);
    expect(restored.start, d.start);
    expect(restored.id, 1);
  });
  test('Provider CRUD and search with fake repository', () async {
    final state = DiaryProvider(FakeRepository());
    await state.save(sample('Beach', 'Nature'));
    await state.save(sample('Museum', 'Culture'));
    expect(state.items.length, 2);
    expect(state.search('beach', 'All').length, 1);
    expect(state.search('', 'Culture').length, 1);
    final id = state.items.first.id!;
    await state.save(sample('Updated', 'Nature', id: id));
    expect(state.search('Updated', 'All').length, 1);
    await state.delete(id);
    expect(state.items.length, 1);
    state.dispose();
  });
  testWidgets('Home and diary navigation', (tester) async {
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => DiaryProvider(FakeRepository())),
      ChangeNotifierProvider(create: (_) => ThemeProvider(null))
    ], child: const TravelDiaryApp()));
    expect(find.text('TravelDiary'), findsOneWidget);
    await tester.tap(find.text('Diaries'));
    await tester.pumpAndSettle();
    expect(find.text('My Diaries'), findsOneWidget);
  });
}
