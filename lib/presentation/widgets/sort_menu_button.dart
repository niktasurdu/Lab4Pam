import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/usecases/filter_doctors.dart';
import '../l10n/app_strings.dart';

class SortMenuButton extends StatelessWidget {
  const SortMenuButton({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final DoctorSort current;
  final ValueChanged<DoctorSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<DoctorSort>(
      tooltip: l10n.sort,
      initialValue: current,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final option in DoctorSort.values)
          CheckedPopupMenuItem(
            value: option,
            checked: option == current,
            child: Text(l10n.sortLabel(option)),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort, size: 18, color: AppColors.primary),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                l10n.sortLabel(current),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
