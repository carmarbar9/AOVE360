import 'dart:typed_data';

import 'package:aove360/data/models/entities/recipe_model.dart';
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

class AcademyRecipeFormData {
  const AcademyRecipeFormData({
    required this.title,
    required this.description,
    required this.oilRecommendation,
    required this.ingredients,
    required this.preparation,
    required this.imageBytes,
    required this.imageFileName,
  });

  final String title;
  final String description;
  final String oilRecommendation;
  final String ingredients;
  final String preparation;
  final Uint8List? imageBytes;
  final String? imageFileName;
}

class AcademyRecipeEditModal extends StatefulWidget {
  const AcademyRecipeEditModal({
    super.key,
    required this.title,
    required this.onConfirm,
    this.recipe,
  });

  final String title;
  final RecipeModel? recipe;
  final Future<bool> Function(AcademyRecipeFormData data) onConfirm;

  @override
  State<AcademyRecipeEditModal> createState() => _AcademyRecipeEditModalState();
}

class _AcademyRecipeEditModalState extends State<AcademyRecipeEditModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _oilController;
  late final TextEditingController _ingredientsController;
  late final TextEditingController _preparationController;
  Uint8List? _imageBytes;
  String? _imageFileName;
  bool _isPickingImage = false;
  bool _isSubmitting = false;
  String? _error;

  bool get _isEditing => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    _titleController = TextEditingController(text: recipe?.title ?? '');
    _descriptionController = TextEditingController(
      text: recipe?.description ?? '',
    );
    _oilController = TextEditingController(
      text: recipe?.oilRecommendation ?? '',
    );
    _ingredientsController = TextEditingController(
      text: recipe?.ingredients ?? '',
    );
    _preparationController = TextEditingController(
      text: recipe?.preparation ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _oilController.dispose();
    _ingredientsController.dispose();
    _preparationController.dispose();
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
                    _RecipeTextField(
                      controller: _titleController,
                      labelText: l10n.title,
                      validator: _requiredValidator(l10n.requiredTitle),
                      textInputAction: TextInputAction.next,
                    ),
                    _RecipeTextField(
                      controller: _descriptionController,
                      labelText: l10n.description,
                      minLines: 2,
                      maxLines: 3,
                      validator: _requiredValidator(l10n.requiredDescription),
                      textInputAction: TextInputAction.newline,
                    ),
                    _RecipeTextField(
                      controller: _oilController,
                      labelText: l10n.oilRecommendation,
                      minLines: 2,
                      maxLines: 3,
                      validator: _requiredValidator(
                        l10n.requiredOilRecommendation,
                      ),
                      textInputAction: TextInputAction.newline,
                    ),
                    _RecipeTextField(
                      controller: _ingredientsController,
                      labelText: l10n.ingredients,
                      hintText: l10n.ingredientsHint,
                      minLines: 3,
                      maxLines: 4,
                      validator: _requiredValidator(l10n.requiredIngredients),
                      textInputAction: TextInputAction.newline,
                    ),
                    _RecipeTextField(
                      controller: _preparationController,
                      labelText: l10n.preparation,
                      hintText: l10n.preparationHint,
                      minLines: 3,
                      maxLines: 5,
                      validator: _requiredValidator(l10n.requiredPreparation),
                      textInputAction: TextInputAction.newline,
                    ),
                    _ImagePickerRow(
                      existingUrl: widget.recipe?.imageUrl,
                      bytes: _imageBytes,
                      fileName: _imageFileName,
                      isPicking: _isPickingImage,
                      onTap: _pickImage,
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

  Future<void> _pickImage() async {
    if (_isSubmitting || _isPickingImage) return;

    final l10n = context.l10n;

    setState(() {
      _isPickingImage = true;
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
        _imageBytes = bytes;
        _imageFileName = file.name;
        _isPickingImage = false;
      });
    } catch (_) {
      _showError(l10n.selectImageError);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!_isEditing && _imageBytes == null) {
      setState(() {
        _error = context.l10n.recipeImageRequired;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final shouldClose = await widget.onConfirm(
      AcademyRecipeFormData(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        oilRecommendation: _oilController.text.trim(),
        ingredients: _ingredientsController.text.trim(),
        preparation: _preparationController.text.trim(),
        imageBytes: _imageBytes,
        imageFileName: _imageFileName,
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

    setState(() => _isPickingImage = false);
  }

  void _showError(String message) {
    if (!mounted) return;

    setState(() {
      _error = message;
      _isPickingImage = false;
    });
  }
}

class _ImagePickerRow extends StatelessWidget {
  const _ImagePickerRow({
    required this.existingUrl,
    required this.bytes,
    required this.fileName,
    required this.isPicking,
    required this.onTap,
  });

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
                    context.l10n.recipeImage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: responsive.text(14),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  SizedBox(height: responsive.value(4)),
                  Text(
                    fileName ??
                        (hasImage
                            ? context.l10n.currentImage
                            : context.l10n.noImage),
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
              semanticLabel: context.l10n.selectRecipeImage,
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

class _RecipeTextField extends StatelessWidget {
  const _RecipeTextField({
    required this.controller,
    required this.labelText,
    this.hintText,
    this.validator,
    this.textInputAction,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final String? Function(String?)? validator;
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
        textInputAction: textInputAction,
        minLines: minLines,
        maxLines: maxLines,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontVariations: AppTheme.expandedRegular,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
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
              context.l10n.save,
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
