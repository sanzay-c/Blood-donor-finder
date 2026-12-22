import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Pulsing search radar; stays static when the platform disables animations.
class SearchRadar extends StatefulWidget {
  const SearchRadar({super.key});

  @override
  State<SearchRadar> createState() => _SearchRadarState();
}

class _SearchRadarState extends State<SearchRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0.18;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final size = 208.r;

    return Semantics(
      label: l10n.searchingRadarLabel,
      image: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (reduceMotion)
                  CustomPaint(
                    size: Size.square(size),
                    painter: _RadarPainter(
                      progress: 0.18,
                      ringColor: colors.primary,
                      glowColor: colors.primaryContainer,
                    ),
                  )
                else
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CustomPaint(
                      size: Size.square(size),
                      painter: _RadarPainter(
                        progress: _controller.value,
                        ringColor: colors.primary,
                        glowColor: colors.primaryContainer,
                      ),
                    ),
                  ),
                Container(
                  width: 72.r,
                  height: 72.r,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.28),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.bloodtype_rounded,
                    size: 36.r,
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.progress,
    required this.ringColor,
    required this.glowColor,
  });

  final double progress;
  final Color ringColor;
  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;

    canvas.drawCircle(
      center,
      maxRadius * 0.46,
      Paint()..color = glowColor.withValues(alpha: 0.75),
    );
    canvas.drawCircle(
      center,
      maxRadius * 0.64,
      Paint()
        ..color = ringColor.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    const ringCount = 3;
    for (var index = 0; index < ringCount; index++) {
      final t = (progress + index / ringCount) % 1;
      final radius = maxRadius * (0.28 + t * 0.72);
      final alpha = (1 - t) * 0.44;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = ringColor.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6 + (1 - t) * 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.glowColor != glowColor;
  }
}
