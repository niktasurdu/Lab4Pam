import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../l10n/language_cubit.dart';

/// Buton rotund care deschide meniul de limbi (EN / RO / RU).
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LanguageCubit>().state;
    return PopupMenuButton<AppLanguage>(
      tooltip: context.l10n.languageLabel,
      initialValue: current,
      onSelected: context.read<LanguageCubit>().change,
      itemBuilder: (_) => [
        for (final lang in AppLanguage.values)
          CheckedPopupMenuItem(
            value: lang,
            checked: lang == current,
            child: Text(lang.nativeName),
          ),
      ],
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              current.code.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
