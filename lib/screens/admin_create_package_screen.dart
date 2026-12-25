import 'package:flutter/material.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/currency_formatter.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../view_models/admin_create_package_viewmodel.dart';
import '../widgets/admin/admin_section_card.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_photo.dart';
import '../widgets/common/app_text_field.dart';

/// The form that creates a package or edits an existing one.
///
/// The images are uploaded as soon as they are picked, so the form always
/// works with a list of addresses: the same list, with the same controls to
/// sort it and to remove from it, when creating and when editing.
class AdminCreatePackageScreen extends StatefulWidget {
  /// Sends the package and its images to the API; a test may pass its own.
  final CatalogService? catalogService;

  /// The package to edit. With null the form creates a new one.
  final TouristService? serviceToEdit;

  /// Creates the package form; with [serviceToEdit] it edits that package.
  const AdminCreatePackageScreen({
    super.key,
    this.catalogService,
    this.serviceToEdit,
  });

  @override
  State<AdminCreatePackageScreen> createState() =>
      _AdminCreatePackageScreenState();
}

class _AdminCreatePackageScreenState extends State<AdminCreatePackageScreen> {
  /// The categories a package can have, as the API names them.
  static const List<String> _categories = [
    'agroturismo',
    'recreacional',
    'metalmecanico',
    'otro',
  ];

  /// Part of the address of an image that is uploaded but not saved with
  /// the package yet.
  static const String _stagingMarker = 'temp-ecotur-images';

  /// Tallest the list of images gets; with more images it scrolls inside.
  static const double _imageListMaxHeight = 300;

  /// Side of the square preview of each image.
  static const double _thumbnailSize = 48;

  final _formKey = GlobalKey<FormState>();
  late final AdminCreatePackageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminCreatePackageViewModel(
      widget.catalogService ?? CatalogService(),
      serviceToEdit: widget.serviceToEdit,
    );
    _viewModel.addListener(_onViewModelChange);
  }

  void _onViewModelChange() {
    if (_viewModel.errorMessage != null) {
      UIHelpers.showSnackBar(context, _viewModel.errorMessage!, isError: true);
      _viewModel.clearError();
    }

    if (_viewModel.isSuccess) {
      final successMsg = _viewModel.isEditMode
          ? '¡Paquete actualizado exitosamente!'
          : '¡Paquete creado exitosamente!';
      UIHelpers.showSnackBar(context, successMsg, isError: false);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    if (_viewModel.isEditMode) {
      _showConfirmationDialog();
    } else {
      _viewModel.savePackage();
    }
  }

  /// Asks before changing a package that already exists.
  void _showConfirmationDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar actualización'),
        content: const Text(
          '¿Estás seguro de que deseas guardar los cambios realizados en '
          'este paquete? Esta acción modificará los datos en el sistema.',
        ),
        actions: [
          AppButton.text(
            label: 'Cancelar',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          AppButton.primary(
            key: const Key('package_form_confirm'),
            label: 'Sí, actualizar',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _viewModel.updatePackage();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          _viewModel.isEditMode ? 'Editar paquete' : 'Crear nuevo paquete',
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: AppContent(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminSectionCard(
                    title: 'Datos del paquete',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          label: 'Nombre del paquete',
                          hint: 'Ej. Ruta de la Cascada Prado',
                          controller: _viewModel.nameController,
                          validator: _validateName,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppDropdown<String>(
                          key: const Key('package_form_category'),
                          label: 'Categoría',
                          initialValue: _viewModel.selectedCategory,
                          items: [
                            for (final category in _categories)
                              AppDropdownItem(
                                value: category,
                                label: categoryLabel(category),
                              ),
                          ],
                          onChanged: (category) {
                            if (category != null) {
                              _viewModel.setCategory(category);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          label: 'Descripción del paquete',
                          hint: 'Detalle exhaustivo de la experiencia...',
                          controller: _viewModel.descriptionController,
                          maxLines: 4,
                          // The same keyboard as before: Enter does not
                          // add a line to the description.
                          keyboardType: TextInputType.text,
                          validator: _validateDescription,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AdminSectionCard(
                    title: 'Capacidad y servicio',
                    content: AppTextField(
                      label: 'Capacidad máxima de turistas',
                      hint: 'Ej. 15',
                      controller: _viewModel.capacityController,
                      keyboardType: TextInputType.number,
                      validator: _validateCapacity,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AdminSectionCard(
                    title: 'Precio e imágenes',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          label: 'Precio base (COP)',
                          hint: 'Ej. 85.000',
                          controller: _viewModel.priceController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [CurrencyInputFormatter()],
                          validator: _validatePrice,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const Text(
                          'Imágenes del paquete',
                          style: AppTextStyles.label,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ListenableBuilder(
                          listenable: _viewModel,
                          builder: (context, _) => _buildImages(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildActionBar(context),
    );
  }

  /// The images of the package, in the order they will be saved, and the
  /// button that adds more. The first one is the cover.
  Widget _buildImages() {
    final imageCount = _viewModel.selectedImagesUrls.length;
    final isUploading = _viewModel.isUploadingImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (imageCount > 0) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _imageListMaxHeight),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              itemCount: imageCount,
              // Nothing moves while images are being uploaded.
              onReorder: isUploading ? (_, _) {} : _viewModel.reorderImages,
              itemBuilder: (context, index) => _buildImageRow(index),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        AppButton.secondary(
          key: const Key('package_form_upload'),
          label: isUploading ? 'Cargando…' : 'Seleccionar imágenes',
          icon: Icons.cloud_upload_outlined,
          isLoading: isUploading,
          expand: true,
          onPressed: _viewModel.pickImages,
        ),
      ],
    );
  }

  /// One image: the handle to move it, its preview, its name, what it is
  /// (the cover, a new one or a saved one) and the control to remove it.
  ///
  /// It is a plain row of the section card, with a line between it and the
  /// next one: a card of its own would be a card inside a card.
  Widget _buildImageRow(int index) {
    final url = _viewModel.selectedImagesUrls[index];
    final name = _viewModel.imageNamesMap[url] ?? url.split('/').last;
    final isCover = index == 0;
    final isLast = index == _viewModel.selectedImagesUrls.length - 1;
    final isUploading = _viewModel.isUploadingImages;

    final status = isCover
        ? 'Portada principal'
        : url.contains(_stagingMarker)
        ? 'Nueva, sin guardar'
        : 'Cargada';

    return DecoratedBox(
      key: ValueKey(url),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Tooltip(
              message: 'Mover imagen',
              // The text is for the mouse and for screen readers. On a touch
              // screen a tooltip opens with a long press, and that long
              // press would take the gesture from the drag: a finger that
              // rests on the handle before moving would not reorder.
              triggerMode: TooltipTriggerMode.manual,
              child: ReorderableDragStartListener(
                index: index,
                enabled: !isUploading,
                child: MouseRegion(
                  cursor: isUploading
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.grab,
                  child: SizedBox.square(
                    dimension: AppSizes.touchTarget,
                    child: Icon(
                      Icons.drag_indicator_outlined,
                      color: isUploading
                          ? AppColors.disabledText
                          : AppColors.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
            ClipRRect(
              borderRadius: AppRadii.card,
              child: SizedBox.square(
                dimension: _thumbnailSize,
                child: AppPhoto(url: url),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tooltip(
                    message: name,
                    child: SelectableText(
                      name,
                      maxLines: 1,
                      style: isCover
                          ? AppTextStyles.bodySmallStrong
                          : AppTextStyles.bodySmall,
                    ),
                  ),
                  // The cover stands out by its words and its weight, not
                  // only by a colour.
                  Text(
                    status,
                    key: Key('package_image_label_$index'),
                    style: isCover
                        ? AppTextStyles.labelStrong
                        : AppTextStyles.label.copyWith(
                            color: AppColors.inkMuted,
                          ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Quitar imagen',
              icon: const Icon(Icons.delete_outlined),
              color: AppColors.danger,
              constraints: const BoxConstraints(
                minWidth: AppSizes.touchTarget,
                minHeight: AppSizes.touchTarget,
              ),
              onPressed: isUploading
                  ? null
                  : () => _viewModel.removeImage(index),
            ),
          ],
        ),
      ),
    );
  }

  /// The bar with the two actions of the form: side by side and as wide as
  /// the screen on a phone, at the right end from there on. Both wait while
  /// images are being uploaded.
  Widget _buildActionBar(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    final actions = ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final isUploading = _viewModel.isUploadingImages;

        final cancel = AppButton.secondary(
          key: const Key('package_form_cancel'),
          label: 'Cancelar',
          onPressed: isUploading ? null : () => Navigator.pop(context),
        );
        final submit = AppButton.primary(
          key: const Key('package_form_submit'),
          label: _viewModel.isEditMode ? 'Actualizar' : 'Guardar',
          // On a phone the two buttons share the row: with the icon, the
          // label would not fit in one line on the narrowest screens.
          icon: isMobile ? null : Icons.save_outlined,
          isLoading: _viewModel.isLoading,
          onPressed: isUploading ? null : _handleSubmit,
        );

        if (isMobile) {
          return Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: submit),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            cancel,
            const SizedBox(width: AppSpacing.md),
            submit,
          ],
        );
      },
    );

    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          // The column keeps the bar as tall as its buttons: AppContent
          // alone would take all the height the screen offers.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [AppContent(child: actions)],
          ),
        ),
      ),
    );
  }
}

/// Name of the package: 20 to 65 characters.
String? _validateName(String? value) {
  if (value == null || value.trim().length < 20) {
    return 'Mínimo 20 caracteres (Ej: Tour Cascada la Encantada)';
  }
  if (value.trim().length > 65) {
    return 'Máximo 65 caracteres permitidos';
  }
  return null;
}

/// Description of the package: 20 to 1000 characters.
String? _validateDescription(String? value) {
  if (value == null || value.trim().length < 20) {
    return 'La descripción debe tener al menos 20 caracteres';
  }
  if (value.trim().length > 1000) {
    return 'Máximo 1000 caracteres';
  }
  return null;
}

/// Most tourists the package takes: 1 to 30.
String? _validateCapacity(String? value) {
  if (value == null || value.isEmpty) return 'Requerido';
  final number = int.tryParse(value.trim());
  if (number == null || number <= 0 || number > 30) {
    return 'La capacidad debe ser entre 1 y 30 personas';
  }
  return null;
}

/// Base price in pesos, typed with dots between thousands: 40.000 or more.
String? _validatePrice(String? value) {
  if (value == null || value.isEmpty) return 'Requerido';
  final cleanValue = value.replaceAll('.', '').trim();
  final number = double.tryParse(cleanValue);
  if (number == null || number < 40000) {
    return 'El precio mínimo permitido es \$40.000 COP';
  }
  return null;
}
