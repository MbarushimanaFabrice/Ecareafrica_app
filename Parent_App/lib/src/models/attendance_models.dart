/// Attendance tracker models — used by the parent-side attendance screens.
/// These are UI-focused models fed by seed data while the backend is pending.

import 'package:flutter/material.dart';

/// Status of a single school day.
enum DayStatus { present, absent, late, none }

extension DayStatusX on DayStatus {
  String get label {
    switch (this) {
      case DayStatus.present:
        return 'Present';
      case DayStatus.absent:
        return 'Absent';
      case DayStatus.late:
        return 'Late';
      case DayStatus.none:
        return '—';
    }
  }

  Color get color {
    switch (this) {
      case DayStatus.present:
        return const Color(0xFF22C55E);
      case DayStatus.absent:
        return const Color(0xFFEF4444);
      case DayStatus.late:
        return const Color(0xFFF59E0B);
      case DayStatus.none:
        return const Color(0xFFCBD5E1);
    }
  }

  /// Soft 10 %-opacity chip background per the design system.
  Color get chipBackground => color.withValues(alpha: 0.12);
}

/// A single attendance record for one day.
class AttendanceRecord {
  final DateTime date;
  final DayStatus status;
  final String? reason; // e.g. "Sick Leave", "Doctor Appointment"
  final String? detail; // e.g. "Arrived at 09:45 AM (85 mins late)"
  final bool excused;
  final String? note; // parent/office notes
  final TimeOfDay? checkInTime;

  const AttendanceRecord({
    required this.date,
    required this.status,
    this.reason,
    this.detail,
    this.excused = true,
    this.note,
    this.checkInTime,
  });
}

/// An entry in the dashboard "Recent Activity" feed.
class ActivityItem {
  final String title; // "Marked Present"
  final String subtitle; // "Today, Oct 24 • Homeroom"
  final String time; // "08:14 AM"
  final IconData icon;
  final Color color;

  const ActivityItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.color,
  });
}

/// Aggregate attendance stats shown on dashboard & reports.
class AttendanceSummary {
  final double attendanceRate; // 0–100
  final double annualGoal; // 0–100
  final int totalDays;
  final int absences;
  final int lates;
  final int unexcusedAbsences;
  final int averageLateMinutes;
  final double rateChangeFromLastTerm; // e.g. +1.2

  const AttendanceSummary({
    required this.attendanceRate,
    required this.annualGoal,
    required this.totalDays,
    required this.absences,
    required this.lates,
    required this.unexcusedAbsences,
    required this.averageLateMinutes,
    required this.rateChangeFromLastTerm,
  });
}

/// Parent / guardian contact shown on the student profile.
class GuardianContact {
  final String name;
  final String relation;
  final String phone;
  final String email;
  final bool isPrimary;

  const GuardianContact({
    required this.name,
    required this.relation,
    required this.phone,
    required this.email,
    this.isPrimary = true,
  });
}

/// School information block on the student profile.
class SchoolInfo {
  final String name;
  final String principal;
  final String address;
  final String phone;
  final String email;

  const SchoolInfo({
    required this.name,
    required this.principal,
    required this.address,
    required this.phone,
    required this.email,
  });
}

/// Full student profile for the profile screen.
class StudentProfile {
  final String fullName;
  final String gradeLabel; // "Grade 5 • Section B"
  final String studentCode; // "#STU-2024-8832"
  final GuardianContact guardian;
  final SchoolInfo school;
  final int presentPercent;
  final int lateCount;
  final int absentCount;

  const StudentProfile({
    required this.fullName,
    required this.gradeLabel,
    required this.studentCode,
    required this.guardian,
    required this.school,
    required this.presentPercent,
    required this.lateCount,
    required this.absentCount,
  });
}

/// A subscription plan option.
class SubscriptionPlan {
  final String name;
  final double pricePerMonth; // 0 == free
  final List<String> features;
  final bool isPopular;
  final bool isCurrent;

  const SubscriptionPlan({
    required this.name,
    required this.pricePerMonth,
    required this.features,
    this.isPopular = false,
    this.isCurrent = false,
  });

  bool get isFree => pricePerMonth == 0;
}

/// A past invoice row in billing history.
class BillingRecord {
  final String title;
  final DateTime date;
  final double amount;

  const BillingRecord({
    required this.title,
    required this.date,
    required this.amount,
  });
}

/// Active subscription state for the subscription screen.
class SubscriptionState {
  final String planName;
  final double pricePerMonth;
  final DateTime nextBillingDate;
  final List<SubscriptionPlan> availablePlans;
  final List<BillingRecord> billingHistory;

  const SubscriptionState({
    required this.planName,
    required this.pricePerMonth,
    required this.nextBillingDate,
    required this.availablePlans,
    required this.billingHistory,
  });
}
