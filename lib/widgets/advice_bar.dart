import 'package:flutter/material.dart';

import '../engine/stats.dart';
import '../engine/tooltips.dart';
import '../l10n/app_localizations.dart';
import 'info_button.dart';

class AdviceBar extends StatelessWidget {
  const AdviceBar({
    super.key,
    required this.stats,
    required this.focusName,
    required this.viewMe,
  });

  final PlayerStats stats;
  final String focusName;
  final bool viewMe;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = switch (stats.advice) {
      Advice.go => Colors.green.shade700,
      Advice.consider => Colors.orange.shade800,
      Advice.stop => Colors.red.shade700,
      Advice.none => Theme.of(context).colorScheme.outline,
    };
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                l.adviceLabel(stats.advice),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            InfoButton(id: StatId.recommendation, stats: stats),
            Expanded(
              child: Text(
                '$focusName  ·  '
                '${l.isTr ? 'Güvenli' : 'Safe'} ${stats.pct(stats.safePct)}  ·  '
                '${stats.unique}/7',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            InfoButton(id: StatId.safePct, stats: stats),
            // EV hit vs stay
            Padding(
              padding: const EdgeInsets.only(right: 2),
              child: Text(
                '${l.isTr ? 'BD' : 'EV'} '
                '${stats.evHit.toStringAsFixed(1)} / '
                '${l.isTr ? 'Dur' : 'Stay'} ${stats.stayScore}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            InfoButton(id: StatId.evHit, stats: stats),
          ],
        ),
      ),
    );
  }
}
