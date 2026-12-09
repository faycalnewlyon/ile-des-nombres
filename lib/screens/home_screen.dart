import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../voice.dart';
import '../widgets/mascot.dart';
import '../widgets/scenery.dart';
import 'activity_screen.dart';
import 'parent_gate.dart';

/// Accueil : la carte de l'île avec le chemin des niveaux.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final lang = st.lang;
    final current = min(st.completedLevels, levelMax.length);

    final String bubble;
    if (st.limitReached) {
      bubble = tr(lang, 'bubblePause');
    } else if (st.allLevelsDone) {
      bubble = tr(lang, 'bubbleAllDone');
    } else {
      bubble = tr(lang, 'bubbleHome', {'n': levelMax[current]});
    }

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          final sx = box.maxWidth / kFrameW;
          final sy = box.maxHeight / kFrameH;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: CustomPaint(painter: MapPainter())),
              Positioned(
                left: 16,
                top: 318 * sy,
                child: _Chip(text: tr(lang, 'island')),
              ),
              for (var i = 0; i < levelMax.length; i++)
                _LevelNode(
                  index: i,
                  center: Offset(
                    kLevelNodes[i].dx * sx,
                    kLevelNodes[i].dy * sy,
                  ),
                  screenWidth: box.maxWidth,
                  current: current,
                ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TopBar(stars: st.stars, name: st.childName, lang: lang),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () => Voice.say(lang, bubble),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Mascot(
                              size: 92,
                              mood: st.limitReached
                                  ? MascotMood.neutral
                                  : MascotMood.happy,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 28),
                                child: _Bubble(text: bubble),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _BottomNav(lang: lang),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.stars, required this.name, required this.lang});

  final int stars;
  final String name;
  final String lang;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.yellow,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: const Icon(Icons.face_rounded, color: AppColors.ink, size: 30),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            tr(lang, 'hello', {'name': name}),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.yellow, size: 22),
              const SizedBox(width: 4),
              Text(
                '$stars',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: Colors.white.withAlpha(180),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ParentGate()),
            ),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.lock_outline_rounded,
                color: AppColors.ink,
                semanticLabel: tr(lang, 'parent'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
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
            fontSize: 19, fontWeight: FontWeight.w700, height: 1.3),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Un rond de niveau sur le chemin : réussi, en cours ou verrouillé.
class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.index,
    required this.center,
    required this.screenWidth,
    required this.current,
  });

  final int index;
  final Offset center;
  final double screenWidth;
  final int current;

  void _play(BuildContext context) {
    final st = AppScope.of(context);
    if (st.limitReached) {
      Voice.say(st.lang, tr(st.lang, 'pauseBody'));
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(tr(st.lang, 'pauseTitle')),
          content: Text(tr(st.lang, 'pauseBody')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(tr(st.lang, 'ok')),
            ),
          ],
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ActivityScreen(levelIndex: index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang;
    final done = index < current;
    final isCurrent = index == current;

    if (isCurrent) {
      const size = 80.0;
      final labelOnLeft = center.dx > screenWidth / 2;
      return Positioned(
        left: 0,
        top: center.dy - size / 2,
        width: screenWidth,
        height: size + 8,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: center.dx - size / 2,
              top: 0,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(color: Color(0x401F2A44), offset: Offset(0, 6)),
                  ],
                  border: Border.all(color: Colors.white, width: 5),
                ),
                child: Material(
                  color: AppColors.orange,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _play(context),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 40,
                      color: AppColors.ink,
                      semanticLabel: tr(lang, 'level', {'n': index + 1}),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: labelOnLeft ? null : center.dx + size / 2 + 10,
              right: labelOnLeft
                  ? screenWidth - (center.dx - size / 2 - 10)
                  : null,
              top: 14,
              child: GestureDetector(
                onTap: () => _play(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(lang, 'level', {'n': index + 1}),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        tr(lang, 'countTo', {'n': levelMax[index]}),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    const size = 52.0;
    return Positioned(
      left: center.dx - size / 2,
      top: center.dy - size / 2,
      child: GestureDetector(
        onTap: () {
          if (done) {
            _play(context);
          } else {
            final msg = tr(lang, 'locked');
            Voice.say(lang, msg);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: done ? AppColors.green : AppColors.locked,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Icon(
            done ? Icons.check_rounded : Icons.lock_rounded,
            color: done ? Colors.white : AppColors.lockedText,
            size: done ? 28 : 22,
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.lang});

  final String lang;

  @override
  Widget build(BuildContext context) {
    void soon() {
      final msg = tr(lang, 'soon');
      Voice.say(lang, msg);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 84,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.map_rounded,
                label: tr(lang, 'navMap'),
                active: true,
                onTap: () {},
              ),
              _NavItem(
                icon: Icons.extension_rounded,
                label: tr(lang, 'navFree'),
                onTap: soon,
              ),
              _NavItem(
                icon: Icons.home_rounded,
                label: tr(lang, 'navMe'),
                onTap: soon,
              ),
              _NavItem(
                icon: Icons.menu_book_rounded,
                label: tr(lang, 'navStories'),
                onTap: soon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink : AppColors.inkSoft;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 36,
              decoration: BoxDecoration(
                color: active ? AppColors.cream : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
