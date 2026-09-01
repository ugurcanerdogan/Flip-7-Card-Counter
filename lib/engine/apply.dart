import '../models/card_id.dart';
import '../models/player.dart';
import 'scorer.dart';

enum DrawKind {
  safeNumber,
  bust,
  savedBySc,
  unlucky7,
  modifier,
  action,
  flip7,
}

class DrawResult {
  DrawResult({
    required this.kind,
    required this.player,
    this.discarded = const [],
  });

  final DrawKind kind;
  final Player player;
  final List<CardId> discarded;

  bool get isBust => kind == DrawKind.bust;
  bool get isFlip7 => kind == DrawKind.flip7;
}

/// Apply a drawn card to a copy of [player]. Does not resolve action targets.
DrawResult applyCard(Player player, CardId card, GameMode mode) {
  final p = player.copy();

  if (card.isModifier) {
    p.modifiers.add(card);
    return DrawResult(kind: DrawKind.modifier, player: p);
  }

  if (card.isAction) {
    if (card == CardId.secondChance) {
      if (!p.secondChance) {
        p.secondChance = true;
      }
      // Duplicate SC is handled by the controller (give away / discard).
    }
    return DrawResult(kind: DrawKind.action, player: p);
  }

  if (card == CardId.unlucky7) {
    final discarded = <CardId>[...p.line, ...p.modifiers];
    p.line = [CardId.unlucky7];
    p.modifiers = [];
    final kind = p.isFlip7 ? DrawKind.flip7 : DrawKind.unlucky7;
    return DrawResult(kind: kind, player: p, discarded: discarded);
  }

  if (wouldBustNumber(p, card, mode)) {
    if (p.secondChance) {
      p.secondChance = false;
      return DrawResult(
        kind: DrawKind.savedBySc,
        player: p,
        discarded: [card, CardId.secondChance],
      );
    }
    p.status = SeatStatus.busted;
    p.pendingDraws = 0;
    return DrawResult(kind: DrawKind.bust, player: p);
  }

  p.line.add(card);
  if (p.isFlip7) {
    return DrawResult(kind: DrawKind.flip7, player: p);
  }
  return DrawResult(kind: DrawKind.safeNumber, player: p);
}
