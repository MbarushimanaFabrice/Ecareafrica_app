/// Netrack Chatroom Package — Main Export
/// Exposes the public API for integrating the chatroom into any Flutter app.
library netrack_chatroom;

// Core service
export 'src/services/chatroom_service.dart';

// Main widget entry point
export 'src/widgets/chatroom_widget.dart';

// Models (for host app type safety)
export 'src/models/user_context.dart';
export 'src/models/chat_thread.dart';
export 'src/models/chat_message.dart';
export 'src/models/attendance_models.dart';
export 'src/models/school_models.dart';

// Theme
export 'src/theme/app_theme.dart';

// Entry screens
export 'src/screens/launch_screen.dart';
export 'src/screens/auth/teacher_parent_login_screen.dart';

// Parent attendance tracker
export 'src/screens/parent/parent_main_shell.dart';
export 'src/screens/parent/dashboard/parent_dashboard_screen.dart';
export 'src/screens/parent/attendance/attendance_shell.dart';
export 'src/screens/parent/attendance/attendance_dashboard_screen.dart';
export 'src/screens/parent/attendance/attendance_calendar_screen.dart';
export 'src/screens/parent/attendance/attendance_history_screen.dart';
export 'src/screens/parent/attendance/student_profile_screen.dart';
export 'src/screens/parent/attendance/subscription_screen.dart';

// Parent school-management modules
export 'src/screens/parent/modules/fees_screen.dart';
export 'src/screens/parent/modules/payments_screen.dart';
export 'src/screens/parent/modules/notifications_screen.dart';
export 'src/screens/parent/modules/visitor_approvals_screen.dart';
export 'src/screens/parent/modules/boarding_screen.dart';
export 'src/screens/parent/modules/reports_screen.dart';
export 'src/screens/parent/modules/timetable_screen.dart';

// Student shell + modules
export 'src/screens/student/student_main_shell.dart';
export 'src/screens/student/modules/student_attendance_screen.dart';
export 'src/screens/student/modules/student_assignments_screen.dart';
export 'src/screens/student/modules/student_results_screen.dart';

// Seed data & demo
export 'src/services/school_seed_data.dart';
export 'src/services/demo_mode.dart';
