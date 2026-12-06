import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../engine/apply.dart';
import '../engine/decks.dart';
import '../engine/scorer.dart';
import '../engine/stats.dart';
import '../l10n/app_localizations.dart';
import '../models/card_id.dart';
import '../models/player.dart';

enum PendingAction {
  none,
  freeze,
  flipThree,
  flipFour,
  justOneMore,
  secondChanceGive,
  steal,
  swap,
  discardCard,
  brutalFlip7,
  modifierGive,
}

class LogEntry {
  LogEntry(this.text, this.undoIndex);
  final String text;
  final int undoIndex;
}

class _Snap {
  _Snap({
    required this.players,
    required this.remaining,
    required this.discard,
    required this.currentIndex,
    required this.round,
    required this.reshuffled,
    required this.roundOver,
    required this.flip7Winner,
    required this.pending,
    required this.pendingDrawsSnapshot,
    required this.starterIndex,
    required this.roundCommitted,
    required this.pendingModifier,
    required this.actionQueue,
  });

  final List<Player> players;
  final Map<CardId, int> remaining;
  final Map<CardId, int> discard;
  final int currentIndex;
  final int round;
  final bool reshuffled;
  final bool roundOver;
  final int? flip7Winner;
  final PendingAction pending;
  final int starterIndex;
  final bool roundCommitted;
  final List<int> pendingDrawsSnapshot;
  final CardId? pendingModifier;
  final List<CardId> actionQueue;
}

class GameController extends ChangeNotifier {
  GameController({StatsEngine? statsEngine})
      : _statsEngine = statsEngine ?? StatsEngine(sims: 900, rng: Random());

  final StatsEngine _statsEngine;

  GameMode mode = GameMode.classic;
  bool brutal = false;
  bool dark = false;
  bool haptic = true;
  bool autoAdvance = true;
  bool viewMe = true;
  AppLocale locale = AppLocale.en;

  List<Player> players = [];
  int meIndex = 0;
  int starterIndex = 0;
  int currentIndex = 0;
  int round = 1;
  Map<CardId, int> remaining = {};
  Map<CardId, int> discard = {};
  bool reshuffled = false;
  bool roundOver = false;
  int? flip7Winner;
  PendingAction pending = PendingAction.none;
  bool started = false;

  final List<_Snap> _undo = [];
  final List<LogEntry> log = [];

  CardId? _pendingModifier;
  List<CardId> _actionQueue = [];

  PlayerStats? stats;

  int get deckStart => fullDeckSize(mode);

  /// Cards that can still be drawn. When the live pile is empty this is the
  /// discard waiting to be shuffled back in; cards in front of players stay out.
  int get deckLeft => mapTotal(_visiblePile());

  int drawable(CardId id) => _visiblePile()[id] ?? 0;

  Map<CardId, int> get visiblePile => _visiblePile();

  Map<CardId, int> _visiblePile() {
    if (mapTotal(remaining) > 0 || mapTotal(discard) == 0) return remaining;
    final pile = copyCounts(remaining);
    addCounts(pile, discard);
    return pile;
  }
  Player get current => players[currentIndex];
  int get focusIndex => viewMe ? meIndex : currentIndex;
  Player get focus => players[focusIndex];

  bool get canTapCards =>
      started &&
      !roundOver &&
      pending == PendingAction.none &&
      (current.isActive || current.pendingDraws > 0);

  /// True when pressing Stay would actually succeed.
  bool get canStay =>
      started &&
      !roundOver &&
      pending == PendingAction.none &&
      current.isActive &&
      current.pendingDraws == 0 &&
      !current.mustHit;

  bool get canForceBust => started && !roundOver && current.isActive;

  bool get canUndo => _undo.isNotEmpty;

  bool roundCommitted = false;

  int totalScore(Player p) =>
      p.cumulativeScore + (roundCommitted ? 0 : roundPts(p));

  void configureAndStart({
    required GameMode mode,
    required bool brutal,
    required List<String> names,
    required int meIndex,
    required int starterIndex,
    required bool dark,
    required bool haptic,
    required bool autoAdvance,
  }) {
    this.mode = mode;
    this.brutal = mode == GameMode.vengeance && brutal;
    this.dark = dark;
    this.haptic = haptic;
    this.autoAdvance = autoAdvance;
    this.meIndex = meIndex.clamp(0, names.length - 1);
    this.starterIndex = starterIndex.clamp(0, names.length - 1);
    viewMe = true;
    players = [for (final n in names) Player(name: n.trim().isEmpty ? 'Player' : n.trim())];
    currentIndex = this.starterIndex;
    round = 1;
    remaining = freshDeck(mode);
    discard = {};
    reshuffled = false;
    roundOver = false;
    flip7Winner = null;
    pending = PendingAction.none;
    started = true;
    _undo.clear();
    log.clear();
    _log('Round 1. ${players[currentIndex].name} starts.');
    _refreshStats();
  }

  void toggleDark() {
    dark = !dark;
    notifyListeners();
  }

  void toggleLocale() {
    locale = locale == AppLocale.en ? AppLocale.tr : AppLocale.en;
    notifyListeners();
  }

  void toggleAutoAdvance() {
    autoAdvance = !autoAdvance;
    notifyListeners();
  }

  void setViewMe(bool v) {
    viewMe = v;
    _refreshStats();
  }

  void nextSeat() {
    if (!started || players.isEmpty) return;
    currentIndex = (currentIndex + 1) % players.length;
    notifyListeners();
    _refreshStats();
  }

  void prevSeat() {
    if (!started || players.isEmpty) return;
    currentIndex = (currentIndex - 1 + players.length) % players.length;
    notifyListeners();
    _refreshStats();
  }

  void selectSeat(int i) {
    if (!started || i < 0 || i >= players.length) return;
    currentIndex = i;
    notifyListeners();
    _refreshStats();
  }

  void _nextActive({bool includeCurrent = false}) {
    if (!autoAdvance || roundOver) return;
    final n = players.length;
    for (var step = includeCurrent ? 0 : 1; step <= n; step++) {
      final i = (currentIndex + step) % n;
      if (players[i].isActive) {
        currentIndex = i;
        return;
      }
    }
  }

  void stay() {
    if (!started || roundOver || pending != PendingAction.none) return;
    if (!current.isActive || current.mustHit || current.pendingDraws > 0) return;
    _pushUndo();
    current.status = SeatStatus.stayed;
    current.pendingDraws = 0;
    _log('${current.name} stays (${roundScore(current, mode: mode, brutal: brutal)} pts).');
    _checkRoundEnd();
    _nextActive();
    _refreshStats();
  }

  void forceBust() {
    if (!started || roundOver) return;
    _pushUndo();
    current.status = SeatStatus.busted;
    current.pendingDraws = 0;
    _buzz(HapticFeedback.heavyImpact);
    _log('${current.name} busts.');
    _checkRoundEnd();
    _nextActive();
    _refreshStats();
  }

  void undo() {
    if (_undo.isEmpty) return;
    _restore(_undo.removeLast());
    _trimLog();
    _refreshStats();
  }

  void undoTo(int undoIndex) {
    while (_undo.length > undoIndex) {
      _restore(_undo.removeLast());
    }
    _trimLog();
    _refreshStats();
  }

  void newRound() {
    if (!started) return;
    _pushUndo();
    if (!roundCommitted) _commitScores();
    for (final p in players) {
      for (final c in p.allInPlay) {
        discard[c] = (discard[c] ?? 0) + 1;
      }
      p.line.clear();
      p.modifiers.clear();
      p.secondChance = false;
      p.status = SeatStatus.active;
      p.pendingDraws = 0;
      p.forceStayAfterDraw = false;
      p.resumeStay = false;
      p.extraScore = 0;
      p.skipFlip7Bonus = false;
    }
    round += 1;
    starterIndex = (starterIndex + 1) % players.length;
    currentIndex = starterIndex;
    roundOver = false;
    roundCommitted = false;
    flip7Winner = null;
    pending = PendingAction.none;
    _pendingModifier = null;
    _actionQueue.clear();
    _log('Round $round. ${players[currentIndex].name} starts.');
    _ensureDrawPile();
    _refreshStats();
  }

  void newGame() {
    started = false;
    players = [];
    remaining = {};
    discard = {};
    log.clear();
    _undo.clear();
    stats = null;
    notifyListeners();
  }

  String? tapCard(CardId id) {
    if (!canTapCards) return 'Cannot tap now';
    if (drawable(id) <= 0) return 'None left';

    _pushUndo();
    _ensureDrawPile();
    remaining[id] = remaining[id]! - 1;
    _buzz(HapticFeedback.selectionClick);

    final p = current;
    final result = applyCard(p, id, mode);
    players[currentIndex] = result.player;
    if (result.kind == DrawKind.savedBySc) {
      discard[id] = (discard[id] ?? 0) + 1;
      discard[CardId.secondChance] = (discard[CardId.secondChance] ?? 0) + 1;
    } else {
      for (final c in result.discarded) {
        discard[c] = (discard[c] ?? 0) + 1;
      }
    }

    String? outcome;
    if (id.isAction) {
      if (players[currentIndex].pendingDraws > 0) {
        _actionQueue.add(id);
        _afterNumberOrMod(id, result);
      } else {
        outcome = _beginAction(id, result);
      }
    } else {
      _afterNumberOrMod(id, result);
    }
    _ensureDrawPile();
    return outcome;
  }

  void _afterNumberOrMod(CardId id, DrawResult result) {
    final p = players[currentIndex];
    if (result.kind == DrawKind.savedBySc) {
      _log('${p.name} hits ${id.label} — Second Chance saves. Duplicate discarded.');
    } else if (result.isBust) {
      _buzz(HapticFeedback.heavyImpact);
      _log('${p.name} draws ${id.label} and busts.');
    } else if (result.isFlip7) {
      _buzz(HapticFeedback.mediumImpact);
      _log('${p.name} draws ${id.label} — Flip 7!');
      _onFlip7(currentIndex);
    } else if (result.kind == DrawKind.unlucky7) {
      _log('${p.name} hits Unlucky 7 — line reset.');
    } else {
      _log('${p.name} draws ${id.label}.');
    }

    if (p.pendingDraws > 0 && !result.isBust && !result.isFlip7) {
      p.pendingDraws -= 1;
    }
    if (p.forceStayAfterDraw && p.pendingDraws == 0 && p.isActive && !result.isFlip7) {
      p.forceStayAfterDraw = false;
      p.status = SeatStatus.stayed;
      _log('${p.name} forced to stay.');
    } else if (p.resumeStay && p.pendingDraws == 0 && p.isActive && !result.isFlip7) {
      p.resumeStay = false;
      p.status = SeatStatus.stayed;
      _log('${p.name} remains stayed.');
    }

    // Vengeance: offer modifier give after a normal (non-forced) draw.
    if (result.kind == DrawKind.modifier &&
        mode == GameMode.vengeance &&
        p.pendingDraws == 0 &&
        !result.isBust &&
        !result.isFlip7 &&
        _nonBusted().length > 1) {
      p.modifiers.remove(id);
      _pendingModifier = id;
      pending = PendingAction.modifierGive;
      _refreshStats();
      return;
    }

    _checkRoundEnd();
    if (!roundOver) {
      if (p.pendingDraws == 0 && _actionQueue.isNotEmpty) {
        _resolveNextQueued();
      } else if (p.pendingDraws == 0) {
        _nextActive();
      }
    }
    _refreshStats();
  }

  String? _beginAction(CardId id, DrawResult result) {
    final name = current.name;
    switch (id) {
      case CardId.freeze:
        pending = PendingAction.freeze;
        _log('$name draws Freeze. Pick a target.');
        _autoIfSingle(_freezeTargets(), _resolveFreeze);
        break;
      case CardId.flipThree:
        pending = PendingAction.flipThree;
        _log('$name draws Flip Three. Pick a target.');
        _autoIfSingle(_hitTargets(), (i) => _resolveFlipN(i, 3));
        break;
      case CardId.flipFour:
        pending = PendingAction.flipFour;
        _log('$name draws Flip Four. Pick a target.');
        _autoIfSingle(_nonBusted(), (i) => _resolveFlipN(i, 4));
        break;
      case CardId.justOneMore:
        pending = PendingAction.justOneMore;
        _log('$name draws Just One More. Pick a target.');
        _autoIfSingle(_nonBusted(), _resolveJustOneMore);
        break;
      case CardId.secondChance:
        if (_hadDuplicateSc()) {
          pending = PendingAction.secondChanceGive;
          _log('$name already has Second Chance. Give it away or discard.');
        } else {
          _log('$name keeps Second Chance.');
          pending = PendingAction.none;
          _afterActionResolved();
        }
        break;
      case CardId.steal:
        pending = PendingAction.steal;
        _log('$name draws Steal.');
        if (_stealTargets().isEmpty) {
          _discardAction(CardId.steal);
          _log('No valid Steal target — discarded.');
          pending = PendingAction.none;
          _afterActionResolved();
        }
        break;
      case CardId.swap:
        pending = PendingAction.swap;
        _log('$name draws Swap.');
        if (_tableCards().length < 2) {
          _discardAction(CardId.swap);
          _log('No valid Swap — discarded.');
          pending = PendingAction.none;
          _afterActionResolved();
        }
        break;
      case CardId.discard:
        pending = PendingAction.discardCard;
        _log('$name draws Discard.');
        if (_tableCards().isEmpty) {
          _discardAction(CardId.discard);
          _log('No valid Discard — discarded.');
          pending = PendingAction.none;
          _afterActionResolved();
        }
        break;
      default:
        pending = PendingAction.none;
        _afterActionResolved();
    }
    _refreshStats();
    return pending == PendingAction.none ? null : pending.name;
  }

  bool _hadDuplicateSc() {
    if (_undo.isEmpty) return false;
    return _undo.last.players[currentIndex].secondChance;
  }

  void _discardAction(CardId id) {
    discard[id] = (discard[id] ?? 0) + 1;
    _ensureDrawPile();
  }

  void resolveFreeze(int target) {
    if (pending != PendingAction.freeze) return;
    _resolveFreeze(target);
  }

  void _resolveFreeze(int target) {
    _discardAction(CardId.freeze);
    final t = players[target];
    if (t.isActive) {
      t.status = SeatStatus.stayed;
    }
    _log('${t.name} is Frozen and stays (${roundScore(t, mode: mode, brutal: brutal)}).');
    pending = PendingAction.none;
    _checkRoundEnd();
    _afterActionResolved();
  }

  void resolveFlipN(int target, int n) {
    if (pending != PendingAction.flipThree && pending != PendingAction.flipFour) {
      return;
    }
    _resolveFlipN(target, n);
  }

  void _resolveFlipN(int target, int n) {
    _discardAction(n == 3 ? CardId.flipThree : CardId.flipFour);
    final t = players[target];
    if (t.stayed) {
      t.resumeStay = true;
      t.status = SeatStatus.active;
    }
    t.pendingDraws += n;
    currentIndex = target;
    _log('${t.name} must flip $n.');
    pending = PendingAction.none;
    _refreshStats();
  }

  void resolveJustOneMore(int target) => _resolveJustOneMore(target);

  void _resolveJustOneMore(int target) {
    _discardAction(CardId.justOneMore);
    final t = players[target];
    t.pendingDraws += 1;
    t.forceStayAfterDraw = true;
    if (t.status == SeatStatus.stayed) t.status = SeatStatus.active;
    currentIndex = target;
    _log('${t.name} must take one more, then stay.');
    pending = PendingAction.none;
    _refreshStats();
  }

  void resolveSecondChanceGive(int? target) {
    if (pending != PendingAction.secondChanceGive) return;
    if (target == null) {
      _discardAction(CardId.secondChance);
      _log('Extra Second Chance discarded.');
    } else {
      players[target].secondChance = true;
      _log('${players[target].name} receives Second Chance.');
    }
    pending = PendingAction.none;
    _afterActionResolved();
  }

  String? resolveSteal(int from, CardId card) {
    if (pending != PendingAction.steal) return 'Not stealing';
    _discardAction(CardId.steal);
    final src = players[from];
    if (!_takeFrom(src, card)) return 'Card not there';
    final r = applyCard(current, card, mode);
    players[currentIndex] = r.player;
    for (final c in r.discarded) {
      discard[c] = (discard[c] ?? 0) + 1;
    }
    _log('${current.name} steals ${card.label} from ${src.name}.');
    if (r.isBust) {
      _buzz(HapticFeedback.heavyImpact);
      _log('${current.name} busts from Steal.');
    } else if (r.isFlip7) {
      _onFlip7(currentIndex);
    }
    pending = PendingAction.none;
    _checkRoundEnd();
    _afterActionResolved();
    return null;
  }

  String? resolveSwap(int a, CardId ca, int b, CardId cb) {
    if (pending != PendingAction.swap) return 'Not swapping';
    _discardAction(CardId.swap);
    final pa = players[a];
    final pb = players[b];
    if (!_hasCard(pa, ca) || !_hasCard(pb, cb)) {
      return 'Missing card';
    }
    _takeFrom(pa, ca);
    _takeFrom(pb, cb);
    _giveTo(pa, cb);
    _giveTo(pb, ca);
    _log('Swap ${ca.label} (${pa.name}) ↔ ${cb.label} (${pb.name}).');
    _checkBustAfterMove(a);
    _checkBustAfterMove(b);
    pending = PendingAction.none;
    _checkRoundEnd();
    _afterActionResolved();
    return null;
  }

  String? resolveDiscardCard(int from, CardId card) {
    if (pending != PendingAction.discardCard) return 'Not discarding';
    _discardAction(CardId.discard);
    final src = players[from];
    if (!_takeFrom(src, card)) return 'Card not there';
    discard[card] = (discard[card] ?? 0) + 1;
    _log('${src.name} discards ${card.label}.');
    pending = PendingAction.none;
    _checkRoundEnd();
    _afterActionResolved();
    return null;
  }

  void resolveBrutalFlip7({required bool takeBonus}) {
    if (pending != PendingAction.brutalFlip7 || flip7Winner == null) return;
    if (!takeBonus) {
      players[flip7Winner!].skipFlip7Bonus = true;
    }
    _log(takeBonus
        ? '${players[flip7Winner!].name} takes +15.'
        : '${players[flip7Winner!].name} skips +15.');
    _commitScores();
    pending = PendingAction.none;
    _refreshStats();
  }

  void resolveBrutalMinus15(int target) {
    if (pending != PendingAction.brutalFlip7 || flip7Winner == null) return;
    players[flip7Winner!].skipFlip7Bonus = true;
    players[target].extraScore -= 15;
    _log('${players[flip7Winner!].name} applies −15 to ${players[target].name}.');
    _commitScores();
    pending = PendingAction.none;
    _refreshStats();
  }

  /// Resolves the Vengeance modifier give. Pass [currentIndex] to keep for self.
  void resolveModifierGive(int target) {
    if (pending != PendingAction.modifierGive || _pendingModifier == null) return;
    final mod = _pendingModifier!;
    _pendingModifier = null;
    players[target].modifiers.add(mod);
    _log('${players[currentIndex].name} gives ${mod.label} to ${players[target].name}.');
    pending = PendingAction.none;
    _afterActionResolved();
  }

  void _resolveNextQueued() {
    if (_actionQueue.isEmpty) return;
    final action = _actionQueue.removeAt(0);
    final dummy = DrawResult(kind: DrawKind.action, player: current);
    _beginAction(action, dummy);
  }

  void _checkBustAfterMove(int i) {
    final p = players[i];
    final seen = <int>{};
    var thirteens = 0;
    var lucky = p.hasLucky13;
    for (final c in p.line) {
      if (c.face == 13) {
        thirteens++;
        continue;
      }
      if (!seen.add(c.face)) {
        if (p.secondChance) {
          p.secondChance = false;
          p.line.remove(c);
          discard[c] = (discard[c] ?? 0) + 1;
          discard[CardId.secondChance] = (discard[CardId.secondChance] ?? 0) + 1;
          _log('${p.name}\'s Second Chance saves from duplicate ${c.label} after the swap.');
          return;
        }
        p.status = SeatStatus.busted;
        _log('${p.name} busts after the swap.');
        return;
      }
    }
    if (thirteens >= 3 || (thirteens >= 2 && !lucky)) {
      p.status = SeatStatus.busted;
      _log('${p.name} busts after the swap.');
    }
  }

  bool _hasCard(Player p, CardId card) {
    if (card == CardId.secondChance) return p.secondChance;
    if (p.line.contains(card)) return true;
    if (p.modifiers.contains(card)) return true;
    return false;
  }

  bool _takeFrom(Player p, CardId card) {
    if (card == CardId.secondChance && p.secondChance) {
      p.secondChance = false;
      return true;
    }
    if (p.line.contains(card)) {
      p.line.remove(card);
      return true;
    }
    if (p.modifiers.contains(card)) {
      p.modifiers.remove(card);
      return true;
    }
    return false;
  }

  void _giveTo(Player p, CardId card) {
    if (card.isNumber) {
      p.line.add(card);
    } else if (card.isModifier) {
      p.modifiers.add(card);
    } else if (card == CardId.secondChance) {
      p.secondChance = true;
    }
  }

  List<int> _freezeTargets() {
    if (mode == GameMode.classic) {
      return [for (var i = 0; i < players.length; i++) if (players[i].isActive) i];
    }
    return _nonBusted();
  }

  List<int> _hitTargets() =>
      mode == GameMode.classic ? _freezeTargets() : _nonBusted();

  List<int> _nonBusted() =>
      [for (var i = 0; i < players.length; i++) if (!players[i].busted) i];

  List<int> _stealTargets() => [
        for (var i = 0; i < players.length; i++)
          if (i != currentIndex && !players[i].busted && players[i].allInPlay.isNotEmpty) i
      ];

  List<(int, CardId)> _tableCards() {
    final out = <(int, CardId)>[];
    for (var i = 0; i < players.length; i++) {
      if (players[i].busted && !brutal) continue;
      for (final c in players[i].allInPlay) {
        out.add((i, c));
      }
    }
    return out;
  }

  List<int> freezeTargets() => _freezeTargets();
  List<int> hitTargets() => _hitTargets();
  List<int> nonBusted() => _nonBusted();
  List<int> stealTargets() => _stealTargets();
  List<(int, CardId)> tableCards() => _tableCards();

  void _autoIfSingle(List<int> targets, void Function(int) apply) {
    if (targets.length == 1) {
      apply(targets.first);
    }
  }

  void _onFlip7(int i) {
    flip7Winner = i;
    roundOver = true;
    if (brutal) {
      pending = PendingAction.brutalFlip7;
    } else {
      _commitScores();
    }
  }

  void _checkRoundEnd() {
    if (roundOver) return;
    if (players.every((p) => !p.isActive)) {
      roundOver = true;
      _commitScores();
      _log('Round over — everyone stayed or busted.');
    }
  }

  void _commitScores() {
    if (roundCommitted) return;
    for (final p in players) {
      p.cumulativeScore += roundScore(p, mode: mode, brutal: brutal);
    }
    roundCommitted = true;
  }

  void _afterActionResolved() {
    _checkRoundEnd();
    if (!roundOver) {
      if (_actionQueue.isNotEmpty) {
        _resolveNextQueued();
      } else {
        _nextActive();
      }
    }
    _refreshStats();
  }

  void _ensureDrawPile() {
    if (mapTotal(remaining) > 0) return;
    if (mapTotal(discard) <= 0) return;
    addCounts(remaining, discard);
    discard.clear();
    reshuffled = true;
    _log('Draw pile empty — discard reshuffled (cards in play stay out).');
    _refreshStats();
  }

  void _trimLog() {
    while (log.isNotEmpty && log.last.undoIndex > _undo.length) {
      log.removeLast();
    }
  }

  void _pushUndo() {
    _undo.add(_Snap(
      players: [for (final p in players) p.copy()],
      remaining: copyCounts(remaining),
      discard: copyCounts(discard),
      currentIndex: currentIndex,
      round: round,
      reshuffled: reshuffled,
      roundOver: roundOver,
      flip7Winner: flip7Winner,
      pending: pending,
      pendingDrawsSnapshot: [for (final p in players) p.pendingDraws],
      starterIndex: starterIndex,
      roundCommitted: roundCommitted,
      pendingModifier: _pendingModifier,
      actionQueue: List<CardId>.from(_actionQueue),
    ));
    if (_undo.length > 80) _undo.removeAt(0);
  }

  void _restore(_Snap s) {
    players = [for (final p in s.players) p.copy()];
    remaining = copyCounts(s.remaining);
    discard = copyCounts(s.discard);
    currentIndex = s.currentIndex;
    round = s.round;
    reshuffled = s.reshuffled;
    roundOver = s.roundOver;
    flip7Winner = s.flip7Winner;
    pending = s.pending;
    starterIndex = s.starterIndex;
    roundCommitted = s.roundCommitted;
    _pendingModifier = s.pendingModifier;
    _actionQueue = List<CardId>.from(s.actionQueue);
  }

  void _log(String text) {
    log.add(LogEntry(text, _undo.length));
  }

  void _buzz(Future<void> Function() fn) {
    if (haptic) fn();
  }

  void _refreshStats() {
    if (!started || players.isEmpty) {
      stats = null;
      notifyListeners();
      return;
    }
    final livePile = mapTotal(remaining) > 0 || mapTotal(discard) == 0;
    stats = _statsEngine.compute(
      focus: focus,
      all: players,
      focusIndex: focusIndex,
      mode: mode,
      brutal: brutal,
      remaining: livePile ? remaining : _visiblePile(),
      discard: livePile ? discard : <CardId, int>{},
    );
    notifyListeners();
  }

  int roundPts(Player p) => roundScore(p, mode: mode, brutal: brutal);
}