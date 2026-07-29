/// School-management models — used by the new parent & student modules.
/// UI-focused models fed by seed data while the backend is pending.
library;

import 'package:flutter/material.dart';

// ─────────────────────────────── Fees ───────────────────────────────

enum FeeStatus { paid, due, overdue, partial }

extension FeeStatusX on FeeStatus {
  String get label {
    switch (this) {
      case FeeStatus.paid:
        return 'Paid';
      case FeeStatus.due:
        return 'Due';
      case FeeStatus.overdue:
        return 'Overdue';
      case FeeStatus.partial:
        return 'Partial';
    }
  }

  Color get color {
    switch (this) {
      case FeeStatus.paid:
        return const Color(0xFF22C55E);
      case FeeStatus.due:
        return const Color(0xFFF59E0B);
      case FeeStatus.overdue:
        return const Color(0xFFEF4444);
      case FeeStatus.partial:
        return const Color(0xFF0288D1);
    }
  }

  Color get chipBackground => color.withValues(alpha: 0.12);
}

/// A single fee line item (tuition, transport, etc.).
class FeeItem {
  final String title;
  final String category; // "Tuition", "Transport", "Meals", "Activities"
  final double amount;
  final double paid;
  final DateTime dueDate;
  final FeeStatus status;

  const FeeItem({
    required this.title,
    required this.category,
    required this.amount,
    required this.paid,
    required this.dueDate,
    required this.status,
  });

  double get balance => amount - paid;
}

/// Aggregate fee summary shown at the top of the Fees screen.
class FeeSummary {
  final double totalBilled;
  final double totalPaid;
  final String term;
  final DateTime nextDueDate;

  const FeeSummary({
    required this.totalBilled,
    required this.totalPaid,
    required this.term,
    required this.nextDueDate,
  });

  double get outstanding => totalBilled - totalPaid;
  double get paidRatio => totalBilled == 0 ? 0 : totalPaid / totalBilled;
}

// ───────────────────────────── Payments ─────────────────────────────

enum PaymentMethod { card, mobileMoney, bankTransfer, cash }

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.cash:
        return 'Cash';
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.card:
        return Icons.credit_card_rounded;
      case PaymentMethod.mobileMoney:
        return Icons.smartphone_rounded;
      case PaymentMethod.bankTransfer:
        return Icons.account_balance_rounded;
      case PaymentMethod.cash:
        return Icons.payments_rounded;
    }
  }
}

/// A completed or pending payment transaction.
class PaymentRecord {
  final String reference;
  final String title;
  final double amount;
  final DateTime date;
  final PaymentMethod method;
  final bool successful;

  const PaymentRecord({
    required this.reference,
    required this.title,
    required this.amount,
    required this.date,
    required this.method,
    this.successful = true,
  });
}

/// A saved payment method on the account.
class SavedPaymentMethod {
  final PaymentMethod method;
  final String label; // "Visa •••• 4242" / "MTN •••• 7788"
  final bool isDefault;

  const SavedPaymentMethod({
    required this.method,
    required this.label,
    this.isDefault = false,
  });
}

// ─────────────────────────── Notifications ──────────────────────────

enum NotificationCategory { attendance, fees, academic, event, general, alert }

extension NotificationCategoryX on NotificationCategory {
  String get label {
    switch (this) {
      case NotificationCategory.attendance:
        return 'Attendance';
      case NotificationCategory.fees:
        return 'Fees';
      case NotificationCategory.academic:
        return 'Academic';
      case NotificationCategory.event:
        return 'Event';
      case NotificationCategory.general:
        return 'General';
      case NotificationCategory.alert:
        return 'Alert';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationCategory.attendance:
        return Icons.event_available_rounded;
      case NotificationCategory.fees:
        return Icons.receipt_long_rounded;
      case NotificationCategory.academic:
        return Icons.school_rounded;
      case NotificationCategory.event:
        return Icons.celebration_rounded;
      case NotificationCategory.general:
        return Icons.campaign_rounded;
      case NotificationCategory.alert:
        return Icons.warning_amber_rounded;
    }
  }

  Color get color {
    switch (this) {
      case NotificationCategory.attendance:
        return const Color(0xFF22C55E);
      case NotificationCategory.fees:
        return const Color(0xFFF59E0B);
      case NotificationCategory.academic:
        return const Color(0xFF1565C0);
      case NotificationCategory.event:
        return const Color(0xFF7C3AED);
      case NotificationCategory.general:
        return const Color(0xFF0288D1);
      case NotificationCategory.alert:
        return const Color(0xFFEF4444);
    }
  }
}

/// An in-app notification / announcement.
class AppNotification {
  final String title;
  final String body;
  final DateTime time;
  final NotificationCategory category;
  final bool read;

  const AppNotification({
    required this.title,
    required this.body,
    required this.time,
    required this.category,
    this.read = false,
  });
}

// ──────────────────────── Visitor approvals ─────────────────────────

enum VisitorStatus { pending, approved, denied }

extension VisitorStatusX on VisitorStatus {
  String get label {
    switch (this) {
      case VisitorStatus.pending:
        return 'Pending';
      case VisitorStatus.approved:
        return 'Approved';
      case VisitorStatus.denied:
        return 'Denied';
    }
  }

  Color get color {
    switch (this) {
      case VisitorStatus.pending:
        return const Color(0xFFF59E0B);
      case VisitorStatus.approved:
        return const Color(0xFF22C55E);
      case VisitorStatus.denied:
        return const Color(0xFFEF4444);
    }
  }

  Color get chipBackground => color.withValues(alpha: 0.12);
}

/// A visitor / pickup approval request.
class VisitorRequest {
  final String id;
  final String visitorName;
  final String relation; // "Uncle", "Driver", "Grandmother"
  final String purpose; // "Early pickup", "Lunch drop-off"
  final DateTime requestedAt;
  final DateTime visitTime;
  final VisitorStatus status;
  final String? photoInitials;

  const VisitorRequest({
    required this.id,
    required this.visitorName,
    required this.relation,
    required this.purpose,
    required this.requestedAt,
    required this.visitTime,
    required this.status,
    this.photoInitials,
  });

  VisitorRequest copyWith({VisitorStatus? status}) => VisitorRequest(
        id: id,
        visitorName: visitorName,
        relation: relation,
        purpose: purpose,
        requestedAt: requestedAt,
        visitTime: visitTime,
        status: status ?? this.status,
        photoInitials: photoInitials,
      );
}

// ───────────────────────────── Boarding ─────────────────────────────

/// A boarding leave / outing request.
class LeaveRequest {
  final String reason;
  final DateTime from;
  final DateTime to;
  final String status; // "Approved" / "Pending" / "Declined"

  const LeaveRequest({
    required this.reason,
    required this.from,
    required this.to,
    required this.status,
  });
}

/// Boarding / hostel information for the student.
class BoardingInfo {
  final String hostelName;
  final String roomNumber;
  final String block;
  final String bedNumber;
  final String wardenName;
  final String wardenPhone;
  final List<String> roommates;
  final String mealPlan;
  final List<LeaveRequest> leaveRequests;

  const BoardingInfo({
    required this.hostelName,
    required this.roomNumber,
    required this.block,
    required this.bedNumber,
    required this.wardenName,
    required this.wardenPhone,
    required this.roommates,
    required this.mealPlan,
    required this.leaveRequests,
  });
}

// ────────────────────────────── Reports ─────────────────────────────

/// A single subject's grade on a report card.
class SubjectGrade {
  final String subject;
  final double score; // 0–100
  final String grade; // "A", "B+", ...
  final String remark;

  const SubjectGrade({
    required this.subject,
    required this.score,
    required this.grade,
    required this.remark,
  });

  Color get color {
    if (score >= 80) return const Color(0xFF22C55E);
    if (score >= 65) return const Color(0xFF1565C0);
    if (score >= 50) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }
}

/// A term report card.
class ReportCard {
  final String term; // "Term 2 · 2026"
  final double overallAverage;
  final int classPosition;
  final int classSize;
  final String teacherRemark;
  final List<SubjectGrade> grades;

  const ReportCard({
    required this.term,
    required this.overallAverage,
    required this.classPosition,
    required this.classSize,
    required this.teacherRemark,
    required this.grades,
  });
}

// ───────────────────────────── Timetable ────────────────────────────

/// A single timetable period.
class TimetableEntry {
  final int weekday; // 1 = Mon … 5 = Fri
  final String startTime; // "08:00"
  final String endTime; // "08:45"
  final String subject;
  final String teacher;
  final String room;
  final Color color;

  const TimetableEntry({
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.color,
  });
}

// ──────────────────────── Assignments (student) ─────────────────────

enum AssignmentStatus { pending, submitted, graded, overdue }

extension AssignmentStatusX on AssignmentStatus {
  String get label {
    switch (this) {
      case AssignmentStatus.pending:
        return 'Pending';
      case AssignmentStatus.submitted:
        return 'Submitted';
      case AssignmentStatus.graded:
        return 'Graded';
      case AssignmentStatus.overdue:
        return 'Overdue';
    }
  }

  Color get color {
    switch (this) {
      case AssignmentStatus.pending:
        return const Color(0xFFF59E0B);
      case AssignmentStatus.submitted:
        return const Color(0xFF0288D1);
      case AssignmentStatus.graded:
        return const Color(0xFF22C55E);
      case AssignmentStatus.overdue:
        return const Color(0xFFEF4444);
    }
  }

  Color get chipBackground => color.withValues(alpha: 0.12);
}

/// A homework / assignment item.
class Assignment {
  final String title;
  final String subject;
  final String description;
  final DateTime dueDate;
  final AssignmentStatus status;
  final String? grade; // set when graded

  const Assignment({
    required this.title,
    required this.subject,
    required this.description,
    required this.dueDate,
    required this.status,
    this.grade,
  });
}

// ────────────────────────── Results (student) ───────────────────────

/// A single exam / assessment result.
class ExamResult {
  final String assessment; // "Mid-Term Exam", "Quiz 3"
  final String subject;
  final double score;
  final double maxScore;
  final String grade;
  final DateTime date;

  const ExamResult({
    required this.assessment,
    required this.subject,
    required this.score,
    required this.maxScore,
    required this.grade,
    required this.date,
  });

  double get percent => maxScore == 0 ? 0 : (score / maxScore) * 100;

  Color get color {
    final p = percent;
    if (p >= 80) return const Color(0xFF22C55E);
    if (p >= 65) return const Color(0xFF1565C0);
    if (p >= 50) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }
}
