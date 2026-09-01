import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/card_id.dart';
import '../state/game_controller.dart';
import '../widgets/advice_bar.dart';
import '../widgets/heat_pad.dart';
import '../widgets/player_bar.dart';
import 'action_dialogs.dart';
import 'log_sheet.dart';
import 'scoreboard_screen.dart';
import 'stats_sheet.dart';

class TableScreen extends StatefulWidget {
  const TableScreen({super.key, required this.game});

  final GameController game;

  @override
  State<TableScreen> createState() => _TableScreenState();
}

class _TableScreenState extends State<TableScreen> {
  PendingAction _handling = PendingAction.none;

  GameController get game => widget.game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
        final l = AppLocalizations.of(context);
        final stats = game.stats;
        final p = game.current;
        final hand = [
          ...p.line.map((c) => c.label),
          ...p.modifiers.map((c) => c.label),
          if (p.secondChance) 'SC',
        ].join('  ');

        return Scaffold(
          appBar: AppBar(
            title: Text(
              game.mode == GameMode.classic ? l.classic : l.vengeance,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: l.themeTooltip,
                onPressed: game.toggleDark,
                icon: Icon(game.dark ? Icons.light_mode : Icons.dark_mode),
              ),
              IconButton(
                tooltip: l.autoAdvanceOn(game.autoAdvance),
                onPressed: game.toggleAutoAdvance,
                icon: Icon(game.autoAdvance
                    ? Icons.fast_forward
                    : Icons.fast_forward_outlined),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'lang') game.toggleLocale();
                  if (v == 'newHand') game.newRound();
                  if (v == 'newGame') game.newGame();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'lang',
                    child: Text(l.isTr ? '🌐 EN' : '🌐 TR'),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(value: 'newHand', child: Text(l.newHand)),
                  PopupMenuItem(value: 'newGame', child: Text(l.newGame)),
                ],
              ),
            ],
          ),
          // ── Bottom bar lifted above system nav bar automatically ──────────
          bottomNavigationBar: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (stats != null)
                  AdviceBar(
                    stats: stats,
                    focusName: game.focus.name,
                    viewMe: game.viewMe,
                  ),
                Row(
                  children: [
                    _nav(context, Icons.insights, l.statsNav,
                        () => openStatsSheet(context, game)),
                    _nav(
                      context,
                      Icons.scoreboard,
                      l.scoreNav,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ScoreboardScreen(game: game)),
                      ),
                    ),
                    _nav(context, Icons.history, l.logNav,
                        () => openLogSheet(context, game)),
                  ],
                ),
                Text(
                  'made by Uqi',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.35),
                      ),
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l.me),
                      selected: game.viewMe,
                      onSelected: (_) => game.setViewMe(true),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 4),
                    FilterChip(
                      label: Text(l.active),
                      selected: !game.viewMe,
                      onSelected: (_) => game.setViewMe(false),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    Text(
                      '${game.deckLeft}/${game.deckStart}'
                      '${game.reshuffled ? ' ↺' : ''}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(width: 8),
                    Text('R${game.round}',
                        style: Theme.of(context).textTheme.labelLarge),
                    if (game.roundOver)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Chip(
                          label: Text(l.roundOver),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ),
              PlayerBar(game: game),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: game.prevSeat,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            '${p.name}'
                            '${game.currentIndex == game.meIndex ? l.youSuffix : ''}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            hand.isEmpty ? l.emptyLine : hand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (p.pendingDraws > 0)
                            Text(
                              l.forcedFlipsLeft(p.pendingDraws),
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: game.nextSeat,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: game.canStay ? game.stay : null,
                        child: Text(l.stayBtn),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: game.canForceBust ? game.forceBust : null,
                        child: Text(l.bustBtn),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: game.canUndo ? game.undo : null,
                        child: Text(l.undoBtn),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: HeatPad(
                  game: game,
                  onTap: (id) {
                    final err = game.tapCard(id);
                    if (err != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(err),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _nav(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }

  void _openPending() {
    if (!mounted) return;
    if (game.pending == PendingAction.none) {
      _handling = PendingAction.none;
      return;
    }
    if (_handling == game.pending) return;
    _handling = game.pending;
    maybeShowPendingDialog(context, game);
  }
}
