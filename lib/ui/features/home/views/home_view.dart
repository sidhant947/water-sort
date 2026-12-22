import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/expressive_chrome.dart';
import 'package:watersort/ui/core/widgets/snowfall_overlay.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/home/views/customization_view.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';
import 'package:watersort/ui/features/how_to_play/views/how_to_play_view.dart';
import 'package:watersort/ui/features/level_select/views/level_select_view.dart';
import 'package:watersort/ui/features/multiplayer/views/multiplayer_view.dart';
import 'package:watersort/ui/providers.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  static const _avatarEmojis = [
    '🧪',
    '🧬',
    '💧',
    '🎨',
    '🔮',
    '🌟',
    '🔥',
    '🏆',
    '👾',
    '🚀',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(homeViewModelProvider.notifier).loadProgress(),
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

  Future<void> _launchKofi() async {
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
  }

  void _showHolidayGreetingDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD166).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.ac_unit_rounded,
                color: Color(0xFFFFD166),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.holidayDialogTitle,
                style: textTheme.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.holidayDialogMessage,
          style: textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.holidayDialogLaterBtn),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFD166),
              foregroundColor: const Color(0xFF141418),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              if (!ref.read(homeViewModelProvider).isHolidayModeEnabled) {
                ref.read(homeViewModelProvider.notifier).toggleHolidayMode();
              }
            },
            icon: const Icon(Icons.ac_unit_rounded, size: 18),
            label: Text(l10n.holidayDialogTryBtn),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeViewModelProvider, (prev, next) {
      if (next.shouldShowHolidayGreeting &&
          !(prev?.shouldShowHolidayGreeting ?? false)) {
        ref.read(homeViewModelProvider.notifier).markHolidayGreetingShown();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showHolidayGreetingDialog(context);
        });
      }
    });

    final state = ref.watch(homeViewModelProvider);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final bgPath = effectiveBackgroundPath(
      state.customBackgroundImagePath,
      state.isHolidayModeEnabled,
    );
    final bgImage = resolveBackgroundImage(bgPath);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Container(
        decoration: bgImage != null
            ? BoxDecoration(
                image: DecorationImage(
                  image: bgImage,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.45),
                    BlendMode.darken,
                  ),
                ),
              )
            : null,
        child: Stack(
          children: [
            if (state.isHolidayModeEnabled) const SnowfallOverlay(),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (state.activeProfile != null)
                          Flexible(
                            child: Material(
                              color: scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () =>
                                    _showProfileSwitcherDialog(context),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        state.activeProfile!.avatarEmoji,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          state.activeProfile!.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelLarge?.copyWith(
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExpressiveIconButton(
                              icon: Icons.favorite_rounded,
                              foregroundColor: Colors.redAccent,
                              backgroundColor:
                                  Colors.redAccent.withValues(alpha: 0.14),
                              onTap: _launchKofi,
                            ),
                            ExpressiveIconButton(
                              icon: Icons.help_outline_rounded,
                              tooltip: l10n.howToPlay,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HowToPlayView(),
                                ),
                              ),
                            ),
                            ExpressiveIconButton(
                              icon: Icons.settings_rounded,
                              tooltip: l10n.settings,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsView(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(flex: 3),
                    if (state.isHolidayModeEnabled) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD166).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.ac_unit_rounded,
                              size: 14,
                              color: Color(0xFFFFD166),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.holidayGreeting,
                              style: textTheme.labelMedium?.copyWith(
                                color: const Color(0xFFFFD166),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(
                      l10n.appTitle,
                      textAlign: TextAlign.center,
                      style: textTheme.displayLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.homeSubtitle,
                      textAlign: TextAlign.center,
                      style: textTheme.titleSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(flex: 2),
                    if (state.progress != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.homeLevelPill(state.progress!.currentLevel),
                          style: textTheme.titleSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(flex: 3),
                    ] else ...[
                      const Spacer(flex: 5),
                    ],
                    TangibleButton(
                      text:
                          state.progress == null ||
                              state.progress!.currentLevel <= 1
                          ? l10n.startGame
                          : l10n.continueGame,
                      icon: Icons.play_arrow_rounded,
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GameView(
                                    levelNumber:
                                        state.progress?.currentLevel ?? 1,
                                  ),
                                ),
                              );
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .loadProgress();
                            },
                    ),
                    const SizedBox(height: 10),
                    TangibleButton(
                      text: l10n.selectLevel,
                      icon: Icons.apps_rounded,
                      isSecondary: true,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LevelSelectView(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TangibleButton(
                      text: l10n.randomPuzzle,
                      icon: Icons.shuffle_rounded,
                      isSecondary: true,
                      onPressed: () => _showDifficultyDialog(context),
                    ),
                    const SizedBox(height: 10),
                    TangibleButton(
                      text: l10n.multiplayer,
                      icon: Icons.group_rounded,
                      isSecondary: true,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MultiplayerView(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TangibleButton(
                      text: l10n.customization,
                      icon: Icons.palette_rounded,
                      isSecondary: true,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomizationView(),
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDifficultyDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      builder: (context) {
        String selectedDifficulty = 'Easy';
        int selectedCapacity = 4;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...[
                        {'value': 'Easy', 'defaultCap': 4},
                        {'value': 'Medium', 'defaultCap': 4},
                        {'value': 'Hard', 'defaultCap': 5},
                        {'value': 'Super Hard', 'defaultCap': 5},
                        {'value': 'Super Duper Hard', 'defaultCap': 6},
                      ].map((diff) {
                        final diffValue = diff['value'] as String;
                        final isSelected = selectedDifficulty == diffValue;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TangibleButton(
                            text: _difficultyLabel(context, diffValue),
                            isSecondary: !isSelected,
                            onPressed: () {
                              setState(() {
                                selectedDifficulty = diffValue;
                                selectedCapacity = diff['defaultCap'] as int;
                              });
                            },
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.tubeCapacity,
                            style: textTheme.titleMedium,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$selectedCapacity',
                              style: textTheme.titleSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: selectedCapacity.toDouble(),
                        min: 4,
                        max: 6,
                        divisions: 2,
                        onChanged: (val) {
                          setState(() {
                            selectedCapacity = val.round();
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      TangibleButton(
                        text: l10n.playPuzzle,
                        icon: Icons.play_arrow_rounded,
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GameView(
                                levelNumber: 0,
                                isRandom: true,
                                randomDifficulty: selectedDifficulty,
                                randomCapacity: selectedCapacity,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancelUpper),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showProfileSwitcherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(homeViewModelProvider);
            final l10n = AppLocalizations.of(context)!;
            final scheme = Theme.of(context).colorScheme;
            final textTheme = Theme.of(context).textTheme;

            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.selectProfileTitle,
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: SingleChildScrollView(
                        child: Column(
                          children: state.profiles.map((profile) {
                            final isActive =
                                state.activeProfile?.id == profile.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Material(
                                color: isActive
                                    ? scheme.primaryContainer
                                        .withValues(alpha: 0.45)
                                    : scheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  onTap: () {
                                    ref
                                        .read(homeViewModelProvider.notifier)
                                        .switchProfile(profile.id);
                                    Navigator.pop(context);
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: scheme.surfaceContainerHigh,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            profile.avatarEmoji,
                                            style: const TextStyle(
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            profile.name,
                                            style: textTheme.titleMedium,
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.edit_rounded,
                                            color: scheme.onSurfaceVariant,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _showProfileFormDialog(
                                              context,
                                              existing: profile,
                                            );
                                          },
                                        ),
                                        if (isActive)
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: scheme.primary,
                                            size: 20,
                                          )
                                        else if (state.profiles.length > 1)
                                          IconButton(
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              color: scheme.error,
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    homeViewModelProvider
                                                        .notifier,
                                                  )
                                                  .deleteProfile(profile.id);
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TangibleButton(
                      text: l10n.createNewProfile,
                      icon: Icons.person_add_rounded,
                      onPressed: () {
                        Navigator.pop(context);
                        _showProfileFormDialog(context);
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.cancelUpper),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showProfileFormDialog(BuildContext context, {UserProfile? existing}) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isEdit = existing != null;
    final nameController = TextEditingController(text: existing?.name ?? '');
    String selectedEmoji = existing?.avatarEmoji ?? '🧪';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEdit ? l10n.editProfileTitle : l10n.createProfileTitle,
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      style: textTheme.bodyLarge,
                      decoration: InputDecoration(
                        hintText: l10n.enterProfileName,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.selectAvatarEmoji,
                        style: textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _avatarEmojis.map((emoji) {
                        final isSelected = selectedEmoji == emoji;
                        return GestureDetector(
                          onTap: () => setState(() => selectedEmoji = emoji),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? scheme.primaryContainer
                                  : scheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(
                                isSelected ? 14 : 999,
                              ),
                              border: isSelected
                                  ? Border.all(color: scheme.primary, width: 2)
                                  : null,
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    TangibleButton(
                      text: isEdit ? l10n.saveChanges : l10n.createUpper,
                      onPressed: nameController.text.trim().isEmpty
                          ? null
                          : () {
                              final trimmed = nameController.text.trim();
                              if (isEdit) {
                                ref
                                    .read(homeViewModelProvider.notifier)
                                    .updateProfile(
                                      existing.copyWith(
                                        name: trimmed,
                                        avatarEmoji: selectedEmoji,
                                      ),
                                    );
                              } else {
                                ref
                                    .read(homeViewModelProvider.notifier)
                                    .createProfile(trimmed, selectedEmoji);
                              }
                              Navigator.pop(context);
                            },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (isEdit) _showProfileSwitcherDialog(context);
                      },
                      child: Text(l10n.cancelUpper),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
