import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/expressive_chrome.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/providers.dart';

class CustomizationView extends ConsumerWidget {
  const CustomizationView({super.key});

  static String _themeName(BuildContext context, ThemePack theme) {
    final l10n = AppLocalizations.of(context)!;
    switch (theme) {
      case ThemePack.neon:
        return l10n.themeNeon;
      case ThemePack.monochrome:
        return l10n.themeMonochrome;
      case ThemePack.cyberpunk:
        return l10n.themeCyberpunk;
      case ThemePack.ocean:
        return l10n.themeOcean;
      case ThemePack.sunset:
        return l10n.themeSunset;
      case ThemePack.lavender:
        return l10n.themeLavender;
      case ThemePack.forest:
        return l10n.themeForest;
      case ThemePack.light:
        return l10n.themeLight;
      case ThemePack.pastelBlue:
        return l10n.themePastelBlue;
    }
  }

  static const Map<ThemePack, _ThemeSpec> _themeSpecs = {
    ThemePack.neon: _ThemeSpec(
      name: 'NEON',
      bg: Color(0xFF050505),
      accent: Color(0xFF39FF14),
    ),
    ThemePack.monochrome: _ThemeSpec(
      name: 'MONOCHROME',
      bg: Color(0xFF1A1A1A),
      accent: Color(0xFFE0E0E0),
    ),
    ThemePack.cyberpunk: _ThemeSpec(
      name: 'CYBERPUNK',
      bg: Color(0xFF0F0B1E),
      accent: Color(0xFFFF007F),
    ),
    ThemePack.ocean: _ThemeSpec(
      name: 'OCEAN',
      bg: Color(0xFF0A192F),
      accent: Color(0xFF00D2FF),
    ),
    ThemePack.sunset: _ThemeSpec(
      name: 'SUNSET',
      bg: Color(0xFF1E0E25),
      accent: Color(0xFFF9844A),
    ),
    ThemePack.lavender: _ThemeSpec(
      name: 'LAVENDER',
      bg: Color(0xFF15101F),
      accent: Color(0xFFE0B0FF),
    ),
    ThemePack.forest: _ThemeSpec(
      name: 'FOREST',
      bg: Color(0xFF0D140F),
      accent: Color(0xFF50C878),
    ),
    ThemePack.light: _ThemeSpec(
      name: 'LIGHT',
      bg: Color(0xFFF6F7FB),
      accent: Color(0xFF1A73E8),
    ),
    ThemePack.pastelBlue: _ThemeSpec(
      name: 'PASTEL BLUE',
      bg: Color(0xFFEAF4FF),
      accent: Color(0xFF4A90D9),
    ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final activeSpec =
        _themeSpecs[state.activeTheme] ?? _themeSpecs[ThemePack.neon]!;
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpressiveTopBar(
              title: l10n.customizationTitle,
              onBack: () {
                if (state.isHapticFeedbackEnabled) {
                  HapticFeedback.lightImpact();
                }
                Navigator.pop(context);
              },
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  _buildSectionHeader(context, title: l10n.visualsTitle),
                  _buildCardGroup(
                    context,
                    children: [
                        _buildSettingRow(
                          icon: Icons.visibility_rounded,
                          title: l10n.colorblindModeTitle,
                          description: l10n.colorblindModeDesc,
                          value: state.isColorblindModeEnabled,
                          isHapticEnabled: state.isHapticFeedbackEnabled,
                          onTap: () => ref
                              .read(homeViewModelProvider.notifier)
                              .toggleColorblindMode(),
                        ),
                        _buildDivider(),
                        _buildSettingRow(
                          icon: Icons.blur_on_rounded,
                          title: l10n.frostSolvedTubesTitle,
                          description: l10n.frostSolvedTubesDesc,
                          value: state.isBlurSolvedTubesEnabled,
                          isHapticEnabled: state.isHapticFeedbackEnabled,
                          onTap: () => ref
                              .read(homeViewModelProvider.notifier)
                              .toggleBlurSolvedTubes(),
                        ),
                        _buildDivider(),
                        _buildTubeSizeSelector(context, ref, state.tubeSize),
                        _buildDivider(),
                        _buildCustomBackgroundTile(
                          context,
                          ref,
                          state.customBackgroundImagePath,
                        ),
                      ],
                    ),
                    _buildSectionHeader(
                      context,
                      title: l10n.themePalettesTitle,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: activeSpec.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _themeName(context, state.activeTheme),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildCardGroup(
                      context,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Row(
                            children: ThemePack.values.map((theme) {
                              final spec = _themeSpecs[theme]!;
                              final isSelected = state.activeTheme == theme;

                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: GestureDetector(
                                  onTap: () {
                                    if (state.isHapticFeedbackEnabled) {
                                      HapticFeedback.selectionClick();
                                    }
                                    ref
                                        .read(homeViewModelProvider.notifier)
                                        .setThemePack(theme);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: spec.bg,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? spec.accent
                                            : scheme.outlineVariant,
                                        width: isSelected ? 2.5 : 1.0,
                                      ),
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: spec.accent,
                                          shape: BoxShape.circle,
                                        ),
                                        child: isSelected
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 12,
                                                color: spec.bg,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    _buildSectionHeader(
                      context,
                      title: l10n.customizeLiquidColorsTitle,
                    ),
                    _buildLiquidColorsGrid(
                      context,
                      ref,
                      state.customWaterColors,
                      state.isColorblindModeEnabled,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TangibleButton(
                            text: l10n.jsonUpper,
                            icon: Icons.code_rounded,
                            height: 48,
                            onPressed: () {
                              if (state.isHapticFeedbackEnabled) {
                                HapticFeedback.lightImpact();
                              }
                              _showJsonThemeDialog(
                                context,
                                ref,
                                state.customWaterColors,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TangibleButton(
                            text: l10n.resetAllUpper,
                            icon: Icons.refresh_rounded,
                            isSecondary: true,
                            height: 48,
                            onPressed: () {
                              if (state.isHapticFeedbackEnabled) {
                                HapticFeedback.lightImpact();
                              }
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .resetWaterColors();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.liquidColorsResetSuccess),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildTubeSizeSelector(
    BuildContext context,
    WidgetRef ref,
    String currentSize,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final options = [
      {'key': 'slim', 'label': l10n.tubeThicknessSlim},
      {'key': 'medium', 'label': l10n.tubeThicknessMedium},
      {'key': 'wide', 'label': l10n.tubeThicknessWide},
      {'key': 'adaptive', 'label': l10n.tubeThicknessAdaptive},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.view_column_rounded,
                  color: AppColors.accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tubeThicknessTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.headingWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.tubeThicknessDesc,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtext,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: options.map((opt) {
                final isSelected = currentSize == opt['key'];
                final scheme = Theme.of(context).colorScheme;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (ref
                          .read(homeViewModelProvider)
                          .isHapticFeedbackEnabled) {
                        HapticFeedback.selectionClick();
                      }
                      ref
                          .read(homeViewModelProvider.notifier)
                          .setTubeSize(opt['key']!);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        opt['label']!,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    Widget? trailing,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }

  Widget _buildCardGroup(
    BuildContext context, {
    required List<Widget> children,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.white.withValues(alpha: 0.06),
      indent: 64,
      endIndent: 16,
    );
  }

  Widget _buildSettingRow({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required VoidCallback onTap,
    bool isEnabled = true,
    bool isHapticEnabled = true,
  }) {
    final bool isActive = value && isEnabled;

    return InkWell(
      onTap: isEnabled
          ? () {
              if (isHapticEnabled) {
                HapticFeedback.selectionClick();
              }
              onTap();
            }
          : null,
      splashColor: AppColors.accent.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isEnabled ? 1.0 : 0.38,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.accent.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isActive ? AppColors.accent : AppColors.subtext,
                  size: 18,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isEnabled
                            ? AppColors.headingWhite
                            : AppColors.subtext,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtext,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(
                value: isActive,
                thumbIcon: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Icon(Icons.check_rounded, size: 16);
                  }
                  return null;
                }),
                onChanged: isEnabled
                    ? (_) {
                        if (isHapticEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        onTap();
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomBackgroundTile(
    BuildContext context,
    WidgetRef ref,
    String? customBgPath,
  ) {
    final bgImage = resolveBackgroundImage(customBgPath);
    final bool hasBg = bgImage != null;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: hasBg
                      ? AppColors.accent.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.image_rounded,
                  color: hasBg ? AppColors.accent : AppColors.subtext,
                  size: 18,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.customBackgroundTitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.headingWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.customBackgroundDesc,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtext,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.holidayBackgroundsTitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.subtext,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: holidayBackgroundAssets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final assetPath = holidayBackgroundAssets[index];
                final isSelected = customBgPath == assetPath;
                return GestureDetector(
                  onTap: () {
                    if (ref
                        .read(homeViewModelProvider)
                        .isHapticFeedbackEnabled) {
                      HapticFeedback.lightImpact();
                    }
                    ref
                        .read(homeViewModelProvider.notifier)
                        .setPresetBackgroundImage(assetPath);
                  },
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.accent
                            : Colors.white.withValues(alpha: 0.08),
                        width: isSelected ? 2.0 : 1.0,
                      ),
                      image: DecorationImage(
                        image: AssetImage(assetPath.substring(6)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (hasBg) ...[
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                image: DecorationImage(
                  image: bgImage,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  onPressed: () async {
                    final picker = ImagePicker();
                    final pickedFile = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (pickedFile != null) {
                      await ref
                          .read(homeViewModelProvider.notifier)
                          .setCustomBackgroundImage(pickedFile.path);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.customBackgroundSetSuccess,
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(
                    Icons.photo_library_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    hasBg ? l10n.changeImage : l10n.setBackgroundImage,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              if (hasBg) ...[
                const SizedBox(width: 10),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.redAccent.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    await ref
                        .read(homeViewModelProvider.notifier)
                        .removeCustomBackgroundImage();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.customBackgroundRemovedSuccess),
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiquidColorsGrid(
    BuildContext context,
    WidgetRef ref,
    List<Color> colors,
    bool isColorblindModeEnabled,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: colors.length,
      itemBuilder: (context, index) {
        final color = colors[index];
        final iconColor = AppColors.getIconColorForSlot(index);
        return GestureDetector(
          onTap: () {
            if (ref.read(homeViewModelProvider).isHapticFeedbackEnabled) {
              HapticFeedback.selectionClick();
            }
            _showColorPickerDialog(context, ref, index, color, iconColor);
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.darkSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
                width: 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: isColorblindModeEnabled
                      ? Icon(
                          AppColors.getIconForSlot(index),
                          size: 15,
                          color: iconColor,
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.subtext,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showColorPickerDialog(
    BuildContext context,
    WidgetRef ref,
    int slotIndex,
    Color initialColor,
    Color initialIconColor,
  ) {
    final l10n = AppLocalizations.of(context)!;
    Color currentColor = initialColor;
    Color currentIconColor = initialIconColor;
    final textController = TextEditingController(
      text: (initialColor.toARGB32() & 0xFFFFFF)
          .toRadixString(16)
          .padLeft(6, '0')
          .toUpperCase(),
    );

    const presetColors = [
      Color(0xFFE53935),
      Color(0xFFE91E63),
      Color(0xFF9C27B0),
      Color(0xFF2196F3),
      Color(0xFF00BCD4),
      Color(0xFF4CAF50),
      Color(0xFFFFC107),
      Color(0xFFFF5722),
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final scheme = Theme.of(ctx).colorScheme;
            final textTheme = Theme.of(ctx).textTheme;
            final isHaptic =
                ref.read(homeViewModelProvider).isHapticFeedbackEnabled;

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: currentColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            AppColors.getIconForSlot(slotIndex),
                            size: 20,
                            color: currentIconColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            l10n.customizeColorTitle,
                            style: textTheme.headlineSmall,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.defaultUpper,
                          icon: Icon(
                            Icons.restart_alt_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                          onPressed: () {
                            if (isHaptic) HapticFeedback.lightImpact();
                            final defaultColor =
                                AppColors.defaultWaterColors[slotIndex];
                            setState(() {
                              currentColor = defaultColor;
                              currentIconColor =
                                  AppColors.defaultWaterIconColors[slotIndex];
                              textController.text =
                                  (defaultColor.toARGB32() & 0xFFFFFF)
                                      .toRadixString(16)
                                      .padLeft(6, '0')
                                      .toUpperCase();
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.hexNumber,
                            style: textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: textController,
                              style: textTheme.titleMedium?.copyWith(
                                letterSpacing: 1.4,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: 'RRGGBB',
                                hintStyle: textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(6),
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9a-fA-F]'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val.length == 6) {
                                  final parsed = int.tryParse(
                                    'FF$val',
                                    radix: 16,
                                  );
                                  if (parsed != null) {
                                    setState(() {
                                      currentColor = Color(parsed);
                                    });
                                  }
                                }
                              },
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: currentColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (isHaptic) HapticFeedback.selectionClick();
                                setState(() {
                                  currentIconColor = Colors.white;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: currentIconColor == Colors.white
                                      ? scheme.primaryContainer
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.whiteUpper,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: currentIconColor == Colors.white
                                            ? scheme.onPrimaryContainer
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (isHaptic) HapticFeedback.selectionClick();
                                setState(() {
                                  currentIconColor = Colors.black;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: currentIconColor == Colors.black
                                      ? scheme.primaryContainer
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: scheme.outline,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.blackUpper,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: currentIconColor == Colors.black
                                            ? scheme.onPrimaryContainer
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: presetColors.map((color) {
                        final isSelected =
                            (color.toARGB32() & 0xFFFFFF) ==
                            (currentColor.toARGB32() & 0xFFFFFF);
                        return GestureDetector(
                          onTap: () {
                            if (isHaptic) HapticFeedback.selectionClick();
                            setState(() {
                              currentColor = color;
                              textController.text =
                                  (color.toARGB32() & 0xFFFFFF)
                                      .toRadixString(16)
                                      .padLeft(6, '0')
                                      .toUpperCase();
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(
                                isSelected ? 11 : 999,
                              ),
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 2.5)
                                  : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: color.computeLuminance() > 0.5
                                        ? Colors.black87
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: Text(l10n.cancelUpper),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              if (isHaptic) HapticFeedback.mediumImpact();
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .setWaterColor(
                                    slotIndex,
                                    currentColor,
                                    currentIconColor,
                                  );
                              Navigator.pop(dialogContext);
                            },
                            child: Text(l10n.applyUpper),
                          ),
                        ),
                      ],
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

  void _showJsonThemeDialog(
    BuildContext context,
    WidgetRef ref,
    List<Color> currentColors,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final hexList = currentColors
        .map(
          (c) =>
              '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
        )
        .toList();
    final initialJson = const JsonEncoder.withIndent('  ').convert(hexList);
    final textController = TextEditingController(text: initialJson);
    String? errorMessage;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final scheme = Theme.of(ctx).colorScheme;
            final textTheme = Theme.of(ctx).textTheme;

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.code_rounded,
                            size: 20,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.themeJsonTitle,
                            style: textTheme.headlineSmall,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: textController.text),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    l10n.themeJsonCopiedSuccess,
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.paste_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          onPressed: () async {
                            final data = await Clipboard.getData(
                              Clipboard.kTextPlain,
                            );
                            if (data != null && data.text != null) {
                              setState(() {
                                textController.text = data.text!;
                                errorMessage = null;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.themeJsonDesc,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 180,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        border: errorMessage != null
                            ? Border.all(color: scheme.error)
                            : null,
                      ),
                      child: TextField(
                        controller: textController,
                        maxLines: null,
                        expands: true,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: scheme.onSurface,
                        ),
                        decoration: const InputDecoration(
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorMessage!,
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: Text(l10n.cancelUpper),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                          onPressed: () {
                            try {
                              final decoded = jsonDecode(textController.text);
                              if (decoded is! List) {
                                setState(() {
                                  errorMessage =
                                      l10n.jsonMustBe16Hex;
                                });
                                return;
                              }
                              if (decoded.length !=
                                  AppColors.defaultWaterColors.length) {
                                setState(() {
                                  errorMessage =
                                      l10n.mustContainExactColors(AppColors.defaultWaterColors.length, decoded.length);
                                });
                                return;
                              }
                              final List<Color> parsedColors = [];
                              for (var item in decoded) {
                                if (item is! String) {
                                  setState(() {
                                    errorMessage =
                                        l10n.jsonItemMustBeHex;
                                  });
                                  return;
                                }
                                var clean = item.trim().replaceFirst('#', '');
                                if (clean.length == 3) {
                                  clean =
                                      'FF${clean[0]}${clean[0]}${clean[1]}${clean[1]}${clean[2]}${clean[2]}';
                                } else if (clean.length == 6) {
                                  clean = 'FF$clean';
                                } else if (clean.length != 8) {
                                  setState(() {
                                    errorMessage = l10n.invalidHexColor(item);
                                  });
                                  return;
                                }
                                final val = int.tryParse(clean, radix: 16);
                                if (val == null) {
                                  setState(() {
                                    errorMessage = l10n.invalidHexColor(item);
                                  });
                                  return;
                                }
                                parsedColors.add(Color(val));
                              }
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .setAllWaterColors(parsedColors);
                              Navigator.pop(dialogContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.themeAppliedSuccess),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } catch (_) {
                              setState(() {
                                errorMessage = l10n.invalidJsonSyntax;
                              });
                            }
                          },
                          child: Text(
                            l10n.applyUpper,
                          ),
                        ),
                        ),
                      ],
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

class _ThemeSpec {
  final String name;
  final Color bg;
  final Color accent;
  const _ThemeSpec({
    required this.name,
    required this.bg,
    required this.accent,
  });
}
