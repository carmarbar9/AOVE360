import 'dart:typed_data';

import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class ShopProductFormData {
  const ShopProductFormData({
    required this.name,
    required this.description,
    required this.price,
    required this.imageBytes,
    required this.imageFileName,
    required this.type,
    required this.available,
    required this.isConfigurable,
    required this.configurationSlots,
    required this.varietyNames,
  });

  final String name;
  final String description;
  final double price;
  final Uint8List? imageBytes;
  final String? imageFileName;
  final String type;
  final bool available;
  final bool isConfigurable;
  final int? configurationSlots;
  final List<String> varietyNames;
}

class ShopProductEditModal extends StatefulWidget {
  const ShopProductEditModal({
    super.key,
    required this.title,
    required this.onConfirm,
    this.product,
  });

  final String title;
  final ProductModel? product;
  final Future<bool> Function(ShopProductFormData data) onConfirm;

  @override
  State<ShopProductEditModal> createState() => _ShopProductEditModalState();
}

class _ShopProductEditModalState extends State<ShopProductEditModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late String _selectedType;
  late Set<String> _selectedVarietyNames;
  int? _configurationSlots;
  Uint8List? _imageBytes;
  String? _imageFileName;
  bool _available = true;
  bool _isConfigurable = false;
  bool _isPickingImage = false;
  bool _isSubmitting = false;
  String? _error;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(2),
    );
    _selectedType = _initialType(product?.type);
    _selectedVarietyNames = _initialVarietyNames(product);
    _available = product?.available ?? true;
    _isConfigurable = product?.isConfigurable ?? false;
    _configurationSlots = product?.configurationSlots ?? 2;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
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
                    _ProductTextField(
                      controller: _nameController,
                      labelText: l10n.name,
                      validator: _requiredValidator(l10n.requiredName),
                      textInputAction: TextInputAction.next,
                    ),
                    _ProductTextField(
                      controller: _priceController,
                      labelText: l10n.price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _priceValidator,
                      textInputAction: TextInputAction.next,
                    ),
                    _ProductTextField(
                      controller: _descriptionController,
                      labelText: l10n.description,
                      minLines: 3,
                      maxLines: 4,
                      validator: _requiredValidator(l10n.requiredDescription),
                      textInputAction: TextInputAction.newline,
                    ),
                    _ProductTypeSelect(
                      value: _selectedType,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _selectedType = value);
                      },
                    ),
                    _AvailabilitySelect(
                      value: _available,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _available = value);
                      },
                    ),
                    _ConfigurableSelect(
                      value: _isConfigurable,
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _isConfigurable = value);
                      },
                    ),
                    if (_isConfigurable) ...[
                      _ConfigurationSlotsSelect(
                        value: _configurationSlots ?? 2,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _configurationSlots = value);
                        },
                      ),
                      _ProductVarietyOptionsSelect(
                        selectedNames: _selectedVarietyNames,
                        onToggle: _toggleVariety,
                      ),
                    ],
                    _ImagePickerRow(
                      existingUrl: widget.product?.imageUrl,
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

  String? _priceValidator(String? value) {
    final price = _parsePrice(value);
    if (price == null) return context.l10n.validPriceRequired;
    if (price < 0) return context.l10n.priceCannotBeNegative;
    return null;
  }

  double? _parsePrice(String? value) {
    if (value == null) return null;

    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_isConfigurable && _selectedVarietyNames.isEmpty) {
      setState(() {
        _error = context.l10n.selectAtLeastOneVariety;
      });
      return;
    }

    if (!_isEditing && _imageBytes == null) {
      setState(() {
        _error = context.l10n.productImageRequired;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final shouldClose = await widget.onConfirm(
      ShopProductFormData(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: _parsePrice(_priceController.text)!,
        imageBytes: _imageBytes,
        imageFileName: _imageFileName,
        type: _selectedType,
        available: _available,
        isConfigurable: _isConfigurable,
        configurationSlots: _isConfigurable ? _configurationSlots : null,
        varietyNames: _isConfigurable
            ? _selectedVarietyNames.toList(growable: false)
            : const [],
      ),
    );

    if (!mounted) return;

    if (shouldClose) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _isSubmitting = false);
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

  String _initialType(String? productType) {
    final normalizedType = productType?.trim();
    if (normalizedType != null &&
        ShopProvider.productTypeOptions.contains(normalizedType)) {
      return normalizedType;
    }

    return ShopProvider.productTypeOptions.first;
  }

  Set<String> _initialVarietyNames(ProductModel? product) {
    if (product == null) return <String>{};

    return product.varieties
        .map((variety) => variety.name)
        .where(ShopProvider.configurableVarietyOptions.contains)
        .toSet();
  }

  void _toggleVariety(String varietyName) {
    setState(() {
      if (_selectedVarietyNames.contains(varietyName)) {
        _selectedVarietyNames = {..._selectedVarietyNames}..remove(varietyName);
      } else {
        _selectedVarietyNames = {..._selectedVarietyNames, varietyName};
      }
      _error = null;
    });
  }
}

class _ProductTypeSelect extends StatelessWidget {
  const _ProductTypeSelect({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ModalSelectField(
      label: l10n.type,
      value: value,
      onTap: () => _showTypeDialog(context),
    );
  }

  void _showTypeDialog(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _ModalSelectDialog<String>(
        title: l10n.productType,
        selectedValue: value,
        options: [
          for (final type in ShopProvider.productTypeOptions)
            _SelectOption(value: type, label: type),
        ],
        onSelected: (selectedValue) {
          onChanged(selectedValue);
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}

class _AvailabilitySelect extends StatelessWidget {
  const _AvailabilitySelect({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ModalSelectField(
      label: l10n.status,
      value: value ? l10n.available : l10n.soldOut,
      onTap: () => _showAvailabilityDialog(context),
    );
  }

  void _showAvailabilityDialog(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _ModalSelectDialog<bool>(
        title: l10n.productStatus,
        selectedValue: value,
        options: [
          _SelectOption(value: true, label: l10n.available),
          _SelectOption(value: false, label: l10n.soldOut),
        ],
        onSelected: (selectedValue) {
          onChanged(selectedValue);
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}

class _ConfigurableSelect extends StatelessWidget {
  const _ConfigurableSelect({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ModalSelectField(
      label: l10n.customization,
      value: value ? l10n.configurable : l10n.simple,
      onTap: () => _showConfigurableDialog(context),
    );
  }

  void _showConfigurableDialog(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _ModalSelectDialog<bool>(
        title: l10n.customization,
        selectedValue: value,
        options: [
          _SelectOption(value: false, label: l10n.simple),
          _SelectOption(value: true, label: l10n.configurable),
        ],
        onSelected: (selectedValue) {
          onChanged(selectedValue);
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}

class _ConfigurationSlotsSelect extends StatelessWidget {
  const _ConfigurationSlotsSelect({
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ModalSelectField(
      label: l10n.unitsToChoose,
      value: l10n.unitsCount(value),
      onTap: () => _showSlotsDialog(context),
    );
  }

  void _showSlotsDialog(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _ModalSelectDialog<int>(
        title: l10n.unitsToChoose,
        selectedValue: value,
        options: [
          _SelectOption(value: 2, label: l10n.unitsCount(2)),
          _SelectOption(value: 4, label: l10n.unitsCount(4)),
        ],
        onSelected: (selectedValue) {
          onChanged(selectedValue);
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}

class _ProductVarietyOptionsSelect extends StatelessWidget {
  const _ProductVarietyOptionsSelect({
    required this.selectedNames,
    required this.onToggle,
  });

  final Set<String> selectedNames;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.md)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.secondary.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.16),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.varieties,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: responsive.text(14),
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(AppSpacing.xs)),
              Wrap(
                spacing: responsive.value(AppSpacing.xs),
                runSpacing: responsive.value(AppSpacing.xs),
                children: [
                  for (final variety in ShopProvider.configurableVarietyOptions)
                    _VarietyOptionChip(
                      label: variety,
                      isSelected: selectedNames.contains(variety),
                      onTap: () => onToggle(variety),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VarietyOptionChip extends StatelessWidget {
  const _VarietyOptionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.sm),
            vertical: responsive.value(8, minScale: 0.92),
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary.withValues(alpha: 0.16)
                : colorScheme.surface.withValues(alpha: 0.66),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.54)
                  : colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected
                    ? EvaIcons.checkmarkCircle2
                    : EvaIcons.plusCircleOutline,
                color: colorScheme.primary,
                size: responsive.icon(16),
              ),
              SizedBox(width: responsive.value(4, minScale: 0.90)),
              Text(
                label,
                maxLines: 1,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: responsive.text(12),
                  fontVariations: isSelected
                      ? AppTheme.medium
                      : AppTheme.expandedRegular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalSelectField extends StatelessWidget {
  const _ModalSelectField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.md)),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.secondary.withValues(alpha: 0.30),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.16),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.value(AppSpacing.md),
                vertical: responsive.value(10, minScale: 0.92),
              ),
              child: Row(
                children: [
                  Container(
                    width: responsive.value(5, minScale: 0.90),
                    height: responsive.value(32, minScale: 0.90),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(
                              alpha: 0.68,
                            ),
                            fontVariations: AppTheme.expandedRegular,
                          ),
                        ),
                        SizedBox(height: responsive.value(2, minScale: 0.90)),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontVariations: AppTheme.medium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Container(
                    width: responsive.value(30, minScale: 0.94),
                    height: responsive.value(30, minScale: 0.94),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      EvaIcons.chevronDown,
                      color: colorScheme.primary,
                      size: responsive.icon(20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectOption<T> {
  const _SelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

class _ModalSelectDialog<T> extends StatelessWidget {
  const _ModalSelectDialog({
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final String title;
  final List<_SelectOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.lg),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(330)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: responsive.text(21),
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        EvaIcons.closeCircleOutline,
                        color: colorScheme.primary,
                        size: responsive.icon(30),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: responsive.value(AppSpacing.xs)),
                for (final option in options)
                  _ModalSelectOptionTile<T>(
                    option: option,
                    isSelected: option.value == selectedValue,
                    onTap: () => onSelected(option.value),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModalSelectOptionTile<T> extends StatelessWidget {
  const _ModalSelectOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _SelectOption<T> option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.xs)),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.12)
                  : colorScheme.secondary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.44)
                    : colorScheme.primary.withValues(alpha: 0.10),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.value(AppSpacing.sm),
                vertical: responsive.value(9, minScale: 0.92),
              ),
              child: Row(
                children: [
                  ClipPath(
                    clipper: const _SelectOptionMarkerClipper(),
                    child: SizedBox(
                      width: responsive.value(18, minScale: 0.92),
                      height: responsive.value(28, minScale: 0.92),
                      child: ColoredBox(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.primary.withValues(alpha: 0.30),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: Text(
                      option.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(14),
                        fontVariations: isSelected
                            ? AppTheme.medium
                            : AppTheme.expandedRegular,
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  AnimatedOpacity(
                    opacity: isSelected ? 1 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      EvaIcons.checkmarkCircle2,
                      color: colorScheme.primary,
                      size: responsive.icon(22),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectOptionMarkerClipper extends CustomClipper<Path> {
  const _SelectOptionMarkerClipper();

  @override
  Path getClip(Size size) {
    final slant = size.width * 0.48;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - slant, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _SelectOptionMarkerClipper oldClipper) {
    return false;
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
                    l10n.productImage,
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
              semanticLabel: l10n.selectProductImage,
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

class _ProductTextField extends StatelessWidget {
  const _ProductTextField({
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
