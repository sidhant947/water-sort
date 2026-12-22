import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/providers.dart';

class CustomizationView extends ConsumerWidget {
  const CustomizationView({super.key});

  static String _themeName(BuildContext context, ThemePack theme) {
    final l10n = AppLocalizations.of(context)!;
    switch (theme) {
      case ThemePack.midnight:
        return l10n.themeMidnight;
      case ThemePack.cyberpunk:
        return l10n.themeCyberpunk;
      case ThemePack.forest:
        return l10n.themeForest;
      case ThemePack.space:
        return l10n.themeSpace;
      case ThemePack.retro:
        return l10n.themeRetro;
      case ThemePack.sunset:
        return l10n.themeSunset;
      case ThemePack.neon:
        return l10n.themeNeon;
      case ThemePack.ocean:
        return l10n.themeOcean;
      case ThemePack.volcano:
        return l10n.themeVolcano;
      case ThemePack.aurora:
        return l10n.themeAurora;
      case ThemePack.lavender:
        return l10n.themeLavender;
      case ThemePack.desert:
        return l10n.themeDesert;
      case ThemePack.glitch:
        return l10n.themeGlitch;
      case ThemePack.sakura:
        return l10n.themeSakura;
      case ThemePack.monochrome:
        return l10n.themeMonochrome;
      case ThemePack.aquamarine:
        return l10n.themeAquamarine;
      case ThemePack.solar:
        return l10n.themeSolar;
      case ThemePack.christmas:
        return l10n.themeChristmas;
    }
  }

  static const Map<ThemePack, _ThemeSpec> _themeSpecs = {
    ThemePack.midnight: _ThemeSpec(
      name: 'MIDNIGHT',
      bg: Color(0xFF0F0F14),
      accent: Color(0xFF6C5CE7),
    ),
    ThemePack.cyberpunk: _ThemeSpec(
      name: 'CYBERPUNK',
      bg: Color(0xFF0F0B1E),
      accent: Color(0xFFFF007F),
    ),
    ThemePack.forest: _ThemeSpec(
      name: 'FOREST',
      bg: Color(0xFF0D140F),
      accent: Color(0xFF50C878),
    ),
    ThemePack.space: _ThemeSpec(
      name: 'SPACE',
      bg: Color(0xFF090A15),
      accent: Color(0xFFBD93F9),
    ),
    ThemePack.retro: _ThemeSpec(
      name: 'RETRO',
      bg: Color(0xFF17130E),
      accent: Color(0xFFFFB86C),
    ),
    ThemePack.sunset: _ThemeSpec(
      name: 'SUNSET',
      bg: Color(0xFF1E0E25),
      accent: Color(0xFFF9844A),
    ),
    ThemePack.neon: _ThemeSpec(
      name: 'NEON',
      bg: Color(0xFF050505),
      accent: Color(0xFF39FF14),
    ),
    ThemePack.ocean: _ThemeSpec(
      name: 'OCEAN',
      bg: Color(0xFF0A192F),
      accent: Color(0xFF00D2FF),
    ),
    ThemePack.volcano: _ThemeSpec(
      name: 'VOLCANO',
      bg: Color(0xFF1A0A0A),
      accent: Color(0xFFFF4500),
    ),
    ThemePack.aurora: _ThemeSpec(
      name: 'AURORA',
      bg: Color(0xFF0B1B1E),
      accent: Color(0xFF00FFCC),
    ),
    ThemePack.lavender: _ThemeSpec(
      name: 'LAVENDER',
      bg: Color(0xFF15101F),
      accent: Color(0xFFE0B0FF),
    ),
    ThemePack.desert: _ThemeSpec(
      name: 'DESERT',
      bg: Color(0xFF221A0F),
      accent: Color(0xFFE6C229),
    ),
    ThemePack.glitch: _ThemeSpec(
      name: 'GLITCH',
      bg: Color(0xFF0D0208),
      accent: Color(0xFF00FF00),
    ),
    ThemePack.sakura: _ThemeSpec(
      name: 'SAKURA',
      bg: Color(0xFF261820),
      accent: Color(0xFFFFB7C5),
    ),
    ThemePack.monochrome: _ThemeSpec(
      name: 'MONOCHROME',
      bg: Color(0xFF1A1A1A),
      accent: Color(0xFFE0E0E0),
    ),
    ThemePack.aquamarine: _ThemeSpec(
      name: 'AQUAMARINE',
      bg: Color(0xFF081C15),
      accent: Color(0xFF7FFFD4),
    ),
    ThemePack.solar: _ThemeSpec(
      name: 'SOLAR',
      bg: Color(0xFF200F00),
      accent: Color(0xFFFFCC00),
    ),
    ThemePack.christmas: _ThemeSpec(
      name: 'CHRISTMAS',
      bg: Color(0xFF0B101B),
      accent: Color(0xFFFFD166),
    ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final activeSpec =
        _themeSpecs[state.activeTheme] ?? _themeSpecs[ThemePack.neon]!;
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: 'sans-serif'),
      ),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (state.isHapticFeedbackEnabled) {
                          HapticFeedback.lightImpact();
                        }
                        Navigator.pop(context);
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: kMinInteractiveDimension,
                          minHeight: kMinInteractiveDimension,
                        ),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.darkSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.06),
                                width: 1.0,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      l10n.customizationTitle,
                      style: TextStyle(
                        fontFamily: 'BebasNeue',
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.headingWhite,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  children: [
                    _buildSectionHeader(title: l10n.visualsTitle),
                    _buildCardGroup(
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
                      title: l10n.themePalettesTitle,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: activeSpec.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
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
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: activeSpec.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildCardGroup(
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
                                            : Colors.white.withValues(
                                                alpha: 0.12,
                                              ),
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
                      title: l10n.customizeLiquidColorsTitle,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (state.isHapticFeedbackEnabled) {
                                HapticFeedback.lightImpact();
                              }
                              _showJsonThemeDialog(
                                context,
                                ref,
                                state.customWaterColors,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.code_rounded,
                                    size: 12,
                                    color: AppColors.accent,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.jsonUpper,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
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
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.refresh_rounded,
                                    size: 12,
                                    color: AppColors.subtext,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    l10n.resetAllUpper,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.subtext,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildLiquidColorsGrid(
                      context,
                      ref,
                      state.customWaterColors,
                      state.isColorblindModeEnabled,
                    ),
                  ],
                ),
              ),
            ],
          ),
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
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Row(
              children: options.map((opt) {
                final isSelected = currentSize == opt['key'];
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
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accent.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accent.withValues(alpha: 0.5)
                              : Colors.transparent,
                          width: 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        opt['label']!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.subtext,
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

  Widget _buildSectionHeader({
    required String title,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.subtext.withValues(alpha: 0.85),
                letterSpacing: 1.2,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }

  Widget _buildCardGroup({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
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
              _PremiumSwitch(
                value: isActive,
                onTap: isEnabled
                    ? () {
                        if (isHapticEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        onTap();
                      }
                    : () {},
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
    HSLColor currentHsl = HSLColor.fromColor(initialColor);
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
      Color(0xFF673AB7),
      Color(0xFF3F51B5),
      Color(0xFF2196F3),
      Color(0xFF03A9F4),
      Color(0xFF00BCD4),
      Color(0xFF009688),
      Color(0xFF4CAF50),
      Color(0xFF8BC34A),
      Color(0xFFCDDC39),
      Color(0xFFFFEB3B),
      Color(0xFFFFC107),
      Color(0xFFFF9800),
      Color(0xFFFF5722),
      Color(0xFF00E676),
      Color(0xFF00B0FF),
      Color(0xFFFF1744),
      Color(0xFFFFEA00),
      Color(0xFFD500F9),
      Color(0xFF8D6E63),
      Color(0xFF78909C),
      Color(0xFFFFFFFF),
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              backgroundColor: const Color(0xFF181818),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2A2A34), width: 1.0),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: currentColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            AppColors.getIconForSlot(slotIndex),
                            size: 18,
                            color: currentIconColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l10n.customizeColorTitle,
                              style: TextStyle(
                                fontFamily: 'BebasNeue',
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.headingWhite,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF101014),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF282834)),
                      ),
                      child: Row(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.hexNumber,
                              style: TextStyle(
                                fontFamily: 'BebasNeue',
                                fontSize: 16,
                                color: AppColors.subtext,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: textController,
                              style: TextStyle(
                                color: AppColors.headingWhite,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                border: InputBorder.none,
                                hintText: 'RRGGBB',
                                hintStyle: TextStyle(
                                  color: Color(0xFF555566),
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
                                      currentHsl = HSLColor.fromColor(currentColor);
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
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFF444455),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.iconColorTitle,
                        style: TextStyle(
                          fontFamily: 'BebasNeue',
                          fontSize: 13,
                          color: AppColors.subtext,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF101014),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF282834)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (ref
                                    .read(homeViewModelProvider)
                                    .isHapticFeedbackEnabled) {
                                  HapticFeedback.selectionClick();
                                }
                                setState(() {
                                  currentIconColor = Colors.white;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  color: currentIconColor == Colors.white
                                      ? const Color(0xFF22222E)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: currentIconColor == Colors.white
                                        ? AppColors.accent
                                        : Colors.transparent,
                                  ),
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
                                      style: TextStyle(
                                        fontFamily: 'BebasNeue',
                                        fontSize: 13,
                                        color: currentIconColor == Colors.white
                                            ? Colors.white
                                            : AppColors.subtext,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (ref
                                    .read(homeViewModelProvider)
                                    .isHapticFeedbackEnabled) {
                                  HapticFeedback.selectionClick();
                                }
                                setState(() {
                                  currentIconColor = Colors.black;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  color: currentIconColor == Colors.black
                                      ? const Color(0xFF22222E)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: currentIconColor == Colors.black
                                        ? AppColors.accent
                                        : Colors.transparent,
                                  ),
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
                                          color: const Color(0xFF555566),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.blackUpper,
                                      style: TextStyle(
                                        fontFamily: 'BebasNeue',
                                        fontSize: 13,
                                        color: currentIconColor == Colors.black
                                            ? Colors.white
                                            : AppColors.subtext,
                                        letterSpacing: 0.6,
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
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.hslAdjustmentTitle,
                        style: TextStyle(
                          fontFamily: 'BebasNeue',
                          fontSize: 13,
                          color: AppColors.subtext,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildHslSliderRow(
                      label: 'H',
                      valueText: '${currentHsl.hue.round()}°',
                      value: currentHsl.hue,
                      min: 0,
                      max: 360,
                      onChanged: (val) {
                        setState(() {
                          currentHsl = currentHsl.withHue(val);
                          currentColor = currentHsl.toColor();
                          textController.text = (currentColor.toARGB32() & 0xFFFFFF)
                              .toRadixString(16)
                              .padLeft(6, '0')
                              .toUpperCase();
                        });
                      },
                    ),
                    _buildHslSliderRow(
                      label: 'S',
                      valueText: '${(currentHsl.saturation * 100).round()}%',
                      value: currentHsl.saturation,
                      min: 0,
                      max: 1,
                      onChanged: (val) {
                        setState(() {
                          currentHsl = currentHsl.withSaturation(val);
                          currentColor = currentHsl.toColor();
                          textController.text = (currentColor.toARGB32() & 0xFFFFFF)
                              .toRadixString(16)
                              .padLeft(6, '0')
                              .toUpperCase();
                        });
                      },
                    ),
                    _buildHslSliderRow(
                      label: 'L',
                      valueText: '${(currentHsl.lightness * 100).round()}%',
                      value: currentHsl.lightness,
                      min: 0,
                      max: 1,
                      onChanged: (val) {
                        setState(() {
                          currentHsl = currentHsl.withLightness(val);
                          currentColor = currentHsl.toColor();
                          textController.text = (currentColor.toARGB32() & 0xFFFFFF)
                              .toRadixString(16)
                              .padLeft(6, '0')
                              .toUpperCase();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.palettePresetsTitle,
                        style: TextStyle(
                          fontFamily: 'BebasNeue',
                          fontSize: 13,
                          color: AppColors.subtext,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: presetColors.map((color) {
                        final isSelected =
                            (color.toARGB32() & 0xFFFFFF) ==
                            (currentColor.toARGB32() & 0xFFFFFF);
                        return GestureDetector(
                          onTap: () {
                            if (ref
                                .read(homeViewModelProvider)
                                .isHapticFeedbackEnabled) {
                              HapticFeedback.selectionClick();
                            }
                            setState(() {
                              currentColor = color;
                              currentHsl = HSLColor.fromColor(color);
                              textController.text =
                                  (color.toARGB32() & 0xFFFFFF)
                                      .toRadixString(16)
                                      .padLeft(6, '0')
                                      .toUpperCase();
                            });
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    isSelected
                                        ? Colors.white
                                        : const Color(0xFF333344),
                                width: isSelected ? 2.5 : 1.0,
                              ),
                            ),
                            child:
                                isSelected
                                    ? Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color:
                                          color.computeLuminance() > 0.5
                                              ? Colors.black87
                                              : Colors.white,
                                    )
                                    : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    if (ref
                                        .read(homeViewModelProvider)
                                        .isHapticFeedbackEnabled) {
                                      HapticFeedback.lightImpact();
                                    }
                                    final defaultColor =
                                        AppColors.defaultWaterColors[slotIndex];
                                    setState(() {
                                      currentColor = defaultColor;
                                      currentHsl = HSLColor.fromColor(defaultColor);
                                      currentIconColor =
                                          AppColors.defaultWaterIconColors[slotIndex];
                                      textController.text =
                                          (defaultColor.toARGB32() & 0xFFFFFF)
                                              .toRadixString(16)
                                              .padLeft(6, '0')
                                              .toUpperCase();
                                    });
                                  },
                                  child: Text(
                                    l10n.defaultUpper,
                                    style: TextStyle(
                                      fontFamily: 'BebasNeue',
                                      fontSize: 14,
                                      color: AppColors.subtext,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFF333340),
                                        ),
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(dialogContext),
                                      child: Text(
                                        l10n.cancelUpper,
                                        style: TextStyle(
                                          fontFamily: 'BebasNeue',
                                          fontSize: 14,
                                          color: AppColors.subtext,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        backgroundColor: AppColors.accent,
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      onPressed: () {
                                        if (ref
                                            .read(homeViewModelProvider)
                                            .isHapticFeedbackEnabled) {
                                          HapticFeedback.mediumImpact();
                                        }
                                        ref
                                            .read(
                                              homeViewModelProvider.notifier,
                                            )
                                            .setWaterColor(
                                              slotIndex,
                                              currentColor,
                                              currentIconColor,
                                            );
                                        Navigator.pop(dialogContext);
                                      },
                                      child: Text(
                                        l10n.applyUpper,
                                        style: const TextStyle(
                                          fontFamily: 'BebasNeue',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.8,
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

  Widget _buildHslSliderRow({
    required String label,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 16,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'BebasNeue',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.subtext,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: AppColors.accent,
              inactiveTrackColor: const Color(0xFF282834),
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.headingWhite,
            ),
          ),
        ),
      ],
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
            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              backgroundColor: const Color(0xFF181818),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF2A2A34), width: 1.0),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.code_rounded,
                            size: 18,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.themeJsonTitle,
                            style: TextStyle(
                              fontFamily: 'BebasNeue',
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.headingWhite,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: Colors.white,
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
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtext,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 180,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF101014),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              errorMessage != null
                                  ? Colors.redAccent
                                  : const Color(0xFF282834),
                        ),
                      ),
                      child: TextField(
                        controller: textController,
                        maxLines: null,
                        expands: true,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.white,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorMessage!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            side: const BorderSide(color: Color(0xFF333340)),
                          ),
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text(
                            l10n.cancelUpper,
                            style: TextStyle(
                              fontFamily: 'BebasNeue',
                              fontSize: 14,
                              color: AppColors.subtext,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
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
                            style: const TextStyle(
                              fontFamily: 'BebasNeue',
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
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

class _PremiumSwitch extends StatelessWidget {
  const _PremiumSwitch({required this.value, required this.onTap});

  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 44,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: value
              ? AppColors.accent.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: value ? AppColors.accent : const Color(0xFF33333C),
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? AppColors.accent : const Color(0xFF888896),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
