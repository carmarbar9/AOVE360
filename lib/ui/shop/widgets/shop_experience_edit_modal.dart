import 'dart:typed_data';

import 'package:aove360/data/models/entities/experience_image_upload_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/experience_schedule.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ShopExperienceFormData {
  const ShopExperienceFormData({
    required this.name,
    required this.description,
    required this.location,
    required this.durationMinutes,
    required this.price,
    required this.minPeople,
    required this.maxPeople,
    required this.retainedMediaIds,
    required this.newImages,
    required this.dates,
  });

  final String name;
  final String description;
  final String location;
  final int durationMinutes;
  final double price;
  final int minPeople;
  final int maxPeople;
  final List<String> retainedMediaIds;
  final List<ExperienceImageUploadModel> newImages;
  final List<DateTime> dates;
}

class ShopExperienceEditModal extends StatefulWidget {
  const ShopExperienceEditModal({
    super.key,
    required this.title,
    required this.onConfirm,
    this.experience,
  });

  final String title;
  final ExperienceModel? experience;
  final Future<bool> Function(ShopExperienceFormData data) onConfirm;

  @override
  State<ShopExperienceEditModal> createState() =>
      _ShopExperienceEditModalState();
}

class _ShopExperienceEditModalState extends State<ShopExperienceEditModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;
  late final TextEditingController _minPeopleController;
  late final TextEditingController _maxPeopleController;
  late List<_ExperienceImageDraft> _images;
  late List<DateTime> _dates;
  bool _isPickingImages = false;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final experience = widget.experience;
    _nameController = TextEditingController(text: experience?.name ?? '');
    _descriptionController = TextEditingController(
      text: experience?.description ?? '',
    );
    _locationController = TextEditingController(
      text: experience?.location ?? '',
    );
    _priceController = TextEditingController(
      text: experience == null ? '' : experience.price.toStringAsFixed(2),
    );
    _durationController = TextEditingController(
      text: (experience?.durationMinutes ?? 60).toString(),
    );
    _minPeopleController = TextEditingController(
      text: (experience?.minPeople ?? 5).toString(),
    );
    _maxPeopleController = TextEditingController(
      text: (experience?.maxPeople ?? 15).toString(),
    );
    _images = [
      if (experience != null)
        for (final media in experience.media)
          _ExperienceImageDraft.existing(id: media.id, url: media.url),
      if (experience != null && experience.media.isEmpty)
        _ExperienceImageDraft.existing(
          id: 'legacy-image',
          url: experience.imageUrl,
        ),
    ];
    _dates = [
      if (experience != null)
        for (final date in experience.dates) date.dateTime,
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _minPeopleController.dispose();
    _maxPeopleController.dispose();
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
            maxWidth: responsive.contentMaxWidth(354),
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
                    _ExperienceTextField(
                      controller: _nameController,
                      labelText: l10n.name,
                      validator: _requiredValidator(l10n.requiredName),
                      textInputAction: TextInputAction.next,
                    ),
                    _ExperienceTextField(
                      controller: _descriptionController,
                      labelText: l10n.description,
                      minLines: 3,
                      maxLines: 5,
                      validator: _requiredValidator(l10n.requiredDescription),
                      textInputAction: TextInputAction.newline,
                    ),
                    _ExperienceTextField(
                      controller: _priceController,
                      labelText: l10n.pricePerPerson,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _priceValidator,
                      textInputAction: TextInputAction.next,
                    ),
                    _ExperienceTextField(
                      controller: _locationController,
                      labelText: l10n.googleMapsLink,
                      validator: _mapsUrlValidator,
                      textInputAction: TextInputAction.next,
                    ),
                    _ExperienceTextField(
                      controller: _durationController,
                      labelText: l10n.durationMinutes,
                      keyboardType: TextInputType.number,
                      validator: _durationValidator,
                      textInputAction: TextInputAction.next,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _ExperienceTextField(
                            controller: _minPeopleController,
                            labelText: l10n.minPeople,
                            keyboardType: TextInputType.number,
                            validator: _peopleValidator,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        SizedBox(width: responsive.value(AppSpacing.sm)),
                        Expanded(
                          child: _ExperienceTextField(
                            controller: _maxPeopleController,
                            labelText: l10n.maxPeople,
                            keyboardType: TextInputType.number,
                            validator: _peopleValidator,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    _ImagesSection(
                      images: _images,
                      isPicking: _isPickingImages,
                      onAdd: _pickImages,
                      onRemove: _removeImage,
                    ),
                    SizedBox(height: responsive.value(AppSpacing.md)),
                    _DatesSection(
                      dates: _dates,
                      onAdd: _pickDate,
                      onRemove: _removeDate,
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

  String? _durationValidator(String? value) {
    final duration = int.tryParse(value?.trim() ?? '');
    if (duration == null) return context.l10n.invalidDurationRequired;
    if (duration <= 0) return context.l10n.durationMustBePositive;
    return null;
  }

  String? _peopleValidator(String? value) {
    final people = int.tryParse(value?.trim() ?? '');
    if (people == null) return context.l10n.invalidValue;
    if (people <= 0) return context.l10n.valueMustBePositive;
    return null;
  }

  String? _mapsUrlValidator(String? value) {
    final rawValue = value?.trim() ?? '';
    if (rawValue.isEmpty) return context.l10n.googleMapsLinkRequired;
    if (!_isGoogleMapsUrl(rawValue)) {
      return context.l10n.validGoogleMapsLinkRequired;
    }

    return null;
  }

  double? _parsePrice(String? value) {
    if (value == null) return null;

    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  bool _isGoogleMapsUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme) return false;
    if (uri.scheme != 'https' && uri.scheme != 'http') return false;

    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();

    return host == 'maps.app.goo.gl' ||
        host == 'maps.google.com' ||
        (host == 'goo.gl' && path.startsWith('/maps')) ||
        (host.endsWith('google.com') && path.contains('/maps'));
  }

  Future<void> _pickImages() async {
    if (_isSubmitting || _isPickingImages) return;
    final l10n = context.l10n;

    setState(() {
      _isPickingImages = true;
      _error = null;
    });

    try {
      final result = await FilePicker.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );

      final files = result?.files ?? const [];
      if (files.isEmpty) {
        _clearPicking();
        return;
      }

      final drafts = <_ExperienceImageDraft>[];
      for (final file in files) {
        final bytes = file.bytes;
        if (bytes == null || bytes.isEmpty) {
          _showError(l10n.readOneImageError);
          return;
        }
        drafts.add(
          _ExperienceImageDraft.newImage(bytes: bytes, fileName: file.name),
        );
      }

      setState(() {
        _images = [..._images, ...drafts];
        _isPickingImages = false;
      });
    } catch (_) {
      _showError(l10n.selectImagesError);
    }
  }

  Future<void> _pickDate() async {
    if (_isSubmitting) return;
    final l10n = context.l10n;
    final durationMinutes = int.tryParse(_durationController.text.trim());
    if (durationMinutes == null || durationMinutes <= 0) {
      setState(() => _error = l10n.validDurationBeforeDates);
      return;
    }

    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(now.year + 3);
    final initialDate = _firstSelectableDate(
      firstDate: firstDate,
      lastDate: lastDate,
      durationMinutes: durationMinutes,
    );
    if (initialDate == null) {
      setState(() => _error = l10n.noAvailableDates);
      return;
    }

    final date = await showDatePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: initialDate,
      selectableDayPredicate: (day) => _timeSlotsForDate(
        date: day,
        durationMinutes: durationMinutes,
      ).any((slot) => slot.isAvailable),
    );
    if (date == null || !mounted) return;

    final availableSlots = _timeSlotsForDate(
      date: date,
      durationMinutes: durationMinutes,
    ).where((slot) => slot.isAvailable).toList(growable: false);
    if (availableSlots.isEmpty) {
      setState(() => _error = l10n.noAvailableTimesForDay);
      return;
    }

    final selected = await showDialog<DateTime>(
      context: context,
      builder: (_) => _AvailableTimeDialog(
        date: date,
        slots: _timeSlotsForDate(date: date, durationMinutes: durationMinutes),
        durationMinutes: durationMinutes,
      ),
    );
    if (selected == null) return;
    if (!selected.isAfter(DateTime.now())) {
      setState(() => _error = l10n.noAvailableTimesForDay);
      return;
    }

    setState(() {
      _dates = [..._dates, selected]..sort();
      _error = null;
    });
  }

  DateTime? _firstSelectableDate({
    required DateTime firstDate,
    required DateTime lastDate,
    required int durationMinutes,
  }) {
    return ExperienceSchedule.firstSelectableDate(
      firstDate: firstDate,
      lastDate: lastDate,
      durationMinutes: durationMinutes,
      existingDates: _dates,
    );
  }

  List<ExperienceTimeSlotOption> _timeSlotsForDate({
    required DateTime date,
    required int durationMinutes,
  }) {
    return ExperienceSchedule.timeSlotsForDate(
      date: date,
      durationMinutes: durationMinutes,
      existingDates: _dates,
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_images.isEmpty) {
      setState(() => _error = context.l10n.selectAtLeastOneImage);
      return;
    }
    final minPeople = int.parse(_minPeopleController.text.trim());
    final maxPeople = int.parse(_maxPeopleController.text.trim());
    if (maxPeople < minPeople) {
      setState(() => _error = context.l10n.maxPeopleMustBeAtLeastMin);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final shouldClose = await widget.onConfirm(
      ShopExperienceFormData(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        durationMinutes: int.parse(_durationController.text.trim()),
        price: _parsePrice(_priceController.text)!,
        minPeople: minPeople,
        maxPeople: maxPeople,
        retainedMediaIds: _images
            .where((image) => image.id != null && image.id != 'legacy-image')
            .map((image) => image.id!)
            .toList(growable: false),
        newImages: _images
            .where((image) => image.bytes != null && image.fileName != null)
            .map(
              (image) => ExperienceImageUploadModel(
                bytes: image.bytes!,
                fileName: image.fileName!,
              ),
            )
            .toList(growable: false),
        dates: _dates,
      ),
    );

    if (!mounted) return;

    if (shouldClose) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _isSubmitting = false);
  }

  void _removeImage(_ExperienceImageDraft image) {
    setState(() {
      _images = _images.where((item) => item != image).toList(growable: false);
      _error = null;
    });
  }

  void _removeDate(DateTime date) {
    setState(() {
      _dates = _dates.where((item) => item != date).toList(growable: false);
      _error = null;
    });
  }

  void _clearPicking() {
    if (!mounted) return;

    setState(() => _isPickingImages = false);
  }

  void _showError(String message) {
    if (!mounted) return;

    setState(() {
      _error = message;
      _isPickingImages = false;
    });
  }
}

class _ExperienceImageDraft {
  const _ExperienceImageDraft._({
    required this.id,
    required this.url,
    required this.bytes,
    required this.fileName,
  });

  factory _ExperienceImageDraft.existing({
    required String id,
    required String url,
  }) {
    return _ExperienceImageDraft._(
      id: id,
      url: url,
      bytes: null,
      fileName: null,
    );
  }

  factory _ExperienceImageDraft.newImage({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _ExperienceImageDraft._(
      id: null,
      url: null,
      bytes: bytes,
      fileName: fileName,
    );
  }

  final String? id;
  final String? url;
  final Uint8List? bytes;
  final String? fileName;
}

class _ImagesSection extends StatelessWidget {
  const _ImagesSection({
    required this.images,
    required this.isPicking,
    required this.onAdd,
    required this.onRemove,
  });

  final List<_ExperienceImageDraft> images;
  final bool isPicking;
  final VoidCallback onAdd;
  final ValueChanged<_ExperienceImageDraft> onRemove;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.imageCarousel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: responsive.text(14),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ),
                AppGlassCircleButton(
                  semanticLabel: l10n.addImages,
                  onTap: isPicking ? () {} : onAdd,
                  size: 40,
                  showShadow: false,
                  child: isPicking
                      ? AppLoadingOverlay(
                          size: responsive.icon(18),
                          fullScreen: false,
                        )
                      : Icon(EvaIcons.imageOutline, size: responsive.icon(22)),
                ),
              ],
            ),
            SizedBox(height: responsive.value(AppSpacing.sm)),
            if (images.isEmpty)
              Text(
                l10n.noImages,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.62),
                  fontVariations: AppTheme.expandedRegular,
                ),
              )
            else
              SizedBox(
                height: responsive.value(78, minScale: 0.92, maxScale: 1.04),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, __) =>
                      SizedBox(width: responsive.value(AppSpacing.xs)),
                  itemBuilder: (context, index) => _ImageDraftTile(
                    image: images[index],
                    onRemove: () => onRemove(images[index]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ImageDraftTile extends StatelessWidget {
  const _ImageDraftTile({required this.image, required this.onRemove});

  final _ExperienceImageDraft image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: responsive.value(86, minScale: 0.92),
            height: responsive.value(78, minScale: 0.92),
            child: ColoredBox(
              color: colorScheme.secondary.withValues(alpha: 0.34),
              child: image.bytes != null
                  ? Image.memory(image.bytes!, fit: BoxFit.cover)
                  : AppCachedImage(url: image.url!, fit: BoxFit.cover),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.86),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  EvaIcons.closeCircleOutline,
                  color: colorScheme.error,
                  size: responsive.icon(20),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DatesSection extends StatelessWidget {
  const _DatesSection({
    required this.dates,
    required this.onAdd,
    required this.onRemove,
  });

  final List<DateTime> dates;
  final VoidCallback onAdd;
  final ValueChanged<DateTime> onRemove;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.visitDates,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: responsive.text(14),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ),
                AppGlassCircleButton(
                  semanticLabel: l10n.addDate,
                  onTap: onAdd,
                  size: 40,
                  showShadow: false,
                  child: Icon(
                    Icons.event_available_outlined,
                    size: responsive.icon(22),
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.value(AppSpacing.sm)),
            if (dates.isEmpty)
              Text(
                l10n.noDates,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.62),
                  fontVariations: AppTheme.expandedRegular,
                ),
              )
            else
              Wrap(
                spacing: responsive.value(AppSpacing.xs),
                runSpacing: responsive.value(AppSpacing.xs),
                children: [
                  for (final date in dates)
                    _DateChip(
                      label: formatter.format(date),
                      onRemove: () => onRemove(date),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.only(
        left: responsive.value(AppSpacing.sm),
        right: responsive.value(4),
        top: responsive.value(5, minScale: 0.90),
        bottom: responsive.value(5, minScale: 0.90),
      ),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: responsive.text(11),
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(width: responsive.value(4)),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              EvaIcons.closeCircleOutline,
              color: colorScheme.error,
              size: responsive.icon(18),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailableTimeDialog extends StatelessWidget {
  const _AvailableTimeDialog({
    required this.date,
    required this.slots,
    required this.durationMinutes,
  });

  final DateTime date;
  final List<ExperienceTimeSlotOption> slots;
  final int durationMinutes;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dayFormatter = DateFormat('dd/MM/yyyy');
    final timeFormatter = DateFormat('HH:mm');
    final availableCount = slots.where((slot) => slot.isAvailable).length;
    final l10n = context.l10n;
    final durationLabel = durationMinutes < 60
        ? '$durationMinutes min'
        : '${durationMinutes ~/ 60} h${durationMinutes % 60 == 0 ? '' : ' ${durationMinutes % 60} min'}';
    final isDark = theme.brightness == Brightness.dark;
    final headerStart = Color.lerp(
      colorScheme.primary,
      colorScheme.surface,
      isDark ? 0.18 : 0.04,
    )!;
    final headerEnd = Color.lerp(
      colorScheme.primary,
      colorScheme.surface,
      isDark ? 0.54 : 0.32,
    )!;
    final headerForeground = colorScheme.onPrimary;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.lg),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsive.contentMaxWidth(330),
          maxHeight: responsive.height * 0.72,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.18),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.24),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [headerStart, headerEnd],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      responsive.value(AppSpacing.md),
                      responsive.value(AppSpacing.md),
                      responsive.value(AppSpacing.sm),
                      responsive.value(AppSpacing.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: responsive.value(46, minScale: 0.94),
                          height: responsive.value(46, minScale: 0.94),
                          decoration: BoxDecoration(
                            color: headerForeground.withValues(alpha: 0.13),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: headerForeground.withValues(alpha: 0.20),
                            ),
                          ),
                          child: Icon(
                            Icons.schedule_outlined,
                            color: headerForeground,
                            size: responsive.icon(24),
                          ),
                        ),
                        SizedBox(width: responsive.value(AppSpacing.sm)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.selectShift,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: headerForeground,
                                  fontSize: responsive.text(21),
                                  fontVariations: AppTheme.medium,
                                ),
                              ),
                              SizedBox(height: responsive.value(6)),
                              Wrap(
                                spacing: responsive.value(AppSpacing.xs),
                                runSpacing: responsive.value(AppSpacing.xs),
                                children: [
                                  _TimeMetaPill(
                                    icon: Icons.event_outlined,
                                    label: dayFormatter.format(date),
                                    isInverted: true,
                                  ),
                                  _TimeMetaPill(
                                    icon: Icons.timelapse_outlined,
                                    label: durationLabel,
                                    isInverted: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            EvaIcons.closeCircleOutline,
                            color: headerForeground,
                            size: responsive.icon(30),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    responsive.value(AppSpacing.md),
                    responsive.value(AppSpacing.md),
                    responsive.value(AppSpacing.md),
                    responsive.value(AppSpacing.sm),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: responsive.value(178, minScale: 0.94),
                      ),
                      child: _TimeSummaryTile(
                        icon: Icons.event_available_outlined,
                        label: l10n.availableSlots,
                        value:
                            '$availableCount/${l10n.shiftCount(slots.length)}',
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      responsive.value(AppSpacing.md),
                      0,
                      responsive.value(AppSpacing.md),
                      responsive.value(AppSpacing.md),
                    ),
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: responsive.isSmallPhone ? 2 : 3,
                        mainAxisSpacing: responsive.value(AppSpacing.sm),
                        crossAxisSpacing: responsive.value(AppSpacing.sm),
                        childAspectRatio: 1.42,
                      ),
                      itemCount: slots.length,
                      itemBuilder: (context, index) {
                        final slot = slots[index];

                        return _AvailableTimeOption(
                          startLabel: timeFormatter.format(slot.start),
                          endLabel: timeFormatter.format(slot.end),
                          isAvailable: slot.isAvailable,
                          onTap: slot.isAvailable
                              ? () => Navigator.of(context).pop(slot.start)
                              : null,
                        );
                      },
                    ),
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

class _TimeMetaPill extends StatelessWidget {
  const _TimeMetaPill({
    required this.icon,
    required this.label,
    this.isInverted = false,
  });

  final IconData icon;
  final String label;
  final bool isInverted;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.xs),
        vertical: responsive.value(4, minScale: 0.90),
      ),
      decoration: BoxDecoration(
        color: isInverted
            ? colorScheme.onPrimary.withValues(alpha: 0.13)
            : colorScheme.surface.withValues(alpha: 0.66),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isInverted
              ? colorScheme.onPrimary.withValues(alpha: 0.18)
              : colorScheme.primary.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isInverted ? colorScheme.onPrimary : colorScheme.primary,
            size: responsive.icon(13),
          ),
          SizedBox(width: responsive.value(4, minScale: 0.90)),
          Text(
            label,
            maxLines: 1,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isInverted ? colorScheme.onPrimary : null,
              fontSize: responsive.text(10),
              fontVariations: AppTheme.medium,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeSummaryTile extends StatelessWidget {
  const _TimeSummaryTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.sm),
          vertical: responsive.value(8, minScale: 0.92),
        ),
        child: Row(
          children: [
            Container(
              width: responsive.value(30, minScale: 0.92),
              height: responsive.value(30, minScale: 0.92),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: colorScheme.primary,
                size: responsive.icon(16),
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.xs)),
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
                      color: colorScheme.onSurface.withValues(alpha: 0.58),
                      fontSize: responsive.text(10),
                      fontVariations: AppTheme.expandedRegular,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: responsive.text(12),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailableTimeOption extends StatelessWidget {
  const _AvailableTimeOption({
    required this.startLabel,
    required this.endLabel,
    required this.isAvailable,
    required this.onTap,
  });

  final String startLabel;
  final String endLabel;
  final bool isAvailable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = isAvailable ? theme.successColor : colorScheme.error;
    final foregroundColor = isAvailable
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.44);

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        splashColor: colorScheme.primary.withValues(alpha: 0.10),
        highlightColor: colorScheme.primary.withValues(alpha: 0.06),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: isAvailable
                ? colorScheme.surface
                : colorScheme.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isAvailable
                  ? colorScheme.primary.withValues(alpha: 0.18)
                  : colorScheme.onSurface.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(
                  alpha: isAvailable ? 0.10 : 0.04,
                ),
                blurRadius: isAvailable ? 14 : 8,
                offset: Offset(0, isAvailable ? 6 : 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: responsive.value(5, minScale: 0.90),
                  child: ColoredBox(
                    color: isAvailable
                        ? colorScheme.primary
                        : colorScheme.onSurface.withValues(alpha: 0.18),
                  ),
                ),
                Positioned(
                  right: responsive.value(7, minScale: 0.90),
                  top: responsive.value(7, minScale: 0.90),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.value(5, minScale: 0.90),
                      vertical: responsive.value(2, minScale: 0.90),
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      isAvailable
                          ? context.l10n.freeSlot
                          : context.l10n.occupiedSlot,
                      maxLines: 1,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontSize: responsive.text(9),
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    responsive.value(AppSpacing.sm + 5),
                    responsive.value(AppSpacing.sm),
                    responsive.value(AppSpacing.xs),
                    responsive.value(AppSpacing.xs),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        startLabel,
                        maxLines: 1,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: foregroundColor,
                          fontSize: responsive.text(21),
                          height: 0.95,
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                      SizedBox(height: responsive.value(5, minScale: 0.90)),
                      Row(
                        children: [
                          Icon(
                            EvaIcons.arrowForwardOutline,
                            color: foregroundColor.withValues(alpha: 0.58),
                            size: responsive.icon(14),
                          ),
                          SizedBox(width: responsive.value(4, minScale: 0.90)),
                          Expanded(
                            child: Text(
                              endLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.72,
                                ),
                                fontSize: responsive.text(11),
                                fontVariations: AppTheme.medium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _ExperienceTextField extends StatelessWidget {
  const _ExperienceTextField({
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
