import 'dart:typed_data';

import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class HomeAwardFormData {
  const HomeAwardFormData({
    required this.title,
    required this.description,
    required this.year,
    required this.awardImageBytes,
    required this.awardImageFileName,
    required this.productImageBytes,
    required this.productImageFileName,
  });

  final String title;
  final String description;
  final int year;
  final Uint8List? awardImageBytes;
  final String? awardImageFileName;
  final Uint8List? productImageBytes;
  final String? productImageFileName;
}

class HomeAwardEditModal extends StatefulWidget {
  const HomeAwardEditModal({
    super.key,
    required this.title,
    required this.onConfirm,
    this.award,
  });

  final String title;
  final AwardModel? award;
  final Future<bool> Function(HomeAwardFormData data) onConfirm;

  @override
  State<HomeAwardEditModal> createState() => _HomeAwardEditModalState();
}

class _HomeAwardEditModalState extends State<HomeAwardEditModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _yearController;
  Uint8List? _awardImageBytes;
  String? _awardImageFileName;
  Uint8List? _productImageBytes;
  String? _productImageFileName;
  _AwardImageSlot? _pickingSlot;
  bool _isSubmitting = false;
  String? _error;

  bool get _isEditing => widget.award != null;

  @override
  void initState() {
    super.initState();
    final award = widget.award;
    _titleController = TextEditingController(text: award?.title ?? '');
    _descriptionController = TextEditingController(
      text: award?.description ?? '',
    );
    _yearController = TextEditingController(
      text: award?.year?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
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
            maxWidth: responsive.contentMaxWidth(342),
            maxHeight: responsive.height * 0.88,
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
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                responsive.value(AppSpacing.sm),
                responsive.value(AppSpacing.sm),
                responsive.value(AppSpacing.sm),
                responsive.value(AppSpacing.md),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ModalHeader(title: widget.title),
                    SizedBox(height: responsive.value(AppSpacing.lg)),
                    _AwardTextField(
                      controller: _titleController,
                      labelText: l10n.title,
                      validator: _requiredValidator(l10n.requiredTitle),
                      textInputAction: TextInputAction.next,
                    ),
                    _AwardTextField(
                      controller: _descriptionController,
                      labelText: l10n.description,
                      minLines: 3,
                      maxLines: 4,
                      validator: _requiredValidator(l10n.requiredDescription),
                      textInputAction: TextInputAction.newline,
                    ),
                    _AwardTextField(
                      controller: _yearController,
                      labelText: l10n.year,
                      keyboardType: TextInputType.number,
                      validator: _validateYear,
                      textInputAction: TextInputAction.done,
                    ),
                    _ImagePickerRow(
                      label: l10n.awardImage,
                      existingUrl: widget.award?.awardImage,
                      bytes: _awardImageBytes,
                      fileName: _awardImageFileName,
                      isPicking: _pickingSlot == _AwardImageSlot.award,
                      onTap: () => _pickImage(_AwardImageSlot.award),
                    ),
                    SizedBox(height: responsive.value(AppSpacing.md)),
                    _ImagePickerRow(
                      label: l10n.productImage,
                      existingUrl: widget.award?.productImage,
                      bytes: _productImageBytes,
                      fileName: _productImageFileName,
                      isPicking: _pickingSlot == _AwardImageSlot.product,
                      onTap: () => _pickImage(_AwardImageSlot.product),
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
                    SizedBox(height: responsive.value(AppSpacing.md)),
                    _ConfirmButton(isSubmitting: _isSubmitting, onTap: _submit),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? Function(String?) _requiredValidator(String message) {
    return (value) {
      if (value == null || value.trim().isEmpty) return message;
      return null;
    };
  }

  String? _validateYear(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return context.l10n.enterYear;

    final year = int.tryParse(text);
    if (year == null || year < 1900 || year > 2100) {
      return context.l10n.validYearRequired;
    }

    return null;
  }

  Future<void> _pickImage(_AwardImageSlot slot) async {
    if (_isSubmitting || _pickingSlot != null) return;
    final l10n = context.l10n;

    setState(() {
      _pickingSlot = slot;
      _error = null;
    });

    try {
      final result = await FilePicker.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );

      final file = result?.files.single;
      final bytes = file?.bytes;

      if (file == null) {
        _clearPicking();
        return;
      }

      if (bytes == null || bytes.isEmpty) {
        _showError(l10n.readSelectedImageError);
        return;
      }

      setState(() {
        if (slot == _AwardImageSlot.award) {
          _awardImageBytes = bytes;
          _awardImageFileName = file.name;
        } else {
          _productImageBytes = bytes;
          _productImageFileName = file.name;
        }

        _pickingSlot = null;
      });
    } catch (_) {
      _showError(l10n.selectImageError);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }

    setState(() => _error = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_isEditing &&
        (_awardImageBytes == null || _productImageBytes == null)) {
      setState(() {
        _error = context.l10n.awardImagesRequired;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final yearText = _yearController.text.trim();
    final shouldClose = await widget.onConfirm(
      HomeAwardFormData(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        year: int.parse(yearText),
        awardImageBytes: _awardImageBytes,
        awardImageFileName: _awardImageFileName,
        productImageBytes: _productImageBytes,
        productImageFileName: _productImageFileName,
      ),
    );

    if (!mounted) return;

    if (shouldClose) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _isSubmitting = false);
  }

  void _clearPicking() {
    if (!mounted) return;

    setState(() => _pickingSlot = null);
  }

  void _showError(String message) {
    if (!mounted) return;

    setState(() {
      _error = message;
      _pickingSlot = null;
    });
  }
}

enum _AwardImageSlot { award, product }

class _ImagePickerRow extends StatelessWidget {
  const _ImagePickerRow({
    required this.label,
    required this.existingUrl,
    required this.bytes,
    required this.fileName,
    required this.isPicking,
    required this.onTap,
  });

  final String label;
  final String? existingUrl;
  final Uint8List? bytes;
  final String? fileName;
  final bool isPicking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final hasImage = bytes != null || existingUrl != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Row(
          children: [
            _ImagePreview(bytes: bytes, existingUrl: existingUrl),
            SizedBox(width: responsive.value(AppSpacing.md)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: responsive.text(14),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  SizedBox(height: responsive.value(4)),
                  Text(
                    fileName ?? (hasImage ? l10n.currentImage : l10n.noImage),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.64),
                      fontVariations: AppTheme.expandedRegular,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            AppGlassCircleButton(
              semanticLabel: label,
              onTap: isPicking ? () {} : onTap,
              size: 42,
              showShadow: false,
              child: isPicking
                  ? AppLoadingOverlay(
                      size: responsive.icon(20),
                      fullScreen: false,
                    )
                  : Icon(EvaIcons.imageOutline, size: responsive.icon(24)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.bytes, required this.existingUrl});

  final Uint8List? bytes;
  final String? existingUrl;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final size = responsive.value(64, minScale: 0.94, maxScale: 1.04);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: size,
        height: size,
        child: ColoredBox(
          color: colorScheme.secondary.withValues(alpha: 0.34),
          child: _buildImage(context),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final responsive = context.responsive;

    if (bytes != null) {
      return Image.memory(bytes!, fit: BoxFit.cover);
    }

    if (existingUrl != null) {
      return AppCachedImage(
        url: existingUrl!,
        fit: BoxFit.cover,
        errorBuilder: _fallbackIcon,
      );
    }

    return Icon(
      EvaIcons.imageOutline,
      color: colorScheme.primary,
      size: responsive.icon(28),
    );
  }

  Widget _fallbackIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final responsive = context.responsive;

    return Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colorScheme.primary,
        size: responsive.icon(28),
      ),
    );
  }
}

class _AwardTextField extends StatelessWidget {
  const _AwardTextField({
    required this.controller,
    required this.labelText,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.md)),
      child: TextFormField(
        controller: controller,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        minLines: minLines,
        maxLines: maxLines,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontVariations: AppTheme.expandedRegular,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          alignLabelWithHint: maxLines > 1,
          fillColor: colorScheme.secondary.withValues(alpha: 0.30),
          filled: true,
          contentPadding: EdgeInsets.all(responsive.value(AppSpacing.md)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.24),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.16),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
          ),
        ),
      ),
    );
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

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.isSubmitting, required this.onTap});

  final bool isSubmitting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return AppGlassButton(
      onPressed: isSubmitting ? null : onTap,
      width: 166,
      height: 42,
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
              l10n.save,
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface,
                fontSize: responsive.text(16),
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.xs)),
            Icon(
              EvaIcons.saveOutline,
              color: colorScheme.primary,
              size: responsive.icon(20),
            ),
          ],
        ),
      ),
    );
  }
}
