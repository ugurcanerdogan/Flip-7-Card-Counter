import 'package:flutter/material.dart';

import '../engine/stats.dart';
import '../engine/tooltips.dart';
import '../l10n/app_localizations.dart';

class InfoButton extends StatelessWidget {
  const InfoButton({super.key, required this.id, required this.stats});

  final StatId id;
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: l.whatIsThis,
      icon: const Icon(Icons.info_outline, size: 18),
      onPressed: () => showStatTooltip(context, id, stats),
    );
  }
}

Future<void> showStatTooltip(
    BuildContext context, StatId id, PlayerStats stats) {
  final l = AppLocalizations.of(context);
  // Fall back to EN copy so the sheet always opens even if a TR entry is missing.
  final copy = l.tooltips[id] ?? kTooltips[id]!;
  final now = l.rightNow(id, stats);
  return showModalBottomSheet<void>(
    context: context,
    // useRootNavigator allows this to be called from inside another modal sheet.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          24 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(copy.title,
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              _block(ctx, l.whatLabel, copy.what),
              _block(ctx, l.whyLabel, copy.why),
              _block(ctx, l.howLabel, copy.how),
              _block(ctx, l.rightNowLabel, now),
              _block(ctx, l.exampleLabel, copy.example),
              if (copy.related.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(l.relatedLabel,
                    style: Theme.of(ctx).textTheme.titleSmall),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in copy.related)
                      ActionChip(
                        label: Text((l.tooltips[r] ?? kTooltips[r]!).title),
                        onPressed: () {
                          Navigator.pop(ctx);
                          showStatTooltip(context, r, stats);
                        },
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    },
  );
}

Widget _block(BuildContext ctx, String title, String body) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(ctx).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(body),
      ],
    ),
  );
}

class StatRow extends StatelessWidget {
  const StatRow({
    super.key,
    required this.id,
    required this.stats,
    required this.value,
    this.subtitle,
  });

  final StatId id;
  final PlayerStats stats;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = (l.tooltips[id] ?? kTooltips[id]!).title;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          InfoButton(id: id, stats: stats),
        ],
      ),
    );
  }
}
