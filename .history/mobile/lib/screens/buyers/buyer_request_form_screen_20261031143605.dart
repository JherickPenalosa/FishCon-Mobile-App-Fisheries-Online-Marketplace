import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buyer_requests_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class BuyerRequestFormScreen extends StatefulWidget {
  const BuyerRequestFormScreen({
    super.key,
    this.requestId,
  });

  /// Leave empty to create a post; supply an ID to edit one.
  final String? requestId;

  @override
  State<BuyerRequestFormScreen> createState() =>
      _BuyerRequestFormScreenState();
}

class _BuyerRequestFormScreenState
    extends State<BuyerRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fishController = TextEditingController();
  final _quantityController = TextEditingController();
  final _budgetController = TextEditingController();
  final _cityController = TextEditingController();
  final _barangayController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _accountId;
  String? _loadError;
  String? _saveError;

  bool _initialized = false;
  bool _dirty = false;
  bool _busy = false;
  bool _confirmingExit = false;
  bool _editingClosedRequest = false;

  bool get _editing => widget.requestId != null;

  List<TextEditingController> get _controllers => [
        _fishController,
        _quantityController,
        _budgetController,
        _cityController,
        _barangayController,
        _descriptionController,
      ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) {
      return;
    }

    _initialized = true;

    final user = context.read<AuthProvider>().currentUser;

    if (user == null || !user.isBuyer) {
      _loadError = 'Log in with a buyer account to manage requests.';
      return;
    }

    _accountId = user.id;

    if (_editing) {
      final request = context
          .read<BuyerRequestsProvider>()
          .requestById(widget.requestId!);

      if (request == null) {
        _loadError = 'This buyer request is no longer available.';
        return;
      }

      if (request.buyerId != user.id) {
        _loadError = 'You can only edit your own requests.';
        return;
      }

      _fishController.text = request.fishName;
      _quantityController.text = _number(request.quantityNeededKg);
      _budgetController.text = request.budgetPerKg == null
          ? ''
          : _number(request.budgetPerKg!);
      _cityController.text = request.city;
      _barangayController.text = request.barangay;
      _descriptionController.text = request.description;
      _editingClosedRequest = !request.isOpen;
    } else {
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
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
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
    if (!_dirty || _accountId == null) {
      return true;
    }

    final confirm = context
        .read<SettingsProvider>()
        .settingsFor(_accountId!)
        .confirmBeforeDiscarding;

    if (!confirm) {
      return true;
    }

    if (_confirmingExit) {
      return false;
    }

    _confirmingExit = true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text(
            'Your buyer request has not been saved.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard Changes'),
            ),
          ],
        );
      },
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

  String? _validateAmount(
    String? value, {
    bool optional = false,
  }) {
    final text = value?.trim() ?? '';

    if (optional && text.isEmpty) {
      return null;
    }

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a number with up to 2 decimal places.';
    }

    final amount = double.tryParse(text);

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        !(amount * 100).isFinite) {
      return 'Enter a valid amount greater than zero.';
    }

    return null;
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final owner = context.read<AuthProvider>().currentUser;

    if (owner == null ||
        !owner.isBuyer ||
        owner.id != _accountId) {
      setState(() {
        _saveError = 'Your account session has changed. Please log in again.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _saveError = null;
    });

    final provider = context.read<BuyerRequestsProvider>();
    final quantity = double.parse(_quantityController.text.trim());
    final budgetText = _budgetController.text.trim();
    final budget = budgetText.isEmpty
        ? null
        : double.parse(budgetText);

    final String? error;

    if (_editing) {
      error = provider.updateRequest(
        owner: owner,
        requestId: widget.requestId!,
        fishName: _fishController.text,
        quantityNeededKg: quantity,
        budgetPerKg: budget,
        city: _cityController.text,
        barangay: _barangayController.text,
        description: _descriptionController.text,
      );
    } else {
      error = provider.createRequest(
        owner: owner,
        fishName: _fishController.text,
        quantityNeededKg: quantity,
        budgetPerKg: budget,
        city: _cityController.text,
        barangay: _barangayController.text,
        description: _descriptionController.text,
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
              ? 'Buyer request updated successfully'
              : 'Buyer request published successfully',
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
    String? hint,
    String? helperText,
    bool numeric = false,
    bool optional = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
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
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          helperMaxLines: 2,
        ),
        validator: (value) {
          if (numeric) {
            return _validateAmount(value, optional: optional);
          }

          if (!optional &&
              (value == null || value.trim().isEmpty)) {
            return 'This field is required.';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    final confirmDiscard = _accountId != null &&
        context
            .watch<SettingsProvider>()
            .settingsFor(_accountId!)
            .confirmBeforeDiscarding;

    final canEdit = user != null &&
        user.isBuyer &&
        user.id == _accountId;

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
          title: _editing ? 'Edit Buyer Request' : 'New Buyer Request',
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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: _loadError != null || !canEdit
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _loadError ?? 'Your account session has changed.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Form(
                      key: _formKey,
                      child: ListView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.all(20),
                        children: [
                          const Text(
                            'What fish are you looking for?',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Share your needs so local fishermen '
                            'can respond with their available catch.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          if (_editingClosedRequest) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'This request is closed. Saving edits '
                              'will keep it closed until you reopen it.',
                              style: TextStyle(
                                color: AppColors.warning,
                                height: 1.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          _field(
                            controller: _fishController,
                            label: 'Fish wanted',
                            hint: 'Example: Bangus',
                          ),
                          _field(
                            controller: _quantityController,
                            label: 'Quantity needed (kg)',
                            numeric: true,
                          ),
                          _field(
                            controller: _budgetController,
                            label: 'Budget per kg (₱, optional)',
                            numeric: true,
                            optional: true,
                            helperText:
                                'Leave empty if you have no set budget.',
                          ),
                          _field(
                            controller: _cityController,
                            label: 'City / Municipality',
                          ),
                          _field(
                            controller: _barangayController,
                            label: 'Barangay',
                          ),
                          _field(
                            controller: _descriptionController,
                            label: 'Request details',
                            hint: 'Describe what you need and '
                                'your pickup availability.',
                            maxLines: 4,
                          ),
                          const Text(
                            'This publishes a request for fishermen '
                            'to respond to. To purchase fish, place '
                            'an order through a catch listing.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                          if (_saveError != null) ...[
                            const SizedBox(height: 16),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _saveError!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _busy ? null : _save,
                            child: Text(
                              _editing
                                  ? 'Save Changes'
                                  : 'Publish Request',
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}