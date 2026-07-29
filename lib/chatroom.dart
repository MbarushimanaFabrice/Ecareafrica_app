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

// Theme
export 'src/theme/app_theme.dart';

// Entry screens
export 'src/screens/launch_screen.dart';
export 'src/screens/auth/teacher_parent_login_screen.dart';

// Parent attendance tracker
export 'src/screens/parent/parent_main_shell.dart';
export 'src/screens/parent/attendance/attendance_dashboard_screen.dart';
export 'src/screens/parent/attendance/attendance_calendar_screen.dart';
export 'src/screens/parent/attendance/attendance_history_screen.dart';
export 'src/screens/parent/attendance/student_profile_screen.dart';
export 'src/screens/parent/attendance/subscription_screen.dart';
export 'src/services/demo_mode.dart';
