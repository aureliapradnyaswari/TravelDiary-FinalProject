import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/diary.dart';

abstract class DiaryRepository {
  Future<List<Diary>> getAll();
  Future<void> save(Diary diary);
  Future<void> delete(int id);
}

class SqliteDiaryRepository implements DiaryRepository {
  Database? _db;
  Future<Database> get db async => _db ??= await openDatabase(
    p.join(await getDatabasesPath(), 'travel_diary.db'),
    version: 1,
    onCreate: (db, version) => db.execute(
      '''CREATE TABLE diaries (
      id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL,
      destination TEXT NOT NULL, category TEXT NOT NULL, description TEXT NOT NULL,
      start_date TEXT NOT NULL, end_date TEXT NOT NULL,
      rating INTEGER NOT NULL CHECK(rating BETWEEN 1 AND 5), image_path TEXT)''',
    ),
  );
  @override
  Future<List<Diary>> getAll() async => (await (await db).query(
    'diaries',
    orderBy: 'start_date DESC, id DESC',
  )).map(Diary.fromMap).toList();
  @override
  Future<void> save(Diary diary) async {
    final values = diary.toMap()..remove('id');
    final database = await db;
    if (diary.id == null) {
      await database.insert('diaries', values);
    } else {
      await database.update(
        'diaries',
        values,
        where: 'id = ?',
        whereArgs: [diary.id],
      );
    }
  }

  @override
  Future<void> delete(int id) async {
    await (await db).delete('diaries', where: 'id = ?', whereArgs: [id]);
  }
}
