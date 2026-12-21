import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UnitsStepper extends StatelessWidget {
  const UnitsStepper({
    required this.units,
    required this.minUnits,
    required this.maxUnits,
    required this.onChanged,
    super.key,
  });

  final int units;
  final int minUnits;
  final int maxUnits;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      constraints: BoxConstraints(minHeight: 48.h),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: units > minUnits ? () => onChanged(units - 1) : null,
            tooltip: l10n.requestUnitsDecrease,
            icon: const Icon(Icons.remove_rounded),
          ),
          Expanded(
            child: Text(
              l10n.requestUnitsValue(units),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            onPressed: units < maxUnits ? () => onChanged(units + 1) : null,
            tooltip: l10n.requestUnitsIncrease,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
