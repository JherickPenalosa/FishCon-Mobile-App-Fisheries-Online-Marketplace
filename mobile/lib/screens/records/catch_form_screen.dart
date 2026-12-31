import '../../widgets/confirm_action.dart';
import '../../widgets/harbor_banner.dart';
import '../../widgets/marketplace_form.dart';
import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/catch_photo_service.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';

class CatchFormScreen extends StatefulWidget {
  const CatchFormScreen({super.key, this.listingId});

  /// Leave empty to publish a new catch.
  /// Supply an existing listing ID to edit it.
  final String? listingId;

  @override
  State<CatchFormScreen> createState() => _CatchFormScreenState();
}

class _CatchFormScreenState extends State<CatchFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fishController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _pickupController = TextEditingController();
  final _cityController = TextEditingController();
  final _barangayController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _photos = [];

  CatchArrivalStatus _arrivalStatus = CatchArrivalStatus.arrived;
  DateTime _arrivalAt = DateTime.now();

  bool _initialized = false;
  bool _dirty = false;
  bool _busy = false;
  bool _confirmingExit = false;

  String? _loadError;
  String? _saveError;

  bool get _editing => widget.listingId != null;

  List<TextEditingController> get _controllers => [
    _fishController,
    _quantityController,
    _priceController,
    _pickupController,
    _cityController,
    _barangayController,
    _notesController,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    AccountShell.registerFormGuard(
      context,
      () async => mounted && !_busy && await _canLeave(),
    );

    if (_initialized) {
      return;
    }

    _initialized = true;

    final user = context.read<AuthProvider>().currentUser;

    if (user == null || !user.isFisherman) {
      _loadError = 'Log in with a fisherman account to manage catches.';
      return;
    }

    if (_editing) {
      final listing = context.read<CatchesProvider>().listingById(
        widget.listingId!,
      );

      if (listing == null) {
        _loadError = 'This catch listing is no longer available.';
        return;
      }

      if (listing.fishermanId != user.id) {
        _loadError = 'You can only edit your own catch listings.';
        return;
      }

      _fishController.text = listing.fishName;
      _quantityController.text = _number(listing.totalQuantityKg);
      _priceController.text = _number(listing.pricePerKg);
      _pickupController.text = listing.pickupLocation;
      _cityController.text = listing.city;
      _barangayController.text = listing.barangay;
      _notesController.text = listing.notes;
      _arrivalStatus = listing.arrivalStatus;
      _arrivalAt = listing.arrivalAt;
      _photos.addAll(listing.photoPaths);
    } else {
      _pickupController.text = user.usualPickupLocation;
      _cityController.text = user.city;
      _barangayController.text = user.barangay;
    }

    for (final controller in _controllers) {
      controller.addListener(_markChanged);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_markChanged);
      controller.dispose();
    }

    super.dispose();
  }

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateLabel(DateTime value) {
    final local = value.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  String _timeLabel(DateTime value) {
    return TimeOfDay.fromDateTime(value.toLocal()).format(context);
  }

  void _markChanged() {
    if (!mounted) {
      return;
    }

    setState(() {
      _dirty = true;
      _saveError = null;
    });
  }

  Future<bool> _canLeave() async {
    final user = context.read<AuthProvider>().currentUser;

    if (!_dirty || user == null) {
      return true;
    }

    final confirm = context
        .read<SettingsProvider>()
        .settingsFor(user.id)
        .confirmBeforeDiscarding;

    if (!confirm) {
      return true;
    }

    if (_confirmingExit) {
      return false;
    }

    _confirmingExit = true;

    final discard = await confirmDiscard(
      context,
      'Your changes have not been saved.',
    );

    _confirmingExit = false;
    return discard == true;
  }

  Future<void> _leave(VoidCallback action) async {
    if (_busy) {
      return;
    }

    FocusScope.of(context).unfocus();

    final allowed = await _canLeave();

    if (!mounted || !allowed) {
      return;
    }

    setState(() {
      _dirty = false;
    });

    await WidgetsBinding.instance.endOfFrame;

    if (mounted) {
      action();
    }
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _arrivalAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _arrivalAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _arrivalAt.hour,
        _arrivalAt.minute,
      );
      _dirty = true;
      _saveError = null;
    });
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_arrivalAt),
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _arrivalAt = DateTime(
        _arrivalAt.year,
        _arrivalAt.month,
        _arrivalAt.day,
        selected.hour,
        selected.minute,
      );
      _dirty = true;
      _saveError = null;
    });
  }

  Future<void> _selectPhotos() async {
    if (_busy) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
    });

    try {
      final selected = await CatchPhotoService.selectPhotos(
        context,
        List<String>.unmodifiable(_photos),
      );

      if (!mounted || selected == null) {
        return;
      }

      setState(() {
        _photos
          ..clear()
          ..addAll(selected);
        _dirty = true;
        _saveError = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  String? _validateAmount(String? value) {
    final text = value?.trim() ?? '';

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a number with up to 2 decimal places.';
    }

    final amount = double.tryParse(text);

    if (amount == null || !amount.isFinite || amount <= 0) {
      return 'Enter an amount greater than zero.';
    }

    return null;
  }

  Future<void> _save() async {
    if (_busy || !MarketplaceForm.validate(_formKey)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final now = DateTime.now();

    if (_arrivalStatus == CatchArrivalStatus.expected &&
        !_arrivalAt.isAfter(now)) {
      setState(() {
        _saveError = 'Choose a future expected arrival date and time.';
      });
      return;
    }

    if (_arrivalStatus == CatchArrivalStatus.arrived &&
        _arrivalAt.isAfter(now)) {
      setState(() {
        _saveError = 'Actual arrival cannot be in the future.';
      });
      return;
    }

    final owner = context.read<AuthProvider>().currentUser;

    if (owner == null) {
      setState(() {
        _saveError = 'Log in before saving a catch.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _saveError = null;
    });

    final provider = context.read<CatchesProvider>();
    final price = double.parse(_priceController.text.trim());
    final quantity = double.parse(_quantityController.text.trim());

    final String? error;

    if (_editing) {
      error = provider.updateCatch(
        owner: owner,
        listingId: widget.listingId!,
        fishName: _fishController.text,
        pricePerKg: price,
        totalQuantityKg: quantity,
        pickupLocation: _pickupController.text,
        city: _cityController.text,
        barangay: _barangayController.text,
        arrivalStatus: _arrivalStatus,
        arrivalAt: _arrivalAt,
        notes: _notesController.text,
        photoPaths: _photos,
      );
    } else {
      error = provider.publishCatch(
        owner: owner,
        fishName: _fishController.text,
        pricePerKg: price,
        totalQuantityKg: quantity,
        pickupLocation: _pickupController.text,
        city: _cityController.text,
        barangay: _barangayController.text,
        arrivalStatus: _arrivalStatus,
        arrivalAt: _arrivalAt,
        notes: _notesController.text,
        photoPaths: _photos,
      );
    }

    if (error != null) {
      setState(() {
        _busy = false;
        _saveError = error;
      });
      return;
    }

    setState(() {
      _dirty = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _editing
              ? 'Catch updated successfully'
              : 'Catch published successfully',
        ),
      ),
    );

    await WidgetsBinding.instance.endOfFrame;

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    bool numeric = false,
    bool optional = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        controller: controller,
        enabled: !_busy,
        maxLines: maxLines,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : maxLines > 1
            ? TextInputType.multiline
            : TextInputType.text,
        textCapitalization: numeric
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        textInputAction: maxLines > 1
            ? TextInputAction.newline
            : TextInputAction.next,
        decoration: InputDecoration(labelText: label),
        validator: numeric
            ? _validateAmount
            : (value) {
                if (!optional && (value == null || value.trim().isEmpty)) {
                  return 'This field is required.';
                }

                return null;
              },
      ),
    );
  }

  Widget _photosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Catch Photos',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          'Optional · ${_photos.length}/'
          '${CatchPhotoService.maxPhotos} photos',
          style: TextStyle(
            color: context.fishColors.textSecondary,
            fontSize: 13,
          ),
        ),
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (int index = 0; index < _photos.length; index++)
                SizedBox(
                  key: ValueKey(_photos[index]),
                  width: 96,
                  height: 96,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CatchPhoto(
                          path: _photos[index],
                          semanticLabel: 'Catch photo ${index + 1}',
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(
                          tooltip: 'Remove photo ${index + 1}',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.headerEnd,
                            foregroundColor: AppColors.textPrimary,
                          ),
                          onPressed: _busy
                              ? null
                              : () {
                                  setState(() {
                                    _photos.removeAt(index);
                                    _dirty = true;
                                    _saveError = null;
                                  });
                                },
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        if (_photos.length >= CatchPhotoService.maxPhotos) ...[
          const SizedBox(height: 10),
          Text(
            'Remove a photo if you want to replace it.',
            style: TextStyle(
              color: context.fishColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    final confirmDiscard =
        user != null &&
        context
            .watch<SettingsProvider>()
            .settingsFor(user.id)
            .confirmBeforeDiscarding;

    final dateType = _arrivalStatus == CatchArrivalStatus.expected
        ? 'Expected'
        : 'Actual';

    return PopScope(
      canPop: !_busy && (!_dirty || !confirmDiscard),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_busy) {
          _leave(() {
            Navigator.of(context).maybePop();
          });
        }
      },
      child: Scaffold(
        appBar: FishConAppBar(
          title: _editing ? 'Edit Catch' : 'Add New Catch',
          showBackButton: true,
          onBackPressed: () {
            _leave(() {
              Navigator.of(context).maybePop();
            });
          },
          onSettingsPressed: () {
            _leave(() {
              AccountShell.openSettings(context);
            });
          },
          onNotificationsPressed: () {
            _leave(() {
              AccountShell.openNotifications(context);
            });
          },
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: WorkspaceColumns.desktop(context) ? 1180 : 600,
              ),
              child: _loadError != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_loadError!, textAlign: TextAlign.center),
                    )
                  : MarketplaceForm(
                      formKey: _formKey,
                      banner: HarborBanner(
                        heading: _editing
                            ? 'Update your listing'
                            : 'List your catch for sale',
                        description: _fishController.text.trim().isEmpty
                            ? 'Set a price per kilogram and tell buyers when and where to collect their fish.'
                            : [
                                _fishController.text.trim(),
                                _arrivalStatus.label,
                                _dateLabel(_arrivalAt),
                                _timeLabel(_arrivalAt),
                              ].join('  /  '),
                        symbol: Icons.set_meal_rounded,
                        actions: [
                          if (_photos.length < CatchPhotoService.maxPhotos)
                            FilledButton.icon(
                              onPressed: _busy ? null : _selectPhotos,
                              icon: const Icon(
                                Icons.add_a_photo_outlined,
                                size: 18,
                              ),
                              label: Text(
                                _photos.isEmpty
                                    ? 'Add photos'
                                    : 'Add more photos',
                              ),
                            ),
                        ],
                      ),
                      firstTitle: 'Catch and pricing',
                      firstIcon: Icons.set_meal_outlined,
                      first: [
                        _field(
                          controller: _fishController,
                          label: 'Fish name / type',
                        ),
                        _field(
                          controller: _quantityController,
                          label: 'Total quantity (kg)',
                          numeric: true,
                        ),
                        _field(
                          controller: _priceController,
                          label: 'Price per kg (₱)',
                          numeric: true,
                        ),

                        _photosSection(),
                        _field(
                          controller: _notesController,
                          label: 'Description / Notes (optional)',
                          optional: true,
                          maxLines: 4,
                        ),

                        QuantityEstimate(
                          label: 'Value of the full catch',
                          emptyHint:
                              'Enter quantity and price to see the total.',
                          quantity:
                              _validateAmount(_quantityController.text) == null
                              ? _quantityController.text.trim()
                              : '',
                          price: _validateAmount(_priceController.text) == null
                              ? _priceController.text.trim()
                              : '',
                        ),
                      ],
                      secondTitle: 'Pickup and arrival',
                      secondIcon: Icons.anchor_outlined,
                      second: [
                        _field(
                          controller: _pickupController,
                          label: 'Pickup / landing location',
                        ),
                        _field(
                          controller: _cityController,
                          label: 'City / Municipality',
                        ),
                        _field(
                          controller: _barangayController,
                          label: 'Barangay',
                        ),
                        const Text(
                          'Arrival Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (final status in CatchArrivalStatus.values)
                              ChoiceChip(
                                label: Text(status.label),
                                selected: _arrivalStatus == status,
                                onSelected: _busy
                                    ? null
                                    : (_) {
                                        if (_arrivalStatus == status) {
                                          return;
                                        }

                                        setState(() {
                                          _arrivalStatus = status;
                                          final now = DateTime.now();

                                          _arrivalAt =
                                              status ==
                                                  CatchArrivalStatus.expected
                                              ? now.add(
                                                  const Duration(hours: 1),
                                                )
                                              : now;

                                          _dirty = true;
                                          _saveError = null;
                                        });
                                      },
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _busy ? null : _pickDate,
                          child: Text(
                            '$dateType date: ${_dateLabel(_arrivalAt)}',
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _busy ? null : _pickTime,
                          child: Text(
                            'Arrival time: ${_timeLabel(_arrivalAt)}',
                          ),
                        ),
                        const SizedBox(height: 24),

                        if (_saveError != null) ...[
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _saveError!,
                              style: TextStyle(
                                color: context.fishColors.error,
                                height: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        ElevatedButton(
                          onPressed: _busy ? null : _save,
                          child: Text(
                            _editing ? 'Save Changes' : 'Publish Catch',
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
