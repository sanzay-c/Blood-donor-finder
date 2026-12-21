import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/request/domain/entities/needed_by_preset.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NeededBySelector extends StatelessWidget {
  const NeededBySelector({
    required this.selectedPreset,
    required this.neededBy,
    required this.onPresetSelected,
    required this.onPickCustom,
    super.key,
  });

  final NeededByPreset? selectedPreset;
  final DateTime? neededBy;
  final ValueChanged<NeededByPreset> onPresetSelected;
  final VoidCallback onPickCustom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final isCustom = selectedPreset == NeededByPreset.custom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final preset in const [
              NeededByPreset.within3Hours,
              NeededByPreset.today,
              NeededByPreset.tomorrow,
            ])
              ChoiceChip(
                label: Text(switch (preset) {
                  NeededByPreset.within3Hours => l10n.requestPresetWithin3Hours,
                  NeededByPreset.today => l10n.requestPresetToday,
                  NeededByPreset.tomorrow => l10n.requestPresetTomorrow,
                  NeededByPreset.custom => l10n.requestPresetCustom,
                }),
                selected: selectedPreset == preset,
                showCheckmark: false,
                onSelected: (_) => onPresetSelected(preset),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        OutlinedButton.icon(
          onPressed: onPickCustom,
          icon: const Icon(Icons.event_rounded),
          label: Text(
            isCustom && neededBy != null
                ? formatLocalDateTime(context, neededBy!)
                : l10n.requestPresetCustom,
          ),
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            side: BorderSide(color: isCustom ? colors.primary : colors.outline),
          ),
        ),
      ],
    );
  }
}
