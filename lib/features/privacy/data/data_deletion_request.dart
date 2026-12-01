class DataDeletionRequest {
  const DataDeletionRequest({
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory DataDeletionRequest.fromJson(Map<String, dynamic> json) {
    return DataDeletionRequest(
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }
}
