import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import 'parent_screen.dart';

/// Contrôle adulte : une multiplication qu'un enfant de 4-7 ans ne sait pas faire.
class ParentGate extends StatefulWidget {
  const ParentGate({super.key});

  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate> {
  final Random _rnd = Random();
  late final int _a;
  late final int _b;
  late final List<int> _choices;

  @override
  void initState() {
    super.initState();
    _a = 3 + _rnd.nextInt(7);
    _b = 3 + _rnd.nextInt(7);
    final product = _a * _b;
    final deltas = [_a, -_a, _b, -_b, 1, -1];
    final options = <int>{product};
    while (options.length < 4) {
      options.add(product + deltas[_rnd.nextInt(deltas.length)]);
    }
    _choices = options.toList()..shuffle(_rnd);
  }

  void _pick(int value) {
    if (value == _a * _b) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ParentScreen()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang;
    return Scaffold(
      backgroundColor: AppColors.parentBg,
      appBar: AppBar(
        backgroundColor: AppColors.parentBg,
        title: Text(tr(lang, 'gateTitle')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.lock_outline_rounded,
                size: 56, color: AppColors.ink),
            const SizedBox(height: 16),
            Text(
              tr(lang, 'gateQuestion', {'a': _a, 'b': _b}),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 32),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 2.2,
              children: [
                for (final c in _choices)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                    onPressed: () => _pick(c),
                    child: Text('$c'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
