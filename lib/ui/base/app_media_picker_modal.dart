import 'dart:typed_data';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

enum AppPickedMediaType { image, video }

class AppPickedMediaResult {
  const AppPickedMediaResult({
    required this.bytes,
    required this.fileName,
    required this.type,
    this.extension,
  });

  final Uint8List bytes;
  final String fileName;
  final String? extension;
  final AppPickedMediaType type;
}

class AppMediaPickerModal extends StatefulWidget {
  const AppMediaPickerModal({
    super.key,
    required this.title,
    required this.onConfirm,
  });

  final String title;
  final Future<bool> Function(AppPickedMediaResult result) onConfirm;

  @override
  State<AppMediaPickerModal> createState() => _AppMediaPickerModalState();
}

class _AppMediaPickerModalState extends State<AppMediaPickerModal> {
  AppPickedMediaType? _submittingType;
  String? _error;

  bool get _isSubmitting => _submittingType != null;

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
          horizontal: responsive.value(AppSpacing.md),
          vertical: responsive.value(AppSpacing.lg),
        ),
        backgroundColor: AppColors.transparent,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(330),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.modalBorderColor,
                width: responsive.value(4, minScale: 0.94, maxScale: 1.04),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.value(AppSpacing.sm),
                responsive.value(AppSpacing.sm),
                responsive.value(AppSpacing.sm),
                responsive.value(AppSpacing.md),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModalHeader(title: widget.title),
                  SizedBox(height: responsive.value(AppSpacing.lg)),
                  _PickerActionButton(
                    label: l10n.image,
                    icon: EvaIcons.imageOutline,
                    isSubmitting: _submittingType == AppPickedMediaType.image,
                    isDisabled: _isSubmitting,
                    onTap: () => _pickMedia(AppPickedMediaType.image),
                  ),
                  SizedBox(height: responsive.value(AppSpacing.md)),
                  _PickerActionButton(
                    label: l10n.video,
                    icon: EvaIcons.videoOutline,
                    isSubmitting: _submittingType == AppPickedMediaType.video,
                    isDisabled: _isSubmitting,
                    onTap: () => _pickMedia(AppPickedMediaType.video),
                  ),
                  if (_error != null) ...[
                    SizedBox(height: responsive.value(AppSpacing.md)),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickMedia(AppPickedMediaType type) async {
    if (_isSubmitting) return;
    final l10n = context.l10n;

    setState(() {
      _submittingType = type;
      _error = null;
    });

    try {
      final result = await FilePicker.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: switch (type) {
          AppPickedMediaType.image => const ['jpg', 'jpeg', 'png', 'webp'],
          AppPickedMediaType.video => const ['mp4', 'mov', 'webm'],
        },
        withData: true,
      );

      final file = result?.files.single;
      final bytes = file?.bytes;

      if (file == null) {
        _clearSubmitting();
        return;
      }

      if (bytes == null || bytes.isEmpty) {
        _showError(l10n.selectedFileReadError);
        return;
      }

      final shouldClose = await widget.onConfirm(
        AppPickedMediaResult(
          bytes: bytes,
          fileName: file.name,
          extension: file.extension,
          type: type,
        ),
      );

      if (!mounted) return;

      if (shouldClose) {
        Navigator.of(context).pop();
        return;
      }

      _clearSubmitting();
    } catch (_) {
      _showError(l10n.selectedFileError);
    }
  }

  void _showError(String message) {
    if (!mounted) return;

    setState(() {
      _error = message;
      _submittingType = null;
    });
  }

  void _clearSubmitting() {
    if (!mounted) return;

    setState(() {
      _submittingType = null;
    });
  }
}

class _ModalHeader extends StatelessWidget {
  const _ModalHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(22),
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(4, minScale: 0.94)),
              Container(
                width: responsive.value(138, minScale: 0.90, maxScale: 1.04),
                height: responsive.value(5, minScale: 0.94, maxScale: 1.04),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.70),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          child: SizedBox(
            width: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            height: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              alignment: Alignment.topRight,
              icon: Icon(
                EvaIcons.closeCircleOutline,
                color: colorScheme.primary,
                size: responsive.icon(34),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PickerActionButton extends StatelessWidget {
  const _PickerActionButton({
    required this.label,
    required this.icon,
    required this.isSubmitting,
    required this.isDisabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSubmitting;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return AppGlassButton(
      onPressed: isDisabled ? null : onTap,
      width: 220,
      height: 46,
      borderRadius: 99,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSubmitting) ...[
              AppLoadingOverlay(size: responsive.icon(18), fullScreen: false),
              SizedBox(width: responsive.value(AppSpacing.xs)),
            ],
            Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface,
                fontSize: responsive.text(16),
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Icon(icon, color: colorScheme.primary, size: responsive.icon(22)),
          ],
        ),
      ),
    );
  }
}
