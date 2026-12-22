import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/widgets/expressive_chrome.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';

class MultiplayerView extends StatefulWidget {
  const MultiplayerView({super.key});

  @override
  State<MultiplayerView> createState() => _MultiplayerViewState();
}

class _MultiplayerViewState extends State<MultiplayerView> {
  static const _difficulties = [
    {'value': 'Easy', 'cap': 4},
    {'value': 'Medium', 'cap': 4},
    {'value': 'Hard', 'cap': 5},
    {'value': 'Super Hard', 'cap': 5},
    {'value': 'Super Duper Hard', 'cap': 6},
  ];

  String _selectedDifficulty = 'Easy';
  late int _seed;
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _regenerateSeed();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _regenerateSeed() {
    setState(() {
      _seed = 100000 + Random().nextInt(900000);
    });
  }

  String _encodeRoom(String diff, int seed) {
    final idx = _difficulties.indexWhere((d) => d['value'] == diff);
    final safeIdx = idx == -1 ? 0 : idx;
    return '$safeIdx-$seed';
  }

  (String, int)? _decodeRoom(String raw) {
    final clean = raw.trim();
    final parts = clean.split('-');
    if (parts.length == 2) {
      final idx = int.tryParse(parts[0]);
      final s = int.tryParse(parts[1]);
      if (idx != null && s != null && idx >= 0 && idx < _difficulties.length) {
        return (_difficulties[idx]['value'] as String, s);
      }
    }
    final numericOnly = int.tryParse(clean);
    if (numericOnly != null) {
      return (_selectedDifficulty, numericOnly);
    }
    return null;
  }

  int _getCap(String diff) {
    final item = _difficulties.firstWhere(
      (d) => d['value'] == diff,
      orElse: () => _difficulties.first,
    );
    return item['cap'] as int;
  }

  void _launchGame(String diff, int seed) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameView(
          levelNumber: 0,
          isRandom: true,
          randomDifficulty: diff,
          randomCapacity: _getCap(diff),
          randomSeed: seed,
        ),
      ),
    );
  }

  String _difficultyLabel(BuildContext context, String value) {
    final l10n = AppLocalizations.of(context)!;
    switch (value) {
      case 'Easy':
        return l10n.diffEasy;
      case 'Medium':
        return l10n.diffMedium;
      case 'Hard':
        return l10n.diffHard;
      case 'Super Hard':
        return l10n.diffExpert;
      case 'Super Duper Hard':
        return l10n.diffExtreme;
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final code = _encodeRoom(_selectedDifficulty, _seed);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpressiveTopBar(
              title: l10n.multiplayerTitle,
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.createRoom,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _difficulties.map((diff) {
                              final diffValue = diff['value'] as String;
                              final isSelected = _selectedDifficulty == diffValue;
                              return ChoiceChip(
                                showCheckmark: false,
                                label: Text(
                                  _difficultyLabel(context, diffValue),
                                  style: textTheme.labelMedium?.copyWith(
                                    color: isSelected
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                selected: isSelected,
                                selectedColor: scheme.primaryContainer,
                                backgroundColor: scheme.surfaceContainerHigh,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    isSelected ? 14 : 999,
                                  ),
                                ),
                                onSelected: (_) {
                                  setState(() {
                                    _selectedDifficulty = diffValue;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.roomCode,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      SelectableText(
                                        code,
                                        style:
                                            textTheme.headlineSmall?.copyWith(
                                          color: scheme.onSurface,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ExpressiveIconButton(
                                  icon: Icons.refresh_rounded,
                                  onTap: _regenerateSeed,
                                ),
                                ExpressiveIconButton(
                                  icon: Icons.copy_rounded,
                                  isActive: true,
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: code),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.roomCodeCopied),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TangibleButton(
                            text: l10n.playThisPuzzle,
                            icon: Icons.play_arrow_rounded,
                            onPressed: () =>
                                _launchGame(_selectedDifficulty, _seed),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.joinRoom,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _codeController,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              letterSpacing: 1.2,
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.enterCodeHint(code),
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant
                                    .withValues(alpha: 0.6),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  Icons.paste_rounded,
                                  color: scheme.onSurfaceVariant,
                                ),
                                onPressed: () async {
                                  final data = await Clipboard.getData(
                                    Clipboard.kTextPlain,
                                  );
                                  if (data?.text != null) {
                                    _codeController.text = data!.text!.trim();
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TangibleButton(
                            text: l10n.joinPuzzle,
                            isSecondary: true,
                            onPressed: () {
                              final decoded =
                                  _decodeRoom(_codeController.text);
                              if (decoded == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.invalidRoomCode),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                                return;
                              }
                              _launchGame(decoded.$1, decoded.$2);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
