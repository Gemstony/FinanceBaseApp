import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/features/profile/data/customer_account_api.dart';

void main() {
  late Dio dio;
  late CustomerAccountApiService api;

  setUp(() {
    dio = Dio();
    api = CustomerAccountApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );
  });

  test(
    'profile photo endpoint path resolves to the configured API host',
    () async {
      final localDio = Dio();
      localDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: {
                  'success': true,
                  'data': {
                    'customer': {
                      'customer_number': 'CUS-PHOTO',
                      'full_name': 'Photo Customer',
                      'phone': '0712345678',
                      'photo_url': '/customer-profile-photos/12?v=photo-hash',
                    },
                  },
                },
              ),
            );
          },
        ),
      );
      final localApi = CustomerAccountApiService(
        apiClient: ApiClient(
          config: AppConfig.forEnvironment(
            AppEnvironment.development,
            apiBaseUrl: 'http://10.0.2.2:8000',
          ),
          dio: localDio,
        ),
      );

      final profile = await localApi.getProfile();

      expect(
        profile.photoUrl,
        'http://10.0.2.2:8000/customer-profile-photos/12?v=photo-hash',
      );
    },
  );

  test(
    'profile update is fetched back from the customer profile endpoint',
    () async {
      final requests = <RequestOptions>[];
      var email = 'old@example.com';
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            if (options.method == 'PATCH') {
              email = (options.data as Map)['email'] as String;
            }
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: {
                  'success': true,
                  'data': {
                    'customer': {
                      'customer_number': 'FB-123',
                      'full_name': 'Ada Customer',
                      'phone': '0712345678',
                      'email': email,
                      'address': '14 Market Street',
                      'occupation': 'Accountant',
                      'monthly_income': '45000.75',
                      'date_of_birth': '1992-05-17',
                      'gender': 'female',
                      'photo_url': null,
                      'branch': {'name': 'Central', 'code': 'CEN'},
                    },
                  },
                },
              ),
            );
          },
        ),
      );

      final before = await api.getProfile();
      final after = await api.updateProfile({'email': 'new@example.com'});

      expect(before.email, 'old@example.com');
      expect(after.email, 'new@example.com');
      expect(after.phone, '0712345678');
      expect(after.branchName, 'Central');
      expect(after.address, '14 Market Street');
      expect(after.occupation, 'Accountant');
      expect(after.monthlyIncome, 45000.75);
      expect(after.dateOfBirth, '1992-05-17');
      expect(after.gender, 'female');
      expect(requests.map((request) => request.uri.path), [
        '/api/v1/me',
        '/api/v1/me',
        '/api/v1/me',
      ]);
      expect(requests[1].data, {'email': 'new@example.com'});
      expect(requests[2].method, 'GET');
    },
  );

  test('phone change uses its dedicated OTP endpoints', () async {
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final path = options.uri.path;
          final data = path.endsWith('/start')
              ? {'masked_phone': '07******79', 'expires_in': 600}
              : path.endsWith('/verify')
              ? {'customer': {}}
              : {
                  'customer': {
                    'customer_number': 'FB-123',
                    'full_name': 'Ada Customer',
                    'phone': '0712345679',
                    'email': 'ada@example.com',
                  },
                };
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: path.endsWith('/start') ? 202 : 200,
              data: {'success': true, 'data': data},
            ),
          );
        },
      ),
    );

    final challenge = await api.startPhoneChange('0712345679');
    final profile = await api.verifyPhoneChange(
      phone: '0712345679',
      otp: '123456',
    );

    expect(challenge.maskedPhone, '07******79');
    expect(challenge.expiresIn, 600);
    expect(profile.phone, '0712345679');
    expect(requests[0].uri.path, '/api/v1/me/phone-change/start');
    expect(requests[0].data, {'phone': '0712345679'});
    expect(requests[1].uri.path, '/api/v1/me/phone-change/verify');
    expect(requests[1].data, {'phone': '0712345679', 'otp': '123456'});
    expect(requests[2].method, 'GET');
  });

  test('photo and document uploads use multipart payloads', () async {
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final data = options.uri.path.endsWith('/photo')
              ? {'photo_url': 'https://financebase.test/storage/profile.jpg'}
              : {
                  'document': {
                    'id': 7,
                    'document_type': 'National ID',
                    'original_filename': 'identity.pdf',
                    'verification_status': 'pending',
                    'created_at': '2026-11-28T10:00:00Z',
                  },
                };
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 201,
              data: {'success': true, 'data': data, 'message': 'Uploaded.'},
            ),
          );
        },
      ),
    );

    final bytes = Uint8List.fromList([1, 2, 3]);
    await api.uploadProfilePhoto(bytes: bytes, filename: 'profile.png');
    final uploaded = await api.uploadDocument(
      documentType: 'National ID',
      bytes: bytes,
      filename: 'identity.pdf',
    );

    expect(uploaded.documentType, 'National ID');
    expect(requests[0].uri.path, '/api/v1/me/photo');
    expect(requests[1].uri.path, '/api/v1/me/documents');
    final photoForm = requests[0].data as FormData;
    expect(photoForm.files.single.key, 'photo');
    expect(photoForm.files.single.value.filename, 'profile.png');
    final documentForm = requests[1].data as FormData;
    expect(documentForm.fields.map((entry) => (entry.key, entry.value)), [
      ('document_type', 'National ID'),
    ]);
    expect(documentForm.files.single.key, 'file');
    expect(documentForm.files.single.value.filename, 'identity.pdf');
  });

  test('document and login-history endpoints decode pagination', () async {
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final isDocuments = options.uri.path.endsWith('/documents');
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: {
                'success': true,
                'data': {
                  'items': [
                    isDocuments
                        ? {
                            'id': 2,
                            'document_type': 'Passport',
                            'original_filename': 'passport.pdf',
                            'verification_status': 'verified',
                            'created_at': '2026-11-27T10:00:00Z',
                          }
                        : {
                            'id': 4,
                            'event': 'login_success',
                            'created_at': '2026-11-27T10:00:00Z',
                          },
                  ],
                },
                'meta': {
                  'current_page': 2,
                  'last_page': 3,
                  'per_page': 20,
                  'total': 45,
                },
              },
            ),
          );
        },
      ),
    );

    final documents = await api.getDocuments(page: 2);
    final history = await api.getLoginHistory(page: 2);

    expect(documents.items.single.documentType, 'Passport');
    expect(documents.hasMore, isTrue);
    expect(documents.total, 45);
    expect(history.items.single.event, 'login_success');
    expect(history.items.single.createdAt, isNotNull);
    expect(requests[0].queryParameters, {'page': 2, 'per_page': 20});
    expect(requests[1].uri.path, '/api/v1/me/login-history');
  });

  test(
    'unauthorized profile response expires and clears the session',
    () async {
      final storage = _MemoryTokenStorage('expired-token');
      final session = AuthSession(tokenStorage: storage);
      await session.restoration;
      final dio = Dio();
      final securedApi = CustomerAccountApiService(
        apiClient: ApiClient(
          config: AppConfig.forEnvironment(AppEnvironment.development),
          dio: dio,
          tokenStorage: storage,
          onUnauthorized: session.expireSession,
        ),
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<dynamic>(
                  requestOptions: options,
                  statusCode: 401,
                ),
              ),
            );
          },
        ),
      );

      await expectLater(securedApi.getProfile(), throwsA(isA<ApiException>()));

      expect(session.isAuthenticated, isFalse);
      expect(storage.token, isNull);
      session.dispose();
    },
  );
}

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage(this.token);

  String? token;

  @override
  Future<void> deleteToken() async {
    token = null;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async {
    this.token = token;
  }
}
