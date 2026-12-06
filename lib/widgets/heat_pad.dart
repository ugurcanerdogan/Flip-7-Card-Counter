import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../engine/decks.dart';
import '../engine/stats.dart';
import '../l10n/app_localizations.dart';
import '../models/card_id.dart';
import '../state/game_controller.dart';

class HeatPad extends StatelessWidget {
  const HeatPad({super.key, required this.game, required this.onTap});

  final GameController game;
  final void Function(CardId) onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final focus = game.focus;
    final pile = game.visiblePile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      children: [
        _section(context, l.numbers, numbersForMode(game.mode), dark, focus, pile),
        _section(
            context, l.modifiers, modifiersForMode(game.mode), dark, focus, pile),
        _section(context, l.actions, actionsForMode(game.mode), dark, focus, pile),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<CardId> ids,
    bool dark,
    dynamic focus,
    Map<CardId, int> pile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Text(title, style: Theme.of(context).textTheme.labelLarge),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ids.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (ctx, i) {
            final id = ids[i];
            final rem = pile[id] ?? 0;
            final start = startCount(id, game.mode);
            final heat = heatFor(focus, id, pile, game.mode);
            final ui = switch (heat) {
              HeatKind.killer => HeatUi.killer,
              HeatKind.safeNumber => HeatUi.safe,
              HeatKind.modifier => HeatUi.modifier,
              HeatKind.action => HeatUi.action,
              HeatKind.gone => HeatUi.gone,
            };
            final enabled = rem > 0 && game.canTapCards;
            return Material(
              color: heatColor(ui, dark),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                onTap: enabled ? () => onTap(id) : null,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        id.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: id.label.length > 4 ? 10 : 14,
                          color: enabled ? Colors.white : Colors.white54,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$rem/$start',
                        style: TextStyle(
                          fontSize: 10,
                          color: enabled ? Colors.white : Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
