class CustomerProfile {
  const CustomerProfile({
    required this.customerNumber,
    required this.fullName,
    required this.phone,
    this.email,
    this.branchName,
    this.branchCode,
    this.photoUrl,
    this.address,
    this.occupation,
    this.monthlyIncome,
    this.dateOfBirth,
    this.gender,
  });

  final String customerNumber;
  final String fullName;
  final String phone;
  final String? email;
  final String? branchName;
  final String? branchCode;
  final String? photoUrl;
  final String? address;
  final String? occupation;
  final double? monthlyIncome;
  final String? dateOfBirth;
  final String? gender;

  CustomerProfile copyWith({
    String? phone,
    String? email,
    String? photoUrl,
    String? address,
    String? occupation,
    double? monthlyIncome,
    String? dateOfBirth,
    String? gender,
  }) {
    return CustomerProfile(
      customerNumber: customerNumber,
      fullName: fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      branchName: branchName,
      branchCode: branchCode,
      photoUrl: photoUrl ?? this.photoUrl,
      address: address ?? this.address,
      occupation: occupation ?? this.occupation,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
    );
  }

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    final branch = _asMap(json['branch']);
    return CustomerProfile(
      customerNumber: _stringOrEmpty(json['customer_number']),
      fullName: _stringOrEmpty(json['full_name']),
      phone: _stringOrEmpty(json['phone']),
      email: _optionalString(json['email']),
      branchName: _optionalString(branch?['name']),
      branchCode: _optionalString(branch?['code']),
      photoUrl: _optionalString(json['photo_url']),
      address: _optionalString(json['address']),
      occupation: _optionalString(json['occupation']),
      monthlyIncome: _doubleOrNull(json['monthly_income']),
      dateOfBirth: _optionalString(json['date_of_birth']),
      gender: _optionalString(json['gender']),
    );
  }
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is! Map) return null;
  return value.map((key, value) => MapEntry(key.toString(), value));
}

String _stringOrEmpty(Object? value) => value is String ? value : '';

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

double? _doubleOrNull(Object? value) =>
    value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');
