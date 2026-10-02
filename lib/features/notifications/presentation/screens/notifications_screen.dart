import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitterbuddy/core/constants/app_colors.dart';
import 'package:splitterbuddy/core/utils/date_formatter.dart';
import 'package:splitterbuddy/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:splitterbuddy/features/expenses/data/repositories/expense_repository.dart';
import 'package:splitterbuddy/features/expenses/domain/models/pending_change.dart';
import 'package:splitterbuddy/features/expenses/presentation/controllers/expense_controller.dart';
import 'package:splitterbuddy/features/notifications/domain/models/app_notification.dart';
import 'package:splitterbuddy/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:splitterbuddy/features/workspace/presentation/controllers/workspace_controller.dart';
import 'package:splitterbuddy/shared/widgets/custom_button.dart';
import 'package:splitterbuddy/shared/widgets/empty_state_view.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifController = context.watch<NotificationController>();
    final notifications = notifController.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifController.hasUnread)
            TextButton(
              onPressed: () => notifController.markAllAsRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: "You're all caught up",
              subtitle: 'New shared expenses, edit requests, and settlement updates will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: notifications.length,
              itemBuilder: (ctx, index) {
                final notif = notifications[index];
                return _NotificationCard(notification: notif);
              },
            ),
    );
  }
}

class _NotificationCard extends StatefulWidget {
  final AppNotification notification;

  const _NotificationCard({required this.notification});

  @override
  State<_NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<_NotificationCard> {
  bool _isProcessing = false;
  PendingChange? _fetchedPendingChange;
  bool _isLoadingPendingChange = false;

  @override
  void initState() {
    super.initState();
    _fetchPendingChangeIfNeeded();
  }

  @override
  void didUpdateWidget(_NotificationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notification.id != widget.notification.id ||
        oldWidget.notification.pendingChangeId != widget.notification.pendingChangeId) {
      _fetchPendingChangeIfNeeded();
    }
  }

  void _fetchPendingChangeIfNeeded() {
    final notif = widget.notification;
    if (notif.isPendingEdit && notif.pendingChangeId != null) {
      final expController = context.read<ExpenseController>();
      final inMemory = expController.pendingChanges
          .where((p) => p.id == notif.pendingChangeId)
          .firstOrNull;
      if (inMemory == null) {
        setState(() => _isLoadingPendingChange = true);
        context
            .read<ExpenseRepository>()
            .getPendingChange(notif.workspaceId, notif.pendingChangeId!)
            .then((change) {
          if (mounted) {
            setState(() {
              _fetchedPendingChange = change;
              _isLoadingPendingChange = false;
            });
          }
        }).catchError((_) {
          if (mounted) {
            setState(() => _isLoadingPendingChange = false);
          }
        });
      }
    }
  }

  PendingChange? _resolvePendingChange(ExpenseController expController) {
    final notif = widget.notification;
    if (notif.pendingChangeId == null) return null;
    return expController.pendingChanges
            .where((p) => p.id == notif.pendingChangeId)
            .firstOrNull ??
        _fetchedPendingChange;
  }

  Future<void> _handleApprove() async {
    final notif = widget.notification;
    final expController = context.read<ExpenseController>();
    final wsController = context.read<WorkspaceController>();
    final auth = context.read<AuthController>();
    final notifController = context.read<NotificationController>();
    final currentWs = wsController.currentWorkspace;

    final pendingChange = _resolvePendingChange(expController);
    if (pendingChange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This edit request has already been reviewed or resolved.'),
          backgroundColor: AppColors.warning,
        ),
      );
      await notifController.markAsRead(notif.id);
      return;
    }

    setState(() => _isProcessing = true);
    final success = await expController.approvePendingChange(
      pendingChange: pendingChange,
      reviewerId: auth.uid,
      reviewerName: auth.displayName,
      allMemberIds: currentWs?.memberIds,
      memberNames: currentWs?.memberNames,
    );
    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (success) {
      await notifController.markAsRead(notif.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Edit accepted! Shared balance updated.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Future<void> _handleReject() async {
    final notif = widget.notification;
    final expController = context.read<ExpenseController>();
    final wsController = context.read<WorkspaceController>();
    final auth = context.read<AuthController>();
    final notifController = context.read<NotificationController>();
    final currentWs = wsController.currentWorkspace;

    final pendingChange = _resolvePendingChange(expController);
    if (pendingChange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This edit request has already been reviewed or resolved.'),
          backgroundColor: AppColors.warning,
        ),
      );
      await notifController.markAsRead(notif.id);
      return;
    }

    setState(() => _isProcessing = true);
    final success = await expController.rejectPendingChange(
      pendingChange: pendingChange,
      reviewerId: auth.uid,
      reviewerName: auth.displayName,
      allMemberIds: currentWs?.memberIds,
      memberNames: currentWs?.memberNames,
    );
    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (success) {
      await notifController.markAsRead(notif.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Edit declined. Official balance remains unchanged.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Widget _buildDiffSection(
    List<PendingChangeDiffItem> diffItems,
    PendingChange? pendingChange,
    AppNotification notif,
  ) {
    if (_isLoadingPendingChange) {
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(
              'Loading change details...',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    if (diffItems.isEmpty) {
      final summary = pendingChange?.formatDiffSummary() ?? notif.message;
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primaryLight),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                summary,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.compare_arrows_rounded, size: 16, color: AppColors.primaryLight),
              SizedBox(width: 6),
              Text(
                'What Changed:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...diffItems.map((diff) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    diff.label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
                          ),
                          child: Text(
                            diff.oldValue,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.error,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.textMuted),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
                          ),
                          child: Text(
                            diff.newValue,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notif = widget.notification;
    final notifController = context.read<NotificationController>();
    final expController = context.watch<ExpenseController>();
    final wsController = context.watch<WorkspaceController>();
    final currentWs = wsController.currentWorkspace;

    final pendingChange = _resolvePendingChange(expController);
    final hasPendingAction = notif.isPendingEdit && (pendingChange == null || pendingChange.isPending);
    final diffItems = pendingChange?.getDetailedDiffs(memberNames: currentWs?.memberNames) ?? [];

    return Card(
      color: notif.isRead ? AppColors.surface : AppColors.surfaceElevated.withValues(alpha: 0.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: notif.isRead ? AppColors.cardBorder : AppColors.primary.withValues(alpha: 0.5),
          width: notif.isRead ? 1 : 1.5,
        ),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (!notif.isRead) {
            notifController.markAsRead(notif.id);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: notif.isPendingEdit ? AppColors.badgeAmberBg : AppColors.badgeGreenBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      notif.isPendingEdit ? Icons.rule_folder_outlined : Icons.notifications_active_outlined,
                      color: notif.isPendingEdit ? AppColors.warning : AppColors.primaryLight,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                notif.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              DateFormatter.formatRelative(notif.createdAt),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          notif.message,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasPendingAction)
                _buildDiffSection(diffItems, pendingChange, notif),
              if (hasPendingAction) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Accept',
                        icon: Icons.check_circle_rounded,
                        height: 42,
                        fontSize: 13.5,
                        iconSize: 18,
                        backgroundColor: AppColors.primary,
                        isLoading: _isProcessing,
                        onPressed: _handleApprove,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        text: 'Decline',
                        icon: Icons.cancel_rounded,
                        height: 42,
                        fontSize: 13.5,
                        iconSize: 18,
                        isOutlined: true,
                        backgroundColor: AppColors.error,
                        textColor: AppColors.error,
                        isLoading: _isProcessing,
                        onPressed: _handleReject,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
