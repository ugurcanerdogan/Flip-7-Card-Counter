import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:flip7_card_counter/engine/apply.dart';
import 'package:flip7_card_counter/engine/decks.dart';
import 'package:flip7_card_counter/engine/scorer.dart';
import 'package:flip7_card_counter/engine/stats.dart';
import 'package:flip7_card_counter/models/card_id.dart';
import 'package:flip7_card_counter/models/player.dart';

void main() {
  test('classic deck is 94 cards', () {
    final d = freshDeck(GameMode.classic);
    expect(mapTotal(d), 94);
    expect(fullDeckSize(GameMode.classic), 94);
    expect(d[CardId.n12], 12);
    expect(d[CardId.n0], 1);
    expect(d[CardId.n1], 1);
    expect(d[CardId.freeze], 3);
    expect(d[CardId.x2], 1);
    expect(d[CardId.n13], isNull);
  });

  test('vengeance deck is 108 cards', () {
    final d = freshDeck(GameMode.vengeance);
    expect(mapTotal(d), 108);
    expect(d[CardId.n7], 6);
    expect(d[CardId.unlucky7], 1);
    expect(d[CardId.n13], 12);
    expect(d[CardId.lucky13], 1);
    expect(d[CardId.steal], 2);
    expect(d[CardId.div2], 1);
  });

  test('classic remaining sum at start is 680', () {
    expect(remainingSum(freshDeck(GameMode.classic)), 680);
  });

  test('classic score 8+6+3 with x2 and +4 is 38', () {
    final p = Player(
      name: 'A',
      line: [CardId.n8, CardId.n6, CardId.n3],
      modifiers: [CardId.x2, CardId.plus4],
    );
    expect(roundScore(p, mode: GameMode.classic), 38);
  });

  test('vengeance score 13+11+8 ÷2 then -6 is 10', () {
    final p = Player(
      name: 'A',
      line: [CardId.n13, CardId.n11, CardId.n8],
      modifiers: [CardId.div2, CardId.minus6],
    );
    expect(roundScore(p, mode: GameMode.vengeance), 10);
  });

  test('bust scores 0', () {
    final p = Player(name: 'A', line: [CardId.n12], status: SeatStatus.busted);
    expect(roundScore(p, mode: GameMode.classic), 0);
  });

  test('The Zero scores 0 unless Flip 7', () {
    final p = Player(name: 'A', line: [CardId.n0, CardId.n5, CardId.n8]);
    expect(roundScore(p, mode: GameMode.vengeance), 0);
    p.line.addAll([CardId.n2, CardId.n3, CardId.n4, CardId.n6]);
    expect(p.isFlip7, isTrue);
    expect(roundScore(p, mode: GameMode.vengeance), 0 + 5 + 8 + 2 + 3 + 4 + 6 + 15);
  });

  test('Second Chance saves a duplicate', () {
    final p = Player(name: 'A', line: [CardId.n12], secondChance: true);
    final r = applyCard(p, CardId.n12, GameMode.classic);
    expect(r.kind, DrawKind.savedBySc);
    expect(r.player.secondChance, isFalse);
    expect(r.player.line, [CardId.n12]);
    expect(r.player.busted, isFalse);
  });

  test('duplicate without SC busts', () {
    final p = Player(name: 'A', line: [CardId.n12]);
    final r = applyCard(p, CardId.n12, GameMode.classic);
    expect(r.isBust, isTrue);
    expect(killerCount(p, freshDeck(GameMode.classic), GameMode.classic), 12);
  });

  test('SC makes next-card killers 0', () {
    final p = Player(name: 'A', line: [CardId.n12], secondChance: true);
    expect(killerCount(p, freshDeck(GameMode.classic), GameMode.classic), 0);
  });

  test('Lucky 13 allows a second 13', () {
    final p = Player(name: 'A', line: [CardId.lucky13]);
    expect(wouldBustNumber(p, CardId.n13, GameMode.vengeance), isFalse);
    final r = applyCard(p, CardId.n13, GameMode.vengeance);
    expect(r.isBust, isFalse);
    expect(r.player.line.length, 2);
    expect(wouldBustNumber(r.player, CardId.n13, GameMode.vengeance), isTrue);
  });

  test('Unlucky 7 resets the line', () {
    final p = Player(
      name: 'A',
      line: [CardId.n12, CardId.n7],
      modifiers: [CardId.minus4],
    );
    final r = applyCard(p, CardId.unlucky7, GameMode.vengeance);
    expect(r.kind, DrawKind.unlucky7);
    expect(r.player.line, [CardId.unlucky7]);
    expect(r.player.modifiers, isEmpty);
    expect(wouldBustNumber(p, CardId.unlucky7, GameMode.vengeance), isFalse);
  });

  test('empty-hand Flip 3 survive is high', () {
    final engine = StatsEngine(rng: Random(1), sims: 1500);
    final p = Player(name: 'A');
    final s = engine.compute(
      focus: p,
      all: [p],
      focusIndex: 0,
      mode: GameMode.classic,
      brutal: false,
      remaining: freshDeck(GameMode.classic),
      discard: {},
    );
    expect(s.flipN, 3);
    expect(s.flipNSurvive, greaterThan(0.78));
    expect(s.safePct, 1.0);
    expect((s.deckAverage - 7.23).abs(), lessThan(0.05));
    expect(s.advice, Advice.go);
  });

  test('holding a 12 raises bust chance', () {
    final engine = StatsEngine(rng: Random(1), sims: 400);
    final p = Player(name: 'A', line: [CardId.n12]);
    final rem = freshDeck(GameMode.classic);
    rem[CardId.n12] = 11;
    final s = engine.compute(
      focus: p,
      all: [p],
      focusIndex: 0,
      mode: GameMode.classic,
      brutal: false,
      remaining: rem,
      discard: {},
    );
    expect(s.killerTotal, 11);
    expect(s.bustPct, closeTo(11 / 93, 0.001));
    expect(s.mostDangerousFace, 12);
  });

  test('reshuffle puts discard back except in-play modeled as remaining', () {
    final rem = <CardId, int>{CardId.n5: 0};
    final disc = <CardId, int>{CardId.n5: 3, CardId.n2: 2};
    expect(mapTotal(rem), 0);
    addCounts(rem, disc);
    disc.clear();
    expect(mapTotal(rem), 5);
    expect(rem[CardId.n2], 2);
  });
}
