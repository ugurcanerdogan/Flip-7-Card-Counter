import '../models/card_id.dart';
import '../models/player.dart';

int roundScore(
  Player p, {
  required GameMode mode,
  bool brutal = false,
  bool includeFlip7Bonus = true,
}) {
  if (p.busted) return 0;
  if (mode == GameMode.vengeance && p.hasZero && !p.isFlip7) return 0;

  var sum = 0;
  for (final c in p.line) {
    sum += c.face;
  }

  if (mode == GameMode.classic) {
    if (p.modifiers.contains(CardId.x2)) {
      sum *= 2;
    }
    for (final m in p.modifiers) {
      sum += m.modifierAdd;
    }
  } else {
    if (p.modifiers.contains(CardId.div2)) {
      sum = sum ~/ 2;
    }
    for (final m in p.modifiers) {
      sum += m.modifierAdd;
    }
    if (!brutal && sum < 0) sum = 0;
  }

  if (includeFlip7Bonus && p.isFlip7 && !p.skipFlip7Bonus) {
    sum += 15;
  }
  return sum + p.extraScore;
}

/// Whether [card] would bust [p] as a number duplicate (Unlucky 7 never busts).
bool wouldBustNumber(Player p, CardId card, GameMode mode) {
  if (!card.isNumber) return false;
  if (card == CardId.unlucky7) return false;

  final held = p.faceCount(card.face);
  if (held == 0) return false;

  if (mode == GameMode.vengeance && card.face == 13) {
    final lucky = p.hasLucky13 || card == CardId.lucky13;
    if (held == 1 && lucky) return false;
    return true;
  }
  return held >= 1;
}

/// Next-card killer copies in [remaining], honoring SC / Lucky 13 / Unlucky 7.
int killerCount(
  Player p,
  Map<CardId, int> remaining,
  GameMode mode,
) {
  if (p.secondChance) return 0;
  var killers = 0;
  remaining.forEach((id, n) {
    if (n <= 0) return;
    if (wouldBustNumber(p, id, mode)) {
      killers += n;
    }
  });
  return killers;
}

Set<int> heldFaces(Player p) => p.line.map((c) => c.face).toSet();
