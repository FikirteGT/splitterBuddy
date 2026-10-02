import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitterbuddy/core/constants/app_colors.dart';
import 'package:splitterbuddy/core/constants/app_constants.dart';
import 'package:splitterbuddy/core/utils/currency_formatter.dart';
import 'package:splitterbuddy/core/utils/date_formatter.dart';
import 'package:splitterbuddy/features/history/presentation/controllers/history_controller.dart';
import 'package:splitterbuddy/features/history/domain/models/activity_log.dart';
import 'package:splitterbuddy/shared/widgets/empty_state_view.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final historyController = context.watch<HistoryController>();
    final logs = historyController.activityLogs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity History'),
      ),
      body: logs.isEmpty
          ? const EmptyStateView(
              icon: Icons.history_rounded,
              title: 'Your activity will appear here',
              subtitle: 'Every expense added, edited, or settled in this workspace will be recorded in this chronological log.',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: logs.length,
              itemBuilder: (ctx, index) {
                final log = logs[index];
                return _buildActivityItem(ctx, log);
              },
            ),
    );
  }

  void _showLogDetails(
    BuildContext context,
    ActivityLog log,
    String cleanDesc,
    String? changeDetails,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: iconColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cleanDesc,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.formatFull(log.timestamp),
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColors.cardBorder),
                const SizedBox(height: 14),
                _buildDetailRow('Actor', log.actorName),
                if (log.amount != null)
                  _buildDetailRow('Current Amount', CurrencyFormatter.format(log.amount!)),
                if (log.previousAmount != null)
                  _buildDetailRow('Previous Amount', CurrencyFormatter.format(log.previousAmount!)),
                if (log.paidByName != null && log.paidByName!.isNotEmpty)
                  _buildDetailRow('Payer', log.paidByName!),
                if (changeDetails != null && changeDetails.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'What Changed:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Text(
                      changeDetails,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, ActivityLog log) {
    IconData icon;
    Color iconColor;
    Color iconBg;
    String actionTitle;
    String? subDetails;

    // Clean description and extract change details if available
    String cleanDesc = log.expenseDescription ?? 'Expense';
    String? changeDetails = log.details;
    if ((changeDetails == null || changeDetails.isEmpty) && cleanDesc.contains('(') && cleanDesc.contains('➔')) {
      final match = RegExp(r'\(([^)]+➔[^)]+)\)').firstMatch(cleanDesc);
      if (match != null) {
        changeDetails = match.group(1);
      }
      cleanDesc = cleanDesc.replaceAll(RegExp(r'\s*\([^)]+➔[^)]+\)'), '').trim();
    }

    final amountStr = log.amount != null ? CurrencyFormatter.format(log.amount!) : null;
    final prevAmountStr = log.previousAmount != null ? CurrencyFormatter.format(log.previousAmount!) : null;
    final paidByStr = log.paidByName != null && log.paidByName!.isNotEmpty
        ? 'Paid by ${log.paidByName}'
        : null;

    switch (log.action) {
      case AppConstants.actionAdded:
        icon = Icons.add_circle_outline_rounded;
        iconColor = AppColors.primary;
        iconBg = AppColors.badgeGreenBg;
        actionTitle = '${log.actorName} added "$cleanDesc"';
        final details = <String>[];
        if (amountStr != null) details.add(amountStr);
        if (paidByStr != null) details.add(paidByStr);
        subDetails = details.isNotEmpty ? details.join(' • ') : null;
        break;

      case AppConstants.actionEdited:
        icon = Icons.edit_outlined;
        iconColor = AppColors.info;
        iconBg = AppColors.badgeBlueBg;
        actionTitle = '${log.actorName} updated "$cleanDesc"';
        final details = <String>[];
        if (prevAmountStr != null && amountStr != null && prevAmountStr != amountStr) {
          details.add('$prevAmountStr → $amountStr');
        } else if (amountStr != null) {
          details.add(amountStr);
        }
        if (paidByStr != null) details.add(paidByStr);
        subDetails = details.isNotEmpty ? details.join(' • ') : null;
        break;

      case AppConstants.actionProposedEdit:
        icon = Icons.rule_folder_outlined;
        iconColor = AppColors.warning;
        iconBg = AppColors.badgeAmberBg;
        actionTitle = '${log.actorName} requested edit on "$cleanDesc"';
        final details = <String>[];
        if (prevAmountStr != null && amountStr != null && prevAmountStr != amountStr) {
          details.add('Proposed: $prevAmountStr → $amountStr');
        } else if (amountStr != null) {
          details.add('Proposed: $amountStr');
        }
        if (paidByStr != null) details.add(paidByStr);
        subDetails = details.isNotEmpty ? details.join(' • ') : null;
        break;

      case AppConstants.actionApprovedEdit:
        icon = Icons.check_circle_outline_rounded;
        iconColor = AppColors.success;
        iconBg = AppColors.badgeGreenBg;
        actionTitle = '${log.actorName} approved edit on "$cleanDesc"';
        final details = <String>[];
        if (amountStr != null) details.add(amountStr);
        if (paidByStr != null) details.add(paidByStr);
        subDetails = details.isNotEmpty ? details.join(' • ') : null;
        break;

      case AppConstants.actionRejectedEdit:
        icon = Icons.cancel_outlined;
        iconColor = AppColors.error;
        iconBg = AppColors.badgeRedBg;
        actionTitle = '${log.actorName} declined proposed edit on "$cleanDesc"';
        if (amountStr != null) subDetails = amountStr;
        break;

      case AppConstants.actionDeleted:
        icon = Icons.delete_outline_rounded;
        iconColor = AppColors.error;
        iconBg = AppColors.badgeRedBg;
        actionTitle = '${log.actorName} deleted "$cleanDesc"';
        if (amountStr != null) subDetails = amountStr;
        break;

      case AppConstants.actionSettled:
        icon = Icons.handshake_rounded;
        iconColor = AppColors.primaryLight;
        iconBg = AppColors.badgeGreenBg;
        actionTitle = '${log.actorName} settled the balance';
        if (amountStr != null) subDetails = 'Settled amount: $amountStr';
        break;

      default:
        icon = Icons.info_outline_rounded;
        iconColor = AppColors.textSecondary;
        iconBg = AppColors.surfaceElevated;
        actionTitle = '${log.actorName} updated "$cleanDesc"';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showLogDetails(context, log, cleanDesc, changeDetails, icon, iconColor, iconBg),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      actionTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    if (subDetails != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subDetails,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                    if (changeDetails != null && changeDetails.isNotEmpty) ...[
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.difference_rounded,
                              size: 13,
                              color: AppColors.primaryLight,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                changeDetails,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Text(
                      DateFormatter.formatRelative(log.timestamp),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
