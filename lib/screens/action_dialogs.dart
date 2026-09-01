import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/card_id.dart';
import '../state/game_controller.dart';

Future<void> maybeShowPendingDialog(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  switch (game.pending) {
    case PendingAction.none:
      return;
    case PendingAction.freeze:
      await _pickPlayer(context, game, l.freezeWhom, game.freezeTargets(),
          game.resolveFreeze);
    case PendingAction.flipThree:
      await _pickPlayer(
        context,
        game,
        l.flipThreeWhom,
        game.hitTargets(),
        (i) => game.resolveFlipN(i, 3),
      );
    case PendingAction.flipFour:
      await _pickPlayer(
        context,
        game,
        l.flipFourWhom,
        game.nonBusted(),
        (i) => game.resolveFlipN(i, 4),
      );
    case PendingAction.justOneMore:
      await _pickPlayer(
        context,
        game,
        l.justOneMoreWhom,
        game.nonBusted(),
        game.resolveJustOneMore,
      );
    case PendingAction.secondChanceGive:
      await _giveSc(context, game);
    case PendingAction.steal:
      await _steal(context, game);
    case PendingAction.swap:
      await _swap(context, game);
    case PendingAction.discardCard:
      await _discard(context, game);
    case PendingAction.brutalFlip7:
      await _brutal(context, game);
    case PendingAction.modifierGive:
      await _modifierGive(context, game);
  }
}

Future<void> _pickPlayer(
  BuildContext context,
  GameController game,
  String title,
  List<int> targets,
  void Function(int) onPick,
) async {
  if (targets.isEmpty) return;
  if (targets.length == 1) {
    onPick(targets.first);
    return;
  }
  final i = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(title),
      children: [
        for (final t in targets)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, t),
            child: Text(game.players[t].name),
          ),
      ],
    ),
  );
  if (i != null) onPick(i);
}

Future<void> _giveSc(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  final others = [
    for (var i = 0; i < game.players.length; i++)
      if (i != game.currentIndex &&
          game.players[i].isActive &&
          !game.players[i].secondChance)
        i,
  ];
  final i = await showDialog<int?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(l.giveExtraSc),
      children: [
        for (final t in others)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, t),
            child: Text(game.players[t].name),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, -1),
          child: Text(l.discardIt),
        ),
      ],
    ),
  );
  if (i == null) return;
  game.resolveSecondChanceGive(i < 0 ? null : i);
}

Future<void> _steal(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  final from = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(l.stealFrom),
      children: [
        for (final t in game.stealTargets())
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, t),
            child: Text(game.players[t].name),
          ),
      ],
    ),
  );
  if (from == null || !context.mounted) return;
  final cards = game.players[from].allInPlay;
  final card = await showDialog<CardId>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(l.stealWhichCard(game.players[from].name)),
      children: [
        for (final c in cards)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, c),
            child: Text(c.longName),
          ),
      ],
    ),
  );
  if (card != null) game.resolveSteal(from, card);
}

Future<void> _swap(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  final table = game.tableCards();
  if (table.length < 2) return;
  final aIdx =
      await _pickTableCardAt(context, game, l.firstCardToSwap, table, null);
  if (aIdx == null || !context.mounted) return;
  final bIdx =
      await _pickTableCardAt(context, game, l.secondCardToSwap, table, aIdx);
  if (bIdx == null) return;
  game.resolveSwap(
      table[aIdx].$1, table[aIdx].$2, table[bIdx].$1, table[bIdx].$2);
}

Future<void> _discard(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  final table = game.tableCards();
  final pick =
      await _pickTableCardAt(context, game, l.discardWhichCard, table, null);
  if (pick == null) return;
  game.resolveDiscardCard(table[pick].$1, table[pick].$2);
}

/// Returns the index inside [table] of the chosen card, excluding [excludeIdx].
Future<int?> _pickTableCardAt(
  BuildContext context,
  GameController game,
  String title,
  List<(int, CardId)> table,
  int? excludeIdx,
) {
  final available = [
    for (var i = 0; i < table.length; i++)
      if (i != excludeIdx) i,
  ];
  if (available.length == 1) return Future.value(available.first);
  return showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(title),
      children: [
        for (final i in available)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, i),
            child: Text('${game.players[table[i].$1].name} — ${table[i].$2.longName}'),
          ),
      ],
    ),
  );
}

Future<void> _modifierGive(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  final options = [
    for (var i = 0; i < game.players.length; i++)
      if (!game.players[i].busted) i,
  ];
  if (options.isEmpty) {
    game.resolveModifierGive(game.currentIndex);
    return;
  }
  if (options.length == 1) {
    game.resolveModifierGive(options.first);
    return;
  }
  final i = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(l.giveModifierToWhom),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, game.currentIndex),
          child: Text(l.keepSelf(game.players[game.currentIndex].name)),
        ),
        for (final t in options)
          if (t != game.currentIndex)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, t),
              child: Text(game.players[t].name),
            ),
      ],
    ),
  );
  if (i != null) game.resolveModifierGive(i);
}

Future<void> _brutal(BuildContext context, GameController game) async {
  final l = AppLocalizations.of(context);
  final choice = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => SimpleDialog(
      title: Text(l.brutalFlip7),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, 'plus'),
          child: Text(l.takePlus15),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, 'minus'),
          child: Text(l.subtractFrom),
        ),
      ],
    ),
  );
  if (choice == 'plus') {
    game.resolveBrutalFlip7(takeBonus: true);
    return;
  }
  if (choice == 'minus' && context.mounted) {
    final t = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.minus15ToWhom),
        children: [
          for (var i = 0; i < game.players.length; i++)
            if (i != game.flip7Winner)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, i),
                child: Text(game.players[i].name),
              ),
        ],
      ),
    );
    if (t != null) game.resolveBrutalMinus15(t);
  }
}
