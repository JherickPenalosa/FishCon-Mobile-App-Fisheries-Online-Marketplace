import '../../widgets/action_surface.dart';
import '../../widgets/activity_strip.dart';
import '../../widgets/harbor_banner.dart';
import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/buyer_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buyer_requests_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/fishcon_app_bar.dart';

class BuyerRequestsScreen extends StatefulWidget {
  const BuyerRequestsScreen({super.key, required this.onRequestSelected});

  final ValueChanged<BuyerRequest> onRequestSelected;

  @override
  State<BuyerRequestsScreen> createState() => _BuyerRequestsScreenState();
}

class _BuyerRequestsScreenState extends State<BuyerRequestsScreen> {
  final _searchController = TextEditingController();

  String _query = '';
  bool _openOnly = false;
  bool _withBudget = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _postedDate(DateTime value) {
    final local = value.toLocal();

    return '${local.day}/${local.month}/${local.year}';
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _query = '';
    });
  }

  Widget _requestCard(BuyerRequest request, AppUser? buyer) {
    return Padding(
      key: ValueKey(request.id),
      padding: const EdgeInsets.only(bottom: 16),
      child: ActionSurface(
        radius: 16,
        onTap: () {
          FocusScope.of(context).unfocus();
          widget.onRequestSelected(request);
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: context.fishColors.selectedBackground,
                    foregroundColor: context.fishColors.primary,
                    child: Text(buyer?.initials ?? '?'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          buyer?.fullName ?? 'Profile unavailable',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        if (buyer != null && buyer.businessName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            buyer.businessName,
                            style: TextStyle(
                              color: context.fishColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          request.locationLabel,
                          style: TextStyle(
                            color: context.fishColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Looking for ${request.fishName}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${_number(request.quantityNeededKg)} kg needed',
                style: TextStyle(
                  color: context.fishColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                request.budgetPerKg == null
                    ? 'Budget not specified'
                    : 'Budget: ₱${_number(request.budgetPerKg!)}/kg',
                style: TextStyle(
                  color: context.fishColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                request.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.fishColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    request.status.label,
                    style: TextStyle(
                      color: request.isOpen
                          ? context.fishColors.success
                          : context.fishColors.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    'Posted ${_postedDate(request.postedAt)}',
                    style: TextStyle(
                      color: context.fishColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View Post',
                    style: TextStyle(
                      color: context.fishColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    color: context.fishColors.primary,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    final hasSearch = _query.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text(
            hasSearch || _openOnly
                ? 'No matching requests'
                : 'No buyer requests yet',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            'Try another fish name, adjust the filters, '
            'or change your location.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.fishColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (hasSearch) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _clearSearch,
              child: const Text('Clear Search'),
            ),
          ],
          if (_openOnly)
            TextButton(
              onPressed: () {
                setState(() {
                  _openOnly = false;
                });
              },
              child: const Text('Show All Requests'),
            ),
          TextButton(
            onPressed: () {
              AccountShell.openSettings(context);
            },
            child: const Text('Change Location'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final settings = context.watch<SettingsProvider>().settingsFor(user.id);

    final matches = context.watch<BuyerRequestsProvider>().browseRequests(
      query: _query,
      location: settings.marketplaceLocation,
      openOnly: false,
    );

    final locationLabel = settings.marketplaceLocation.isEmpty
        ? 'All locations'
        : settings.marketplaceLocation;

    final desktop = WorkspaceColumns.desktop(context);
    final open = matches.where((r) => r.isOpen);
    final requests = matches
        .where(
          (r) =>
              (!_openOnly || r.isOpen) &&
              (!_withBudget || r.budgetPerKg != null),
        )
        .toList();
    final filters = Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(desktop ? 'All Requests' : 'All'),
          selected: !_openOnly,
          onSelected: (_) {
            setState(() {
              _openOnly = false;
            });
          },
        ),
        ChoiceChip(
          label: Text(desktop ? 'Open Only' : 'Open'),
          selected: _openOnly,
          onSelected: (_) {
            setState(() {
              _openOnly = true;
            });
          },
        ),
        FilterChip(
          label: const Text('Budget listed'),
          selected: _withBudget,
          onSelected: (value) => setState(() => _withBudget = value),
        ),
      ],
    );
    return Scaffold(
      appBar: FishConAppBar(
        title: 'Find Buyers',
        onSettingsPressed: () {
          AccountShell.openSettings(context);
        },
        onNotificationsPressed: () {
          AccountShell.openNotifications(context);
        },
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              children: [
                HarborBanner(
                  heading: desktop
                      ? 'Match your catch with buyers'
                      : 'Local demand',
                  description: desktop
                      ? 'Compare requested quantities and budgets before you offer your catch.'
                      : 'Compare requests and budgets near you.',
                  symbol: Icons.groups_rounded,
                  actions: [
                    FilledButton.icon(
                      onPressed: () => AccountShell.openSettings(context),
                      icon: const Icon(Icons.location_on_outlined, size: 18),
                      label: Text(
                        desktop
                            ? 'Change location - $locationLabel'
                            : locationLabel,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                ...[
                  ActivityStrip([
                    (
                      Icons.groups_outlined,
                      'Buyers',
                      matches.map((r) => r.buyerId).toSet().length.toString(),
                    ),
                    (
                      Icons.campaign_outlined,
                      'Open requests',
                      open.length.toString(),
                    ),
                    (
                      Icons.scale_outlined,
                      'Quantity requested',
                      '${_number(open.fold<double>(0, (sum, r) => sum + r.quantityNeededKg))} kg',
                    ),
                    (
                      Icons.check_circle_outline,
                      'Closed requests',
                      (matches.length - open.length).toString(),
                    ),
                  ]),
                  const SizedBox(height: 16),
                ],
                WorkspaceColumns(
                  children: [
                    if (desktop)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: filters,
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (value) {
                            setState(() {
                              _query = value;
                            });
                          },
                          onSubmitted: (_) {
                            FocusScope.of(context).unfocus();
                          },
                          decoration: InputDecoration(
                            hintText: 'Search fish wanted',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: _clearSearch,
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        if (!desktop) const SizedBox(height: 10),
                      ],
                    ),
                  ],
                ),
                if (!desktop) filters,
                const SizedBox(height: 24),
                const Text(
                  'Buyer Requests',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '${requests.length} '
                  '${requests.length == 1 ? 'request' : 'requests'}',
                  style: TextStyle(
                    color: context.fishColors.textMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                if (requests.isEmpty && _withBudget)
                  TextButton(
                    onPressed: () => setState(() => _withBudget = false),
                    child: const Text(
                      'No matches with a budget. Include all budgets',
                    ),
                  )
                else if (requests.isEmpty)
                  _emptyState()
                else
                  WorkspaceColumns(
                    allowThree: true,
                    children: [
                      for (final request in requests)
                        _requestCard(request, auth.userById(request.buyerId)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
