# ECareAfrica — Implemented Features Report

**Project:** ECareAfrica School Communication App (Flutter)
**Report date:** 2026-07-21
**Version:** 1.0.0+1

---

## 1. Overview

ECareAfrica is a multi-role school communication and management application built
with Flutter. It connects **parents**, **students**, and **teachers** through a
shared real-time chatroom plus a suite of school-management modules (attendance,
fees, timetable, reports, and more).

The codebase is organized as two units:

| Unit | Location | Role |
|------|----------|------|
| **`app`** (test shell) | `/nexus/ecare/app` | Thin host application that boots the chatroom package. |
| **`netrack_chatroom`** package | `/ecare_app/Parent_App` | Reusable package containing all screens, services, and business logic. |

The `app` shell depends on `netrack_chatroom` as a path package and launches it
via `ChatroomService.initialize(...)` then renders the `LaunchScreen`. This keeps
the chatroom feature set embeddable in any host Flutter app.

---

## 2. Architecture

- **Package-based, embeddable design** — the entire feature set is exposed through
  a single public export (`chatroom.dart`) so a host app integrates it with one import.
- **Layered structure** under `lib/src/`:
  - `models/` — typed data models (chat, attendance, school, user context)
  - `services/` — API client, auth, presence, notifications, chatroom lifecycle
  - `providers/` — `ChangeNotifier` state management (threads, messages)
  - `screens/` — role-scoped UI (parent / student / teacher / auth)
  - `widgets/` — reusable UI components (message bubbles, cards, states)
  - `theme/` — centralized brand theme
- **State management:** `provider` package with `ChangeNotifier` providers.
- **Brand theming:** `AppColors` / `AppTheme` derived from the Education Care Africa
  logo (deep navy `#1A237E`, blues, amber accent, green success).

---

## 3. Core Services

| Service | Responsibility |
|---------|----------------|
| **ChatroomService** | Package lifecycle — initializes API base URL, optional Firebase, and notifications. Runs in mock mode when Firebase options are absent. |
| **ApiService** | Central `dio` HTTP client. Auto-injects JWT via an interceptor, centralized error logging, configurable timeouts. Covers the full REST surface (threads, messages, broadcast, search, presence, mute, children, auth, device tokens). |
| **AuthService** | JWT token + current `UserContext` management, persisted in `flutter_secure_storage`; token restore on restart and session clearing. |
| **PresenceService** | Real-time online/offline presence via Firebase Realtime Database, with `onDisconnect` auto-offline and a 30-second SQL heartbeat sync. |
| **NotificationService** | Firebase Cloud Messaging + `flutter_local_notifications`, dedicated Android notification channel, permission requests, background message handling. |
| **DemoMode / Seed data** | Toggleable auth bypass (`kDisableAuth`) that boots straight into the parent or student shell with seeded users, threads, and messages so every screen renders without a backend. |

---

## 4. Authentication

- **Teacher login:** phone + password → OTP verification.
- **Parent login:** phone-only → OTP (no password required).
- **Student login:** student-ID based OTP request/verify flow.
- **Shared OTP verification** endpoint for teacher and parent.
- **JWT-based sessions** with secure storage and automatic token restore.
- **Branded launch screen** (~2.2 s) that routes to login or the correct home
  shell based on the restored session and role.

---

## 5. Real-Time Chat

- **Threaded conversations** with pagination (30 messages/page).
- **Message types:** text, image, document, voice, and system messages.
- **Delivery lifecycle statuses:** composing → sending → sent → delivered → seen,
  plus failed / retrying.
- **Message features:** send, edit (with edited indicator), mark-as-seen/read.
- **Typing indicators** and live message streaming via Firebase subscriptions.
- **Rich input bar:** attachment sheet (Camera, Gallery, File, Voice), attach
  button, and push-to-talk voice recording (long-press).
- **Broadcast messaging** — teachers send announcements to groups.
- **Search:** global search and per-thread search.
- **Thread controls:** per-thread mute and global mute-all.
- **Unread counts** and presence dots (online/last-seen).

---

## 6. Role Experiences

### 6.1 Parent
A 4-tab bottom-navigation shell: **Dashboard · Chat · Notifications · Profile.**

- **Dashboard hub** linking to every school-management module.
- **Chat** with the child's teachers (multi-teacher support).
- **Child selection** for multi-child parents.
- **School-management modules:**
  - **Attendance tracker** — sub-shell with Overview (attendance ring, today's
    presence, quick stats, insights, activity feed), monthly **Calendar** grid
    with per-day detail, and **History** with term filters and summary cards.
  - **Fees** — outstanding balance + itemized breakdown.
  - **Payments** — saved payment methods + transaction history.
  - **Timetable** — weekday selector with the day's periods.
  - **Reports** — term report cards with per-subject grades and remarks.
  - **Boarding** — hostel details, roommates, warden contact, leave requests.
  - **Visitor Approvals** — approve/deny pickup and visit requests.
  - **Notifications** — categorized feed of announcements and alerts.
  - **Subscription** — active plan, available plans, and billing history.
- **Student profile** — identity card, guardian contacts, school info, quick links.

### 6.2 Student
A 5-tab bottom-navigation shell: **Timetable · Attendance · Assignments · Results · Notifications.**

- **Attendance self-view** — rate ring, streak, recent records.
- **Assignments** — homework grouped by status with due dates.
- **Results** — exam/assessment scores grouped by assessment with overall average.
- **Timetable** and **Notifications** (shared with parent modules).

### 6.3 Teacher
- **Teacher home** with conversation list.
- **Contact picker** — browse students and their parents to start direct chats.
- **Broadcast** — compose and send group announcements.
- **Roll-number search** — look up students by roll number.

---

## 7. UI / UX Components

- Reusable common widgets: empty states, error states, shimmer loading lists,
  online dots, module cards, thread list tiles, section scaffolds.
- Attendance-specific visualization widgets (rings, stat cards).
- Message widgets: message bubbles, typing indicator, input bar.
- Animations via `flutter_animate` and `lottie`; loading via `shimmer`.
- Consistent brand theme and Material 3 navigation bars across all shells.

---

## 8. Technology Stack

- **Framework:** Flutter (Dart SDK ^3.12.2)
- **Networking:** `dio`, `http`
- **Backend/real-time:** Firebase Core, Cloud Messaging, Realtime Database
- **State:** `provider`
- **Storage:** `shared_preferences`, `flutter_secure_storage`, `path_provider`
- **Media:** `image_picker`, `file_picker`, `flutter_sound`, `just_audio`,
  `audio_waveforms`, image compression, `open_file`, `permission_handler`
- **Auth:** `dart_jsonwebtoken`
- **UI:** `cached_network_image`, `shimmer`, `lottie`, `flutter_animate`,
  `intl`, `timeago`, `badges`
- **Other:** `uuid`, `connectivity_plus`, `flutter_local_notifications`

---

## 9. Current Status & Notes

- **Demo mode is currently enabled** (`kDisableAuth = true` in `demo_mode.dart`),
  so the app boots directly into the parent shell with seeded data. Flip this flag
  to `false` to activate the live login/OTP flow.
- Chat runs in **mock mode** when Firebase options are not supplied (see
  `main.dart`, where `firebaseOptions: null`).
- The full REST API surface is wired in `ApiService`, ready to connect to the
  backend (`http://13.140.133.61:3000` by default, overridable via `--dart-define=API_URL`).

---

*Report generated from source inspection of the `netrack_chatroom` package and the `app` host shell.*
