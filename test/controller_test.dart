import 'package:flutter_test/flutter_test.dart';
import 'package:flip7_card_counter/engine/decks.dart';
import 'package:flip7_card_counter/models/card_id.dart';
import 'package:flip7_card_counter/state/game_controller.dart';

GameController _start({bool autoAdvance = false}) {
  final g = GameController();
  g.configureAndStart(
    mode: GameMode.classic,
    brutal: false,
    names: ['A', 'B'],
    meIndex: 0,
    starterIndex: 0,
    dark: false,
    haptic: false,
    autoAdvance: autoAdvance,
  );
  return g;
}

void _emptyRemaining(GameController g) {
  for (final id in g.remaining.keys.toList()) {
    g.remaining[id] = 0;
  }
}

void main() {
  test('tap, undo, me-lock focus', () {
    final g = GameController();
    g.configureAndStart(
      mode: GameMode.classic,
      brutal: false,
      names: ['Ali', 'Bo', 'Cam'],
      meIndex: 0,
      starterIndex: 0,
      dark: false,
      haptic: false,
      autoAdvance: false,
    );
    expect(g.deckLeft, 94);
    expect(g.focusIndex, 0);

    g.tapCard(CardId.n12);
    expect(g.players[0].line, [CardId.n12]);
    expect(g.remaining[CardId.n12], 11);

    g.currentIndex = 1;
    g.viewMe = true;
    g.setViewMe(true);
    expect(g.focusIndex, 0);
    expect(g.stats!.unique, 1);

    g.setViewMe(false);
    expect(g.focusIndex, 1);
    expect(g.stats!.unique, 0);

    g.undo();
    expect(g.players[0].line, isEmpty);
    expect(g.remaining[CardId.n12], 12);
  });

  test('auto-advance moves to next active seat', () {
    final g = GameController();
    g.configureAndStart(
      mode: GameMode.classic,
      brutal: false,
      names: ['A', 'B', 'C'],
      meIndex: 0,
      starterIndex: 0,
      dark: false,
      haptic: false,
      autoAdvance: true,
    );
    g.tapCard(CardId.n1);
    expect(g.currentIndex, 1);
    g.tapCard(CardId.n2);
    expect(g.currentIndex, 2);
  });

  test('empty draw pile reshuffles discard, not cards in play', () {
    final g = _start();
    g.tapCard(CardId.n12);
    _emptyRemaining(g);
    g.discard = {CardId.n5: 3, CardId.n2: 2};

    expect(g.drawable(CardId.n5), 3);
    expect(g.drawable(CardId.n12), 0);
    expect(g.deckLeft, 5);

    expect(g.tapCard(CardId.n5), isNull);
    expect(g.players[0].line, [CardId.n12, CardId.n5]);
    expect(g.remaining[CardId.n12], 0);
    expect(g.remaining[CardId.n5], 2);
    expect(g.remaining[CardId.n2], 2);
    expect(g.reshuffled, isTrue);
    expect(mapTotal(g.discard), 0);

    g.undo();
    expect(g.players[0].line, [CardId.n12]);
    expect(g.reshuffled, isFalse);
    expect(mapTotal(g.remaining), 0);
    expect(g.discard[CardId.n5], 3);
    expect(g.discard[CardId.n2], 2);
    expect(g.drawable(CardId.n5), 3);
  });

  test('drawing the last card reshuffles discard for the next draw', () {
    final g = _start();
    _emptyRemaining(g);
    g.remaining[CardId.n1] = 1;
    g.discard = {CardId.n2: 4};

    expect(g.tapCard(CardId.n1), isNull);
    expect(g.players[0].line, [CardId.n1]);
    expect(g.reshuffled, isTrue);
    expect(g.deckLeft, 4);
    expect(g.remaining[CardId.n2], 4);
    expect(g.remaining[CardId.n1] ?? 0, 0);
    expect(mapTotal(g.discard), 0);
  });

  test('empty draw pile and empty discard cannot tap', () {
    final g = _start();
    _emptyRemaining(g);
    g.discard = {};

    expect(g.tapCard(CardId.n5), 'None left');
    expect(g.reshuffled, isFalse);
    expect(g.deckLeft, 0);
    expect(g.canUndo, isFalse);
  });

  test('newRound reshuffles discard when the draw pile is empty', () {
    final g = _start();
    g.tapCard(CardId.n12);
    _emptyRemaining(g);
    g.discard = {CardId.n2: 2};

    g.newRound();
    expect(g.players[0].line, isEmpty);
    expect(g.remaining[CardId.n12], 1);
    expect(g.remaining[CardId.n2], 2);
    expect(g.reshuffled, isTrue);
    expect(g.deckLeft, 3);
  });
}
