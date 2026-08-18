/// Demo-mode providers & context used while authentication is disabled.
/// Seeds a parent user plus a few chat threads and messages so every screen
/// renders with data. Remove/flip [kDisableAuth] once the backend flow is live.

import '../models/chat_message.dart';
import '../models/chat_thread.dart';
import '../models/user_context.dart';
import '../providers/threads_provider.dart';

/// Global switch — when true the app skips login/OTP and boots straight
/// into the parent shell with seeded data.
const bool kDisableAuth = false;

/// Which demo shell to boot when [kDisableAuth] is true.
/// Set to 'student' to preview the student 5-tab shell instead of the parent hub.
const String kDemoRole = 'parent'; // 'parent' | 'student'

/// Seeded student user context (matches the attendance seed student).
final UserContext demoStudentContext = UserContext.fromJson({
  'student_id': 'demo-student-001',
  'school_id': 'demo-school-001',
  'role': 'student',
  'full_name': 'Ethan Thompson',
  'admission_number': 'STU-2024-8832',
  'class_id': 'grade-5',
  'section': 'B',
  'teachers': [
    {
      'teacher_id': 'demo-teacher-001',
      'user_id': 'demo-teacher-user-001',
      'full_name': 'Mr. David Okafor',
      'subject': 'Mathematics',
      'is_online': true,
    },
  ],
});

/// Seeded parent user context (matches the attendance seed student).
final UserContext demoParentContext = UserContext.fromJson({
  'user_id': 'demo-parent-001',
  'school_id': 'demo-school-001',
  'role': 'parent',
  'full_name': 'Sarah Thompson',
  'children': [
    {
      'student_id': 'demo-student-001',
      'full_name': 'Ethan Thompson',
      'first_name': 'Ethan',
      'last_name': 'Thompson',
      'class': {'id': 'demo-class-5', 'name': 'Grade 5', 'level': 5},
      'section': {
        'id': 'demo-section-5b',
        'name': 'B',
        'full_name': 'Grade 5 B',
      },
      'teachers': [
        {
          'teacher_id': 'demo-teacher-001',
          'user_id': 'demo-teacher-user-001',
          'full_name': 'Mr. David Okafor',
          'subject': 'Mathematics',
          'is_online': true,
        },
        {
          'teacher_id': 'demo-teacher-002',
          'user_id': 'demo-teacher-user-002',
          'full_name': 'Ms. Grace Mwangi',
          'subject': 'English',
          'is_online': false,
        },
        {
          'teacher_id': 'demo-teacher-003',
          'user_id': 'demo-teacher-user-003',
          'full_name': 'Mrs. Amina Diallo',
          'subject': 'Science',
          'is_online': true,
        },
      ],
    },
  ],
});

List<ChatThread> _demoThreads() {
  final now = DateTime.now();
  return [
    ChatThread(
      id: 'demo-thread-001',
      schoolId: 'demo-school-001',
      threadType: ThreadType.direct,
      threadInitiator: ThreadInitiator.parent,
      parentId: 'demo-parent-001',
      teacherId: 'demo-teacher-001',
      studentId: 'demo-student-001',
      lastMessageAt: now.subtract(const Duration(minutes: 12)),
      displayName: 'Mr. David Okafor — Mathematics',
      subjectLabel: 'Mathematics',
      lastMessagePreview:
          'Ethan did very well on today\'s fractions quiz — 18/20!',
      unreadCount: 2,
      isOnline: true,
    ),
    ChatThread(
      id: 'demo-thread-002',
      schoolId: 'demo-school-001',
      threadType: ThreadType.direct,
      threadInitiator: ThreadInitiator.parent,
      parentId: 'demo-parent-001',
      teacherId: 'demo-teacher-002',
      studentId: 'demo-student-001',
      lastMessageAt: now.subtract(const Duration(hours: 3)),
      displayName: 'Ms. Grace Mwangi — English',
      subjectLabel: 'English',
      lastMessagePreview: 'Please remind Ethan to bring his reading journal.',
      unreadCount: 0,
      isOnline: false,
      lastSeen: now.subtract(const Duration(minutes: 45)),
    ),
    ChatThread(
      id: 'demo-thread-003',
      schoolId: 'demo-school-001',
      threadType: ThreadType.broadcast,
      threadInitiator: ThreadInitiator.parent,
      teacherId: 'demo-teacher-003',
      studentId: 'demo-student-001',
      broadcastId: 'demo-broadcast-001',
      lastMessageAt: now.subtract(const Duration(days: 1)),
      displayName: 'Science Class Announcements',
      subjectLabel: 'Science',
      lastMessagePreview:
          'Science fair projects are due next Friday. See the attached rubric.',
      unreadCount: 1,
      isOnline: true,
    ),
  ];
}

/// ThreadsProvider that serves seeded threads instead of calling the API.
class MockThreadsProvider extends ThreadsProvider {
  @override
  Future<void> loadThreads() async {
    // Small delay so shimmer/loading states remain visible for UI review.
    await Future.delayed(const Duration(milliseconds: 400));
    for (final t in _demoThreads()) {
      addOrUpdateThread(t);
    }
  }
}

/// Builds a demo thread for a teacher not covered by the seeded threads
/// (used when the parent starts a new chat from the teacher list).
ChatThread demoThreadForTeacher(TeacherContact teacher, ChildInfo child) {
  // Reuse an existing seeded thread when one matches the teacher.
  final existing = _demoThreads()
      .where((t) => t.teacherId == teacher.teacherId)
      .toList();
  if (existing.isNotEmpty) return existing.first;
  return ChatThread(
    id: 'demo-thread-${teacher.teacherId}',
    schoolId: 'demo-school-001',
    threadType: ThreadType.direct,
    threadInitiator: ThreadInitiator.parent,
    parentId: 'demo-parent-001',
    teacherId: teacher.teacherId,
    studentId: child.studentId,
    lastMessageAt: DateTime.now(),
    displayName: '${teacher.fullName} — ${teacher.subject}',
    subjectLabel: teacher.subject,
    unreadCount: 0,
    isOnline: teacher.isOnline,
  );
}

ChatMessage _demoMsg({
  required String id,
  required String threadId,
  required String content,
  required bool fromParent,
  required String teacherName,
  required Duration ago,
  bool broadcast = false,
}) {
  return ChatMessage(
    id: id,
    schoolId: 'demo-school-001',
    threadId: threadId,
    senderId: fromParent ? 'demo-parent-001' : 'demo-teacher-x',
    senderRole: fromParent ? 'parent' : 'teacher',
    messageType: MessageType.text,
    content: content,
    isBroadcast: broadcast,
    sentAt: DateTime.now().subtract(ago),
    status: fromParent ? MessageStatus.seen : MessageStatus.sent,
    isMe: fromParent,
    senderName: fromParent ? 'Sarah Thompson' : teacherName,
  );
}

/// Seeded message history per demo thread.
List<ChatMessage> demoMessagesForThread(String threadId) {
  switch (threadId) {
    case 'demo-thread-001':
      return [
        _demoMsg(
          id: 'demo-msg-101',
          threadId: threadId,
          content: 'Good morning Mr. Okafor, how is Ethan doing in Maths this term?',
          fromParent: true,
          teacherName: 'Mr. David Okafor',
          ago: const Duration(hours: 5),
        ),
        _demoMsg(
          id: 'demo-msg-102',
          threadId: threadId,
          content: 'Good morning Mrs. Thompson! He has improved a lot, especially in fractions.',
          fromParent: false,
          teacherName: 'Mr. David Okafor',
          ago: const Duration(hours: 4, minutes: 40),
        ),
        _demoMsg(
          id: 'demo-msg-103',
          threadId: threadId,
          content: 'That\'s great to hear. Anything we should practise at home?',
          fromParent: true,
          teacherName: 'Mr. David Okafor',
          ago: const Duration(hours: 4, minutes: 20),
        ),
        _demoMsg(
          id: 'demo-msg-104',
          threadId: threadId,
          content: 'Ethan did very well on today\'s fractions quiz — 18/20!',
          fromParent: false,
          teacherName: 'Mr. David Okafor',
          ago: const Duration(minutes: 12),
        ),
      ];
    case 'demo-thread-002':
      return [
        _demoMsg(
          id: 'demo-msg-201',
          threadId: threadId,
          content: 'Hello Ms. Mwangi, did Ethan submit his book report?',
          fromParent: true,
          teacherName: 'Ms. Grace Mwangi',
          ago: const Duration(hours: 6),
        ),
        _demoMsg(
          id: 'demo-msg-202',
          threadId: threadId,
          content: 'Yes he did, and it was well written. Please remind Ethan to bring his reading journal.',
          fromParent: false,
          teacherName: 'Ms. Grace Mwangi',
          ago: const Duration(hours: 3),
        ),
      ];
    case 'demo-thread-003':
      return [
        _demoMsg(
          id: 'demo-msg-301',
          threadId: threadId,
          content: 'Science fair projects are due next Friday. See the attached rubric.',
          fromParent: false,
          teacherName: 'Mrs. Amina Diallo',
          ago: const Duration(days: 1),
          broadcast: true,
        ),
      ];
    default:
      return [
        _demoMsg(
          id: 'demo-msg-hello-$threadId',
          threadId: threadId,
          content: 'Hello! This is the start of your conversation.',
          fromParent: false,
          teacherName: 'Teacher',
          ago: const Duration(minutes: 1),
        ),
      ];
  }
}
