import 'card_id.dart';

enum SeatStatus { active, stayed, busted }

class Player {
  String name;
  List<CardId> line;
  List<CardId> modifiers;
  bool secondChance;
  SeatStatus status;
  int pendingDraws;
  bool forceStayAfterDraw;
  bool resumeStay;
  int cumulativeScore;
  /// Brutal Mode: extra points applied to this player (e.g. −15 from a Flip 7).
  int extraScore;
  bool skipFlip7Bonus;

  Player({
    required this.name,
    List<CardId>? line,
    List<CardId>? modifiers,
    this.secondChance = false,
    this.status = SeatStatus.active,
    this.pendingDraws = 0,
    this.forceStayAfterDraw = false,
    this.resumeStay = false,
    this.cumulativeScore = 0,
    this.extraScore = 0,
    this.skipFlip7Bonus = false,
  })  : line = line ?? [],
        modifiers = modifiers ?? [];

  Player copy() => Player(
        name: name,
        line: List<CardId>.from(line),
        modifiers: List<CardId>.from(modifiers),
        secondChance: secondChance,
        status: status,
        pendingDraws: pendingDraws,
        forceStayAfterDraw: forceStayAfterDraw,
        resumeStay: resumeStay,
        cumulativeScore: cumulativeScore,
        extraScore: extraScore,
        skipFlip7Bonus: skipFlip7Bonus,
      );

  bool get isActive => status == SeatStatus.active;
  bool get busted => status == SeatStatus.busted;
  bool get stayed => status == SeatStatus.stayed;

  int get numberCount => line.length;

  int faceCount(int face) => line.where((c) => c.face == face).length;

  bool get hasZero => line.contains(CardId.n0);
  bool get hasLucky13 => line.contains(CardId.lucky13);
  bool get hasUnlucky7 => line.contains(CardId.unlucky7);
  bool get isFlip7 => line.length >= 7;

  bool get mustHit => hasZero && !isFlip7 && isActive;

  List<CardId> get allInPlay {
    final out = <CardId>[...line, ...modifiers];
    if (secondChance) out.add(CardId.secondChance);
    return out;
  }
}
