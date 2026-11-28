class CustomerDocument {
  const CustomerDocument({
    required this.id,
    required this.documentType,
    required this.originalFilename,
    required this.verificationStatus,
    required this.createdAt,
    this.downloadUrl,
  });

  final int id;
  final String documentType;
  final String originalFilename;
  final String verificationStatus;
  final DateTime? createdAt;
  final String? downloadUrl;

  factory CustomerDocument.fromJson(Map<String, dynamic> json) {
    return CustomerDocument(
      id: json['id'] is num ? (json['id'] as num).toInt() : 0,
      documentType: _stringOrEmpty(json['document_type']),
      originalFilename: _stringOrEmpty(json['original_filename']),
      verificationStatus: _stringOrEmpty(json['verification_status']),
      createdAt: DateTime.tryParse(
        json['created_at'] is String ? json['created_at'] as String : '',
      ),
      downloadUrl: json['download_url'] is String
          ? json['download_url'] as String
          : null,
    );
  }
}

String _stringOrEmpty(Object? value) => value is String ? value : '';
