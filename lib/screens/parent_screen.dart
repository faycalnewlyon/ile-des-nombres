import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/mascot.dart';

/// Espace parent : temps de jeu, progrès, conseil et réglages.
class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final lang = st.lang;
    final mins = st.last7DaysMinutes();
    final weekTotal = mins.fold<int>(0, (a, b) => a + b);
    final maxValue = max(st.dailyLimitMinutes, mins.reduce(max));
    final now = DateTime.now();
    final letters = weekdayLetters[lang] ?? weekdayLetters['fr']!;

    return Scaffold(
      backgroundColor: AppColors.parentBg,
      appBar: AppBar(
        backgroundColor: AppColors.parentBg,
        title: Text(
          tr(lang, 'parent'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr(lang, 'thisWeek'), style: _label),
                    Text(
                      tr(lang, 'goal', {'n': st.dailyLimitMinutes}),
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.inkSoft),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tr(lang, 'minutes', {'n': weekTotal}),
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 96,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  height: 6 + 64 * mins[i] / maxValue,
                                  decoration: BoxDecoration(
                                    color: mins[i] > 0
                                        ? AppColors.orange
                                        : AppColors.locked,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  letters[now
                                          .subtract(Duration(days: 6 - i))
                                          .weekday -
                                      1],
                                  style: const TextStyle(
                                      fontSize: 13, color: AppColors.inkSoft),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(lang, 'progressOf', {'name': st.childName}),
                    style: _label),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.yellow, size: 22),
                    const SizedBox(width: 4),
                    Text(
                      tr(lang, 'starsTotal', {'n': st.stars}),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < levelMax.length; i++)
                  _LevelRow(
                    title: tr(lang, 'countTo', {'n': levelMax[i]}),
                    status: i < st.completedLevels
                        ? tr(lang, 'done')
                        : (i == st.completedLevels
                            ? tr(lang, 'inProgress')
                            : tr(lang, 'todo')),
                    done: i < st.completedLevels,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.tipBg,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Mascot(size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(lang, 'tip'),
                    style: const TextStyle(fontSize: 15, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr(lang, 'settings'), style: _label),
                const SizedBox(height: 14),
                Text(tr(lang, 'screenTime'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final m in const [10, 20, 30])
                      ButtonSegment<int>(
                        value: m,
                        label: Text(tr(lang, 'minutes', {'n': m})),
                      ),
                  ],
                  selected: {st.dailyLimitMinutes},
                  onSelectionChanged: (s) => st.setDailyLimit(s.first),
                ),
                const SizedBox(height: 18),
                Text(tr(lang, 'language'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    for (final l in supportedLangs)
                      ButtonSegment<String>(
                        value: l,
                        label: Text(langNames[l] ?? l),
                      ),
                  ],
                  selected: {lang},
                  onSelectionChanged: (s) => st.setLang(s.first),
                ),
                const SizedBox(height: 18),
                TextButton.icon(
                  style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFB42318)),
                  onPressed: () => _confirmReset(context, st),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: Text(tr(lang, 'reset')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _label = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.inkSoft,
  );

  void _confirmReset(BuildContext context, AppState st) {
    final lang = st.lang;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(tr(lang, 'resetConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tr(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () {
              st.resetProgress();
              Navigator.of(ctx).pop();
            },
            child: Text(tr(lang, 'confirm')),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.title,
    required this.status,
    required this.done,
  });

  final String title;
  final String status;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: done ? AppColors.green : AppColors.locked,
              shape: BoxShape.circle,
            ),
            child: Icon(
              done ? Icons.check_rounded : Icons.more_horiz_rounded,
              size: 18,
              color: done ? Colors.white : AppColors.lockedText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            status,
            style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}
