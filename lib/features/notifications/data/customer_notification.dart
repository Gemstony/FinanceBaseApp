class CustomerNotification {
  const CustomerNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
  });

  final int id;
  final String type;
  final String title;
  final String message;
  final DateTime? createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  factory CustomerNotification.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final type = json['type'];
    final title = json['title'];
    final message = json['message'];
    if (id is! num ||
        type is! String ||
        title is! String ||
        message is! String) {
      throw const FormatException('Invalid customer notification.');
    }

    return CustomerNotification(
      id: id.toInt(),
      type: type,
      title: title,
      message: message,
      createdAt: _dateTime(json['created_at']),
      readAt: _dateTime(json['read_at']),
    );
  }

  CustomerNotification copyWith({DateTime? readAt}) => CustomerNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
  );

  static DateTime? _dateTime(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}

class CustomerNotificationPage {
  const CustomerNotificationPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.unreadCount,
  });

  final List<CustomerNotification> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int unreadCount;

  bool get hasMore => currentPage < lastPage;
}
