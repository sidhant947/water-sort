import 'package:material_ui/material_ui.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/widgets/expressive_chrome.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';

class HowToPlayView extends StatelessWidget {
  const HowToPlayView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExpressiveTopBar(
              title: l10n.howToPlayTitle,
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    _step(
                      context,
                      1,
                      l10n.howToPlayStep1Title,
                      l10n.howToPlayStep1Desc,
                      Icons.touch_app_rounded,
                    ),
                    const SizedBox(height: 14),
                    _step(
                      context,
                      2,
                      l10n.howToPlayStep2Title,
                      l10n.howToPlayStep2Desc,
                      Icons.water_drop_rounded,
                    ),
                    const SizedBox(height: 14),
                    _step(
                      context,
                      3,
                      l10n.howToPlayStep3Title,
                      l10n.howToPlayStep3Desc,
                      Icons.done_all_rounded,
                    ),
                    const SizedBox(height: 14),
                    _step(
                      context,
                      4,
                      l10n.howToPlayStep4Title,
                      l10n.howToPlayStep4Desc,
                      Icons.accessibility_new_rounded,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: TangibleButton(
                text: l10n.gotIt,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(
    BuildContext context,
    int num,
    String title,
    String desc,
    IconData icon,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Icon(icon, color: scheme.onPrimaryContainer, size: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.howToPlayStep(num),
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
