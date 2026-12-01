import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_colors.dart';
import '../models/catch_listing.dart';
import '../providers/auth_provider.dart';
import '../providers/catches_provider.dart';

/// Shared form for creating and editing fisherman catch listings.
class CatchFormScreen extends StatefulWidget {
  const CatchFormScreen({
    super.key,
    required this.authProvider,
    required this.catchesProvider,
    required this.onBack,
    required this.onSaved,
    this.listingId,
  });

  final AuthProvider authProvider;
  final CatchesProvider catchesProvider;

  final VoidCallback onBack;
  final VoidCallback onSaved;

  /// Null for a new catch; an existing ID for editing.
  final String? listingId;

  @override
  State<CatchFormScreen> createState() => _CatchFormScreenState();
}

class _CatchFormScreenState extends State<CatchFormScreen> {
  static const int _maxImages = 3;

  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  final _fishNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _pickupController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _imagePaths = [];

  CatchListing? _originalListing;

  CatchArrivalStatus _arrivalStatus = CatchArrivalStatus.arrived;

  DateTime? _expectedArrivalAt;

  String? _errorMessage;

  bool _isPickingImages = false;
  bool _isSaving = false;

  bool get _isEditing => widget.listingId != null;

  bool get _canAccess {
    final user = widget.authProvider.currentUser;

    if (user == null || !user.isFisherman) {
      return false;
    }

    if (!_isEditing) {
      return true;
    }

    final listing = widget.catchesProvider.listingById(widget.listingId!);

    return listing != null && listing.belongsTo(user.id);
  }

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      _loadExistingListing();
    }
  }

  void _loadExistingListing() {
    if (!_canAccess) return;

    final listing = widget.catchesProvider.listingById(widget.listingId!);

    if (listing == null) return;

    _originalListing = listing;

    _fishNameController.text = listing.fishName;

    _priceController.text = _formatNumber(listing.pricePerKg);

    _quantityController.text = _formatNumber(listing.availableKg);

    _pickupController.text = listing.pickupLocation;
    _descriptionController.text = listing.description;

    _imagePaths.addAll(listing.imagePaths);

    _arrivalStatus = listing.arrivalStatus;
    _expectedArrivalAt = listing.expectedArrivalAt;
  }

  static String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toString();
  }

  @override
  void dispose() {
    _fishNameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _pickupController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  // ==========================================================
  // IMAGE SELECTION
  // ==========================================================

  Future<void> _pickImages() async {
    if (_isPickingImages || _isSaving) return;

    final remainingSlots = _maxImages - _imagePaths.length;

    if (remainingSlots <= 0) {
      setState(() {
        _errorMessage = 'You can upload up to 3 catch photos.';
      });

      return;
    }

    setState(() {
      _isPickingImages = true;
      _errorMessage = null;
    });

    try {
      final selectedImages = await _imagePicker.pickMultiImage(
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (!mounted) return;

      if (selectedImages.length > remainingSlots) {
        setState(() {
          _errorMessage = 'You can only add $remainingSlots more photo(s).';
        });

        return;
      }

      setState(() {
        for (final image in selectedImages) {
          final path = image.path.trim();

          if (path.isNotEmpty && !_imagePaths.contains(path)) {
            _imagePaths.add(path);
          }
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to select images. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImages = false;
        });
      }
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imagePaths.removeAt(index);
      _errorMessage = null;
    });
  }

  Widget _imageFallback() {
    return const ColoredBox(
      color: AppColors.inputBackground,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: AppColors.textMuted,
          size: 32,
        ),
      ),
    );
  }

  Widget _previewImage(String path) {
    final scheme = Uri.tryParse(path)?.scheme.toLowerCase();

    final isWebImage =
        scheme == 'http' ||
        scheme == 'https' ||
        scheme == 'blob' ||
        scheme == 'data';

    if (isWebImage) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imageFallback();
        },
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _imageFallback();
      },
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Catch Photos'),

        const SizedBox(height: 8),

        const Text(
          'Upload at least one clear photo of your catch. '
          'You may upload up to 3 photos.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),

        const SizedBox(height: 16),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (int index = 0; index < _imagePaths.length; index++)
              SizedBox(
                width: 150,
                height: 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _previewImage(_imagePaths[index]),
                    ),

                    if (index == 0)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.headerEnd,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Main photo',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),

                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: AppColors.headerEnd,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Remove photo',
                          iconSize: 18,
                          onPressed: _isSaving || _isPickingImages
                              ? null
                              : () => _removeImage(index),
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (_imagePaths.length < _maxImages)
              SizedBox(
                width: 150,
                height: 120,
                child: OutlinedButton(
                  onPressed: _isPickingImages || _isSaving ? null : _pickImages,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isPickingImages)
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 32,
                          color: AppColors.primary,
                        ),

                      const SizedBox(height: 8),

                      Text(_isPickingImages ? 'Selecting...' : 'Add photos'),
                    ],
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 12),

        Text(
          '${_imagePaths.length}/$_maxImages photos',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }

  // ==========================================================
  // EXPECTED ARRIVAL
  // ==========================================================

  Future<void> _selectExpectedArrival() async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);

    final existingDate = _expectedArrivalAt?.toLocal();

    final initialDate =
        existingDate != null &&
            !DateUtils.dateOnly(existingDate).isBefore(today)
        ? DateUtils.dateOnly(existingDate)
        : today;

    final defaultLastDate = DateTime(now.year + 1, now.month, now.day);

    final lastDate = initialDate.isAfter(defaultLastDate)
        ? initialDate
        : defaultLastDate;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
      helpText: 'Select expected arrival date',
    );

    if (!mounted || selectedDate == null) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        existingDate ?? now.add(const Duration(hours: 1)),
      ),
      helpText: 'Select expected arrival time',
    );

    if (!mounted || selectedTime == null) return;

    final arrival = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (!arrival.isAfter(DateTime.now())) {
      setState(() {
        _errorMessage = 'Expected arrival must be in the future.';
      });

      return;
    }

    setState(() {
      _expectedArrivalAt = arrival;
      _errorMessage = null;
    });
  }

  String _formatArrival(BuildContext context) {
    final arrival = _expectedArrivalAt?.toLocal();

    if (arrival == null) {
      return 'Select date and time';
    }

    final localizations = MaterialLocalizations.of(context);

    final date = localizations.formatMediumDate(arrival);

    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(arrival),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return '$date at $time';
  }

  Widget _buildArrivalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Arrival Status'),

        const SizedBox(height: 8),

        const Text(
          'Indicate whether your catch is already available '
          'for pickup or is expected to arrive later.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),

        const SizedBox(height: 16),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final status in CatchArrivalStatus.values)
              ChoiceChip(
                label: Text(status.label),
                selected: _arrivalStatus == status,
                onSelected: _isSaving
                    ? null
                    : (_) {
                        setState(() {
                          _arrivalStatus = status;
                          _errorMessage = null;

                          if (status == CatchArrivalStatus.arrived) {
                            _expectedArrivalAt = null;
                          }
                        });
                      },
              ),
          ],
        ),

        if (_arrivalStatus == CatchArrivalStatus.expected) ...[
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: _isSaving ? null : _selectExpectedArrival,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(_formatArrival(context)),
          ),
        ],
      ],
    );
  }

  // ==========================================================
  // FORM VALIDATION
  // ==========================================================

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter $fieldName.';
    }

    return null;
  }

  String? _validateNumber(
    String? value,
    String fieldName, {
    bool allowZero = false,
  }) {
    final number = double.tryParse(value?.trim() ?? '');

    if (number == null || !number.isFinite) {
      return 'Enter a valid $fieldName.';
    }

    if (number < 0 || (!allowZero && number == 0)) {
      return allowZero
          ? 'Enter a value of zero or more.'
          : 'Enter a value greater than zero.';
    }

    return null;
  }

  // ==========================================================
  // SAVE CATCH
  // ==========================================================

  void _saveCatch() {
    if (_isSaving || _isPickingImages) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _errorMessage = null;
    });

    if (!_canAccess) {
      setState(() {
        _errorMessage = 'You are not authorized to manage this catch.';
      });

      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_imagePaths.isEmpty) {
      setState(() {
        _errorMessage = 'Add at least one catch photo.';
      });

      return;
    }

    if (_imagePaths.length > _maxImages) {
      setState(() {
        _errorMessage = 'Only 3 catch photos are allowed.';
      });

      return;
    }

    final arrivalDate = _arrivalStatus == CatchArrivalStatus.expected
        ? _expectedArrivalAt
        : null;

    final arrivalUnchanged =
        _originalListing?.arrivalStatus == CatchArrivalStatus.expected &&
        _originalListing?.expectedArrivalAt == arrivalDate;

    if (_arrivalStatus == CatchArrivalStatus.expected) {
      if (arrivalDate == null) {
        setState(() {
          _errorMessage = 'Select the expected arrival date and time.';
        });

        return;
      }

      if (!arrivalUnchanged && !arrivalDate.isAfter(DateTime.now())) {
        setState(() {
          _errorMessage = 'Expected arrival must be in the future.';
        });

        return;
      }
    }

    setState(() {
      _isSaving = true;
    });

    final fishName = _fishNameController.text.trim();

    final price = double.parse(_priceController.text.trim());

    final quantity = double.parse(_quantityController.text.trim());

    final pickup = _pickupController.text.trim();

    final description = _descriptionController.text.trim();

    String? error;

    try {
      if (_isEditing) {
        error = widget.catchesProvider.updateListing(
          listingId: widget.listingId!,
          fishName: fishName,
          pricePerKg: price,
          availableKg: quantity,
          pickupLocation: pickup,
          description: description,
          imagePaths: List<String>.of(_imagePaths),
          arrivalStatus: _arrivalStatus,
          expectedArrivalAt: arrivalUnchanged ? null : arrivalDate,
        );
      } else {
        error = widget.catchesProvider.createListing(
          fishName: fishName,
          pricePerKg: price,
          availableKg: quantity,
          pickupLocation: pickup,
          description: description,
          imagePaths: List<String>.of(_imagePaths),
          arrivalStatus: _arrivalStatus,
          expectedArrivalAt: arrivalDate,
        );
      }
    } catch (_) {
      error = 'Unable to save the catch. Please try again.';
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
      _errorMessage = error;
    });

    if (error != null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Catch updated successfully.'
              : 'Catch posted successfully.',
        ),
      ),
    );

    widget.onSaved();
  }

  // ==========================================================
  // REUSABLE UI
  // ==========================================================

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _section({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: child,
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? prefix,
    String? suffix,
    bool allowZero = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isSaving,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        suffixText: suffix,
      ),
      validator: (value) =>
          _validateNumber(value, label.toLowerCase(), allowZero: allowZero),
    );
  }

  Widget _buildCatchDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Catch Details'),

        const SizedBox(height: 20),

        TextFormField(
          controller: _fishNameController,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Fish name',
            hintText: 'e.g. Tilapia, Bangus, Galunggong',
            prefixIcon: Icon(Icons.set_meal_outlined),
          ),
          validator: (value) {
            return _validateRequired(value, 'the fish name');
          },
        ),

        const SizedBox(height: 18),

        LayoutBuilder(
          builder: (context, constraints) {
            final priceField = _numberField(
              controller: _priceController,
              label: 'Price per kilogram',
              hint: '150.00',
              prefix: '₱ ',
            );

            final quantityField = _numberField(
              controller: _quantityController,
              label: 'Available quantity',
              hint: '10',
              suffix: 'kg',
              allowZero: _isEditing,
            );

            if (constraints.maxWidth < 500) {
              return Column(
                children: [
                  priceField,
                  const SizedBox(height: 18),
                  quantityField,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: priceField),
                const SizedBox(width: 16),
                Expanded(child: quantityField),
              ],
            );
          },
        ),

        const SizedBox(height: 18),

        TextFormField(
          controller: _descriptionController,
          enabled: !_isSaving,
          minLines: 3,
          maxLines: 5,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Description (optional)',
            hintText: 'Provide additional details about your catch.',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPickupDetails() {
    final user = widget.authProvider.currentUser!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Pickup Details'),

        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, color: AppColors.primary),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Registered location',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _originalListing?.location ??
                          '${user.barangay}, ${user.city}',
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        TextFormField(
          controller: _pickupController,
          enabled: !_isSaving,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Pickup location',
            hintText: 'e.g. Fish landing area, public market',
            alignLabelWithHint: true,
          ),
          validator: (value) {
            return _validateRequired(value, 'the pickup location');
          },
        ),
      ],
    );
  }

  Widget _buildError() {
    if (_errorMessage == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.error),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnauthorized() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              color: AppColors.textMuted,
              size: 48,
            ),

            const SizedBox(height: 16),

            const Text(
              'Catch unavailable',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 10),

            const Text(
              'You do not have permission to manage this catch.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go back'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // MAIN SCREEN
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.authProvider,
      builder: (context, child) {
        if (!_canAccess) {
          return _buildUnauthorized();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _isSaving || _isPickingImages
                            ? null
                            : widget.onBack,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back'),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      _isEditing ? 'Edit Catch' : 'Post a Catch',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _isEditing
                          ? 'Update the information of your existing catch.'
                          : 'Provide your catch details to make it visible '
                                'in the FishCon marketplace.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 28),

                    _section(child: _buildPhotoSection()),

                    const SizedBox(height: 20),

                    _section(child: _buildCatchDetails()),

                    const SizedBox(height: 20),

                    _section(child: _buildPickupDetails()),

                    const SizedBox(height: 20),

                    _section(child: _buildArrivalSection()),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 20),
                      _buildError(),
                    ],

                    const SizedBox(height: 28),

                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton(
                          onPressed: _isSaving || _isPickingImages
                              ? null
                              : widget.onBack,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),

                        FilledButton.icon(
                          onPressed: _isSaving || _isPickingImages
                              ? null
                              : _saveCatch,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textOnPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  _isEditing
                                      ? Icons.save_outlined
                                      : Icons.add_circle_outline,
                                ),
                          label: Text(
                            _isSaving
                                ? 'Saving...'
                                : _isEditing
                                ? 'Save Changes'
                                : 'Post Catch',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
