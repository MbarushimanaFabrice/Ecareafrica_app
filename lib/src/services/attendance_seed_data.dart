/// Seed / mock data for the parent attendance tracker screens.
/// Replace with real API calls once the backend endpoints are ready.

import 'package:flutter/material.dart';
import '../models/attendance_models.dart';

class AttendanceSeedData {
  AttendanceSeedData._();

  // ───────────────────────── Student & profile ─────────────────────────

  static const StudentProfile studentProfile = StudentProfile(
    fullName: 'Ethan Thompson',
    gradeLabel: 'Grade 5 • Section B',
    studentCode: '#STU-2024-8832',
    guardian: GuardianContact(
      name: 'Sarah Thompson',
      relation: 'Mother',
      phone: '+1 (555) 012-3456',
      email: 's.thompson@email.com',
      isPrimary: true,
    ),
    school: SchoolInfo(
      name: 'Maplewood Heights Elementary',
      principal: 'Dr. Helena Vance',
      address: '4221 Academic Way, Springfield, IL 62704',
      phone: '(555) 987-6543',
      email: 'office@maplewood.edu',
    ),
    presentPercent: 94,
    lateCount: 3,
    absentCount: 2,
  );

  // ───────────────────────── Summary stats ─────────────────────────

  static const AttendanceSummary summary = AttendanceSummary(
    attendanceRate: 94.2,
    annualGoal: 95,
    totalDays: 142,
    absences: 4,
    lates: 7,
    unexcusedAbsences: 2,
    averageLateMinutes: 12,
    rateChangeFromLastTerm: 1.2,
  );

  static const String insight =
      'Highest attendance is on Wednesdays. Keep up the mid-week momentum!';

  // ───────────────────────── Today's presence ─────────────────────────

  static const DayStatus todayStatus = DayStatus.present;
  static const String todayCheckIn = '08:14 AM';

  // ───────────────────────── Recent activity feed ─────────────────────────

  static const List<ActivityItem> recentActivity = [
    ActivityItem(
      title: 'Marked Present',
      subtitle: 'Today • Homeroom',
      time: '08:14 AM',
      icon: Icons.event_available_rounded,
      color: Color(0xFF22C55E),
    ),
    ActivityItem(
      title: 'Marked Late (Excused)',
      subtitle: 'Yesterday • Physics',
      time: '09:45 AM',
      icon: Icons.schedule_rounded,
      color: Color(0xFFF59E0B),
    ),
    ActivityItem(
      title: 'Absence Note Submitted',
      subtitle: 'Jul 10 • For Jul 11 absence',
      time: '02:30 PM',
      icon: Icons.description_rounded,
      color: Color(0xFF1565C0),
    ),
  ];

  // ───────────────────────── Calendar records ─────────────────────────

  /// Attendance records for the current month.
  /// Weekends carry no record (DayStatus.none is implied by absence of entry).
  static List<AttendanceRecord> monthRecords(DateTime month) {
    final now = DateTime.now();
    final records = <AttendanceRecord>[];
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    // Deterministic "random-looking" pattern seeded off the month
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(month.year, month.month, d);
      if (date.weekday == DateTime.saturday ||
          date.weekday == DateTime.sunday) {
        continue; // no school
      }
      // Only up to today for the current month
      if (date.isAfter(DateTime(now.year, now.month, now.day))) break;

      final key = (d * 7 + month.month * 3) % 17;
      if (key == 4) {
        records.add(AttendanceRecord(
          date: date,
          status: DayStatus.absent,
          reason: 'Sick Leave',
          detail: 'Reported: Flu symptoms — Doc submitted at 08:45 AM',
          excused: true,
          note: 'Status confirmed by administrative office.',
        ));
      } else if (key == 9) {
        records.add(AttendanceRecord(
          date: date,
          status: DayStatus.absent,
          reason: 'Family Emergency',
          detail: 'Unexcused — No documentation provided',
          excused: false,
        ));
      } else if (key == 6 || key == 13) {
        records.add(AttendanceRecord(
          date: date,
          status: DayStatus.late,
          reason: 'Traffic / Transport',
          detail: 'Arrived at 08:35 AM (15 mins late)',
          excused: true,
          checkInTime: const TimeOfDay(hour: 8, minute: 35),
        ));
      } else {
        records.add(AttendanceRecord(
          date: date,
          status: DayStatus.present,
          checkInTime: const TimeOfDay(hour: 8, minute: 14),
        ));
      }
    }
    return records;
  }

  // ───────────────────────── Detailed history ─────────────────────────

  static final List<AttendanceRecord> detailedHistory = [
    AttendanceRecord(
      date: DateTime(2026, 7, 14),
      status: DayStatus.absent,
      reason: 'Sick Leave',
      detail: 'Reported via parent portal at 08:15 AM',
      excused: true,
      note: 'Flu symptoms. Medical certificate submitted.',
    ),
    AttendanceRecord(
      date: DateTime(2026, 7, 12),
      status: DayStatus.late,
      reason: 'Doctor Appointment',
      detail: 'Arrived at 09:45 AM (85 mins late)',
      excused: true,
      note: 'Pre-approved by class teacher.',
    ),
    AttendanceRecord(
      date: DateTime(2026, 6, 28),
      status: DayStatus.absent,
      reason: 'Family Emergency',
      detail: 'Unexcused — No documentation provided',
      excused: false,
    ),
    AttendanceRecord(
      date: DateTime(2026, 6, 15),
      status: DayStatus.late,
      reason: 'Traffic / Transport',
      detail: 'Arrived at 08:35 AM (15 mins late)',
      excused: true,
    ),
  ];

  // ───────────────────────── Subscription ─────────────────────────

  static final SubscriptionState subscription = SubscriptionState(
    planName: 'Premium Family',
    pricePerMonth: 9.99,
    nextBillingDate: DateTime(2026, 8, 15),
    availablePlans: const [
      SubscriptionPlan(
        name: 'Basic',
        pricePerMonth: 0,
        features: ['Single Student Tracking', 'Standard Reports'],
      ),
      SubscriptionPlan(
        name: 'Pro',
        pricePerMonth: 14.99,
        features: [
          'Unlimited Students',
          'Priority SMS Alerts',
          'Historical Trend Analysis',
        ],
        isPopular: true,
      ),
    ],
    billingHistory: [
      BillingRecord(
        title: 'Premium Family Subscription',
        date: DateTime(2026, 7, 15),
        amount: 9.99,
      ),
      BillingRecord(
        title: 'Premium Family Subscription',
        date: DateTime(2026, 6, 15),
        amount: 9.99,
      ),
    ],
  );
}
