import 'dart:typed_data';

import 'package:financebaseapp/features/documents/data/customer_document.dart';
import 'package:financebaseapp/features/profile/data/account_media_picker.dart';
import 'package:financebaseapp/features/profile/data/customer_account_api.dart';
import 'package:financebaseapp/features/profile/data/customer_profile.dart';
import 'package:financebaseapp/features/profile/data/login_history_item.dart';
import 'package:financebaseapp/features/profile/data/paginated_result.dart';

class FakeCustomerAccountApi implements CustomerAccountApi {
  CustomerProfile profile = const CustomerProfile(
    customerNumber: 'FB-123',
    fullName: 'Ada Customer',
    phone: '0712345678',
    email: 'ada@example.com',
    branchName: 'Central',
    branchCode: 'CEN',
  );
  final documents = <CustomerDocument>[];
  final historyPages = <int, PaginatedResult<LoginHistoryItem>>{};
  final requests = <String>[];
  Object? profileError;
  Object? updateError;
  Object? photoError;
  Object? documentsError;
  Object? uploadDocumentError;
  Object? historyError;

  @override
  Future<CustomerProfile> getProfile() async {
    requests.add('profile:get');
    if (profileError != null) throw profileError!;
    return profile;
  }

  @override
  Future<CustomerProfile> updateProfile(Map<String, dynamic> fields) async {
    requests.add('profile:update:$fields');
    if (updateError != null) throw updateError!;
    profile = profile.copyWith(
      email: fields['email'] as String?,
      address: fields['address'] as String?,
      occupation: fields['occupation'] as String?,
      monthlyIncome: double.tryParse('${fields['monthly_income']}'),
      dateOfBirth: fields['date_of_birth'] as String?,
      gender: fields['gender'] as String?,
    );
    return profile;
  }

  @override
  Future<PhoneChangeChallenge> startPhoneChange(String phone) async {
    requests.add('phone:start:$phone');
    return const PhoneChangeChallenge(
      maskedPhone: '07******79',
      expiresIn: 600,
    );
  }

  @override
  Future<CustomerProfile> verifyPhoneChange({
    required String phone,
    required String otp,
  }) async {
    requests.add('phone:verify:$phone:$otp');
    profile = profile.copyWith(phone: phone);
    return profile;
  }

  @override
  Future<String> uploadProfilePhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    requests.add('profile:photo:$filename:${bytes.length}');
    if (photoError != null) throw photoError!;
    const url = 'https://example.test/profile.jpg';
    profile = profile.copyWith(photoUrl: url);
    return url;
  }

  @override
  Future<PaginatedResult<CustomerDocument>> getDocuments({int page = 1}) async {
    requests.add('documents:get:$page');
    if (documentsError != null) throw documentsError!;
    const pageSize = 20;
    final start = (page - 1) * pageSize;
    final end = (start + pageSize).clamp(0, documents.length);
    return PaginatedResult<CustomerDocument>(
      items: start >= documents.length
          ? const []
          : documents.sublist(start, end),
      currentPage: page,
      lastPage: (documents.length / pageSize).ceil().clamp(1, 999),
      total: documents.length,
    );
  }

  @override
  Future<CustomerDocument> uploadDocument({
    required String documentType,
    required Uint8List bytes,
    required String filename,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    requests.add('documents:upload:$documentType:$filename:${bytes.length}');
    if (uploadDocumentError != null) throw uploadDocumentError!;
    onSendProgress?.call(bytes.length, bytes.length);
    final document = CustomerDocument(
      id: documents.length + 1,
      documentType: documentType,
      originalFilename: filename,
      verificationStatus: 'pending',
      createdAt: DateTime.utc(2026, 1, 1),
    );
    documents.insert(0, document);
    return document;
  }

  @override
  Future<PaginatedResult<LoginHistoryItem>> getLoginHistory({
    int page = 1,
  }) async {
    requests.add('history:get:$page');
    if (historyError != null) throw historyError!;
    return historyPages[page] ??
        PaginatedResult<LoginHistoryItem>(
          items: const [],
          currentPage: page,
          lastPage: page,
          total: 0,
        );
  }
}

class FakeAccountMediaPicker implements AccountMediaPicker {
  PickedMedia? photo;
  PickedMedia? document;
  Object? photoError;
  Object? documentError;
  final photoRequests = <bool>[];
  int documentRequests = 0;

  @override
  Future<PickedMedia?> pickPhoto({required bool useCamera}) async {
    photoRequests.add(useCamera);
    if (photoError != null) throw photoError!;
    return photo;
  }

  @override
  Future<PickedMedia?> pickDocument() async {
    documentRequests++;
    if (documentError != null) throw documentError!;
    return document;
  }
}
