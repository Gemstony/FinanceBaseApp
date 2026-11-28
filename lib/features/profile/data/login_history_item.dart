class LoginHistoryItem {
  const LoginHistoryItem({
    required this.id,
    required this.event,
    required this.createdAt,
  });

  final int id;
  final String event;
  final DateTime? createdAt;

  factory LoginHistoryItem.fromJson(Map<String, dynamic> json) {
    return LoginHistoryItem(
      id: _intOrZero(json['id']),
      event: json['event'] is String ? json['event'] as String : 'activity',
      createdAt: DateTime.tryParse(
        json['created_at'] is String ? json['created_at'] as String : '',
      ),
    );
  }
}

int _intOrZero(Object? value) => value is num ? value.toInt() : 0;
