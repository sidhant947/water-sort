import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/widgets/expressive_chrome.dart';
import 'package:watersort/ui/providers.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  Future<void> _launchExternalUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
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

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final jsonString = await ref
          .read(homeViewModelProvider.notifier)
          .exportBackupJson();
      final bytes = Uint8List.fromList(utf8.encode(jsonString));
      final fileName =
          'watersort_backup_${DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first}.json';
      final uri = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (uri != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.backupExportedSuccess),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.backupExportFailed),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (files.isEmpty) return;

      final file = files.first;
      final bytes = await file.readAsBytes();
      final jsonString = utf8.decode(bytes);

      final success = await ref
          .read(homeViewModelProvider.notifier)
          .importBackupJson(jsonString);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? l10n.backupImportedSuccess : l10n.backupImportInvalid,
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.backupImportFailed),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showResetConfirmationDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: scheme.onErrorContainer,
                  size: 28,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.resetProgressTitle,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.resetProgressDesc,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                      ),
                      onPressed: () async {
                        Navigator.pop(dialogContext);
                        await ref
                            .read(homeViewModelProvider.notifier)
                            .resetProgress();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.progressResetSuccess),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Text(l10n.resetUpper),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpressiveTopBar(
              title: l10n.settingsTitle,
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
                  _buildSectionHeader(context, title: l10n.sectionGameplayRules),
                  _buildCardGroup(
                    context,
                    children: [
                      _buildSettingRow(
                        context,
                        icon: Icons.timer_rounded,
                        title: l10n.settingTimerTitle,
                        description: l10n.settingTimerDesc,
                        value: state.isTimerEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleTimer(),
                      ),
                      _buildDivider(context),
                      _buildSettingRow(
                        context,
                        icon: Icons.lightbulb_rounded,
                        title: l10n.settingHintHelperTitle,
                        description: l10n.settingHintHelperDesc,
                        value: state.isHintHelperEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleHintHelper(),
                      ),
                      if (state.isHintHelperEnabled) ...[
                        _buildDivider(context),
                        _buildSettingRow(
                          context,
                          icon: Icons.check_circle_outline_rounded,
                          title: l10n.settingCheckButtonTitle,
                          description: l10n.settingCheckButtonDesc,
                          value: state.isCheckButtonEnabled,
                          isHapticEnabled: state.isHapticFeedbackEnabled,
                          onTap: () => ref
                              .read(homeViewModelProvider.notifier)
                              .toggleCheckButton(),
                        ),
                      ],
                      _buildDivider(context),
                      _buildSettingRow(
                        context,
                        icon: Icons.visibility_off_rounded,
                        title: l10n.settingSuperHardTitle,
                        description: l10n.settingSuperHardDesc,
                        value: state.isSuperHardModeEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleSuperHardMode(),
                      ),
                      _buildDivider(context),
                      _buildSettingRow(
                        context,
                        icon: Icons.undo_rounded,
                        title: l10n.settingDecrementMovesTitle,
                        description: l10n.settingDecrementMovesDesc,
                        value: state.isUndoDecrementsMovesEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleUndoDecrementsMoves(),
                      ),
                    ],
                  ),
                  _buildSectionHeader(
                    context,
                    title: l10n.sectionAudioAnimations,
                  ),
                  _buildCardGroup(
                    context,
                    children: [
                      _buildSettingRow(
                        context,
                        icon: state.isSoundEffectsEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        title: l10n.settingSoundEffectsTitle,
                        description: l10n.settingSoundEffectsDesc,
                        value: state.isSoundEffectsEnabled,
                        isEnabled: !state.isInstantPouringEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleSoundEffects(),
                      ),
                      _buildDivider(context),
                      _buildSettingRow(
                        context,
                        icon: Icons.vibration_rounded,
                        title: l10n.settingHapticFeedbackTitle,
                        description: l10n.settingHapticFeedbackDesc,
                        value: state.isHapticFeedbackEnabled,
                        isHapticEnabled: !state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleHapticFeedback(),
                      ),
                      _buildDivider(context),
                      _buildSettingRow(
                        context,
                        icon: Icons.motion_photos_off_rounded,
                        title: l10n.settingTurnOffAnimationsTitle,
                        description: l10n.settingTurnOffAnimationsDesc,
                        value: state.isInstantPouringEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleInstantPouring(),
                      ),
                      _buildDivider(context),
                      _buildSettingRow(
                        context,
                        icon: Icons.ac_unit_rounded,
                        title: l10n.holidayModeTitle,
                        description: l10n.holidayModeDesc,
                        value: state.isHolidayModeEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleHolidayMode(),
                      ),
                    ],
                  ),
                  _buildSectionHeader(context, title: l10n.sectionLanguage),
                  _buildCardGroup(
                    context,
                    children: [
                      _buildActionRow(
                        context,
                        icon: Icons.language_rounded,
                        title: l10n.settingLanguageTitle,
                        description: _getLocaleDisplayName(
                          context,
                          state.localeCode,
                        ),
                        onTap: () => _showLanguageBottomSheet(context, ref),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _getLocaleBadge(context, state.localeCode),
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: scheme.onPrimaryContainer,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildSectionHeader(
                    context,
                    title: l10n.sectionBackupRestore,
                  ),
                  _buildCardGroup(
                    context,
                    children: [
                      _buildActionRow(
                        context,
                        icon: Icons.file_upload_rounded,
                        title: l10n.actionExportBackupTitle,
                        description: l10n.actionExportBackupDesc,
                        onTap: () => _exportBackup(context, ref),
                      ),
                      _buildDivider(context),
                      _buildActionRow(
                        context,
                        icon: Icons.file_download_rounded,
                        title: l10n.actionImportBackupTitle,
                        description: l10n.actionImportBackupDesc,
                        onTap: () => _importBackup(context, ref),
                      ),
                    ],
                  ),
                  _buildSectionHeader(context, title: l10n.sectionSupportAbout),
                  _buildCardGroup(
                    context,
                    children: [
                      _buildActionRow(
                        context,
                        icon: Icons.bug_report_rounded,
                        title: l10n.actionReportBugsTitle,
                        description: l10n.actionReportBugsDesc,
                        onTap: () => _launchExternalUrl(
                          'https://github.com/sidhant947/water-sort',
                        ),
                        trailing: Icon(
                          Icons.open_in_new_rounded,
                          color: scheme.onSurfaceVariant,
                          size: 16,
                        ),
                      ),
                      _buildDivider(context),
                      _buildActionRow(
                        context,
                        icon: Icons.tag_rounded,
                        title: l10n.followMastodon,
                        onTap: () {
                          if (state.isHapticFeedbackEnabled) {
                            HapticFeedback.lightImpact();
                          }
                          _launchExternalUrl(
                            'https://mastodon.social/@sidhant947',
                          );
                        },
                        trailing: Icon(
                          Icons.open_in_new_rounded,
                          color: scheme.onSurfaceVariant,
                          size: 16,
                        ),
                      ),
                      _buildDivider(context),
                      _buildActionRow(
                        context,
                        icon: Icons.restart_alt_rounded,
                        title: l10n.actionResetAllProgressTitle,
                        description: l10n.actionResetAllProgressDesc,
                        isDestructive: true,
                        onTap: () => _showResetConfirmationDialog(context, ref),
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

  Widget _buildSectionHeader(BuildContext context, {required String title}) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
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

  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
      indent: 68,
      endIndent: 16,
    );
  }

  Widget _buildSettingRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required VoidCallback onTap,
    bool isEnabled = true,
    bool isHapticEnabled = true,
  }) {
    final active = value && isEnabled;

    void handleTap() {
      if (isHapticEnabled) {
        HapticFeedback.selectionClick();
      }
      onTap();
    }

    return _buildRow(
      context,
      icon: icon,
      title: title,
      description: description,
      isActive: active,
      isEnabled: isEnabled,
      onTap: handleTap,
      trailing: Switch(
        value: active,
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Icon(Icons.check_rounded, size: 16);
          }
          return null;
        }),
        onChanged: isEnabled ? (_) => handleTap() : null,
      ),
    );
  }

  Widget _buildActionRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? description,
    required VoidCallback onTap,
    Widget? trailing,
    bool isDestructive = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return _buildRow(
      context,
      icon: icon,
      title: title,
      description: description,
      isDestructive: isDestructive,
      onTap: onTap,
      trailing:
          trailing ??
          Icon(
            Icons.chevron_right_rounded,
            color: isDestructive
                ? scheme.error.withValues(alpha: 0.8)
                : scheme.onSurfaceVariant,
            size: 20,
          ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? description,
    required VoidCallback onTap,
    required Widget trailing,
    bool isActive = false,
    bool isEnabled = true,
    bool isDestructive = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final Color iconBgColor = isDestructive
        ? scheme.errorContainer
        : isActive
            ? scheme.primaryContainer
            : scheme.surfaceContainerHigh;
    final Color iconFgColor = isDestructive
        ? scheme.onErrorContainer
        : isActive
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant;

    return InkWell(
      onTap: isEnabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isEnabled ? 1.0 : 0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(isActive ? 14 : 20),
                ),
                child: Icon(icon, color: iconFgColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        color: isDestructive
                            ? scheme.error
                            : isEnabled
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing,
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageBottomSheet(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.read(homeViewModelProvider).localeCode;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final List<String?> localeOptions = [
      null,
      ...AppLocalizations.supportedLocales.map((l) => l.languageCode),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.chooseLanguageTitle,
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: localeOptions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final code = localeOptions[index];
                      final isSelected = currentLocale == code;
                      final title = _getLocaleOptionTitle(context, code);
                      final subtitle = _getLocaleOptionSubtitle(context, code);

                      return Material(
                        color: isSelected
                            ? scheme.primaryContainer.withValues(alpha: 0.45)
                            : scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            if (ref
                                .read(homeViewModelProvider)
                                .isHapticFeedbackEnabled) {
                              HapticFeedback.selectionClick();
                            }
                            Navigator.pop(sheetContext);
                            ref
                                .read(homeViewModelProvider.notifier)
                                .setLocale(code);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? scheme.primaryContainer
                                        : scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    code == null
                                        ? Icons.brightness_auto_rounded
                                        : Icons.translate_rounded,
                                    color: isSelected
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurfaceVariant,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: isSelected
                                              ? scheme.primary
                                              : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: scheme.primary,
                                    size: 22,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getLocaleDisplayName(BuildContext context, String? code) {
    final l10n = AppLocalizations.of(context)!;
    if (code == null) {
      return l10n.localeSystemDesc;
    }
    return _getLocaleNativeName(code);
  }

  String _getLocaleBadge(BuildContext context, String? code) {
    final l10n = AppLocalizations.of(context)!;
    if (code == null) {
      return l10n.localeSystem;
    }
    switch (code) {
      case 'en':
        return l10n.localeEn;
      case 'de':
        return l10n.localeDe;
      default:
        return code.toUpperCase();
    }
  }

  String _getLocaleOptionTitle(BuildContext context, String? code) {
    final l10n = AppLocalizations.of(context)!;
    if (code == null) {
      return l10n.localeSystem;
    }
    switch (code) {
      case 'en':
        return l10n.localeEn;
      case 'de':
        return l10n.localeDe;
      default:
        return code.toUpperCase();
    }
  }

  String _getLocaleOptionSubtitle(BuildContext context, String? code) {
    final l10n = AppLocalizations.of(context)!;
    if (code == null) {
      return l10n.localeSystemDesc;
    }
    return _getLocaleNativeName(code);
  }

  String _getLocaleNativeName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'de':
        return 'Deutsch';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'it':
        return 'Italiano';
      case 'ja':
        return '日本語';
      case 'ko':
        return '한국어';
      case 'pt':
        return 'Português';
      case 'ru':
        return 'Русский';
      case 'zh':
        return '中文';
      case 'ar':
        return 'العربية';
      case 'hi':
        return 'हिन्दी';
      default:
        return code.toUpperCase();
    }
  }
}
