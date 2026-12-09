import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final state = AppState();
  await state.load();
  runApp(AppScope(state: state, child: const IleApp()));
}

class IleApp extends StatelessWidget {
  const IleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Île des Nombres',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomeScreen(),
    );
  }
}
