class CustomerNotification {
  const CustomerNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
    this.titleSw,
    this.messageSw,
  });

  final int id;
  final String type;
  final String title;
  final String message;
  final DateTime? createdAt;
  final DateTime? readAt;
  final String? titleSw;
  final String? messageSw;

  String titleFor(String language) =>
      language == 'sw' ? titleSw ?? title : title;
  String messageFor(String language) =>
      language == 'sw' ? messageSw ?? message : message;

  bool get isRead => readAt != null;

  factory CustomerNotification.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final type = json['type'];
    final title = json['title'];
    final message = json['message'];
    final translations = json['translations'];
    final sw = translations is Map ? translations['sw'] : null;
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
      titleSw: sw is Map && sw['title'] is String
          ? sw['title'] as String
          : null,
      messageSw: sw is Map && sw['message'] is String
          ? sw['message'] as String
          : null,
    );
  }

  CustomerNotification copyWith({DateTime? readAt}) => CustomerNotification(
    id: id,
    type: type,
    title: title,
    message: message,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
    titleSw: titleSw,
    messageSw: messageSw,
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
