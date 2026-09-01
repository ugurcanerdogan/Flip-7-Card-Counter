import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/game_controller.dart';

Future<void> openLogSheet(BuildContext context, GameController game) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, scroll) {
          return ListenableBuilder(
            listenable: game,
            builder: (context, _) {
              final l = AppLocalizations.of(context);
              final entries = game.log.reversed.toList();
              return Column(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      l.logHeader,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: scroll,
                      itemCount: entries.length,
                      itemBuilder: (c, i) {
                        final e = entries[i];
                        return ListTile(
                          dense: true,
                          title: Text(e.text),
                          onTap: () {
                            game.undoTo(e.undoIndex);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    },
  );
}
