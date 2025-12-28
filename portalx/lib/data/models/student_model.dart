import 'package:portalx/data/models/user_model.dart';

class StudentModel extends UserModel {
  final String studentId;
  final String gradeLevel;
  final String parentName;
  final String parentEmail;
  final List<String> enrolledSubjects;
  final String? classId;
  final double gpa;
  final int attendancePercentage;
  final DateTime enrollmentDate;

  StudentModel({
    required String id,
    required String email,
    required String fullName,
    required String role,
    String? avatarUrl,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isActive,
    required this.studentId,
    required this.gradeLevel,
    required this.parentName,
    required this.parentEmail,
    required this.enrolledSubjects,
    this.classId,
    required this.gpa,
    required this.attendancePercentage,
    required this.enrollmentDate,
  }) : super(
          id: id,
          email: email,
          fullName: fullName,
          role: role,
          avatarUrl: avatarUrl,
          createdAt: createdAt,
          updatedAt: updatedAt,
          isActive: isActive,
        );

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      role: json['role'] ?? 'student',
      avatarUrl: json['avatarUrl'],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      isActive: json['isActive'] ?? true,
      studentId: json['studentId'] ?? '',
      gradeLevel: json['gradeLevel'] ?? '10',
      parentName: json['parentName'] ?? '',
      parentEmail: json['parentEmail'] ?? '',
      enrolledSubjects: List<String>.from(json['enrolledSubjects'] ?? []),
      classId: json['classId'],
      gpa: (json['gpa'] ?? 0.0).toDouble(),
      attendancePercentage: json['attendancePercentage'] ?? 100,
      enrollmentDate: json['enrollmentDate'] != null 
          ? DateTime.parse(json['enrollmentDate'])
          : DateTime.now(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'studentId': studentId,
      'gradeLevel': gradeLevel,
      'parentName': parentName,
      'parentEmail': parentEmail,
      'enrolledSubjects': enrolledSubjects,
      'classId': classId,
      'gpa': gpa,
      'attendancePercentage': attendancePercentage,
      'enrollmentDate': enrollmentDate.toIso8601String(),
    };
  }
}