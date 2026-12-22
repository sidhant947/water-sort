import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/snowfall_overlay.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/game/views/water_sort_game.dart';

class GameView extends ConsumerStatefulWidget {
  const GameView({
    super.key,
    required this.levelNumber,
    this.isRandom = false,
    this.randomDifficulty = 'Easy',
    this.randomColorCount,
    this.randomCapacity,
    this.randomSeed,
  });

  final int levelNumber;
  final bool isRandom;
  final String randomDifficulty;
  final int? randomColorCount;
  final int? randomCapacity;
  final int? randomSeed;

  @override
  ConsumerState<GameView> createState() => _GameViewState();
}

class _GameViewState extends ConsumerState<GameView> {
  WaterSortGame? _game;
  final GlobalKey<TooltipState> _solvabilityTooltipKey = GlobalKey<TooltipState>();
  String? _solvabilityTooltipMessage;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (widget.isRandom) {
        ref
            .read(gameViewModelProvider.notifier)
            .loadRandomLevel(
              widget.randomDifficulty,
              colorCount: widget.randomColorCount,
              capacity: widget.randomCapacity,
              seed: widget.randomSeed,
            );
      } else {
        ref.read(gameViewModelProvider.notifier).loadLevel(widget.levelNumber);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _solvabilityTooltipMessage ??= l10n.levelSolvable;

    ref.watch(
      gameViewModelProvider.select(
        (s) => (
          s.level,
          s.isLoading,
          s.error,
          s.isComplete,
          s.isTimeOut,
          s.moveCount,
          s.pouringFromIndex,
          s.selectedTubeIndex,
          s.isSolving,
          s.isHintHelperEnabled,
          s.isCheckButtonEnabled,
          s.hintFromIndex,
          s.hintToIndex,
          s.customBackgroundImagePath,
          s.isHolidayModeEnabled,
          s.moveHistory.length,
        ),
      ),
    );
    final state = ref.read(gameViewModelProvider);
    if (state.level != null && _game == null) {
      _game = WaterSortGame(
        initialState: state,
        onTubeTap: (index) {
          ref.read(gameViewModelProvider.notifier).selectTube(index);
        },
        onPourComplete: () {
          ref.read(gameViewModelProvider.notifier).completePendingPour();
        },
      );
    }

    ref.listen<GameViewModelState>(gameViewModelProvider, (prev, next) {
      if (_game != null &&
          next.level != null &&
          (!identical(prev?.level, next.level) ||
              prev?.selectedTubeIndex != next.selectedTubeIndex ||
              prev?.pouringFromIndex != next.pouringFromIndex ||
              prev?.pouringToIndex != next.pouringToIndex ||
              prev?.hintFromIndex != next.hintFromIndex ||
              prev?.hintToIndex != next.hintToIndex ||
              prev?.isComplete != next.isComplete ||
              prev?.isBlurSolvedTubesEnabled != next.isBlurSolvedTubesEnabled ||
              prev?.isColorblindModeEnabled != next.isColorblindModeEnabled ||
              prev?.isInstantPouringEnabled != next.isInstantPouringEnabled ||
              prev?.isSoundEffectsEnabled != next.isSoundEffectsEnabled ||
              prev?.tubeSize != next.tubeSize ||
              prev?.customBackgroundImagePath != next.customBackgroundImagePath ||
              prev?.isHolidayModeEnabled != next.isHolidayModeEnabled)) {
        _game!.updateState(next);
      }
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        if (!next.isInstantPouringEnabled) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (!mounted) return;
            final currentState = ref.read(gameViewModelProvider);
            if (!currentState.isComplete) return;
            if (currentState.isSoundEffectsEnabled) {
              try {
                FlameAudio.play('level_complete.mp3');
              } catch (_) {}
            }
            _showCompleteDialog();
          });
        } else {
          _showCompleteDialog();
        }
      }
      if (next.isTimeOut && !(prev?.isTimeOut ?? false)) {
        _showTimeOutDialog();
      }
    });

    final bgPath = effectiveBackgroundPath(
      state.customBackgroundImagePath,
      state.isHolidayModeEnabled,
    );
    final bgImage = resolveBackgroundImage(bgPath);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Container(
        decoration: bgImage != null
            ? BoxDecoration(
                image: DecorationImage(
                  image: bgImage,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.3),
                    BlendMode.darken,
                  ),
                ),
              )
            : null,
        child: Stack(
          children: [
            if (state.isHolidayModeEnabled) const SnowfallOverlay(),
            SafeArea(
              child: Column(
                children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHigh
                      .withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      behavior: HitTestBehavior.opaque,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: kMinInteractiveDimension,
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: Center(
                          widthFactor: 1.0,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 20,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: _HudTimerPill(levelNumber: widget.levelNumber),
                      ),
                    ),
                    GestureDetector(
                      onTap: _showRestartConfirmationDialog,
                      behavior: HitTestBehavior.opaque,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: kMinInteractiveDimension,
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: Center(
                          widthFactor: 1.0,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                            child: Icon(
                              Icons.refresh_rounded,
                              size: 20,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => ref
                                .read(gameViewModelProvider.notifier)
                                .resetLevel(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    )
                  : _buildGame(state),
            ),
            _buildBottomBar(state),
            ],
          ),
        ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(GameViewModelState state) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: state.canUndo
                  ? () => ref
                        .read(gameViewModelProvider.notifier)
                        .undoMove()
                  : null,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: kMinInteractiveDimension,
                  minHeight: kMinInteractiveDimension,
                ),
                child: Center(
                  widthFactor: 1.0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.undo_rounded,
                          size: 18,
                          color: state.canUndo
                              ? scheme.primary
                              : scheme.onSurfaceVariant.withValues(alpha: 0.38),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.undo,
                          style: textTheme.labelLarge?.copyWith(
                            color: state.canUndo
                                ? scheme.primary
                                : scheme.onSurfaceVariant
                                    .withValues(alpha: 0.38),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: state.isHintHelperEnabled ? 0 : 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.moves,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${state.moveCount}',
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (state.isHintHelperEnabled)
              if (state.isCheckButtonEnabled)
                Tooltip(
                  key: _solvabilityTooltipKey,
                  message: _solvabilityTooltipMessage ?? l10n.levelSolvable,
                  triggerMode: TooltipTriggerMode.manual,
                  preferBelow: false,
                  verticalOffset: 16,
                  showDuration: const Duration(seconds: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: GestureDetector(
                    onTap: state.isSolving
                        ? null
                        : () async {
                            final isSolvable = await ref
                                .read(gameViewModelProvider.notifier)
                                .checkSolvability();
                            if (!mounted) return;
                            setState(() {
                              _solvabilityTooltipMessage = isSolvable
                                  ? l10n.levelSolvable
                                  : l10n.levelNotSolvable;
                            });
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                _solvabilityTooltipKey.currentState
                                    ?.ensureTooltipVisible();
                              }
                            });
                          },
                    behavior: HitTestBehavior.opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: kMinInteractiveDimension,
                        minHeight: kMinInteractiveDimension,
                      ),
                      child: Center(
                        widthFactor: 1.0,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 18, 14),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (state.isSolving)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF00E676),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: Color(0xFF00E676),
                                ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.check,
                                style: textTheme.labelLarge?.copyWith(
                                  color: const Color(0xFF00E676),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: state.isSolving
                      ? null
                      : () async {
                          final success = await ref
                                .read(gameViewModelProvider.notifier)
                                .showHint();
                          if (!mounted) return;
                          if (!success) {
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n.noSolutionPossible,
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                  behavior: HitTestBehavior.opaque,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: kMinInteractiveDimension,
                      minHeight: kMinInteractiveDimension,
                    ),
                    child: Center(
                      widthFactor: 1.0,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 18, 14),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (state.isSolving)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFFFB300),
                                ),
                              )
                            else
                              const Icon(
                                Icons.lightbulb_rounded,
                                size: 18,
                                color: Color(0xFFFFB300),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.hint,
                              style: textTheme.labelLarge?.copyWith(
                                color: const Color(0xFFFFB300),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildGame(GameViewModelState state) {
    final level = state.level;
    if (level == null) return const SizedBox.shrink();

    return _game != null
        ? RepaintBoundary(child: GameWidget(game: _game!))
        : const SizedBox.shrink();
  }

  void _showCompleteDialog() {
    final state = ref.read(gameViewModelProvider);
    final l10n = AppLocalizations.of(context)!;

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final filledStars = state.level?.calculateStars(state.moveCount) ?? 1;
                  final isFilled = index < filledStars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.star_rounded,
                      color: isFilled
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      size: index == 1 ? 54 : 44,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.levelComplete,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                state.isRandomMode
                    ? l10n.levelCompleteRandomDesc(state.randomDifficulty ?? '', state.moveCount)
                    : l10n.levelCompleteDesc(widget.levelNumber, state.moveCount),
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TangibleButton(
                    text: state.isRandomMode ? l10n.playAgain : l10n.nextLevel,
                    height: 50,
                    onPressed: () async {
                      final notifier = ref.read(gameViewModelProvider.notifier);
                      await notifier.completeLevel();
                      if (!mounted) return;
                      if (context.mounted) {
                        Navigator.pop(context);
                        if (state.isRandomMode) {
                          notifier.loadRandomLevel(
                            state.randomDifficulty ?? 'Easy',
                            colorCount: state.randomColorCount,
                            capacity: state.randomCapacity,
                          );
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  GameView(levelNumber: widget.levelNumber + 1),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.home,
                    isSecondary: true,
                    height: 50,
                    onPressed: () async {
                      final notifier = ref.read(gameViewModelProvider.notifier);
                      await notifier.completeLevel();
                      if (!mounted) return;
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.buyMeACoffeeWithEmoji,
                    isSecondary: true,
                    height: 50,
                    onPressed: () async {
                      final Uri url = Uri.parse('https://ko-fi.com/sidhant947');
                      try {
                        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                          await launchUrl(url, mode: LaunchMode.platformDefault);
                        }
                      } catch (_) {
                        try {
                          await launchUrl(url, mode: LaunchMode.platformDefault);
                        } catch (_) {}
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTimeOutDialog() {
    final l10n = AppLocalizations.of(context)!;

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.timer_off_rounded,
                  color: scheme.onErrorContainer,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.timesUp,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.timesUpDesc,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TangibleButton(
                    text: l10n.tryAgain,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                      ref.read(gameViewModelProvider.notifier).resetLevel();
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.home,
                    isSecondary: true,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRestartConfirmationDialog() {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  color: scheme.onErrorContainer,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.restartLevel,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.restartLevelDesc,
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TangibleButton(
                    text: l10n.restart,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                      ref.read(gameViewModelProvider.notifier).resetLevel();
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.cancel,
                    isSecondary: true,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudTimerPill extends ConsumerStatefulWidget {
  const _HudTimerPill({required this.levelNumber});

  final int levelNumber;

  @override
  ConsumerState<_HudTimerPill> createState() => _HudTimerPillState();
}

class _HudTimerPillState extends ConsumerState<_HudTimerPill> {
  Timer? _hudSwitchTimer;
  bool _showTimerInHud = false;

  @override
  void initState() {
    super.initState();
    _hudSwitchTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {
          _showTimerInHud = !_showTimerInHud;
        });
      }
    });
  }

  @override
  void dispose() {
    _hudSwitchTimer?.cancel();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (timeLeft, isRandomMode) = ref.watch(
      gameViewModelProvider.select((s) => (s.timeLeft, s.isRandomMode)),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: (timeLeft != null && (isRandomMode || _showTimerInHud))
          ? Row(
              key: const ValueKey('timer'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: (timeLeft <= 15 ? scheme.error : scheme.primary)
                        .withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timer_rounded,
                    size: 14,
                    color: timeLeft <= 15 ? scheme.error : scheme.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatTime(timeLeft),
                  style: textTheme.titleMedium?.copyWith(
                    color: timeLeft <= 15 ? scheme.error : scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            )
          : Text(
              key: const ValueKey('level'),
              isRandomMode ? l10n.random : l10n.levelTitle(widget.levelNumber),
              style: textTheme.titleMedium?.copyWith(
                color: !isRandomMode && widget.levelNumber % 10 == 0
                    ? scheme.error
                    : !isRandomMode && widget.levelNumber % 5 == 0
                        ? Colors.amber
                        : scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
