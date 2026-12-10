import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets('Home and tab navigation', (tester) async {
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => DiaryProvider(FakeRepository())),
      ChangeNotifierProvider(create: (_) => ThemeProvider(null))
    ], child: const TravelDiaryApp()));
    expect(find.text('Travel Diary'), findsOneWidget);

    await tester.tap(find.byTooltip('Diaries'));
    await tester.pumpAndSettle();
    expect(find.text('Diaries'), findsOneWidget);

    await tester.tap(find.byTooltip('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Travel Statistics'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Explore Destination'));
    await tester.pumpAndSettle();
    expect(find.text('Find destinations'), findsOneWidget);
  });

  testWidgets('Create, view, and delete diary flow', (tester) async {
    final repo = FakeRepository();
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => DiaryProvider(repo)..load()),
      ChangeNotifierProvider(create: (_) => ThemeProvider(null))
    ], child: const TravelDiaryApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add diary'));
    await tester.pumpAndSettle();
    expect(find.text('Add Diary'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Trip title'),
      'Sunrise Hike',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Destination'),
      'Mount Bromo',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your story'),
      'Amazing view above the clouds.',
    );

    final saveButton = find.text('Save diary');
    await tester.scrollUntilVisible(
      saveButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Sunrise Hike'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read Diary'));
    await tester.pumpAndSettle();

    expect(find.text('SUNRISE HIKE'), findsOneWidget);
    await tester.tap(find.byTooltip('Options'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete Diary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Sunrise Hike'), findsNothing);
  });
}
