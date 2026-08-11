/// User context models — mirrors the user-context bridge API response.

import 'app_models.dart' show SectionInfo;

class TeacherStudentInfo {
  final String studentId;
  final String fullName;
  final String admissionNumber;
  final String sectionId;
  final String section;
  final String? parentName;
  final String? parentPhone;
  final String? parentUserId;
  final List<String> subjects;

  const TeacherStudentInfo({
    required this.studentId,
    required this.fullName,
    required this.admissionNumber,
    required this.sectionId,
    required this.section,
    this.parentName,
    this.parentPhone,
    this.parentUserId,
    this.subjects = const [],
  });

  factory TeacherStudentInfo.fromJson(Map<String, dynamic> json) =>
      TeacherStudentInfo(
        studentId:        json['student_id'] as String,
        fullName:         json['full_name'] as String,
        admissionNumber:  json['admission_number'] as String? ?? '',
        sectionId:        json['section_id'] as String? ?? '',
        section:          json['section'] as String? ?? '',
        parentName:       json['parent_name'] as String?,
        parentPhone:      json['parent_phone'] as String?,
        parentUserId:     json['parent_user_id'] as String?,
        subjects:         List<String>.from(json['subjects'] as List? ?? []),
      );
}

class TeacherContact {
  final String teacherId;
  final String userId;
  final String fullName;
  final String subject;
  final bool isOnline;
  final DateTime? lastSeen;

  const TeacherContact({
    required this.teacherId,
    required this.userId,
    required this.fullName,
    required this.subject,
    this.isOnline = false,
    this.lastSeen,
  });

  factory TeacherContact.fromJson(Map<String, dynamic> json) => TeacherContact(
    teacherId: json['teacher_id'] as String,
    userId: json['user_id'] as String,
    fullName: json['full_name'] as String,
    subject: json['subject'] as String,
    isOnline: json['is_online'] as bool? ?? false,
    lastSeen: json['last_seen'] != null
        ? DateTime.tryParse(json['last_seen'] as String)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'teacher_id': teacherId,
    'user_id': userId,
    'full_name': fullName,
    'subject': subject,
    'is_online': isOnline,
    'last_seen': lastSeen?.toIso8601String(),
  };
}

class StudentInfo {
  final String studentId;
  final String fullName;
  final String classId;
  final String section;
  final String admissionNumber;
  final List<String> parentIds;

  const StudentInfo({
    required this.studentId,
    required this.fullName,
    required this.classId,
    required this.section,
    required this.admissionNumber,
    required this.parentIds,
  });

  factory StudentInfo.fromJson(Map<String, dynamic> json) => StudentInfo(
    studentId: json['student_id'] as String,
    fullName: json['full_name'] as String,
    classId: json['class_id'] as String,
    section: json['section'] as String,
    admissionNumber: json['admission_number'] as String,
    parentIds: List<String>.from(json['parent_ids'] as List? ?? []),
  );
}

class ChildInfo {
  final String studentId;
  final String fullName;
  final String firstName;
  final String lastName;
  final String? studentIdNumber;
  final String? photoUrl;
  final String? gender;
  final String? dateOfBirth;
  final String? studentType;
  final ClassInfo? classInfo;
  final SectionInfo? section;
  final List<TeacherContact> teachers;

  const ChildInfo({
    required this.studentId,
    required this.fullName,
    this.firstName = '',
    this.lastName = '',
    this.studentIdNumber,
    this.photoUrl,
    this.gender,
    this.dateOfBirth,
    this.studentType,
    this.classInfo,
    this.section,
    this.teachers = const [],
  });

  /// Human-readable "Grade 5 • Section B", falling back gracefully when the
  /// student has no active section enrollment.
  String get classLabel {
    final className = classInfo?.name;
    final sectionName = section?.name;
    if (className != null && sectionName != null) {
      return '$className • Section $sectionName';
    }
    return className ?? section?.fullName ?? 'Not enrolled';
  }

  factory ChildInfo.fromJson(Map<String, dynamic> json) => ChildInfo(
    studentId: json['student_id'] as String,
    fullName: json['full_name'] as String,
    firstName: json['first_name'] as String? ?? '',
    lastName: json['last_name'] as String? ?? '',
    studentIdNumber: json['student_id_number'] as String?,
    photoUrl: json['photo_url'] as String?,
    gender: json['gender'] as String?,
    dateOfBirth: json['date_of_birth'] as String?,
    studentType: json['student_type'] as String?,
    classInfo: json['class'] != null
        ? ClassInfo.fromJson(json['class'] as Map<String, dynamic>)
        : null,
    section: json['section'] != null
        ? SectionInfo.fromJson(json['section'] as Map<String, dynamic>)
        : null,
    teachers: (json['teachers'] as List? ?? [])
        .map((t) => TeacherContact.fromJson(t as Map<String, dynamic>))
        .toList(),
  );
}

class ClassInfo {
  final String id;
  final String name;
  final int level;

  const ClassInfo({
    required this.id,
    required this.name,
    required this.level,
  });

  factory ClassInfo.fromJson(Map<String, dynamic> json) => ClassInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    level: json['level'] as int,
  );
}

/// Resolved user context — returned by the bridge and cached for 30 minutes.
class UserContext {
  final String userId;
  final String schoolId;
  final String role; // 'parent' | 'teacher' | 'student'
  final String fullName;
  final String? phone;

  // Parent-specific
  final List<ChildInfo> children;

  // Teacher-specific
  final List<String> subjects;
  final List<Map<String, dynamic>> classes;
  final List<TeacherStudentInfo> students;

  // Student-specific
  final String? studentId;
  final String? admissionNumber;
  final String? classId;
  final String? section;
  final List<TeacherContact> teachers;

  const UserContext({
    required this.userId,
    required this.schoolId,
    required this.role,
    required this.fullName,
    this.phone,
    this.children = const [],
    this.subjects = const [],
    this.classes = const [],
    this.students = const [],
    this.studentId,
    this.admissionNumber,
    this.classId,
    this.section,
    this.teachers = const [],
  });

  factory UserContext.fromJson(Map<String, dynamic> json) => UserContext(
    userId: json['user_id'] as String? ?? json['student_id'] as String,
    schoolId: json['school_id'] as String,
    role: json['role'] as String,
    fullName: json['full_name'] as String,
    phone: json['phone'] as String?,
    children: (json['children'] as List? ?? [])
        .map((c) => ChildInfo.fromJson(c as Map<String, dynamic>))
        .toList(),
    subjects: List<String>.from(json['subjects'] as List? ?? []),
    classes: List<Map<String, dynamic>>.from(json['classes'] as List? ?? []),
    students: (json['students'] as List? ?? [])
        .map((s) => TeacherStudentInfo.fromJson(s as Map<String, dynamic>))
        .toList(),
    studentId: json['student_id'] as String?,
    admissionNumber: json['admission_number'] as String?,
    classId: json['class_id'] as String?,
    section: json['section'] as String?,
    teachers: (json['teachers'] as List? ?? [])
        .map((t) => TeacherContact.fromJson(t as Map<String, dynamic>))
        .toList(),
  );

  bool get isParent  => role == 'parent';
  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';
}
