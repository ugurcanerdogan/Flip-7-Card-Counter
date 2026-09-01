enum GameMode { classic, vengeance }

enum CardGroup { number, modifier, action }

enum CardId {
  n0,
  n1,
  n2,
  n3,
  n4,
  n5,
  n6,
  n7,
  n8,
  n9,
  n10,
  n11,
  n12,
  n13,
  unlucky7,
  lucky13,
  plus2,
  plus4,
  plus6,
  plus8,
  plus10,
  x2,
  freeze,
  flipThree,
  secondChance,
  div2,
  minus2,
  minus4,
  minus6,
  minus8,
  minus10,
  justOneMore,
  flipFour,
  steal,
  swap,
  discard,
}

extension CardIdX on CardId {
  CardGroup get group {
    switch (this) {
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
        return CardGroup.modifier;
      case CardId.freeze:
      case CardId.flipThree:
      case CardId.secondChance:
      case CardId.justOneMore:
      case CardId.flipFour:
      case CardId.steal:
      case CardId.swap:
      case CardId.discard:
        return CardGroup.action;
      default:
        return CardGroup.number;
    }
  }

  bool get isNumber => group == CardGroup.number;
  bool get isModifier => group == CardGroup.modifier;
  bool get isAction => group == CardGroup.action;

  /// Face value for number cards; 0 for modifiers/actions.
  int get face {
    switch (this) {
      case CardId.n0:
        return 0;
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
      case CardId.unlucky7:
        return 7;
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
      case CardId.lucky13:
        return 13;
      default:
        return 0;
    }
  }

  /// Additive score from a modifier (x2 and ÷2 are 0 here).
  int get modifierAdd {
    switch (this) {
      case CardId.plus2:
        return 2;
      case CardId.plus4:
        return 4;
      case CardId.plus6:
        return 6;
      case CardId.plus8:
        return 8;
      case CardId.plus10:
        return 10;
      case CardId.minus2:
        return -2;
      case CardId.minus4:
        return -4;
      case CardId.minus6:
        return -6;
      case CardId.minus8:
        return -8;
      case CardId.minus10:
        return -10;
      default:
        return 0;
    }
  }

  String get label {
    switch (this) {
      case CardId.n0:
        return '0';
      case CardId.n1:
        return '1';
      case CardId.n2:
        return '2';
      case CardId.n3:
        return '3';
      case CardId.n4:
        return '4';
      case CardId.n5:
        return '5';
      case CardId.n6:
        return '6';
      case CardId.n7:
        return '7';
      case CardId.n8:
        return '8';
      case CardId.n9:
        return '9';
      case CardId.n10:
        return '10';
      case CardId.n11:
        return '11';
      case CardId.n12:
        return '12';
      case CardId.n13:
        return '13';
      case CardId.unlucky7:
        return 'U7';
      case CardId.lucky13:
        return 'L13';
      case CardId.plus2:
        return '+2';
      case CardId.plus4:
        return '+4';
      case CardId.plus6:
        return '+6';
      case CardId.plus8:
        return '+8';
      case CardId.plus10:
        return '+10';
      case CardId.x2:
        return '×2';
      case CardId.freeze:
        return 'Freeze';
      case CardId.flipThree:
        return 'Flip 3';
      case CardId.secondChance:
        return '2nd Chance';
      case CardId.div2:
        return '÷2';
      case CardId.minus2:
        return '−2';
      case CardId.minus4:
        return '−4';
      case CardId.minus6:
        return '−6';
      case CardId.minus8:
        return '−8';
      case CardId.minus10:
        return '−10';
      case CardId.justOneMore:
        return 'Just 1';
      case CardId.flipFour:
        return 'Flip 4';
      case CardId.steal:
        return 'Steal';
      case CardId.swap:
        return 'Swap';
      case CardId.discard:
        return 'Discard';
    }
  }

  String get longName {
    switch (this) {
      case CardId.n0:
        return '0 / The Zero';
      case CardId.unlucky7:
        return 'Unlucky 7';
      case CardId.lucky13:
        return 'Lucky 13';
      case CardId.secondChance:
        return 'Second Chance';
      case CardId.flipThree:
        return 'Flip Three';
      case CardId.justOneMore:
        return 'Just One More';
      case CardId.flipFour:
        return 'Flip Four';
      default:
        return label;
    }
  }

  bool inMode(GameMode mode) {
    switch (this) {
      case CardId.n13:
      case CardId.unlucky7:
      case CardId.lucky13:
      case CardId.div2:
      case CardId.minus2:
      case CardId.minus4:
      case CardId.minus6:
      case CardId.minus8:
      case CardId.minus10:
      case CardId.justOneMore:
      case CardId.flipFour:
      case CardId.steal:
      case CardId.swap:
      case CardId.discard:
        return mode == GameMode.vengeance;
      case CardId.plus2:
      case CardId.plus4:
      case CardId.plus6:
      case CardId.plus8:
      case CardId.plus10:
      case CardId.x2:
      case CardId.freeze:
      case CardId.flipThree:
      case CardId.secondChance:
        return mode == GameMode.classic;
      default:
        return true;
    }
  }
}

List<CardId> cardsForMode(GameMode mode) =>
    CardId.values.where((c) => c.inMode(mode)).toList();

List<CardId> numbersForMode(GameMode mode) =>
    cardsForMode(mode).where((c) => c.isNumber).toList();

List<CardId> modifiersForMode(GameMode mode) =>
    cardsForMode(mode).where((c) => c.isModifier).toList();

List<CardId> actionsForMode(GameMode mode) =>
    cardsForMode(mode).where((c) => c.isAction).toList();
