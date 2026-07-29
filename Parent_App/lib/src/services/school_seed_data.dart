/// Seed / mock data for the new parent & student school-management modules.
/// Replace with real API calls once the backend endpoints are ready.
library;

import 'package:flutter/material.dart';
import '../models/school_models.dart';
import '../theme/app_theme.dart';

class SchoolSeedData {
  SchoolSeedData._();

  static final DateTime _now = DateTime.now();
  static DateTime _daysFromNow(int d) => _now.add(Duration(days: d));
  static DateTime _daysAgo(int d) => _now.subtract(Duration(days: d));

  // ─────────────────────────────── Fees ───────────────────────────────

  static FeeSummary get feeSummary => FeeSummary(
        totalBilled: 2450.00,
        totalPaid: 1800.00,
        term: 'Term 2 · 2026',
        nextDueDate: _daysFromNow(9),
      );

  static List<FeeItem> get feeItems => [
        FeeItem(
          title: 'Tuition Fee',
          category: 'Tuition',
          amount: 1500,
          paid: 1500,
          dueDate: _daysAgo(20),
          status: FeeStatus.paid,
        ),
        FeeItem(
          title: 'Boarding & Meals',
          category: 'Boarding',
          amount: 600,
          paid: 300,
          dueDate: _daysFromNow(9),
          status: FeeStatus.partial,
        ),
        FeeItem(
          title: 'Transport (Term)',
          category: 'Transport',
          amount: 200,
          paid: 0,
          dueDate: _daysFromNow(9),
          status: FeeStatus.due,
        ),
        FeeItem(
          title: 'Activities & Clubs',
          category: 'Activities',
          amount: 150,
          paid: 0,
          dueDate: _daysAgo(3),
          status: FeeStatus.overdue,
        ),
      ];

  // ───────────────────────────── Payments ─────────────────────────────

  static List<PaymentRecord> get payments => [
        PaymentRecord(
          reference: 'PAY-2026-00841',
          title: 'Tuition Fee — Term 2',
          amount: 1500,
          date: _daysAgo(20),
          method: PaymentMethod.bankTransfer,
        ),
        PaymentRecord(
          reference: 'PAY-2026-00799',
          title: 'Boarding (part payment)',
          amount: 300,
          date: _daysAgo(14),
          method: PaymentMethod.mobileMoney,
        ),
        PaymentRecord(
          reference: 'PAY-2026-00712',
          title: 'Uniform & Books',
          amount: 180,
          date: _daysAgo(38),
          method: PaymentMethod.card,
        ),
        PaymentRecord(
          reference: 'PAY-2026-00655',
          title: 'Activities Fee — Term 1',
          amount: 150,
          date: _daysAgo(52),
          method: PaymentMethod.card,
          successful: false,
        ),
      ];

  static const List<SavedPaymentMethod> savedMethods = [
    SavedPaymentMethod(
      method: PaymentMethod.card,
      label: 'Visa •••• 4242',
      isDefault: true,
    ),
    SavedPaymentMethod(
      method: PaymentMethod.mobileMoney,
      label: 'MTN MoMo •••• 7788',
    ),
  ];

  // ─────────────────────────── Notifications ──────────────────────────

  static List<AppNotification> get notifications => [
        AppNotification(
          title: 'Fees due in 9 days',
          body: 'Boarding & Transport balance of \$500 is due on ${_fmtDate(feeSummary.nextDueDate)}.',
          time: _hoursAgo(2),
          category: NotificationCategory.fees,
        ),
        AppNotification(
          title: 'Ethan marked present',
          body: 'Checked in at 08:14 AM for Homeroom.',
          time: _hoursAgo(6),
          category: NotificationCategory.attendance,
          read: true,
        ),
        AppNotification(
          title: 'Term 2 report cards published',
          body: 'Ethan\'s Term 2 report is now available under Reports.',
          time: _daysAgo(1),
          category: NotificationCategory.academic,
        ),
        AppNotification(
          title: 'Science Fair — Friday',
          body: 'Projects are due next Friday. Parents welcome from 2 PM.',
          time: _daysAgo(2),
          category: NotificationCategory.event,
          read: true,
        ),
        AppNotification(
          title: 'Visitor request pending',
          body: 'Uncle James requested early pickup approval for tomorrow.',
          time: _daysAgo(2),
          category: NotificationCategory.alert,
        ),
        AppNotification(
          title: 'Mid-term break notice',
          body: 'School closes for mid-term break from the 28th.',
          time: _daysAgo(4),
          category: NotificationCategory.general,
          read: true,
        ),
      ];

  static int get unreadNotifications =>
      notifications.where((n) => !n.read).length;

  // ──────────────────────── Visitor approvals ─────────────────────────

  static List<VisitorRequest> get visitorRequests => [
        VisitorRequest(
          id: 'v1',
          visitorName: 'James Thompson',
          relation: 'Uncle',
          purpose: 'Early pickup — dental appointment',
          requestedAt: _hoursAgo(5),
          visitTime: _daysFromNow(1),
          status: VisitorStatus.pending,
          photoInitials: 'JT',
        ),
        VisitorRequest(
          id: 'v2',
          visitorName: 'Grace Mensah',
          relation: 'Driver',
          purpose: 'Afternoon pickup',
          requestedAt: _hoursAgo(9),
          visitTime: _daysFromNow(0),
          status: VisitorStatus.pending,
          photoInitials: 'GM',
        ),
        VisitorRequest(
          id: 'v3',
          visitorName: 'Mary Thompson',
          relation: 'Grandmother',
          purpose: 'Lunch drop-off',
          requestedAt: _daysAgo(1),
          visitTime: _daysAgo(1),
          status: VisitorStatus.approved,
          photoInitials: 'MT',
        ),
        VisitorRequest(
          id: 'v4',
          visitorName: 'Unknown Courier',
          relation: 'Delivery',
          purpose: 'Package drop-off',
          requestedAt: _daysAgo(3),
          visitTime: _daysAgo(3),
          status: VisitorStatus.denied,
          photoInitials: '?',
        ),
      ];

  // ───────────────────────────── Boarding ─────────────────────────────

  static BoardingInfo get boarding => BoardingInfo(
        hostelName: 'Cedar House',
        roomNumber: 'C-214',
        block: 'Block C',
        bedNumber: 'Bed 2',
        wardenName: 'Mr. Samuel Kato',
        wardenPhone: '+256 700 123 456',
        roommates: ['Liam Carter', 'Noah Bello', 'Aiden Musa'],
        mealPlan: 'Full Board (3 meals + snack)',
        leaveRequests: [
          LeaveRequest(
            reason: 'Weekend home visit',
            from: _daysFromNow(3),
            to: _daysFromNow(5),
            status: 'Approved',
          ),
          LeaveRequest(
            reason: 'Medical — orthodontist',
            from: _daysFromNow(10),
            to: _daysFromNow(10),
            status: 'Pending',
          ),
        ],
      );

  // ────────────────────────────── Reports ─────────────────────────────

  static const ReportCard reportCard = ReportCard(
    term: 'Term 2 · 2026',
    overallAverage: 82.4,
    classPosition: 4,
    classSize: 32,
    teacherRemark:
        'Ethan has shown excellent progress this term, particularly in '
        'Mathematics and Science. Consistent effort and good class '
        'participation. Keep it up!',
    grades: [
      SubjectGrade(subject: 'Mathematics', score: 91, grade: 'A', remark: 'Excellent'),
      SubjectGrade(subject: 'English', score: 78, grade: 'B+', remark: 'Very good'),
      SubjectGrade(subject: 'Science', score: 88, grade: 'A', remark: 'Excellent'),
      SubjectGrade(subject: 'Social Studies', score: 74, grade: 'B', remark: 'Good'),
      SubjectGrade(subject: 'ICT', score: 85, grade: 'A', remark: 'Very good'),
      SubjectGrade(subject: 'Kiswahili', score: 68, grade: 'B-', remark: 'Fair'),
    ],
  );

  static const List<ReportCard> pastReports = [
    ReportCard(
      term: 'Term 1 · 2026',
      overallAverage: 79.1,
      classPosition: 6,
      classSize: 32,
      teacherRemark: 'A solid start to the year with room to grow in languages.',
      grades: [],
    ),
    ReportCard(
      term: 'Term 3 · 2025',
      overallAverage: 76.8,
      classPosition: 8,
      classSize: 30,
      teacherRemark: 'Good improvement in the sciences.',
      grades: [],
    ),
  ];

  // ───────────────────────────── Timetable ────────────────────────────

  static const List<String> periodTimes = [
    '08:00', '08:45', '09:30', '10:30', '11:15', '12:00', '14:00', '14:45',
  ];

  static List<TimetableEntry> get timetable {
    const subjects = {
      'Mathematics': AppColors.modReports,
      'English': Color(0xFFEC4899),
      'Science': AppColors.modAttendance,
      'Social Studies': Color(0xFFF59E0B),
      'ICT': AppColors.modTimetable,
      'Kiswahili': Color(0xFF0EA5A4),
      'P.E.': Color(0xFFEF4444),
      'Art': Color(0xFF8B5CF6),
    };
    Color c(String s) => subjects[s] ?? AppColors.primary;

    final plan = <int, List<String>>{
      1: ['Mathematics', 'English', 'Science', 'Break', 'Social Studies', 'ICT', 'P.E.', 'Kiswahili'],
      2: ['English', 'Mathematics', 'ICT', 'Break', 'Science', 'Art', 'Social Studies', 'Mathematics'],
      3: ['Science', 'Kiswahili', 'Mathematics', 'Break', 'English', 'Social Studies', 'ICT', 'Art'],
      4: ['Mathematics', 'Science', 'English', 'Break', 'P.E.', 'ICT', 'Kiswahili', 'Social Studies'],
      5: ['Social Studies', 'ICT', 'Kiswahili', 'Break', 'Mathematics', 'English', 'Science', 'Art'],
    };

    final rooms = ['Rm 12', 'Rm 8', 'Lab 2', '', 'Rm 12', 'Lab 1', 'Field', 'Rm 5'];
    final teachers = {
      'Mathematics': 'Mr. Okafor',
      'English': 'Ms. Mwangi',
      'Science': 'Mrs. Diallo',
      'Social Studies': 'Mr. Bello',
      'ICT': 'Ms. Achieng',
      'Kiswahili': 'Mr. Juma',
      'P.E.': 'Coach Musa',
      'Art': 'Ms. Kone',
    };

    final entries = <TimetableEntry>[];
    plan.forEach((weekday, subs) {
      for (var i = 0; i < subs.length; i++) {
        final s = subs[i];
        if (s == 'Break') continue;
        entries.add(TimetableEntry(
          weekday: weekday,
          startTime: periodTimes[i],
          endTime: periodTimes[i < periodTimes.length - 1 ? i + 1 : i],
          subject: s,
          teacher: teachers[s] ?? '',
          room: rooms[i],
          color: c(s),
        ));
      }
    });
    return entries;
  }

  // ──────────────────────── Assignments (student) ─────────────────────

  static List<Assignment> get assignments => [
        Assignment(
          title: 'Fractions Worksheet 4',
          subject: 'Mathematics',
          description: 'Complete exercises 1–20 on equivalent fractions.',
          dueDate: _daysFromNow(1),
          status: AssignmentStatus.pending,
        ),
        Assignment(
          title: 'Book Report: Charlotte\'s Web',
          subject: 'English',
          description: 'Two-page report on themes and characters.',
          dueDate: _daysFromNow(3),
          status: AssignmentStatus.pending,
        ),
        Assignment(
          title: 'Plant Cell Diagram',
          subject: 'Science',
          description: 'Label the parts of a plant cell and describe functions.',
          dueDate: _daysAgo(1),
          status: AssignmentStatus.submitted,
        ),
        Assignment(
          title: 'Map of East Africa',
          subject: 'Social Studies',
          description: 'Draw and label the East African countries and capitals.',
          dueDate: _daysAgo(4),
          status: AssignmentStatus.graded,
          grade: 'A',
        ),
        Assignment(
          title: 'Scratch Animation',
          subject: 'ICT',
          description: 'Build a short animation using loops and events.',
          dueDate: _daysAgo(6),
          status: AssignmentStatus.overdue,
        ),
      ];

  // ────────────────────────── Results (student) ───────────────────────

  static List<ExamResult> get results => [
        ExamResult(assessment: 'Mid-Term Exam', subject: 'Mathematics', score: 91, maxScore: 100, grade: 'A', date: _daysAgo(8)),
        ExamResult(assessment: 'Mid-Term Exam', subject: 'English', score: 78, maxScore: 100, grade: 'B+', date: _daysAgo(8)),
        ExamResult(assessment: 'Mid-Term Exam', subject: 'Science', score: 88, maxScore: 100, grade: 'A', date: _daysAgo(9)),
        ExamResult(assessment: 'Quiz 3', subject: 'Mathematics', score: 17, maxScore: 20, grade: 'A', date: _daysAgo(15)),
        ExamResult(assessment: 'Quiz 3', subject: 'Kiswahili', score: 12, maxScore: 20, grade: 'C+', date: _daysAgo(16)),
        ExamResult(assessment: 'Class Test', subject: 'Social Studies', score: 37, maxScore: 50, grade: 'B', date: _daysAgo(22)),
      ];

  // ─────────────────────────────── Utils ──────────────────────────────

  static DateTime _hoursAgo(int h) => _now.subtract(Duration(hours: h));

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static String _fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';
}
