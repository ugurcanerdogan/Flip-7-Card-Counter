import 'package:flutter/material.dart';

import '../engine/decks.dart';
import '../engine/tooltips.dart';
import '../l10n/app_localizations.dart';
import '../models/card_id.dart';
import '../state/game_controller.dart';
import '../widgets/info_button.dart';
import '../widgets/survive_chart.dart';

Future<void> openStatsSheet(BuildContext context, GameController game) {
  final stats = game.stats;
  if (stats == null) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, scroll) {
          return ListenableBuilder(
            listenable: game,
            builder: (context, _) {
              final s = game.stats;
              if (s == null) return const SizedBox.shrink();
              final l = AppLocalizations.of(context);
              return ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      l.statsFor(game.focus.name, game.viewMe),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  _header(context, l.advice),
                  StatRow(
                    id: StatId.recommendation,
                    stats: s,
                    value: l.adviceLabel(s.advice),
                  ),
                  StatRow(
                      id: StatId.evHit, stats: s, value: s.evHit.toStringAsFixed(2)),
                  StatRow(
                      id: StatId.stayScore, stats: s, value: '${s.stayScore}'),
                  StatRow(
                    id: StatId.evEdge,
                    stats: s,
                    value:
                        '${s.evEdge >= 0 ? '+' : ''}${s.evEdge.toStringAsFixed(2)}',
                  ),
                  _header(context, l.nextCard),
                  StatRow(id: StatId.safePct, stats: s, value: s.pct(s.safePct)),
                  StatRow(id: StatId.bustPct, stats: s, value: s.pct(s.bustPct)),
                  StatRow(
                    id: StatId.killers,
                    stats: s,
                    value: '${s.killerTotal}',
                    subtitle: s.killers.isEmpty
                        ? l.noneLabel
                        : s.killers
                            .map((k) => '${k.card.label}×${k.count}')
                            .join(', '),
                  ),
                  StatRow(
                      id: StatId.safeCards, stats: s, value: '${s.safeCards}'),
                  StatRow(
                      id: StatId.pNewNumber, stats: s, value: s.pct(s.pNewNumber)),
                  StatRow(
                      id: StatId.pDuplicate,
                      stats: s,
                      value: s.pct(s.pDuplicate)),
                  StatRow(
                      id: StatId.pModifier, stats: s, value: s.pct(s.pModifier)),
                  StatRow(id: StatId.pAction, stats: s, value: s.pct(s.pAction)),
                  StatRow(
                    id: StatId.expectedSafeFace,
                    stats: s,
                    value: s.expectedSafeFace.toStringAsFixed(2),
                  ),
                  StatRow(
                    id: StatId.deckAverage,
                    stats: s,
                    value: s.deckAverage.toStringAsFixed(2),
                  ),
                  StatRow(
                    id: StatId.remainingDeck,
                    stats: s,
                    value: '${s.remainingTotal} / ${fullDeckSize(game.mode)}',
                  ),
                  _header(context, l.surviveCurveHeader),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(l.survivePLabel)),
                        InfoButton(id: StatId.surviveCurve, stats: s),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: SurviveChart(values: s.survive),
                  ),
                  StatRow(
                    id: StatId.flipNSurvive,
                    stats: s,
                    value: s.pct(s.flipNSurvive),
                  ),
                  _header(context, l.flip7Path),
                  StatRow(id: StatId.unique, stats: s, value: '${s.unique}/7'),
                  StatRow(
                    id: StatId.missing,
                    stats: s,
                    value:
                        '${s.missing.length} ${l.isTr ? 'yüz' : 'faces'}',
                    subtitle: s.missing.isEmpty
                        ? l.allFacesInLine
                        : s.missing
                            .map((m) => '${m.face} (${m.remaining})')
                            .join(' · '),
                  ),
                  StatRow(
                      id: StatId.pFlip7Next,
                      stats: s,
                      value: s.pct(s.pFlip7Next)),
                  StatRow(
                    id: StatId.pFlip7KeepHitting,
                    stats: s,
                    value: s.pct(s.pFlip7KeepHitting),
                  ),
                  StatRow(
                      id: StatId.flip7ScoreNow,
                      stats: s,
                      value: '${s.flip7ScoreNow}'),
                  _header(context, l.actionThreatHeader),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(l.actionSplitLabel)),
                        InfoButton(id: StatId.actionThreat, stats: s),
                      ],
                    ),
                  ),
                  for (final e in s.actionP.entries)
                    ListTile(
                      dense: true,
                      title: Text(e.key.longName),
                      trailing: Text(s.pct(e.value)),
                    ),
                  if (s.actionP.isEmpty)
                    ListTile(
                        dense: true, title: Text(l.noActionsInMode)),
                  _header(context, l.scoreTable),
                  StatRow(
                      id: StatId.pointsNeeded,
                      stats: s,
                      value: '${s.pointsNeeded}'),
                  StatRow(
                    id: StatId.leadVsLeader,
                    stats: s,
                    value: s.leadVsLeader == 0
                        ? l.tied
                        : s.leadVsLeader > 0
                            ? '+${s.leadVsLeader}'
                            : '${s.leadVsLeader}',
                  ),
                  StatRow(
                    id: StatId.closestOpponent,
                    stats: s,
                    value:
                        '${s.closestOpponentName} ${s.closestOpponentUnique}/7',
                  ),
                  _header(context, l.heldCardDanger),
                  StatRow(
                    id: StatId.mostDangerous,
                    stats: s,
                    value: s.mostDangerousFace == null
                        ? '—'
                        : '${s.mostDangerousFace} (${s.mostDangerousRemain} ${l.isTr ? 'kaldı' : 'left'})',
                  ),
                  StatRow(
                    id: StatId.highCardDensity,
                    stats: s,
                    value: s.pct(s.highCardDensity),
                  ),
                  _header(context, l.remainingTable),
                  _remainTable(context, game, l),
                ],
              );
            },
          );
        },
      );
    },
  );
}

Widget _header(BuildContext context, String t) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
    child: Text(t, style: Theme.of(context).textTheme.titleMedium),
  );
}

Widget _remainTable(
    BuildContext context, GameController game, AppLocalizations l) {
  final ids = cardsForMode(game.mode);
  return DataTable(
    headingRowHeight: 32,
    dataRowMinHeight: 28,
    dataRowMaxHeight: 32,
    columns: [
      DataColumn(label: Text(l.cardCol)),
      DataColumn(label: Text(l.leftCol), numeric: true),
      DataColumn(label: Text(l.startCol), numeric: true),
    ],
    rows: [
      for (final id in ids)
        DataRow(
          cells: [
            DataCell(Text(id.longName)),
            DataCell(Text('${game.remaining[id] ?? 0}')),
            DataCell(Text('${startCount(id, game.mode)}')),
          ],
        ),
    ],
  );
}
