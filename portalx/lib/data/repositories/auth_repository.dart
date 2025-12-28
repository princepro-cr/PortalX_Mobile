import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portalx/core/services/biometric_service.dart';
import 'package:portalx/data/models/student_model.dart';
 
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final BiometricService _biometricService = BiometricService();

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection('students')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        return {
          'success': false,
          'message': 'User not found in database',
          'user': null,
        };
      }

      final student = StudentModel.fromJson(userDoc.data()!);

      return {
        'success': true,
        'message': 'Login successful',
        'user': student,
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed';
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        message = 'Invalid email or password';
      } else if (e.code == 'user-disabled') {
        message = 'This account has been disabled';
      }
      return {
        'success': false,
        'message': message,
        'user': null,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred',
        'user': null,
      };
    }
  }

  // Login with biometric (using stored credentials)
  Future<Map<String, dynamic>> loginWithBiometric() async {
    try {
      final credentials = await _biometricService.getStoredCredentials();
      final email = credentials['email'];
      final password = credentials['password'];

      if (email == null || password == null) {
        return {
          'success': false,
          'message': 'No stored credentials found',
          'user': null,
        };
      }

      // Authenticate with biometric first
      final authenticated = await _biometricService.authenticate(
        reason: 'Login to PortalX',
      );

      if (!authenticated) {
        return {
          'success': false,
          'message': 'Biometric authentication failed',
          'user': null,
        };
      }

      // Now login with stored credentials
      return await login(email, password);
    } catch (e) {
      return {
        'success': false,
        'message': 'Biometric login failed',
        'user': null,
      };
    }
  }

  // Register Student
  Future<Map<String, dynamic>> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String studentId,
    required String gradeLevel,
    required String parentName,
    required String parentEmail,
  }) async {
    try {
      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user!.updateDisplayName(fullName);

      // Create student profile in Firestore
      final student = StudentModel(
        id: userCredential.user!.uid,
        email: email,
        fullName: fullName,
        role: 'student',
        avatarUrl: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
        studentId: studentId,
        gradeLevel: gradeLevel,
        parentName: parentName,
        parentEmail: parentEmail,
        enrolledSubjects: [],
        gpa: 0.0,
        attendancePercentage: 100,
        enrollmentDate: DateTime.now(),
      );

      await _firestore
          .collection('students')
          .doc(userCredential.user!.uid)
          .set(student.toJson());

      return {
        'success': true,
        'message': 'Registration successful',
        'user': student,
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed';
      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered';
      } else if (e.code == 'weak-password') {
        message = 'Password is too weak';
      }
      return {
        'success': false,
        'message': message,
        'user': null,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred',
        'user': null,
      };
    }
  }

  // Enable biometric for user
  Future<Map<String, dynamic>> enableBiometric(
      String email, String password) async {
    try {
      // First verify credentials
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Store credentials securely
      await _biometricService.storeCredentials(email, password);

      return {
        'success': true,
        'message': 'Biometric login enabled successfully',
      };
    } on FirebaseAuthException catch (e) {
      String message = 'Failed to enable biometric';
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        message = 'Invalid email or password';
      }
      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred',
      };
    }
  }

  // Disable biometric
  Future<void> disableBiometric() async {
    await _biometricService.clearCredentials();
  }

  // Check if biometric is available and enabled
  Future<bool> isBiometricAvailableAndEnabled() async {
    return await _biometricService.shouldOfferBiometric();
  }

  // Forgot Password
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return {
        'success': true,
        'message': 'Password reset email sent',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send reset email',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Check if user is logged in
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}