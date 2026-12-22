import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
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

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: 'sans-serif'),
        child: Dialog(
        backgroundColor: const Color(0xFF181818),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2A2A34), width: 1.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.3),
                    width: 1.2,
                  ),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.redAccent,
                  size: 28,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.resetProgressTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingWhite,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.resetProgressDesc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.subtext,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFF333340)),
                      ),
                      onPressed: () => Navigator.pop(dialogContext),
                      child: Text(
                        l10n.cancel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.subtext,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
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
                      child: Text(
                        l10n.resetUpper,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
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
                    l10n.settingsTitle,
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
                  _buildSectionHeader(title: l10n.sectionGameplayRules),
                  _buildCardGroup(
                    children: [
                      _buildSettingRow(
                        icon: Icons.timer_rounded,
                        title: l10n.settingTimerTitle,
                        description: l10n.settingTimerDesc,
                        value: state.isTimerEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleTimer(),
                      ),
                      _buildDivider(),
                      _buildSettingRow(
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
                        _buildDivider(),
                        _buildSettingRow(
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
                      _buildDivider(),
                      _buildSettingRow(
                        icon: Icons.visibility_off_rounded,
                        title: l10n.settingSuperHardTitle,
                        description: l10n.settingSuperHardDesc,
                        value: state.isSuperHardModeEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleSuperHardMode(),
                      ),
                      _buildDivider(),
                      _buildSettingRow(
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
                  _buildSectionHeader(title: l10n.sectionAudioAnimations),
                  _buildCardGroup(
                    children: [
                      _buildSettingRow(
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
                      _buildDivider(),
                      _buildSettingRow(
                        icon: Icons.vibration_rounded,
                        title: l10n.settingHapticFeedbackTitle,
                        description: l10n.settingHapticFeedbackDesc,
                        value: state.isHapticFeedbackEnabled,
                        isHapticEnabled: !state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleHapticFeedback(),
                      ),
                      _buildDivider(),
                      _buildSettingRow(
                        icon: Icons.motion_photos_off_rounded,
                        title: l10n.settingTurnOffAnimationsTitle,
                        description: l10n.settingTurnOffAnimationsDesc,
                        value: state.isInstantPouringEnabled,
                        isHapticEnabled: state.isHapticFeedbackEnabled,
                        onTap: () => ref
                            .read(homeViewModelProvider.notifier)
                            .toggleInstantPouring(),
                      ),
                      _buildDivider(),
                      _buildSettingRow(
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
                  _buildSectionHeader(title: l10n.sectionLanguage),
                  _buildCardGroup(
                    children: [
                      _buildActionRow(
                        icon: Icons.language_rounded,
                        title: l10n.settingLanguageTitle,
                        description: _getLocaleDisplayName(
                          context,
                          state.localeCode,
                        ),
                        onTap: () => _showLanguageBottomSheet(context, ref),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _getLocaleBadge(context, state.localeCode),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.subtext,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildSectionHeader(title: l10n.sectionBackupRestore),
                  _buildCardGroup(
                    children: [
                      _buildActionRow(
                        icon: Icons.file_upload_rounded,
                        title: l10n.actionExportBackupTitle,
                        description: l10n.actionExportBackupDesc,
                        onTap: () => _exportBackup(context, ref),
                      ),
                      _buildDivider(),
                      _buildActionRow(
                        icon: Icons.file_download_rounded,
                        title: l10n.actionImportBackupTitle,
                        description: l10n.actionImportBackupDesc,
                        onTap: () => _importBackup(context, ref),
                      ),
                    ],
                  ),
                  _buildSectionHeader(title: l10n.sectionSupportAbout),
                  _buildCardGroup(
                    children: [
                      _buildActionRow(
                        icon: Icons.bug_report_rounded,
                        title: l10n.actionReportBugsTitle,
                        description: l10n.actionReportBugsDesc,
                        onTap: () => _launchExternalUrl(
                          'https://github.com/sidhant947/water-sort',
                        ),
                        trailing: Icon(
                          Icons.open_in_new_rounded,
                          color: AppColors.subtext,
                          size: 16,
                        ),
                      ),
                      _buildDivider(),
                      _buildActionRow(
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
                          color: AppColors.subtext,
                          size: 16,
                        ),
                      ),
                      _buildDivider(),
                      _buildActionRow(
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
      ),
    );
  }

  Widget _buildSectionHeader({required String title}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 20, 6, 8),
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
    return _buildRow(
      icon: icon,
      title: title,
      description: description,
      isActive: value && isEnabled,
      isEnabled: isEnabled,
      onTap: () {
        if (isHapticEnabled) {
          HapticFeedback.selectionClick();
        }
        onTap();
      },
      trailing: _PremiumSwitch(
        value: value && isEnabled,
        onTap: isEnabled
            ? () {
                if (isHapticEnabled) {
                  HapticFeedback.selectionClick();
                }
                onTap();
              }
            : () {},
      ),
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    String? description,
    required VoidCallback onTap,
    Widget? trailing,
    bool isDestructive = false,
  }) {
    return _buildRow(
      icon: icon,
      title: title,
      description: description,
      isDestructive: isDestructive,
      onTap: onTap,
      trailing:
          trailing ??
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: isDestructive
                ? Colors.redAccent.withValues(alpha: 0.7)
                : AppColors.subtext,
            size: 14,
          ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    String? description,
    required VoidCallback onTap,
    required Widget trailing,
    bool isActive = false,
    bool isEnabled = true,
    bool isDestructive = false,
  }) {
    final Color iconBgColor = isDestructive
        ? Colors.redAccent.withValues(alpha: 0.12)
        : isActive
        ? AppColors.accent.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.05);
    final Color iconFgColor = isDestructive
        ? Colors.redAccent
        : isActive
        ? AppColors.accent
        : AppColors.subtext;

    return InkWell(
      onTap: isEnabled ? onTap : null,
      splashColor: (isDestructive ? Colors.redAccent : AppColors.accent)
          .withValues(alpha: 0.08),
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
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconFgColor, size: 18),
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
                        color: isDestructive
                            ? Colors.redAccent
                            : isEnabled
                            ? AppColors.headingWhite
                            : AppColors.subtext,
                      ),
                    ),
                    if (description != null) ...[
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

    final List<String?> localeOptions = [
      null,
      ...AppLocalizations.supportedLocales.map((l) => l.languageCode),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141418),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0xFF242430), width: 1.0),
      ),
      builder: (sheetContext) {
        return DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'sans-serif'),
          child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF383844),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.chooseLanguageTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.headingWhite,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: localeOptions.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.white.withValues(alpha: 0.06),
                      indent: 12,
                      endIndent: 12,
                    ),
                    itemBuilder: (context, index) {
                      final code = localeOptions[index];
                      final isSelected = currentLocale == code;
                      final title = _getLocaleOptionTitle(context, code);
                      final subtitle = _getLocaleOptionSubtitle(context, code);

                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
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
                            horizontal: 12,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.accent.withValues(alpha: 0.14)
                                      : Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  code == null
                                      ? Icons.brightness_auto_rounded
                                      : Icons.translate_rounded,
                                  color: isSelected
                                      ? AppColors.accent
                                      : AppColors.subtext,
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
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.headingWhite
                                            : AppColors.headingWhite.withValues(
                                                alpha: 0.85,
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isSelected
                                            ? AppColors.accent
                                            : AppColors.subtext,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.2,
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.accent,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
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
