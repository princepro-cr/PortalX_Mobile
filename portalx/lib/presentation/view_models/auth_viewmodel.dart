import 'package:flutter/material.dart';
import 'package:portalx/data/models/student_model.dart';
import 'package:portalx/data/repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();
  
  bool _isLoading = false;
  String _errorMessage = '';
  StudentModel? _currentUser;
  bool _biometricAvailable = false;

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  StudentModel? get currentUser => _currentUser;
  bool get biometricAvailable => _biometricAvailable;

  // Check biometric availability
  Future<void> checkBiometricAvailability() async {
    _biometricAvailable = await _repository.isBiometricAvailableAndEnabled();
    notifyListeners();
  }

  // Login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await _repository.login(email, password);

    _isLoading = false;
    
    if (result['success']) {
      _currentUser = result['user'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Login with biometric
  Future<bool> loginWithBiometric() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await _repository.loginWithBiometric();

    _isLoading = false;
    
    if (result['success']) {
      _currentUser = result['user'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Enable biometric login
  Future<bool> enableBiometric(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await _repository.enableBiometric(email, password);

    _isLoading = false;
    
    if (result['success']) {
      _biometricAvailable = true;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Disable biometric login
  Future<void> disableBiometric() async {
    await _repository.disableBiometric();
    _biometricAvailable = false;
    notifyListeners();
  }

  // Register
  Future<bool> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String studentId,
    required String gradeLevel,
    required String parentName,
    required String parentEmail,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await _repository.registerStudent(
      fullName: fullName,
      email: email,
      password: password,
      studentId: studentId,
      gradeLevel: gradeLevel,
      parentName: parentName,
      parentEmail: parentEmail,
    );

    _isLoading = false;
    
    if (result['success']) {
      _currentUser = result['user'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Forgot Password
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    final result = await _repository.forgotPassword(email);

    _isLoading = false;
    
    if (result['success']) {
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}