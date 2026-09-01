import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/card_id.dart';
import '../state/game_controller.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.game});

  final GameController game;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  GameMode _mode = GameMode.classic;
  bool _brutal = false;
  int _count = 4;
  late List<TextEditingController> _names;
  int _me = 0;
  int _starter = 0;
  bool _dark = false;
  bool _haptic = true;
  bool _auto = true;

  @override
  void initState() {
    super.initState();
    _names = List.generate(18, (i) => TextEditingController(text: 'P${i + 1}'));
    _names[0].text = 'You';
    for (final c in _names) {
      c.addListener(_onNameChanged);
    }
  }

  void _onNameChanged() => setState(() {});

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    super.dispose();
  }

  int get _maxPlayers => _mode == GameMode.classic ? 18 : 12;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final maxP = _maxPlayers;
    if (_count > maxP) _count = maxP;
    if (_me >= _count) _me = 0;
    if (_starter >= _count) _starter = 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          TextButton(
            onPressed: widget.game.toggleLocale,
            child: Text(
              l.languageToggleLabel,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.game, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<GameMode>(
            segments: [
              ButtonSegment(value: GameMode.classic, label: Text(l.classic)),
              ButtonSegment(value: GameMode.vengeance, label: Text(l.vengeance)),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          if (_mode == GameMode.vengeance)
            SwitchListTile(
              title: Text(l.brutalMode),
              subtitle: Text(l.brutalModeSubtitle),
              value: _brutal,
              onChanged: (v) => setState(() => _brutal = v),
            ),
          const SizedBox(height: 12),
          Text(l.playersCount(_count),
              style: Theme.of(context).textTheme.titleMedium),
          Slider(
            min: 3,
            max: maxP.toDouble(),
            divisions: maxP - 3,
            value: _count.toDouble(),
            label: '$_count',
            onChanged: (v) => setState(() => _count = v.round()),
          ),
          for (var i = 0; i < _count; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _names[i],
                decoration: InputDecoration(
                  labelText: l.seatN(i + 1),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                inputFormatters: [LengthLimitingTextInputFormatter(12)],
              ),
            ),
          DropdownButtonFormField<int>(
            key: ValueKey('me-$_count-$_me'),
            initialValue: _me,
            decoration: InputDecoration(labelText: l.iAm),
            items: [
              for (var i = 0; i < _count; i++)
                DropdownMenuItem(value: i, child: Text(_names[i].text)),
            ],
            onChanged: (v) => setState(() => _me = v ?? 0),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            key: ValueKey('start-$_count-$_starter'),
            initialValue: _starter,
            decoration: InputDecoration(labelText: l.startsRound),
            items: [
              for (var i = 0; i < _count; i++)
                DropdownMenuItem(value: i, child: Text(_names[i].text)),
            ],
            onChanged: (v) => setState(() => _starter = v ?? 0),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(l.darkTable),
            value: _dark,
            onChanged: (v) => setState(() => _dark = v),
          ),
          SwitchListTile(
            title: Text(l.hapticTaps),
            value: _haptic,
            onChanged: (v) => setState(() => _haptic = v),
          ),
          SwitchListTile(
            title: Text(l.autoAdvance),
            subtitle: Text(l.autoAdvanceSubtitle),
            value: _auto,
            onChanged: (v) => setState(() => _auto = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              widget.game.configureAndStart(
                mode: _mode,
                brutal: _brutal,
                names: [for (var i = 0; i < _count; i++) _names[i].text],
                meIndex: _me,
                starterIndex: _starter,
                dark: _dark,
                haptic: _haptic,
                autoAdvance: _auto,
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l.startRound),
            ),
          ),
        ],
      ),
    );
  }
}
