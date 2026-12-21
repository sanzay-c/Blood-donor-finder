import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RequestSuccessView extends StatelessWidget {
  const RequestSuccessView({
    required this.requestId,
    required this.onViewRequest,
    required this.onBackHome,
    super.key,
  });

  final String? requestId;
  final VoidCallback onViewRequest;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 48.r,
                color: colors.onPrimaryContainer,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.requestSuccessTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.requestSuccessBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (requestId != null) ...[
              SizedBox(height: 16.h),
              SelectableText(
                requestId!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: requestId == null ? null : onViewRequest,
                icon: const Icon(Icons.description_outlined),
                label: Text(l10n.requestViewRequest),
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onBackHome,
                child: Text(l10n.requestBackHome),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
