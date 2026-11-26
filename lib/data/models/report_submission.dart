/// The kinds of correction a shopper can raise from a result screen.
enum ReportIssue {
  wrongStatus('Wrong halal status'),
  missingProduct('Product missing from the database'),
  wrongIngredients('Ingredients are out of date'),
  wrongImage('Wrong product photo'),
  other('Something else');

  const ReportIssue(this.label);

  final String label;
}

/// A queued community correction. The API is read-only, so submissions are
/// stored locally with a review timeline and can be exported for follow-up.
class ReportSubmission {
  const ReportSubmission({
    required this.barcode,
    required this.productName,
    required this.issue,
    required this.note,
    required this.submittedAt,
    this.imagePaths = const [],
    this.status = ReportStatus.queued,
  });

  final String barcode;
  final String productName;
  final ReportIssue issue;
  final String note;
  final DateTime submittedAt;
  final List<String> imagePaths;
  final ReportStatus status;

  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'productName': productName,
    'issue': issue.name,
    'note': note,
    'submittedAt': submittedAt.millisecondsSinceEpoch,
    'imagePaths': imagePaths,
    'status': status.name,
  };

  factory ReportSubmission.fromJson(Map<String, dynamic> json) {
    return ReportSubmission(
      barcode: (json['barcode'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? '',
      issue: ReportIssue.values.firstWhere(
        (i) => i.name == json['issue'],
        orElse: () => ReportIssue.other,
      ),
      note: (json['note'] as String?) ?? '',
      submittedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['submittedAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
      ),
      imagePaths: ((json['imagePaths'] as List?) ?? const [])
          .whereType<String>()
          .toList(),
      status: ReportStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => ReportStatus.queued,
      ),
    );
  }
}

enum ReportStatus {
  queued('Queued for review'),
  synced('Shared with the community database');

  const ReportStatus(this.label);

  final String label;
}
