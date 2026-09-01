import 'package:flutter_test/flutter_test.dart';
import 'package:flip7_card_counter/models/card_id.dart';
import 'package:flip7_card_counter/state/game_controller.dart';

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
}
