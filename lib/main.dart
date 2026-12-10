import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/diary_repository.dart';
import 'providers/diary_provider.dart';
import 'providers/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DiaryProvider(SqliteDiaryRepository())..load(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider(preferences)),
      ],
      child: const TravelDiaryApp(),
    ),
  );
}