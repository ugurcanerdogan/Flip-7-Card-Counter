import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/game_controller.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key, required this.game});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      height: 64,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        scrollDirection: Axis.horizontal,
        itemCount: game.players.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (ctx, i) {
          final p = game.players[i];
          final activeSeat = i == game.currentIndex;
          final me = i == game.meIndex;
          final faded = p.stayed || p.busted;
          return InkWell(
            onTap: () => game.selectSeat(i),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: activeSeat
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  width: 2,
                ),
                color: me
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
              ),
              child: Opacity(
                opacity: faded ? 0.45 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${p.name}${me ? l.youSuffix : ''}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${game.totalScore(p)}  ·  ${p.numberCount}/7'
                      '${p.busted ? l.bust.trim() : p.stayed ? l.stay.trim() : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
