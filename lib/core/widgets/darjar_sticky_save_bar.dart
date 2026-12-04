import 'package:darjar/app/localization/generated/app_localizations.dart';
import 'package:darjar/app/theme/app_colors.dart';
import 'package:darjar/app/theme/app_spacing.dart';
import 'package:darjar/core/widgets/darjar_button.dart';
import 'package:flutter/material.dart';

class DarJarStickySaveBar extends StatelessWidget {
  const DarJarStickySaveBar({required this.onSave, this.buttonKey, super.key});

  final VoidCallback? onSave;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Material(
      color: AppColors.surface,
      elevation: 10,
      shadowColor: AppColors.ink.withValues(alpha: 0.14),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : AppSpacing.xLarge,
          vertical: AppSpacing.medium,
        ),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: Align(
          alignment: AlignmentDirectional.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: DarJarButton(
                key: buttonKey,
                label: localizations.saveChanges,
                icon: Icons.check_rounded,
                expanded: compact,
                onPressed: onSave,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
