import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plus grand nombre à compter pour chaque niveau de l'île.
const List<int> levelMax = [3, 5, 7, 10];

/// État de l'app, sauvegardé sur le téléphone.
class AppState extends ChangeNotifier {
  int stars = 0;
  int completedLevels = 0;
  String lang = 'fr';
  int dailyLimitMinutes = 20;
  String childName = 'Léa';
  Map<String, int> secondsByDay = {};

  SharedPreferences? _prefs;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    stars = p.getInt('stars') ?? 0;
    completedLevels = p.getInt('completedLevels') ?? 0;
    lang = p.getString('lang') ?? 'fr';
    dailyLimitMinutes = p.getInt('dailyLimit') ?? 20;
    childName = p.getString('childName') ?? 'Léa';
    final raw = p.getString('secondsByDay');
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      secondsByDay =
          decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    }
  }

  void _save() {
    final p = _prefs;
    if (p == null) return;
    p.setInt('stars', stars);
    p.setInt('completedLevels', completedLevels);
    p.setString('lang', lang);
    p.setInt('dailyLimit', dailyLimitMinutes);
    p.setString('childName', childName);
    p.setString('secondsByDay', jsonEncode(secondsByDay));
  }

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int get todayMinutes => (secondsByDay[dayKey(DateTime.now())] ?? 0) ~/ 60;

  bool get limitReached => todayMinutes >= dailyLimitMinutes;

  bool get allLevelsDone => completedLevels >= levelMax.length;

  /// Minutes jouées sur les 7 derniers jours, du plus ancien à aujourd'hui.
  List<int> last7DaysMinutes() {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return (secondsByDay[dayKey(d)] ?? 0) ~/ 60;
    });
  }

  void addPlayTime(int seconds) {
    if (seconds <= 0) return;
    final k = dayKey(DateTime.now());
    secondsByDay[k] = (secondsByDay[k] ?? 0) + seconds;
    _save();
    notifyListeners();
  }

  void addStar() {
    stars++;
    _save();
    notifyListeners();
  }

  void completeLevel(int index) {
    if (index + 1 > completedLevels) {
      completedLevels = index + 1;
    }
    _save();
    notifyListeners();
  }

  void setLang(String value) {
    lang = value;
    _save();
    notifyListeners();
  }

  void setDailyLimit(int minutes) {
    dailyLimitMinutes = minutes;
    _save();
    notifyListeners();
  }

  void resetProgress() {
    stars = 0;
    completedLevels = 0;
    secondsByDay = {};
    _save();
    notifyListeners();
  }
}

/// Rend l'état accessible partout : `AppScope.of(context)`.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
