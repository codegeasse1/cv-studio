class CoverLetterDocument {
  final String id;
  final String resumeId;
  final String title;
  final String date;
  final String recipientName;
  final String recipientTitle;
  final String companyName;
  final String companyAddress;
  final String salutation;
  final String body;
  final String closing;
  final DateTime updatedAt;

  const CoverLetterDocument({
    required this.id,
    required this.resumeId,
    this.title = 'Cover Letter',
    this.date = '',
    this.recipientName = 'Hiring Manager',
    this.recipientTitle = '',
    this.companyName = '',
    this.companyAddress = '',
    this.salutation = 'Dear Hiring Manager,',
    this.body = '',
    this.closing = 'Sincerely,',
    required this.updatedAt,
  });

  CoverLetterDocument copyWith({
    String? id,
    String? resumeId,
    String? title,
    String? date,
    String? recipientName,
    String? recipientTitle,
    String? companyName,
    String? companyAddress,
    String? salutation,
    String? body,
    String? closing,
    DateTime? updatedAt,
  }) {
    return CoverLetterDocument(
      id: id ?? this.id,
      resumeId: resumeId ?? this.resumeId,
      title: title ?? this.title,
      date: date ?? this.date,
      recipientName: recipientName ?? this.recipientName,
      recipientTitle: recipientTitle ?? this.recipientTitle,
      companyName: companyName ?? this.companyName,
      companyAddress: companyAddress ?? this.companyAddress,
      salutation: salutation ?? this.salutation,
      body: body ?? this.body,
      closing: closing ?? this.closing,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'resumeId': resumeId,
        'title': title,
        'date': date,
        'recipientName': recipientName,
        'recipientTitle': recipientTitle,
        'companyName': companyName,
        'companyAddress': companyAddress,
        'salutation': salutation,
        'body': body,
        'closing': closing,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CoverLetterDocument.fromJson(Map<String, dynamic> json) => CoverLetterDocument(
        id: json['id'] as String? ?? 'cl-1',
        resumeId: json['resumeId'] as String? ?? '',
        title: json['title'] as String? ?? 'Cover Letter',
        date: json['date'] as String? ?? '',
        recipientName: json['recipientName'] as String? ?? 'Hiring Manager',
        recipientTitle: json['recipientTitle'] as String? ?? '',
        companyName: json['companyName'] as String? ?? '',
        companyAddress: json['companyAddress'] as String? ?? '',
        salutation: json['salutation'] as String? ?? 'Dear Hiring Manager,',
        body: json['body'] as String? ?? '',
        closing: json['closing'] as String? ?? 'Sincerely,',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}
