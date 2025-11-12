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

  /// Validate phone and post; shows snackbars using NavigationService.navigatorKey.
  Future<void> postData() async {
    final rawPhone = phoneController.text.trim();

    // 1) Basic empty check
    if (rawPhone.isEmpty) {
      _showErrorSnackBar('Please enter phone number');
      return;
    }

    // 2) Check 10-digit numeric phone
    final isTenDigits = RegExp(r'^\d{10}$').hasMatch(rawPhone);
    if (!isTenDigits) {
      _showErrorSnackBar('Please enter a valid 10-digit phone number');
      return;
    }

    _state = AuthState.loading;
    notifyListeners();

    try {
      // Example: you previously forced '8129466718' — if you still want that
      // behavior (for dev), you can keep this check. Otherwise remove it.
      if (rawPhone != '8129466718') {
        _showErrorSnackBar('Invalid phone number (dev check)');
        _state = AuthState.error;
        notifyListeners();
        return;
      }

      final phone = rawPhone;
      final countryCode = '+91';

      final fetchedToken = await repo.postData(
        countryCode: countryCode,
        phone: phone,
      );

      if (fetchedToken == null || fetchedToken.isEmpty) {
        _showErrorSnackBar('Failed to get token from server');
        _state = AuthState.error;
        notifyListeners();
        return;
      }

      _token = fetchedToken;
      await localStorage.saveToken(fetchedToken);

      _state = AuthState.success;
      log('✅ Token saved: $fetchedToken');

      // navigate to home using NavigationService (ensure navigatorKey set in MaterialApp)
      NavigationService.goToHomeAndRemoveAll();
    } catch (e, st) {
      _error = e.toString();
      _state = AuthState.error;
      log('❌ Error in postData: $e\n$st');
      _showErrorSnackBar('Something went wrong. Please try again.');
    } finally {
      notifyListeners();
    }
  }

  void _showErrorSnackBar(String message) {
    // Use NavigationService.navigatorKey (make sure it's assigned to MaterialApp)
    final ctx = NavigationService.navigatorKey.currentContext;
    if (ctx != null) {
      // Ensure snackbar is shown after frame to avoid scaffold missing
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      });
    } else {
      // fallback: log the message so you can debug
      log('Navigator context is null — cannot show snackbar: $message');
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }
}
