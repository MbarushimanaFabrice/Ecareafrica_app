/// Models for ECareAfrica Parent App API responses

class AttendanceRecord {
  final String id;
  final String date;
  final String status;
  final String? scanMethod;
  final String? scannedAt;
  final String? notes;
  final SessionInfo? session;

  const AttendanceRecord({
    required this.id,
    required this.date,
    required this.status,
    this.scanMethod,
    this.scannedAt,
    this.notes,
    this.session,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'] as String,
        date: json['date'] as String,
        status: json['status'] as String,
        scanMethod: json['scan_method'] as String?,
        scannedAt: json['scanned_at'] as String?,
        notes: json['notes'] as String?,
        session: json['session'] != null
            ? SessionInfo.fromJson(json['session'] as Map<String, dynamic>)
            : null,
      );
}

class SessionInfo {
  final String id;
  final String sessionType;
  final SectionInfo? section;
  final SubjectInfo? subject;

  const SessionInfo({
    required this.id,
    required this.sessionType,
    this.section,
    this.subject,
  });

  factory SessionInfo.fromJson(Map<String, dynamic> json) => SessionInfo(
    id: json['id'] as String,
    sessionType: json['session_type'] as String,
    section: json['section'] != null
        ? SectionInfo.fromJson(json['section'] as Map<String, dynamic>)
        : null,
    subject: json['subject'] != null
        ? SubjectInfo.fromJson(json['subject'] as Map<String, dynamic>)
        : null,
  );
}

class SectionInfo {
  final String id;
  final String name;
  final String fullName;

  const SectionInfo({
    required this.id,
    required this.name,
    required this.fullName,
  });

  factory SectionInfo.fromJson(Map<String, dynamic> json) => SectionInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    fullName: json['full_name'] as String,
  );
}

class SubjectInfo {
  final String id;
  final String name;
  final String? code;

  const SubjectInfo({
    required this.id,
    required this.name,
    this.code,
  });

  factory SubjectInfo.fromJson(Map<String, dynamic> json) => SubjectInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    code: json['code'] as String?,
  );
}

class GradeRecord {
  final String id;
  final String examId;
  final String examName;
  final String examType;
  final String? examDate;
  final SubjectInfo subject;
  final String? marksObtained;
  final String maxMarks;
  final String? grade;
  final String? gradeLabel;
  final bool isAbsent;
  final String? remarks;
  final String? publishedAt;

  const GradeRecord({
    required this.id,
    required this.examId,
    required this.examName,
    required this.examType,
    this.examDate,
    required this.subject,
    this.marksObtained,
    required this.maxMarks,
    this.grade,
    this.gradeLabel,
    this.isAbsent = false,
    this.remarks,
    this.publishedAt,
  });

  factory GradeRecord.fromJson(Map<String, dynamic> json) => GradeRecord(
    id: json['id'] as String,
    examId: json['exam_id'] as String,
    examName: json['exam_name'] as String,
    examType: json['exam_type'] as String,
    examDate: json['exam_date'] as String?,
    subject: SubjectInfo.fromJson(json['subject'] as Map<String, dynamic>),
    marksObtained: json['marks_obtained'] as String?,
    maxMarks: json['max_marks'] as String,
    grade: json['grade'] as String?,
    gradeLabel: json['grade_label'] as String?,
    isAbsent: json['is_absent'] as bool? ?? false,
    remarks: json['remarks'] as String?,
    publishedAt: json['published_at'] as String?,
  );
}

class TimetableSlot {
  final String id;
  final int dayOfWeek;
  final PeriodInfo period;
  final SubjectInfo subject;
  final TeacherInfo teacher;
  final String? room;

  const TimetableSlot({
    required this.id,
    required this.dayOfWeek,
    required this.period,
    required this.subject,
    required this.teacher,
    this.room,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) => TimetableSlot(
    id: json['id'] as String,
    dayOfWeek: json['day_of_week'] as int,
    period: PeriodInfo.fromJson(json['period'] as Map<String, dynamic>),
    subject: SubjectInfo.fromJson(json['subject'] as Map<String, dynamic>),
    teacher: TeacherInfo.fromJson(json['teacher'] as Map<String, dynamic>),
    room: json['room'] as String?,
  );
}

class PeriodInfo {
  final String id;
  final String name;
  final String? startTime;
  final String? endTime;
  final bool isBreak;
  final int sortOrder;

  const PeriodInfo({
    required this.id,
    required this.name,
    this.startTime,
    this.endTime,
    this.isBreak = false,
    this.sortOrder = 0,
  });

  factory PeriodInfo.fromJson(Map<String, dynamic> json) => PeriodInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    startTime: json['start_time'] as String?,
    endTime: json['end_time'] as String?,
    isBreak: json['is_break'] as bool? ?? false,
    sortOrder: json['sort_order'] as int? ?? 0,
  );
}

class TeacherInfo {
  final String id;
  final String name;

  const TeacherInfo({
    required this.id,
    required this.name,
  });

  factory TeacherInfo.fromJson(Map<String, dynamic> json) => TeacherInfo(
    id: json['id'] as String,
    name: json['name'] as String,
  );
}

class LeaveRequest {
  final String id;
  final String studentId;
  final String leaveType;
  final String startDate;
  final String endDate;
  final String? reason;
  final String status;
  final String? rejectionReason;
  final ApproverInfo? approvedBy;
  final String? approvedAt;
  final String createdAt;

  const LeaveRequest({
    required this.id,
    required this.studentId,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    this.reason,
    required this.status,
    this.rejectionReason,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
    id: json['id'] as String,
    studentId: json['student_id'] as String,
    leaveType: json['leave_type'] as String,
    startDate: json['start_date'] as String,
    endDate: json['end_date'] as String,
    reason: json['reason'] as String?,
    status: json['status'] as String,
    rejectionReason: json['rejection_reason'] as String?,
    approvedBy: json['approved_by'] != null
        ? ApproverInfo.fromJson(json['approved_by'] as Map<String, dynamic>)
        : null,
    approvedAt: json['approved_at'] as String?,
    createdAt: json['created_at'] as String,
  );
}

class ApproverInfo {
  final String id;
  final String name;

  const ApproverInfo({
    required this.id,
    required this.name,
  });

  factory ApproverInfo.fromJson(Map<String, dynamic> json) => ApproverInfo(
    id: json['id'] as String,
    name: json['name'] as String,
  );
}

// ── Finance ─────────────────────────────────────────────────────────────────

class FeeSummary {
  final String totalDue;
  final String totalPaid;
  final String balance;
  final String currency;
  final List<FeeAssignment> assignments;

  const FeeSummary({
    required this.totalDue,
    required this.totalPaid,
    required this.balance,
    required this.currency,
    this.assignments = const [],
  });

  factory FeeSummary.fromJson(Map<String, dynamic> json) => FeeSummary(
    totalDue: json['total_due'] as String,
    totalPaid: json['total_paid'] as String,
    balance: json['balance'] as String,
    currency: json['currency'] as String? ?? 'RWF',
    assignments: (json['assignments'] as List? ?? [])
        .map((a) => FeeAssignment.fromJson(a as Map<String, dynamic>))
        .toList(),
  );
}

class FeeAssignment {
  final String id;
  final String feeStructureId;
  final String name;
  final String amountDue;
  final String amountPaid;
  final String balance;
  final String status;
  final String? dueDate;
  final String? dueDateOriginal;
  final String currency;

  const FeeAssignment({
    required this.id,
    required this.feeStructureId,
    required this.name,
    required this.amountDue,
    required this.amountPaid,
    required this.balance,
    required this.status,
    this.dueDate,
    this.dueDateOriginal,
    required this.currency,
  });

  factory FeeAssignment.fromJson(Map<String, dynamic> json) => FeeAssignment(
    id: json['id'] as String,
    feeStructureId: json['fee_structure_id'] as String,
    name: json['name'] as String,
    amountDue: json['amount_due'] as String,
    amountPaid: json['amount_paid'] as String,
    balance: json['balance'] as String,
    status: json['status'] as String,
    dueDate: json['due_date'] as String?,
    dueDateOriginal: json['due_date_original'] as String?,
    currency: json['currency'] as String? ?? 'RWF',
  );
}

class AppInvoice {
  final String id;
  final String invoiceNumber;
  final String issueDate;
  final String dueDate;
  final String subtotal;
  final String discount;
  final String previousBalance;
  final String lateCharges;
  final String total;
  final String amountPaid;
  final String balance;
  final String currency;
  final String status;
  final String? notes;
  final String? documentUrl;
  final List<InvoiceItem> items;

  const AppInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.issueDate,
    required this.dueDate,
    required this.subtotal,
    required this.discount,
    required this.previousBalance,
    required this.lateCharges,
    required this.total,
    required this.amountPaid,
    required this.balance,
    required this.currency,
    required this.status,
    this.notes,
    this.documentUrl,
    this.items = const [],
  });

  factory AppInvoice.fromJson(Map<String, dynamic> json) => AppInvoice(
    id: json['id'] as String,
    invoiceNumber: json['invoice_number'] as String,
    issueDate: json['issue_date'] as String,
    dueDate: json['due_date'] as String,
    subtotal: json['subtotal'] as String,
    discount: json['discount'] as String,
    previousBalance: json['previous_balance'] as String,
    lateCharges: json['late_charges'] as String,
    total: json['total'] as String,
    amountPaid: json['amount_paid'] as String,
    balance: json['balance'] as String,
    currency: json['currency'] as String? ?? 'RWF',
    status: json['status'] as String,
    notes: json['notes'] as String?,
    documentUrl: json['document_url'] as String?,
    items: (json['items'] as List? ?? [])
        .map((i) => InvoiceItem.fromJson(i as Map<String, dynamic>))
        .toList(),
  );
}

class InvoiceItem {
  final String id;
  final String label;
  final String amount;

  const InvoiceItem({
    required this.id,
    required this.label,
    required this.amount,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) => InvoiceItem(
    id: json['id'] as String,
    label: json['label'] as String,
    amount: json['amount'] as String,
  );
}

class FeeTransaction {
  final String id;
  final String receiptNumber;
  final String amount;
  final String currency;
  final String paymentMethod;
  final String? paymentRef;
  final String paidAt;
  final String? notes;
  final String? receiptUrl;

  const FeeTransaction({
    required this.id,
    required this.receiptNumber,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    this.paymentRef,
    required this.paidAt,
    this.notes,
    this.receiptUrl,
  });

  factory FeeTransaction.fromJson(Map<String, dynamic> json) => FeeTransaction(
    id: json['id'] as String,
    receiptNumber: json['receipt_number'] as String,
    amount: json['amount'] as String,
    currency: json['currency'] as String? ?? 'RWF',
    paymentMethod: json['payment_method'] as String,
    paymentRef: json['payment_ref'] as String?,
    paidAt: json['paid_at'] as String,
    notes: json['notes'] as String?,
    receiptUrl: json['receipt_url'] as String?,
  );
}

// ── Notifications ───────────────────────────────────────────────────────────

class ParentNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final String? studentId;
  final bool isRead;
  final dynamic metadata;
  final String createdAt;

  const ParentNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.studentId,
    this.isRead = false,
    this.metadata,
    required this.createdAt,
  });

  factory ParentNotification.fromJson(Map<String, dynamic> json) =>
      ParentNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        type: json['type'] as String,
        studentId: json['student_id'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        metadata: json['metadata'],
        createdAt: json['created_at'] as String,
      );
}
