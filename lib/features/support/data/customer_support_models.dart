class CustomerSupportMessage {
  const CustomerSupportMessage({
    required this.id,
    required this.fromCustomer,
    required this.message,
    required this.createdAt,
    this.attachmentName,
    this.attachmentUrl,
  });

  final int id;
  final bool fromCustomer;
  final String message;
  final DateTime? createdAt;
  final String? attachmentName;
  final String? attachmentUrl;

  factory CustomerSupportMessage.fromJson(Map<String, dynamic> json) =>
      CustomerSupportMessage(
        id: (json['id'] as num).toInt(),
        fromCustomer: json['from_customer'] == true,
        message: json['message'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
        attachmentName: json['attachment_name'] as String?,
        attachmentUrl: json['attachment_url'] as String?,
      );
}

class CustomerSupportTicket {
  const CustomerSupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.subject,
    required this.category,
    required this.status,
    required this.updatedAt,
    this.messages = const [],
  });

  final int id;
  final String ticketNumber;
  final String subject;
  final String category;
  final String status;
  final DateTime? updatedAt;
  final List<CustomerSupportMessage> messages;

  factory CustomerSupportTicket.fromJson(Map<String, dynamic> json) =>
      CustomerSupportTicket(
        id: (json['id'] as num).toInt(),
        ticketNumber: json['ticket_number'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        category: json['category'] as String? ?? 'other',
        status: json['status'] as String? ?? 'open',
        updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
        messages: (json['messages'] as List? ?? const [])
            .map(
              (item) => CustomerSupportMessage.fromJson(
                (item as Map).map(
                  (key, value) => MapEntry(key.toString(), value),
                ),
              ),
            )
            .toList(),
      );
}
