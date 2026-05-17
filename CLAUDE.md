# Tuition Management System - Frontend AI Instructions

## 🎯 Project Overview
This is a cross-platform Flutter application for a centralized Tuition Management System. The application serves three distinct user roles:
1. **Teacher (Admin):** Web/Desktop-optimized dashboards, full system CRUD.
2. **Center Manager:** Mobile/Tablet-optimized views, data entry for assigned centers.
3. **Student:** Mobile-optimized, read-only feeds and history.

## 🏗️ Architecture & Organization
- **Structure:** Feature-First Architecture. Do not group files by type (e.g., all models together). Group them by domain feature (`lib/features/{feature_name}/{models,views,providers}`).
- **State Management:** `Provider` (`ChangeNotifier`). Keep providers lightweight; they should call repositories, not execute raw HTTP requests themselves.
- **Routing:** `GoRouter` with declarative paths and role-based guards.
- **Network Layer:** Use `Dio` with interceptors for attaching JWTs securely from `flutter_secure_storage`.
- **Environment:** Local development and builds are executed on Mac OS X (aarch64). Ensure any iOS/macOS specific dependency commands (like CocoaPods or FFI) are optimized for Apple Silicon natively.

## ✍️ Coding Standards & Conventions
- **Null Safety:** Strict null safety must be enforced. Avoid the `!` bang operator unless absolute certainty exists; prefer `?` and default fallbacks.
- **Immutability:** Use `final` for all widget properties and variables where possible.
- **UI Components:** Do not hardcode UI logic. Always use the `AppTheme` for colors, padding, and typography.
- **Widgets:** Extract complex UI elements into smaller, private, stateless widgets to keep the `build` method clean and performant. 
- **Imports:** Use relative imports for files within the same feature directory. Use absolute imports (`package:tuition_app/...`) for core or shared components.

## 🔐 Security & Access Control
- All UI elements must respect the `RoleGuard` component.
- Never hardcode JWT tokens or user credentials.
- When generating UI for Center Managers, ensure database queries and API calls enforce filtering by their assigned `centerId`.

## 🎨 UI/UX Guidelines
- **Responsive Design:** Utilize the `ResponsiveWrapper`. Assume >800px width requires a side navigation drawer and dense data tables. Assume <800px requires bottom navigation, touch-friendly list cards, and large input targets.
- **Data Entry UX:** For numerical inputs (grades, fees), automatically set `keyboardType: TextInputType.number`.
- **Status Indicators:** Use uniform visual cues: Soft Green for positive states (Present, Paid), Soft Red/Yellow for negative/pending states (Absent, Overdue).

## 🛠️ Common Commands for Claude
When generating scripts or terminal commands for this project, use the following standards:
- **Run app:** `flutter run`
- **Clean build:** `flutter clean && flutter pub get`
- **Generate routing/json serializable:** `dart run build_runner build --delete-conflicting-outputs`
- **iOS Pod sync (Apple Silicon):** `cd ios && pod install --repo-update && cd ..`

## 🧠 AI Behavior Rules
1. **No Placeholder Code:** Do not write `// TODO: implement logic`. Write the actual, complete Dart code.
2. **Error Handling:** Always wrap network calls in `try/catch` blocks and update the relevant `Provider` error state gracefully.
3. **Terse Explanations:** Provide code first, followed by brief, high-level explanations. Do not over-explain basic Flutter concepts.