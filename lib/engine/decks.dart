import '../models/card_id.dart';

int startCount(CardId id, GameMode mode) {
  if (!id.inMode(mode)) return 0;
  switch (id) {
    case CardId.n0:
      return 1;
    case CardId.n1:
      return 1;
    case CardId.n2:
      return 2;
    case CardId.n3:
      return 3;
    case CardId.n4:
      return 4;
    case CardId.n5:
      return 5;
    case CardId.n6:
      return 6;
    case CardId.n7:
      return mode == GameMode.vengeance ? 6 : 7;
    case CardId.unlucky7:
      return 1;
    case CardId.n8:
      return 8;
    case CardId.n9:
      return 9;
    case CardId.n10:
      return 10;
    case CardId.n11:
      return 11;
    case CardId.n12:
      return 12;
    case CardId.n13:
      return 12;
    case CardId.lucky13:
      return 1;
    case CardId.plus2:
    case CardId.plus4:
    case CardId.plus6:
    case CardId.plus8:
    case CardId.plus10:
    case CardId.x2:
    case CardId.div2:
    case CardId.minus2:
    case CardId.minus4:
    case CardId.minus6:
    case CardId.minus8:
    case CardId.minus10:
      return 1;
    case CardId.freeze:
    case CardId.flipThree:
    case CardId.secondChance:
      return 3;
    case CardId.justOneMore:
    case CardId.flipFour:
    case CardId.steal:
    case CardId.swap:
    case CardId.discard:
      return 2;
  }
}

int fullDeckSize(GameMode mode) =>
    mode == GameMode.classic ? 94 : 108;

Map<CardId, int> freshDeck(GameMode mode) {
  final map = <CardId, int>{};
  for (final id in cardsForMode(mode)) {
    map[id] = startCount(id, mode);
  }
  return map;
}

int mapTotal(Map<CardId, int> m) =>
    m.values.fold(0, (a, b) => a + b);

int remainingSum(Map<CardId, int> remaining) {
  var sum = 0;
  remaining.forEach((id, n) {
    if (n <= 0) return;
    if (id.isNumber) {
      sum += id.face * n;
    } else {
      sum += id.modifierAdd * n;
    }
  });
  return sum;
}

Map<CardId, int> copyCounts(Map<CardId, int> src) => Map<CardId, int>.from(src);

void addCounts(Map<CardId, int> dest, Map<CardId, int> src) {
  src.forEach((k, v) {
    dest[k] = (dest[k] ?? 0) + v;
  });
}
