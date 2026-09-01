import 'dart:math';

import '../models/card_id.dart';
import '../models/player.dart';
import 'apply.dart';
import 'decks.dart';
import 'scorer.dart';

enum Advice { go, consider, stop, none }

enum HeatKind { killer, safeNumber, modifier, action, gone }

class KillerLine {
  KillerLine(this.card, this.count);
  final CardId card;
  final int count;
}

class MissingNumber {
  MissingNumber(this.face, this.remaining);
  final int face;
  final int remaining;
}

class PlayerStats {
  PlayerStats({
    required this.remainingTotal,
    required this.stayScore,
    required this.evHit,
    required this.evEdge,
    required this.advice,
    required this.safePct,
    required this.bustPct,
    required this.killers,
    required this.killerTotal,
    required this.safeCards,
    required this.pNewNumber,
    required this.pDuplicate,
    required this.pModifier,
    required this.pAction,
    required this.expectedSafeFace,
    required this.deckAverage,
    required this.survive,
    required this.flipNSurvive,
    required this.flipN,
    required this.unique,
    required this.missing,
    required this.pFlip7Next,
    required this.pFlip7KeepHitting,
    required this.flip7ScoreNow,
    required this.actionP,
    required this.pointsNeeded,
    required this.leadVsLeader,
    required this.closestOpponentUnique,
    required this.closestOpponentName,
    required this.mostDangerousFace,
    required this.mostDangerousRemain,
    required this.highCardDensity,
    required this.mustHit,
    required this.roundScore,
    required this.cumulative,
    required this.hasSecondChance,
  });

  final int remainingTotal;
  final int stayScore;
  final double evHit;
  final double evEdge;
  final Advice advice;
  final double safePct;
  final double bustPct;
  final List<KillerLine> killers;
  final int killerTotal;
  final int safeCards;
  final double pNewNumber;
  final double pDuplicate;
  final double pModifier;
  final double pAction;
  final double expectedSafeFace;
  final double deckAverage;
  final List<double> survive; // index 0 = survive 1 hit
  final double flipNSurvive;
  final int flipN;
  final int unique;
  final List<MissingNumber> missing;
  final double pFlip7Next;
  final double pFlip7KeepHitting;
  final int flip7ScoreNow;
  final Map<CardId, double> actionP;
  final int pointsNeeded;
  final int leadVsLeader;
  final int closestOpponentUnique;
  final String closestOpponentName;
  final int? mostDangerousFace;
  final int mostDangerousRemain;
  final double highCardDensity;
  final bool mustHit;
  final int roundScore;
  final int cumulative;
  final bool hasSecondChance;

  String get adviceLabel {
    switch (advice) {
      case Advice.go:
        return 'GO';
      case Advice.consider:
        return 'CONSIDER';
      case Advice.stop:
        return 'STOP';
      case Advice.none:
        return '—';
    }
  }

  String pct(double p) => remainingTotal == 0 ? '—' : '${(p * 100).toStringAsFixed(1)}%';
}

HeatKind heatFor(Player p, CardId id, Map<CardId, int> remaining, GameMode mode) {
  if ((remaining[id] ?? 0) <= 0) return HeatKind.gone;
  if (id.isModifier) return HeatKind.modifier;
  if (id.isAction) return HeatKind.action;
  if (wouldBustNumber(p, id, mode) && !p.secondChance) return HeatKind.killer;
  return HeatKind.safeNumber;
}

class StatsEngine {
  StatsEngine({Random? rng, this.sims = 2500}) : rng = rng ?? Random(7);

  final Random rng;
  final int sims;

  PlayerStats compute({
    required Player focus,
    required List<Player> all,
    required int focusIndex,
    required GameMode mode,
    required bool brutal,
    required Map<CardId, int> remaining,
    required Map<CardId, int> discard,
  }) {
    final total = mapTotal(remaining);
    final stay = roundScore(focus, mode: mode, brutal: brutal);
    final cum = focus.cumulativeScore + stay;
    final leader = all
        .map((p) => p.cumulativeScore + roundScore(p, mode: mode, brutal: brutal))
        .fold<int>(0, max);
    final lead = cum - leader;
    final needed = max(0, 200 - cum);

    Player? closest;
    for (var i = 0; i < all.length; i++) {
      if (i == focusIndex) continue;
      final p = all[i];
      if (p.busted) continue;
      if (closest == null || p.numberCount > closest.numberCount) {
        closest = p;
      }
    }

    if (total <= 0 || focus.busted || focus.stayed) {
      final emptySurvive = List<double>.filled(6, 0);
      return PlayerStats(
        remainingTotal: total,
        stayScore: stay,
        evHit: stay.toDouble(),
        evEdge: 0,
        advice: Advice.none,
        safePct: 0,
        bustPct: 0,
        killers: const [],
        killerTotal: 0,
        safeCards: 0,
        pNewNumber: 0,
        pDuplicate: 0,
        pModifier: 0,
        pAction: 0,
        expectedSafeFace: 0,
        deckAverage: 0,
        survive: emptySurvive,
        flipNSurvive: 0,
        flipN: mode == GameMode.classic ? 3 : 4,
        unique: focus.numberCount,
        missing: _missing(focus, remaining, mode),
        pFlip7Next: 0,
        pFlip7KeepHitting: 0,
        flip7ScoreNow: stay + (focus.isFlip7 ? 0 : 15),
        actionP: const {},
        pointsNeeded: needed,
        leadVsLeader: lead,
        closestOpponentUnique: closest?.numberCount ?? 0,
        closestOpponentName: closest?.name ?? '—',
        mostDangerousFace: _danger(focus, remaining, mode).$1,
        mostDangerousRemain: _danger(focus, remaining, mode).$2,
        highCardDensity: 0,
        mustHit: focus.mustHit,
        roundScore: stay,
        cumulative: cum,
        hasSecondChance: focus.secondChance,
      );
    }

    final killers = <KillerLine>[];
    var killerTotal = 0;
    var newNum = 0;
    var dup = 0;
    var mod = 0;
    var act = 0;
    var safeFaceSum = 0;
    var safeFaceN = 0;
    remaining.forEach((id, n) {
      if (n <= 0) return;
      if (id.isModifier) {
        mod += n;
      } else if (id.isAction) {
        act += n;
      } else if (wouldBustNumber(focus, id, mode)) {
        dup += n;
        if (!focus.secondChance) {
          killerTotal += n;
          killers.add(KillerLine(id, n));
        }
      } else if (id != CardId.unlucky7) {
        newNum += n;
        safeFaceSum += id.face * n;
        safeFaceN += n;
      }
    });
    killers.sort((a, b) => b.count.compareTo(a.count));

    final bustN = killerTotal;
    final safeN = total - bustN;
    final safePct = safeN / total;
    final bustPct = bustN / total;
    final pNew = newNum / total;
    final pDup = dup / total;
    final pMod = mod / total;
    final pAct = act / total;
    final expSafe = safeFaceN == 0 ? 0.0 : safeFaceSum / safeFaceN;
    final deckAvg = remainingSum(remaining) / total;

    final survive = List<double>.generate(
      6,
      (i) => _surviveK(focus, remaining, discard, mode, brutal, i + 1),
    );
    final flipN = mode == GameMode.classic ? 3 : 4;
    final flipNSurvive = survive[flipN - 1];

    final ev = _evHit(focus, remaining, discard, mode, brutal, stay);
    final edge = ev - stay;
    final advice = _advice(
      mustHit: focus.mustHit,
      edge: edge,
      safe: safePct,
      pFlip7Next: focus.numberCount == 6 ? pNew : 0,
    );

    var pFlip7Next = 0.0;
    if (focus.numberCount == 6) {
      pFlip7Next = pNew;
    }

    final pKeep = _pFlip7Keep(focus, remaining, discard, mode, brutal);

    var high = 0;
    remaining.forEach((id, n) {
      if (n <= 0 || !id.isNumber) return;
      if (id.face >= 10) high += n;
    });

    final actionP = <CardId, double>{};
    for (final a in actionsForMode(mode)) {
      actionP[a] = (remaining[a] ?? 0) / total;
    }

    final danger = _danger(focus, remaining, mode);

    return PlayerStats(
      remainingTotal: total,
      stayScore: stay,
      evHit: ev,
      evEdge: edge,
      advice: advice,
      safePct: safePct,
      bustPct: bustPct,
      killers: killers,
      killerTotal: killerTotal,
      safeCards: safeN,
      pNewNumber: pNew,
      pDuplicate: pDup,
      pModifier: pMod,
      pAction: pAct,
      expectedSafeFace: expSafe,
      deckAverage: deckAvg,
      survive: survive,
      flipNSurvive: flipNSurvive,
      flipN: flipN,
      unique: focus.numberCount,
      missing: _missing(focus, remaining, mode),
      pFlip7Next: pFlip7Next,
      pFlip7KeepHitting: pKeep,
      flip7ScoreNow: roundScore(focus, mode: mode, brutal: brutal, includeFlip7Bonus: false) + 15,
      actionP: actionP,
      pointsNeeded: needed,
      leadVsLeader: lead,
      closestOpponentUnique: closest?.numberCount ?? 0,
      closestOpponentName: closest?.name ?? '—',
      mostDangerousFace: danger.$1,
      mostDangerousRemain: danger.$2,
      highCardDensity: high / total,
      mustHit: focus.mustHit,
      roundScore: stay,
      cumulative: cum,
      hasSecondChance: focus.secondChance,
    );
  }

  Advice _advice({
    required bool mustHit,
    required double edge,
    required double safe,
    required double pFlip7Next,
  }) {
    if (mustHit) return Advice.go;
    if (pFlip7Next >= 0.20 && edge >= 0) return Advice.go;
    if (edge > 2) return Advice.go;
    if (edge > 0 && safe >= 0.45) return Advice.go;
    if (edge >= -1.5 && safe >= 0.30) return Advice.consider;
    if (edge > 0) return Advice.consider;
    return Advice.stop;
  }

  List<MissingNumber> _missing(
    Player p,
    Map<CardId, int> remaining,
    GameMode mode,
  ) {
    final maxFace = mode == GameMode.vengeance ? 13 : 12;
    final held = heldFaces(p);
    final out = <MissingNumber>[];
    for (var f = 0; f <= maxFace; f++) {
      if (held.contains(f)) continue;
      var n = 0;
      remaining.forEach((id, c) {
        if (id.isNumber && id.face == f) n += c;
      });
      out.add(MissingNumber(f, n));
    }
    return out;
  }

  (int?, int) _danger(Player p, Map<CardId, int> remaining, GameMode mode) {
    int? face;
    var best = 0;
    for (final f in heldFaces(p)) {
      var n = 0;
      remaining.forEach((id, c) {
        if (c <= 0 || !id.isNumber || id.face != f) return;
        if (wouldBustNumber(p, id, mode)) n += c;
      });
      if (n > best) {
        best = n;
        face = f;
      }
    }
    return (face, best);
  }

  CardId? _pick(Map<CardId, int> deck) {
    final total = mapTotal(deck);
    if (total <= 0) return null;
    var r = rng.nextInt(total);
    for (final e in deck.entries) {
      if (e.value <= 0) continue;
      if (r < e.value) return e.key;
      r -= e.value;
    }
    return null;
  }

  void _reshuffleIfNeeded(Map<CardId, int> deck, Map<CardId, int> disc) {
    if (mapTotal(deck) > 0) return;
    addCounts(deck, disc);
    disc.clear();
  }

  double _surviveK(
    Player start,
    Map<CardId, int> remaining,
    Map<CardId, int> discard,
    GameMode mode,
    bool brutal,
    int k,
  ) {
    if (k <= 0) return 1;
    var ok = 0;
    for (var i = 0; i < sims; i++) {
      if (_simDraws(start, remaining, discard, mode, k, stopOnFlip7: true).survived) {
        ok++;
      }
    }
    return ok / sims;
  }

  double _pFlip7Keep(
    Player start,
    Map<CardId, int> remaining,
    Map<CardId, int> discard,
    GameMode mode,
    bool brutal,
  ) {
    if (start.isFlip7) return 1;
    var ok = 0;
    for (var i = 0; i < sims; i++) {
      final deck = copyCounts(remaining);
      final disc = copyCounts(discard);
      var p = start.copy();
      var alive = true;
      for (var d = 0; d < 24 && !p.isFlip7; d++) {
        _reshuffleIfNeeded(deck, disc);
        final card = _pick(deck);
        if (card == null) {
          alive = false;
          break;
        }
        deck[card] = deck[card]! - 1;
        final r = applyCard(p, card, mode);
        p = r.player;
        for (final c in r.discarded) {
          if (c != CardId.secondChance || r.kind == DrawKind.savedBySc) {
            disc[c] = (disc[c] ?? 0) + 1;
          }
        }
        if (r.isBust) {
          alive = false;
          break;
        }
      }
      if (alive && p.isFlip7) ok++;
    }
    return ok / sims;
  }

  _Sim _simDraws(
    Player start,
    Map<CardId, int> remaining,
    Map<CardId, int> discard,
    GameMode mode,
    int k, {
    required bool stopOnFlip7,
  }) {
    final deck = copyCounts(remaining);
    final disc = copyCounts(discard);
    var p = start.copy();
    for (var d = 0; d < k; d++) {
      _reshuffleIfNeeded(deck, disc);
      final card = _pick(deck);
      if (card == null) {
        return _Sim(false, p);
      }
      deck[card] = deck[card]! - 1;
      final r = applyCard(p, card, mode);
      p = r.player;
      if (r.isBust) return _Sim(false, p);
      if (stopOnFlip7 && r.isFlip7) return _Sim(true, p);
    }
    return _Sim(true, p);
  }

  double _evHit(
    Player focus,
    Map<CardId, int> remaining,
    Map<CardId, int> discard,
    GameMode mode,
    bool brutal,
    int stay,
  ) {
    final total = mapTotal(remaining);
    var acc = 0.0;
    remaining.forEach((id, n) {
      if (n <= 0) return;
      final pCard = n / total;
      final afterDeck = copyCounts(remaining);
      afterDeck[id] = afterDeck[id]! - 1;
      final r = applyCard(focus, id, mode);
      double score;
      if (r.isBust) {
        score = 0;
      } else if (id == CardId.flipThree) {
        score = _expectedForced(r.player, afterDeck, discard, mode, brutal, 3);
      } else if (id == CardId.flipFour) {
        score = _expectedForced(r.player, afterDeck, discard, mode, brutal, 4);
      } else if (id == CardId.justOneMore) {
        score = _expectedForced(r.player, afterDeck, discard, mode, brutal, 1);
      } else if (id == CardId.freeze) {
        score = stay.toDouble();
      } else if (id.isAction) {
        score = roundScore(r.player, mode: mode, brutal: brutal).toDouble();
      } else {
        score = roundScore(r.player, mode: mode, brutal: brutal).toDouble();
      }
      acc += pCard * score;
    });
    return acc;
  }

  double _expectedForced(
    Player start,
    Map<CardId, int> remaining,
    Map<CardId, int> discard,
    GameMode mode,
    bool brutal,
    int n,
  ) {
    final inner = max(400, sims ~/ 5);
    var sum = 0.0;
    for (var i = 0; i < inner; i++) {
      final sim = _simDraws(start, remaining, discard, mode, n, stopOnFlip7: true);
      if (!sim.survived) {
        continue;
      }
      sum += roundScore(sim.player, mode: mode, brutal: brutal);
    }
    return sum / inner;
  }
}

class _Sim {
  _Sim(this.survived, this.player);
  final bool survived;
  final Player player;
}
