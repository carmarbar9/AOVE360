import 'dart:ui';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppConfirmDeleteDialog extends StatefulWidget {
  const AppConfirmDeleteDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.cancelText,
    this.confirmText,
    this.icon = Icons.delete_outline_rounded,
  });

  final String title;
  final String message;
  final Future<bool> Function() onConfirm;
  final String? cancelText;
  final String? confirmText;
  final IconData icon;

  @override
  State<AppConfirmDeleteDialog> createState() => _AppConfirmDeleteDialogState();
}

class _AppConfirmDeleteDialogState extends State<AppConfirmDeleteDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.lg),
          vertical: responsive.value(AppSpacing.lg),
        ),
        backgroundColor: AppColors.transparent,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: responsive.contentMaxWidth(320),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: theme.modalBorderColor,
                      width: responsive.value(
                        3,
                        minScale: 0.94,
                        maxScale: 1.04,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.22),
                        blurRadius: 26,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.value(AppSpacing.lg),
                      vertical: responsive.value(24, minScale: 0.94),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _DeleteIcon(icon: widget.icon),
                        SizedBox(height: responsive.value(AppSpacing.md)),
                        Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: responsive.text(22),
                            fontVariations: AppTheme.medium,
                          ),
                        ),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        Text(
                          widget.message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(
                              alpha: 0.78,
                            ),
                            height: 1.15,
                            fontVariations: AppTheme.expandedRegular,
                          ),
                        ),
                        SizedBox(height: responsive.value(AppSpacing.xl)),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: responsive.value(
                                  42,
                                  minScale: 0.94,
                                  maxScale: 1.04,
                                ),
                                child: AppGlassButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : () => Navigator.of(context).pop(),
                                  width: 130,
                                  height: 42,
                                  borderRadius: 12,
                                  padding: EdgeInsets.zero,
                                  isPrimary: false,
                                  label: widget.cancelText ?? l10n.cancel,
                                ),
                              ),
                            ),
                            SizedBox(width: responsive.value(AppSpacing.md)),
                            Expanded(
                              child: SizedBox(
                                height: responsive.value(
                                  42,
                                  minScale: 0.94,
                                  maxScale: 1.04,
                                ),
                                child: AppGlassButton(
                                  onPressed: _isSubmitting ? null : _confirm,
                                  width: 130,
                                  height: 42,
                                  borderRadius: 12,
                                  padding: EdgeInsets.zero,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_isSubmitting) ...[
                                          AppLoadingOverlay(
                                            size: responsive.icon(18),
                                            fullScreen: false,
                                          ),
                                          SizedBox(
                                            width: responsive.value(
                                              AppSpacing.xs,
                                            ),
                                          ),
                                        ],
                                        Text(
                                          widget.confirmText ?? l10n.delete,
                                          maxLines: 1,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: colorScheme.primary,
                                                fontSize: responsive.text(20),
                                                fontVariations:
                                                    AppTheme.expandedRegular,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm() async {
    setState(() => _isSubmitting = true);

    final shouldClose = await widget.onConfirm();

    if (!mounted) return;

    if (shouldClose) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _isSubmitting = false);
  }
}

class _DeleteIcon extends StatelessWidget {
  const _DeleteIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: responsive.value(58, minScale: 0.94, maxScale: 1.04),
      height: responsive.value(58, minScale: 0.94, maxScale: 1.04),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: colorScheme.primary, size: responsive.icon(32)),
    );
  }
}
