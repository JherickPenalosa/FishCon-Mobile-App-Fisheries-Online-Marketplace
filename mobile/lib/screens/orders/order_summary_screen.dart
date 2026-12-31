import '../../widgets/marketplace_form.dart';
import '../../widgets/workspace_columns.dart';
import '../../widgets/catch_photo.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/catch_listing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catches_provider.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/fishcon_app_bar.dart';
import '../../widgets/harbor_banner.dart';

class OrderSummaryScreen extends StatefulWidget {
  const OrderSummaryScreen({super.key, required this.listingId});

  final String listingId;

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();

  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String? _validateQuantity(String? value) {
    final text = value?.trim() ?? '';

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter kilograms with up to 2 decimal places.';
    }

    final quantity = double.tryParse(text);

    if (quantity == null ||
        !quantity.isFinite ||
        quantity <= 0 ||
        !(quantity * 100).isFinite) {
      return 'Enter a valid quantity greater than zero.';
    }

    final listing = context.read<CatchesProvider>().listingById(
      widget.listingId,
    );

    if (listing == null || !listing.canOrder) {
      return 'This catch is no longer available for ordering.';
    }

    if (quantity > listing.availableQuantityKg + 0.0000001) {
      return 'Only ${_number(listing.availableQuantityKg)} kg is available.';
    }

    final scaledTotal = quantity * listing.pricePerKg * 100;

    if (!scaledTotal.isFinite) {
      return 'The order amount is too large.';
    }

    return null;
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.fishColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_submitting || !MarketplaceForm.validate(_formKey)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final buyer = auth.currentUser;
    final listing = context.read<CatchesProvider>().listingById(
      widget.listingId,
    );

    if (buyer == null || !buyer.isBuyer) {
      setState(() {
        _error = 'Log in with a buyer account to place an order.';
      });
      return;
    }

    if (listing == null || !listing.canOrder) {
      setState(() {
        _error = 'This catch is no longer available for ordering.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final error = context.read<OrdersProvider>().submitOrder(
      buyer: buyer,
      listingId: listing.id,
      quantityKg: double.parse(_quantityController.text.trim()),
      buyerNote: _noteController.text,
    );

    if (error != null) {
      setState(() {
        _submitting = false;
        _error = error;
      });
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Order request sent'),
            content: const Text(
              'Your order is pending confirmation. '
              'The fisherman must accept it before the '
              'requested quantity is reserved.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Done'),
              ),
            ],
          ),
        );
      },
    );

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final listing = context.watch<CatchesProvider>().listingById(
      widget.listingId,
    );

    final appBar = FishConAppBar(
      title: 'Order Summary',
      showBackButton: true,
      onBackPressed: () {
        if (!_submitting) {
          Navigator.of(context).maybePop();
        }
      },
      onSettingsPressed: () {
        if (!_submitting) {
          AccountShell.openSettings(context);
        }
      },
      onNotificationsPressed: () {
        if (!_submitting) {
          AccountShell.openNotifications(context);
        }
      },
    );

    if (!user.isBuyer) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Only buyer accounts can place orders.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (listing == null) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This catch listing is no longer available.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final fisherman = auth.userById(listing.fishermanId);

    final quantity = double.tryParse(_quantityController.text.trim()) ?? 0;

    final scaledTotal = quantity * listing.pricePerKg * 100;

    final validQuantity = _validateQuantity(_quantityController.text) == null;
    final double total = validQuantity ? scaledTotal.roundToDouble() / 100 : 0;

    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: appBar,
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: WorkspaceColumns.desktop(context) ? 1100 : 600,
              ),
              child: MarketplaceForm(
                formKey: _formKey,
                banner: HarborBanner(
                  heading: listing.fishName,
                  description:
                      '₱${listing.pricePerKg.toStringAsFixed(2)}/kg · ${_number(listing.availableQuantityKg)} kg available · ${listing.availability.label}',
                  symbol: Icons.receipt_long_outlined,
                  actions: const [],
                ),
                firstTitle: 'Catch and pickup',
                firstIcon: Icons.set_meal_outlined,
                first: [
                  if (listing.photoPaths.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        height: 174,
                        child: CatchPhoto(
                          path: listing.photoPaths.first,
                          semanticLabel: listing.fishName,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  _detail(
                    'Fisherman',
                    fisherman?.fullName ?? 'Profile unavailable',
                  ),
                  _detail(
                    'Pickup / landing location',
                    '${listing.pickupLocation}\n'
                        '${listing.locationLabel}',
                  ),
                  _detail(
                    'Arrival',
                    '${listing.arrivalStatus.label}\n'
                        '${_arrivalLabel(context, listing)}',
                  ),
                  const SizedBox(height: 8),
                ],
                secondTitle: 'Your order',
                secondIcon: Icons.receipt_long_outlined,
                second: [
                  TextFormField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _quantityController,
                    enabled: !_submitting && listing.canOrder,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Quantity to order (kg)',
                      errorMaxLines: 3,
                      hintText: 'Example: 2.5',
                    ),
                    validator: _validateQuantity,
                    onChanged: (_) {
                      setState(() {
                        _error = null;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _noteController,
                    enabled: !_submitting && listing.canOrder,
                    minLines: 2,
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Note to fisherman (optional)',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: context.fishColors.selectedBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.fishColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (validQuantity) ...[
                          Text(
                            '${_number(quantity)} kg × ₱${listing.pricePerKg.toStringAsFixed(2)}/kg',
                          ),
                          const Divider(height: 26),
                        ],
                        Text(
                          'Total Amount',
                          style: TextStyle(
                            color: context.fishColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          validQuantity ? '₱${total.toStringAsFixed(2)}' : '—',
                          style: TextStyle(
                            color: context.fishColors.primary,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Payment is arranged directly with the '
                          'fisherman at pickup.',
                          style: TextStyle(
                            color: context.fishColors.textSecondary,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Submitting sends an order request. Stock is '
                    'reserved only after the fisherman accepts.',
                    style: TextStyle(
                      color: context.fishColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  if (!listing.canOrder) ...[
                    const SizedBox(height: 16),
                    Text(
                      'This catch is not currently accepting orders.',
                      style: TextStyle(
                        color: context.fishColors.warning,
                        height: 1.5,
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: context.fishColors.error,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _submitting || !listing.canOrder
                        ? null
                        : _submit,
                    child: const Text('Submit Order Request'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _arrivalLabel(BuildContext context, CatchListing listing) {
    final local = listing.arrivalAt.toLocal();
    final time = TimeOfDay.fromDateTime(local).format(context);

    return '${local.day}/${local.month}/${local.year} · $time';
  }
}
