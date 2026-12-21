import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Stitch splash logo mark: warm hands holding a blood drop.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" fill="none">
  <path d="M22 60C22 86.5 43.5 108 60 115.5C61.8 116.3 63.8 114.6 63.2 112.7C59.8 101.8 46 89.2 40.5 74.5C36.8 64.6 37.5 52.5 42.5 43.2C43.5 41.3 41.2 39.4 39.4 40.6C28.8 47.6 22 53.2 22 60Z" fill="${_hex(colors.secondary)}"/>
  <path d="M106 60C106 86.5 84.5 108 68 115.5C66.2 116.3 64.2 114.6 64.8 112.7C68.2 101.8 82 89.2 87.5 74.5C91.2 64.6 90.5 52.5 85.5 43.2C84.5 41.3 86.8 39.4 88.6 40.6C99.2 47.6 106 53.2 106 60Z" fill="${_hex(colors.secondary)}"/>
  <path d="M64 20C64 20 44 43.5 44 59.5C44 70.55 52.95 79.5 64 79.5C75.05 79.5 84 70.55 84 59.5C84 43.5 64 20 64 20Z" fill="${_hex(colors.primary)}"/>
  <circle cx="64" cy="59" r="7.5" fill="${_hex(colors.primaryContainer)}"/>
  <circle cx="64" cy="12" r="5" fill="${_hex(colors.tertiary)}"/>
</svg>
''';

    return Container(
      width: 96.r,
      height: 96.r,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.12),
            blurRadius: 24.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: SvgPicture.string(svg, width: 64.r, height: 64.r),
    );
  }

  static String _hex(Color color) {
    final value = color.toARGB32() & 0xFFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0')}';
  }
}
