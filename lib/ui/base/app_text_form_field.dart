import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:flutter/material.dart';

class AppTextFormField extends StatefulWidget {
  const AppTextFormField({
    super.key,
    required this.controller,
    required this.labelText,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.isPassword = false,
    this.maxWidth = 380,
    this.horizontalMargin = AppSpacing.md,
    this.floatingLabelBehavior,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isPassword;
  final double maxWidth;
  final double horizontalMargin;
  final FloatingLabelBehavior? floatingLabelBehavior;

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final suffixIcon = widget.isPassword
        ? IconButton(
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
            icon: Icon(
              _obscureText
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
            ),
          )
        : null;

    return Padding(
      padding: EdgeInsets.only(
        left: responsive.value(widget.horizontalMargin),
        right: responsive.value(widget.horizontalMargin),
        bottom: responsive.value(AppSpacing.md),
      ),
      child: Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(widget.maxWidth),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextFormField(
              controller: widget.controller,
              validator: widget.validator,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              obscureText: widget.isPassword ? _obscureText : false,
              style: textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: widget.labelText,
                labelStyle: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                floatingLabelStyle: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontVariations: AppTheme.expandedRegular,
                ),
                floatingLabelBehavior: widget.floatingLabelBehavior,
                suffixIcon: suffixIcon,
                suffixIconColor: colorScheme.onSurfaceVariant,
                filled: true,
                fillColor: colorScheme.surface,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: responsive.value(AppSpacing.md),
                  vertical: responsive.value(AppSpacing.md),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.18),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: colorScheme.outline.withValues(alpha: 0.18),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.9),
                    width: 1.8,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
