import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/widgets/expressive_chrome.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/providers.dart';

class LevelSelectView extends ConsumerStatefulWidget {
  const LevelSelectView({super.key});

  @override
  ConsumerState<LevelSelectView> createState() => _LevelSelectViewState();
}

class _LevelSelectViewState extends ConsumerState<LevelSelectView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(homeViewModelProvider.notifier).loadProgress(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeViewModelProvider);
    final scheme = Theme.of(context).colorScheme;
    final highestCompleted = state.progress?.highestLevelCompleted ?? 0;
    final currentLevel = state.progress?.currentLevel ?? 1;
    final int totalLevelsToShow = currentLevel + 10;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpressiveTopBar(
              title: AppLocalizations.of(context)!.levelsTitle,
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.0,
                ),
                itemCount: totalLevelsToShow,
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isCompleted = levelNumber <= highestCompleted;
                  final isCurrent = levelNumber == currentLevel;
                  final isLocked = levelNumber > currentLevel;

                  return _buildLevelCard(
                    context,
                    levelNumber: levelNumber,
                    isCompleted: isCompleted,
                    isCurrent: isCurrent,
                    isLocked: isLocked,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(
    BuildContext context, {
    required int levelNumber,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLocked,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isClickable = !isLocked;

    final Color cardBg;
    final BorderRadius radius;
    final Widget content;

    if (isCompleted) {
      cardBg = scheme.surfaceContainer;
      radius = BorderRadius.circular(18);
      final state = ref.read(homeViewModelProvider);
      final stars = (state.levelStars[levelNumber] ??
              state.levelStars[levelNumber.toString()] ??
              0)
          as int;
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$levelNumber',
            style: textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (starIndex) {
              final isStarred = starIndex < (stars > 0 ? stars : 3);
              return Icon(
                Icons.star_rounded,
                size: 12,
                color: isStarred
                    ? scheme.primary
                    : scheme.onSurfaceVariant.withValues(alpha: 0.3),
              );
            }),
          ),
        ],
      );
    } else if (isCurrent) {
      cardBg = scheme.primaryContainer;
      radius = BorderRadius.circular(24);
      content = Text(
        '$levelNumber',
        style: textTheme.headlineSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w900,
        ),
      );
    } else {
      cardBg = scheme.surfaceContainerLowest;
      radius = BorderRadius.circular(18);
      content = Icon(
        Icons.lock_outline_rounded,
        size: 18,
        color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
      );
    }

    return Material(
      color: cardBg,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: isClickable
            ? () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GameView(levelNumber: levelNumber),
                  ),
                );
                ref.read(homeViewModelProvider.notifier).loadProgress();
              }
            : null,
        child: Container(
          decoration: isCurrent
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: scheme.primary, width: 2),
                )
              : null,
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );
  }
}
