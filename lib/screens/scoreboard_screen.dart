import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/game_controller.dart';

class ScoreboardScreen extends StatelessWidget {
  const ScoreboardScreen({super.key, required this.game});

  final GameController game;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.scoreboard)),
      body: ListenableBuilder(
        listenable: game,
        builder: (context, _) {
          final ll = AppLocalizations.of(context);
          final ranked = [...game.players]
            ..sort((a, b) => game.totalScore(b).compareTo(game.totalScore(a)));
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  ll.firstTo200(game.round) +
                      (game.roundOver ? '  ·  ${ll.roundOver}' : ''),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: ranked.length,
                  itemBuilder: (ctx, i) {
                    final p = ranked[i];
                    final total = game.totalScore(p);
                    final round = game.roundPts(p);
                    final need = (200 - total).clamp(0, 200);
                    final lead = total - game.totalScore(ranked.first);
                    return ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(p.name),
                      subtitle: Text(
                        'Round $round  ·  ${ll.needN(need)}  ·  '
                        '${p.numberCount}/7'
                        '${p.busted ? ll.bust : p.stayed ? ll.stay : ''}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$total',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            lead == 0 ? ll.lead : '$lead',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          game.newRound();
                          Navigator.pop(context);
                        },
                        child: Text(l.newHand),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          game.newGame();
                          Navigator.pop(context);
                        },
                        child: Text(l.newGame),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
