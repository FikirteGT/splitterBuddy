import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import 'expense_category.dart';

class PendingChange {
  final String id;
  final String expenseId;
  final String workspaceId;
  final String periodId;
  final String requesterId;
  final String requesterName;
  final String partnerId;
  final Map<String, dynamic> originalValues; // description, amount, paidBy
  final Map<String, dynamic> proposedValues; // description, amount, paidBy
  final String status; // PENDING, APPROVED, REJECTED
  final DateTime createdAt;
  final DateTime? reviewedAt;

  const PendingChange({
    required this.id,
    required this.expenseId,
    required this.workspaceId,
    required this.periodId,
    required this.requesterId,
    required this.requesterName,
    required this.partnerId,
    required this.originalValues,
    required this.proposedValues,
    this.status = AppConstants.pendingChangePending,
    required this.createdAt,
    this.reviewedAt,
  });

  bool get isPending => status == AppConstants.pendingChangePending;
  bool get isApproved => status == AppConstants.pendingChangeApproved;
  bool get isRejected => status == AppConstants.pendingChangeRejected;

  String get originalDescription => originalValues['description']?.toString() ?? '';
  double get originalAmount => (originalValues['amount'] is num) ? (originalValues['amount'] as num).toDouble() : 0.0;
  String get originalPaidBy => originalValues['paidBy']?.toString() ?? '';
  String? get originalCategory => originalValues['category']?.toString();
  String? get originalSplitType => originalValues['splitType']?.toString();
  Map<String, double>? get originalSplitDetails {
    final raw = originalValues['splitDetails'];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
    }
    return null;
  }
  String? get originalSplitSingleMemberId => originalValues['splitSingleMemberId']?.toString();
  String? get originalReceiptUrl => originalValues['receiptUrl']?.toString();
  String? get originalReceiptPath => originalValues['receiptPath']?.toString();

  String get proposedDescription => proposedValues['description']?.toString() ?? '';
  double get proposedAmount => (proposedValues['amount'] is num) ? (proposedValues['amount'] as num).toDouble() : 0.0;
  String get proposedPaidBy => proposedValues['paidBy']?.toString() ?? '';
  String? get proposedCategory => proposedValues['category']?.toString();
  String? get proposedSplitType => proposedValues['splitType']?.toString();
  Map<String, double>? get proposedSplitDetails {
    final raw = proposedValues['splitDetails'];
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
    }
    return null;
  }
  String? get proposedSplitSingleMemberId => proposedValues['splitSingleMemberId']?.toString();
  String? get proposedReceiptUrl => proposedValues['receiptUrl']?.toString();
  String? get proposedReceiptPath => proposedValues['receiptPath']?.toString();

  String _formatSplitType(String? type) {
    if (type == null) return 'Equally';
    switch (type) {
      case AppConstants.splitEqual:
        return 'Equally';
      case AppConstants.splitPercentage:
        return 'Percentage';
      case AppConstants.splitCustom:
        return 'Custom Amount';
      case AppConstants.splitSingle:
        return 'Single Member';
      default:
        return type;
    }
  }

  /// Returns a concise string describing all changes, e.g. "Amount: 500 ETB ➔ 600 ETB, Description: 'Food' ➔ 'Dinner'"
  String formatDiffSummary({Map<String, String>? memberNames}) {
    final diffs = <String>[];

    if (originalDescription.trim() != proposedDescription.trim() && proposedDescription.isNotEmpty) {
      diffs.add('Description: "$originalDescription" ➔ "$proposedDescription"');
    }

    if ((originalAmount - proposedAmount).abs() > 0.009 && proposedAmount > 0) {
      diffs.add('Amount: ${originalAmount.toStringAsFixed(2)} ETB ➔ ${proposedAmount.toStringAsFixed(2)} ETB');
    }

    final oldCat = originalCategory != null ? ExpenseCategory.find(originalCategory!).name : null;
    final newCat = proposedCategory != null ? ExpenseCategory.find(proposedCategory!).name : null;
    if (oldCat != null && newCat != null && oldCat != newCat) {
      diffs.add('Category: $oldCat ➔ $newCat');
    }

    if (originalPaidBy != proposedPaidBy && proposedPaidBy.isNotEmpty) {
      final oldName = memberNames?[originalPaidBy] ?? originalPaidBy;
      final newName = memberNames?[proposedPaidBy] ?? proposedPaidBy;
      diffs.add('Paid By: $oldName ➔ $newName');
    }

    if (originalSplitType != proposedSplitType && proposedSplitType != null) {
      diffs.add('Split: ${_formatSplitType(originalSplitType)} ➔ ${_formatSplitType(proposedSplitType)}');
    } else if (originalSplitDetails != null || proposedSplitDetails != null) {
      final oldD = originalSplitDetails ?? {};
      final newD = proposedSplitDetails ?? {};
      if (oldD.toString() != newD.toString()) {
        diffs.add('Split: Ratios Updated');
      }
    }

    if (originalSplitSingleMemberId != proposedSplitSingleMemberId && proposedSplitSingleMemberId != null) {
      final oldM = memberNames?[originalSplitSingleMemberId] ?? originalSplitSingleMemberId ?? 'None';
      final newM = memberNames?[proposedSplitSingleMemberId] ?? proposedSplitSingleMemberId!;
      diffs.add('Assigned To: $oldM ➔ $newM');
    }

    final hadOldReceipt = originalReceiptUrl != null && originalReceiptUrl!.isNotEmpty;
    final hasNewReceipt = proposedReceiptUrl != null && proposedReceiptUrl!.isNotEmpty;
    if (hadOldReceipt != hasNewReceipt) {
      diffs.add(hasNewReceipt ? 'Receipt: Added' : 'Receipt: Removed');
    }

    if (diffs.isEmpty) {
      return 'Expense details updated';
    }
    return diffs.join(', ');
  }

  /// Returns structured diff items for rendering visual comparisons in UI cards.
  List<PendingChangeDiffItem> getDetailedDiffs({Map<String, String>? memberNames}) {
    final items = <PendingChangeDiffItem>[];

    if (originalDescription.trim() != proposedDescription.trim() && proposedDescription.isNotEmpty) {
      items.add(PendingChangeDiffItem(
        label: 'Description',
        oldValue: originalDescription,
        newValue: proposedDescription,
      ));
    }

    if ((originalAmount - proposedAmount).abs() > 0.009 && proposedAmount > 0) {
      items.add(PendingChangeDiffItem(
        label: 'Amount',
        oldValue: '${originalAmount.toStringAsFixed(2)} ETB',
        newValue: '${proposedAmount.toStringAsFixed(2)} ETB',
      ));
    }

    final oldCat = originalCategory != null ? ExpenseCategory.find(originalCategory!).name : null;
    final newCat = proposedCategory != null ? ExpenseCategory.find(proposedCategory!).name : null;
    if (oldCat != null && newCat != null && oldCat != newCat) {
      items.add(PendingChangeDiffItem(
        label: 'Category',
        oldValue: oldCat,
        newValue: newCat,
      ));
    }

    if (originalPaidBy != proposedPaidBy && proposedPaidBy.isNotEmpty) {
      final oldName = memberNames?[originalPaidBy] ?? originalPaidBy;
      final newName = memberNames?[proposedPaidBy] ?? proposedPaidBy;
      items.add(PendingChangeDiffItem(
        label: 'Paid By',
        oldValue: oldName,
        newValue: newName,
      ));
    }

    if (originalSplitType != proposedSplitType && proposedSplitType != null) {
      items.add(PendingChangeDiffItem(
        label: 'Split Type',
        oldValue: _formatSplitType(originalSplitType),
        newValue: _formatSplitType(proposedSplitType),
      ));
    } else if (originalSplitDetails != null || proposedSplitDetails != null) {
      final oldD = originalSplitDetails ?? {};
      final newD = proposedSplitDetails ?? {};
      if (oldD.toString() != newD.toString()) {
        items.add(const PendingChangeDiffItem(
          label: 'Split Ratios',
          oldValue: 'Previous shares',
          newValue: 'Adjusted shares',
        ));
      }
    }

    if (originalSplitSingleMemberId != proposedSplitSingleMemberId && proposedSplitSingleMemberId != null) {
      final oldM = memberNames?[originalSplitSingleMemberId] ?? originalSplitSingleMemberId ?? 'None';
      final newM = memberNames?[proposedSplitSingleMemberId] ?? proposedSplitSingleMemberId!;
      items.add(PendingChangeDiffItem(
        label: 'Assigned To',
        oldValue: oldM,
        newValue: newM,
      ));
    }

    final hadOldReceipt = originalReceiptUrl != null && originalReceiptUrl!.isNotEmpty;
    final hasNewReceipt = proposedReceiptUrl != null && proposedReceiptUrl!.isNotEmpty;
    if (hadOldReceipt != hasNewReceipt) {
      items.add(PendingChangeDiffItem(
        label: 'Receipt',
        oldValue: hadOldReceipt ? 'Attached' : 'None',
        newValue: hasNewReceipt ? 'New image attached' : 'Removed',
      ));
    }

    return items;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expenseId': expenseId,
      'workspaceId': workspaceId,
      'periodId': periodId,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'partnerId': partnerId,
      'originalValues': originalValues,
      'proposedValues': proposedValues,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      if (reviewedAt != null) 'reviewedAt': Timestamp.fromDate(reviewedAt!),
    };
  }

  factory PendingChange.fromMap(Map<String, dynamic> map, String documentId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return PendingChange(
      id: documentId.isNotEmpty ? documentId : (map['id'] ?? ''),
      expenseId: map['expenseId'] ?? '',
      workspaceId: map['workspaceId'] ?? '',
      periodId: map['periodId'] ?? '',
      requesterId: map['requesterId'] ?? '',
      requesterName: map['requesterName'] ?? 'Partner',
      partnerId: map['partnerId'] ?? '',
      originalValues: Map<String, dynamic>.from(map['originalValues'] ?? {}),
      proposedValues: Map<String, dynamic>.from(map['proposedValues'] ?? {}),
      status: map['status'] ?? AppConstants.pendingChangePending,
      createdAt: parseDate(map['createdAt']),
      reviewedAt: map['reviewedAt'] != null ? parseDate(map['reviewedAt']) : null,
    );
  }
}

class PendingChangeDiffItem {
  final String label;
  final String oldValue;
  final String newValue;

  const PendingChangeDiffItem({
    required this.label,
    required this.oldValue,
    required this.newValue,
  });
}
