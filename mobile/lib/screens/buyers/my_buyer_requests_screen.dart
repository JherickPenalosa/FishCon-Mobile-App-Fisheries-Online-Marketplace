import '../../widgets/workspace_columns.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../models/buyer_request.dart';
import '../../models/catch_listing.dart';
import '../../models/post_comment.dart';
import '../../providers/auth_provider.dart';
import '../../providers/buyer_requests_provider.dart';
import '../../providers/comments_provider.dart';
import '../../widgets/fishcon_app_bar.dart';
import '../../widgets/harbor_banner.dart';
import '../../widgets/post_comments_section.dart';
import 'buyer_request_details_screen.dart';
import 'buyer_request_form_screen.dart';

enum _RequestAction { changeStatus, delete }

/// Lets buyers manage their own public fish requests.
class MyBuyerRequestsScreen extends StatefulWidget {
  const MyBuyerRequestsScreen({super.key, required this.onCatchSelected});

  final ValueChanged<CatchListing> onCatchSelected;

  @override
  State<MyBuyerRequestsScreen> createState() => _MyBuyerRequestsScreenState();
}

class _MyBuyerRequestsScreenState extends State<MyBuyerRequestsScreen> {
  BuyerRequestStatus? _selectedStatus;
  bool _processing = false;

  String _number(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _dateLabel(DateTime value) {
    final local = value.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  void _openForm({String? requestId}) {
    if (_processing) {
      return;
    }

    Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BuyerRequestFormScreen(requestId: requestId),
      ),
    );
  }

  void _openRequest(BuyerRequest request) {
    if (_processing) {
      return;
    }

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BuyerRequestDetailsScreen(
          requestId: request.id,
          onEditRequest: (selectedRequest) {
            _openForm(requestId: selectedRequest.id);
          },
          commentsBuilder: (postContext, selectedRequest) {
            return PostCommentsSection(
              key: ValueKey('buyer_request_${selectedRequest.id}'),
              postType: CommentPostType.buyerRequest,
              postId: selectedRequest.id,
              onCatchSelected: widget.onCatchSelected,
            );
          },
        ),
      ),
    );
  }

  Future<void> _manageRequest(
    BuyerRequest request,
    _RequestAction action,
  ) async {
    if (_processing) {
      return;
    }

    final accountId = context.read<AuthProvider>().currentUser?.id;

    if (accountId == null) {
      return;
    }

    final deleting = action == _RequestAction.delete;

    final title = deleting
        ? 'Delete this request?'
        : request.isOpen
        ? 'Close this request?'
        : 'Reopen this request?';

    final message = deleting
        ? 'This post and its public thread will no longer be '
              'accessible. Existing catch orders are unaffected.'
        : request.isOpen
        ? 'Fishermen will see that this request is closed. '
              'Existing comments will remain viewable.'
        : 'Fishermen will be able to respond to this request again.';

    final buttonLabel = deleting
        ? 'Delete Request'
        : request.isOpen
        ? 'Close Request'
        : 'Reopen Request';

    setState(() {
      _processing = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(buttonLabel),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) {
        return;
      }

      final owner = context.read<AuthProvider>().currentUser;

      if (owner == null || owner.id != accountId) {
        return;
      }

      final provider = context.read<BuyerRequestsProvider>();

      final error = deleting
          ? provider.deleteRequest(owner: owner, requestId: request.id)
          : provider.setStatus(
              owner: owner,
              requestId: request.id,
              status: request.isOpen
                  ? BuyerRequestStatus.closed
                  : BuyerRequestStatus.open,
            );

      final successMessage = deleting
          ? 'Buyer request deleted'
          : request.isOpen
          ? 'Buyer request closed'
          : 'Buyer request reopened';

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error ?? successMessage)));
    } finally {
      if (mounted) {
        setState(() {
          _processing = false;
        });
      }
    }
  }

  Widget _filters() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: _selectedStatus == null,
          onSelected: (_) {
            setState(() {
              _selectedStatus = null;
            });
          },
        ),
        for (final status in BuyerRequestStatus.values)
          ChoiceChip(
            label: Text(status.label),
            selected: _selectedStatus == status,
            onSelected: (_) {
              setState(() {
                _selectedStatus = status;
              });
            },
          ),
      ],
    );
  }

  Widget _requestCard(BuyerRequest request, {required int commentCount}) {
    return Padding(
      key: ValueKey(request.id),
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: context.fishColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.fishColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _processing ? null : () => _openRequest(request),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Looking for ${request.fishName}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Request options',
                      enabled: !_processing,
                      onSelected: (action) {
                        switch (action) {
                          case 'edit':
                            _openForm(requestId: request.id);
                            break;

                          case 'status':
                            _manageRequest(
                              request,
                              _RequestAction.changeStatus,
                            );
                            break;

                          case 'delete':
                            _manageRequest(request, _RequestAction.delete);
                            break;
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit Request'),
                        ),
                        PopupMenuItem(
                          value: 'status',
                          child: Text(
                            request.isOpen ? 'Close Request' : 'Reopen Request',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete Request'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
                  style: TextStyle(color: context.fishColors.textSecondary),
                ),
                const SizedBox(height: 12),
                Text(
                  request.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.fishColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  request.status.label,
                  style: TextStyle(
                    color: request.isOpen
                        ? context.fishColors.success
                        : context.fishColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Posted ${_dateLabel(request.postedAt)}',
                  style: TextStyle(
                    color: context.fishColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '$commentCount '
                  '${commentCount == 1 ? 'comment or reply' : 'comments and replies'}'
                  ' · View Post',
                  style: TextStyle(
                    color: context.fishColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final appBar = FishConAppBar(
      title: 'My Buyer Requests',
      showBackButton: true,
      onSettingsPressed: () {
        if (!_processing) {
          AccountShell.openSettings(context);
        }
      },
      onNotificationsPressed: () {
        if (!_processing) {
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
              'This page is for buyer accounts.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final provider = context.watch<BuyerRequestsProvider>();
    final comments = context.watch<CommentsProvider>();

    final allRequests = provider.requestsFor(user.id);
    final visibleRequests = allRequests
        .where(
          (request) =>
              _selectedStatus == null || request.status == _selectedStatus,
        )
        .toList();

    final desktop = WorkspaceColumns.desktop(context);
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: desktop ? 1180 : 600),
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: visibleRequests.isEmpty
                  ? 2
                  : (desktop
                            ? (visibleRequests.length + 1) ~/ 2
                            : visibleRequests.length) +
                        1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HarborBanner(
                        heading: 'Your buying requests',
                        description:
                            '${allRequests.where((item) => item.isOpen).length} open · ${allRequests.length} total',
                        symbol: Icons.campaign_outlined,
                        actions: [
                          FilledButton.icon(
                            onPressed: _processing ? null : () => _openForm(),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Create Buyer Request'),
                          ),
                        ],
                      ),
                      _filters(),
                      const SizedBox(height: 16),
                      Text(
                        '${visibleRequests.length} '
                        '${visibleRequests.length == 1 ? 'request' : 'requests'}',
                        style: TextStyle(
                          color: context.fishColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }

                if (visibleRequests.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        Text(
                          allRequests.isEmpty
                              ? 'No buyer requests yet'
                              : 'No matching requests',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          allRequests.isEmpty
                              ? 'Create a request to tell fishermen '
                                    'what fish you are looking for.'
                              : 'Choose another status filter '
                                    'to view your other posts.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.fishColors.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final first = (index - 1) * (desktop ? 2 : 1);
                return WorkspaceColumns(
                  children: [
                    for (final request
                        in visibleRequests.skip(first).take(desktop ? 2 : 1))
                      _requestCard(
                        request,
                        commentCount: comments.commentCountFor(
                          postType: CommentPostType.buyerRequest,
                          postId: request.id,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
