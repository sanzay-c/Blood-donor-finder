import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Six styled OTP boxes backed by one hidden field so paste and SMS/email
/// autofill work naturally.
class OtpInputField extends StatefulWidget {
  const OtpInputField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.length = 6,
    this.hasError = false,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final int length;
  final bool hasError;
  final bool enabled;

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(covariant OtpInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.focusNode != widget.focusNode) {
      _detach(oldWidget);
      _attach();
    }
  }

  @override
  void dispose() {
    _detach(widget);
    super.dispose();
  }

  void _attach() {
    widget.controller.addListener(_onTextChanged);
    widget.focusNode.addListener(_onFocusChanged);
    _focused = widget.focusNode.hasFocus;
  }

  void _detach(OtpInputField target) {
    target.controller.removeListener(_onTextChanged);
    target.focusNode.removeListener(_onFocusChanged);
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() => _focused = widget.focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    final activeIndex = code.length >= widget.length
        ? widget.length - 1
        : code.length;

    return Stack(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var index = 0; index < widget.length; index++) ...[
                if (index > 0) SizedBox(width: 8.w),
                Expanded(
                  child: _OtpBox(
                    digit: index < code.length ? code[index] : '',
                    isActive: _focused && index == activeIndex,
                    hasError: widget.hasError,
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLines: 1,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: widget.onChanged,
              decoration: const InputDecoration.collapsed(hintText: ''),
              style: const TextStyle(color: Colors.transparent),
              cursorColor: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.digit,
    required this.isActive,
    required this.hasError,
  });

  final String digit;
  final bool isActive;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final borderColor = hasError
        ? colors.error
        : isActive
        ? colors.primary
        : colors.outline;

    return Container(
      constraints: BoxConstraints(minHeight: 52.h),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(
          color: borderColor,
          width: isActive || hasError ? 1.5 : 1,
        ),
      ),
      child: Text(
        digit,
        style: theme.textTheme.titleLarge?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
