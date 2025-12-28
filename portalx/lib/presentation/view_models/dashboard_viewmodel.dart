import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portalx/data/models/student_model.dart';
 
class DashboardViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  StudentModel? _student;
  bool _isLoading = false;
  List<Map<String, dynamic>> _grades = [];
  List<Map<String, dynamic>> _attendance = [];

  StudentModel? get student => _student;
  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get grades => _grades;
  List<Map<String, dynamic>> get attendance => _attendance;

  // Load student data
  Future<void> loadStudentData(String studentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get student profile
      final studentDoc = await _firestore
          .collection('students')
          .doc(studentId)
          .get();

      if (studentDoc.exists) {
        _student = StudentModel.fromJson(studentDoc.data()!);
      }

      // Get grades
      final gradesSnapshot = await _firestore
          .collection('grades')
          .where('studentId', isEqualTo: studentId)
          .get();

      _grades = gradesSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
        };
      }).toList();

      // Get attendance
      final attendanceSnapshot = await _firestore
          .collection('attendance')
          .where('studentId', isEqualTo: studentId)
          .get();

      _attendance = attendanceSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
        };
      }).toList();
    } catch (e) {
      print('Error loading student data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Calculate average grade
  double get averageGrade {
    if (_grades.isEmpty) return 0.0;
    final total = _grades.fold(0.0, (sum, grade) => sum + (grade['totalScore'] ?? 0.0));
    return total / _grades.length;
  }

  // Calculate attendance percentage
  double get attendancePercentage {
    if (_attendance.isEmpty) return 100.0;
    final presentDays = _attendance.where((a) => a['status'] == 'Present').length;
    return (presentDays / _attendance.length) * 100;
  }
}