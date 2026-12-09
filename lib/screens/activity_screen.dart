import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../voice.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';

/// Activité « Combien de pommes ? » : 5 questions par niveau.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, required this.levelIndex});

  final int levelIndex;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  static const int questionsPerLevel = 5;
  static const List<Color> _buttonColors = [
    AppColors.yellow,
    AppColors.orange,
    AppColors.purple,
  ];

  final Random _rnd = Random();
  final Stopwatch _clock = Stopwatch()..start();
  late AppState _state;

  int _question = 0;
  int _count = 0;
  List<int> _choices = [];
  final Set<int> _wrong = {};
  bool _correct = false;
  bool _showNumbers = false;
  bool _finished = false;
  String? _bubbleKey;

  @override
  void initState() {
    super.initState();
    _newQuestion();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppScope.of(context);
  }

  @override
  void dispose() {
    final st = _state;
    final seconds = _clock.elapsed.inSeconds;
    // Enregistré juste après la fermeture de l'écran, pas pendant.
    Future<void>(() => st.addPlayTime(seconds));
    Voice.stop();
    super.dispose();
  }

  void _speakQuestion() {
    if (!mounted) return;
    Voice.say(_state.lang, tr(_state.lang, 'question'));
  }

  void _newQuestion() {
    final maxN = min(levelMax[widget.levelIndex], TreePainter.maxApples);
    final minN = widget.levelIndex == 0 ? 1 : levelMax[widget.levelIndex - 1];
    var n = minN + _rnd.nextInt(maxN - minN + 1);
    if (n == _count && maxN > minN) {
      n = n == maxN ? n - 1 : n + 1;
    }
    _count = n;

    final options = <int>{n};
    while (options.length < 3) {
      final c = n + _rnd.nextInt(5) - 2;
      if (c >= 1 && c <= maxN + 2) options.add(c);
    }
    _choices = options.toList()..shuffle(_rnd);
    _wrong.clear();
    _correct = false;
    _showNumbers = false;
    _bubbleKey = null;
  }

  void _answer(int value) {
    if (_correct || _finished || _wrong.contains(value)) return;
    final lang = _state.lang;
    if (value == _count) {
      setState(() {
        _correct = true;
        _bubbleKey = 'bravo';
      });
      _state.addStar();
      Voice.say(lang, tr(lang, 'bravo'));
      Future<void>.delayed(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        if (_question + 1 >= questionsPerLevel) {
          _state.completeLevel(widget.levelIndex);
          setState(() => _finished = true);
          Voice.say(lang, tr(lang, 'levelDone'));
        } else {
          setState(() {
            _question++;
            _newQuestion();
          });
          _speakQuestion();
        }
      });
    } else {
      setState(() {
        _wrong.add(value);
        _bubbleKey = 'tryAgain';
      });
      Voice.say(lang, tr(lang, 'tryAgain'));
    }
  }

  void _hint() {
    setState(() => _showNumbers = true);
    Voice.say(_state.lang, tr(_state.lang, 'hintSpeech'));
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang;
    final bubble = tr(lang, _bubbleKey ?? 'question');
    final mood = _correct
        ? MascotMood.happy
        : (_bubbleKey == 'tryAgain' ? MascotMood.surprised : MascotMood.neutral);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: HillsPainter())),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: [
                  _topBar(context, lang),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => Voice.say(lang, bubble),
                    child: Row(
                      children: [
                        Mascot(size: 72, mood: mood),
                        const SizedBox(width: 10),
                        Expanded(child: _bubbleBox(bubble)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 300 / 330,
                          child: CustomPaint(
                            painter: TreePainter(
                              count: _count,
                              showNumbers: _showNumbers,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < _choices.length; i++)
                        _answerButton(_choices[i], _buttonColors[i % 3]),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    onPressed: _correct ? null : _hint,
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: Text(tr(lang, 'hint')),
                  ),
                ],
              ),
            ),
          ),
          if (_finished) Positioned.fill(child: _finishOverlay(context, lang)),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context, String lang) {
    return Row(
      children: [
        _squareButton(
          icon: Icons.close_rounded,
          label: tr(lang, 'backToMap'),
          onTap: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < questionsPerLevel; i++)
                Expanded(
                  child: Container(
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i < _question || (i == _question && _correct)
                          ? AppColors.green
                          : (i == _question
                              ? AppColors.yellow
                              : Colors.white.withAlpha(150)),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _squareButton(
          icon: Icons.volume_up_rounded,
          label: tr(lang, 'question'),
          onTap: _speakQuestion,
        ),
      ],
    );
  }

  Widget _squareButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withAlpha(205),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.ink, semanticLabel: label),
        ),
      ),
    );
  }

  Widget _bubbleBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
          bottomRight: Radius.circular(22),
          bottomLeft: Radius.circular(6),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 20, fontWeight: FontWeight.w700, height: 1.25),
      ),
    );
  }

  Widget _answerButton(int value, Color color) {
    final wrong = _wrong.contains(value);
    final right = _correct && value == _count;
    final fill = wrong ? AppColors.locked : (right ? AppColors.green : color);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: wrong
                ? const []
                : const [
                    BoxShadow(color: Color(0x381F2A44), offset: Offset(0, 6)),
                  ],
          ),
          child: Material(
            color: fill,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: const BorderSide(color: Colors.white, width: 4),
            ),
            child: InkWell(
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              onTap: wrong ? null : () => _answer(value),
              child: Center(
                child: Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: wrong ? const Color(0xFF9AA8B6) : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _finishOverlay(BuildContext context, String lang) {
    return Container(
      color: const Color(0xB31F2A44),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(28),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Mascot(size: 110, mood: MascotMood.happy),
            const SizedBox(height: 12),
            Text(
              tr(lang, 'levelDone'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_rounded, color: AppColors.yellow, size: 34),
                const SizedBox(width: 6),
                Text(
                  tr(lang, 'starsWon', {'n': questionsPerLevel}),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.ink,
                  minimumSize: const Size(0, 60),
                  textStyle: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(tr(lang, 'backToMap')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
