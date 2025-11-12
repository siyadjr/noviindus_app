// lib/presentation/providers/auth_provider.dart
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:task_noviindus/core/services/navigation_service.dart';
import 'package:task_noviindus/data/repositories/auth_repository.dart';
import 'package:task_noviindus/data/repositories/local_storage_repository.dart';

enum AuthState { idle, loading, success, error }

class AuthProvider extends ChangeNotifier {
  
  final AuthRepository repo;
  final LocalStorageRepository localStorage;
  AuthState _state = AuthState.idle;
  String? _error;
  String? _token;

  AuthProvider(this.repo, {LocalStorageRepository? localStorage})
    : localStorage = localStorage ?? LocalStorageRepository();

  AuthState get state => _state;
  String? get error => _error;
  String? get token => _token;
  final TextEditingController phoneController = TextEditingController();
  Future<void> postData() async {
    _state = AuthState.loading;
    notifyListeners();
    try {
      final phone = '8129466718';
      final countryCode = '+91';
      final fetchedToken = await repo.postData(
        countryCode: countryCode,
        phone: phone,
      );
      _token = fetchedToken;

      await localStorage.saveToken(fetchedToken);

      _state = AuthState.success;
      log('✅ Token saved: $fetchedToken');
      NavigationService.goToHomeAndRemoveAll();
    } catch (e) {
      _error = e.toString();
      _state = AuthState.error;
      log('❌ Error in postData: $e');
    }
    notifyListeners();
  }
}
