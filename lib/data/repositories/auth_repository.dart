// lib/data/repositories/auth_repository.dart
import 'dart:developer';

import '../../core/network/api_service.dart';

class AuthRepository {
  final ApiService api;

  AuthRepository(this.api);

  Future<String> postData({
    required String countryCode,
    required String phone,
  }) async {
    final jsonData = {'country_code': countryCode, 'phone': phone};

    log('📦 JSON Data: $jsonData');

    try {
      final response = await api.post('otp_verified', data: jsonData);

      log('✅ AUTH REPOSITORY: Response received');
      log('📊 Status Code: ${response.statusCode}');
      log('📋 Response Data: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202) {
        final data = response.data;
        log('🔑 Full Response: $data');
        // response is a Dio Response

        final access = data['token']?['access'];
        if (access != null && access is String) {
          print('Access token: $access');
          return access;
        } else {
          throw Exception('Token not found');
        }
      } else {
        throw Exception(
          'Failed to authenticate: ${response.statusCode} ${response.data}',
        );
      }
    } catch (e) {
      log('❌ AUTH REPOSITORY ERROR: $e');
      rethrow;
    }
  }
}
