# FieldTrack – Offline-First Field Visit Management

**FieldTrack — Built for field operations. Designed for unreliable connectivity.** 

An offline-first mobile application built with Flutter, designed for field agents to record, manage, and synchronize shop visits reliably, even in environments with intermittent network connectivity.

FieldTrack combines a modern, professional user interface with persistent local storage, automatic background synchronization while the application is active, and a resilient retry mechanism to ensure that visit records are not lost during network interruptions.

---

## 1. Project Overview

Field agents frequently operate in locations where internet connectivity is unreliable or unavailable. Traditional network-dependent applications can prevent users from recording important information during such interruptions.

FieldTrack addresses this challenge through an offline-first architecture that prioritizes local data persistence and automatically synchronizes pending records when network connectivity becomes available.

### Key Objectives

- Enable field agents to record shop visits regardless of network availability.
- Ensure visit records persist across application restarts.
- Automatically synchronize locally stored records when connected.
- Provide individual synchronization status for every visit.
- Handle synchronization failures through an automated retry mechanism.
- Deliver a responsive, intuitive, and professional mobile experience.
- Maintain a modular, scalable, and testable codebase.

---

## 2. Features

### Visit Management

- View today's recorded shop visits.
- Create new visit records.
- Enter shop name and visit notes.
- Select a predefined visit outcome.
- Validate mandatory form fields.
- Display visit creation time and synchronization status.
- Filter visits based on synchronization status.

### Supported Visit Outcomes

- Successful
- Follow-up Required
- Shop Closed
- Not Interested

### Offline-First Functionality

- Record visits without an internet connection.
- Store all visit records locally using SQLite.
- Preserve records across application restarts.
- Automatically identify pending synchronization records.
- Continue using the application during network interruptions.

### Automatic Synchronization

- Automatically initiate synchronization immediately after saving a visit when network connectivity is available.
- Synchronize pending visits when connectivity is restored.
- Update synchronization status without requiring manual refresh.
- Queue newly created visits while an existing synchronization operation is running.
- Prevent overlapping synchronization operations.
- Support manual synchronization as an additional recovery option.
- Automatically retry eligible failed records.

### Dashboard

- Total visits count.
- Successfully synchronized visits count.
- Pending synchronization count.
- Synchronization progress indicator.
- Real-time connectivity status.
- Visit history with individual status indicators.
- Pull-to-refresh functionality.
- Empty-state illustrations.

### User Interface

- Premium Midnight Navy and Royal Blue color palette.
- Champagne Gold accent colors.
- Material Design 3 components.
- Custom illustrations using Flutter CustomPainter.
- Responsive layouts.
- Animated status indicators.
- Professional cards, banners, and filter chips.
- Form validation and contextual feedback.
- Consistent typography and reusable UI components.

---

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| Provider | Reactive state management and dependency injection |
| SQLite | Persistent local database |
| Sqflite | SQLite database integration |
| Connectivity Plus | Network connectivity monitoring |
| UUID | Unique visit record identification |
| Intl | Date and time formatting |
| CustomPainter | Custom illustrations and graphical elements |
| Material Design 3 | Application design system |
| Flutter Test | Automated unit testing |
| Git | Version control |

---

## 4. Application Architecture

The application follows a modular, layered architecture inspired by Clean Architecture principles, with a clear separation of responsibilities between presentation, state management, data persistence, and synchronization logic.

This approach improves maintainability, scalability, testability, and code reusability without introducing unnecessary architectural complexity.

### Architecture Flow

```text
┌─────────────────────────────────────┐
│          Presentation Layer         │
│      Screens and UI Widgets         │
└──────────────────┬──────────────────┘
                   │
                   ▼
┌─────────────────────────────────────┐
│       State Management Layer        │
│          VisitProvider              │
│      ChangeNotifier / Provider      │
└──────────────────┬──────────────────┘
                   │
          ┌────────┴────────┐
          ▼                 ▼
┌─────────────────┐ ┌─────────────────┐
│ Repository Layer│ │  Service Layer  │
│ VisitRepository │ │   SyncService   │
└────────┬────────┘ └────────┬────────┘
         │                   │
         ▼                   ▼
┌─────────────────┐ ┌─────────────────┐
│ Local Database  │ │   Sync API      │
│     SQLite      │ │   Local Stub    │
└─────────────────┘ └─────────────────┘
```

### Presentation Layer

Responsible for displaying application data and handling user interactions.

Responsibilities:

- Render the visit dashboard.
- Display visit history and synchronization status.
- Collect and validate visit information.
- Display connectivity indicators.
- React to Provider state changes.
- Present loading, empty, success, and error states.

### State Management Layer

Implemented using Provider and ChangeNotifier.

The VisitProvider acts as the central state management component responsible for:

- Loading visit records.
- Creating new visits.
- Maintaining dashboard statistics.
- Monitoring connectivity changes.
- Triggering automatic synchronization.
- Managing synchronization requests.
- Coordinating retry operations.
- Updating the UI reactively.
- Handling application lifecycle events.

### Repository Layer

The repository abstracts data access operations from the presentation and state management layers.

Responsibilities:

- Insert visit records.
- Retrieve today's visits.
- Retrieve eligible synchronization records.
- Update synchronization status.
- Persist retry information.
- Recover interrupted synchronization operations.

The repository abstraction allows the underlying data implementation to be replaced without requiring major changes to the UI.

### Service Layer

The service layer contains synchronization-related business logic.

Responsibilities:

- Process pending synchronization records.
- Communicate with the synchronization API.
- Handle request timeouts.
- Manage failed upload attempts.
- Calculate retry delays.
- Prevent concurrent synchronization operations.
- Notify the state management layer of status changes.

### Data Layer

SQLite is used as the persistent local data source.

Every visit is saved locally before attempting synchronization. This ensures that network failures do not prevent users from recording visit information.

---

## 5. Project Folder Structure

```text
fieldtrack/
│
├── android/
├── ios/
│
├── lib/
│   │
│   ├── core/
│   │   ├── database/
│   │   │   └── app_database.dart
│   │   │
│   │   └── theme/
│   │       └── app_theme.dart
│   │
│   ├── models/
│   │   └── visit_model.dart
│   │
│   ├── providers/
│   │   └── visit_provider.dart
│   │
│   ├── repositories/
│   │   └── visit_repository.dart
│   │
│   ├── services/
│   │   ├── sync_api.dart
│   │   └── sync_service.dart
│   │
│   ├── screens/
│   │   ├── visits_screen.dart
│   │   └── add_visit_screen.dart
│   │
│   ├── widgets/
│   │   ├── app_illustrations.dart
│   │   ├── dashboard_banner.dart
│   │   ├── statistics_card.dart
│   │   ├── connectivity_banner.dart
│   │   ├── sync_status_badge.dart
│   │   ├── visit_card.dart
│   │   ├── empty_state.dart
│   │   └── outcome_card.dart
│   │
│   └── main.dart
│
├── test/
│   └── sync_service_test.dart
│
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
├── .gitignore
└── README.md
```

### Core File Responsibilities

| File | Responsibility |
|---|---|
| main.dart | Application initialization and dependency injection |
| app_database.dart | SQLite initialization, schema creation, and database access |
| app_theme.dart | Global application theme and color palette |
| visit_model.dart | Visit data model, enums, and serialization |
| visit_provider.dart | Application state and synchronization coordination |
| visit_repository.dart | Local data access abstraction and implementation |
| sync_api.dart | Synchronization API contract and simulated backend |
| sync_service.dart | Upload processing, retry logic, and status management |
| visits_screen.dart | Dashboard and visit history |
| add_visit_screen.dart | Visit creation form |
| sync_service_test.dart | Automated synchronization tests |

---

## 6. Application Screens

### Screen 1 – Today's Visits

The dashboard provides a consolidated overview of the field agent's daily activity.

Features include:

- Connectivity status indicator.
- Total visits summary.
- Synced and pending visit counts.
- Synchronization progress.
- Visit history.
- Synchronization status badges.
- Visit filtering.
- Manual synchronization option.
- Pull-to-refresh.
- Navigation to the visit creation screen.

### Screen 2 – Add Visit

The visit creation screen allows field agents to record shop visit information.

Form fields:

| Field | Type | Requirement |
|---|---|---|
| Shop Name | Text input | Required |
| Visit Outcome | Selection | Required |
| Visit Notes | Multiline text | Optional |

Additional functionality:

- Input validation.
- Character limits.
- Duplicate submission prevention while saving.
- Local persistence.
- Automatic synchronization after saving.
- User feedback through SnackBars.
- Navigation back to the dashboard after successful local persistence.

---

## 7. Local Database Design

SQLite provides durable local storage for visit records.

Database name:

```text
fieldtrack.db
```

### Visits Table

```text
visits
```

| Column | Data Type | Description |
|---|---|---|
| id | TEXT | Unique visit identifier and primary key |
| shop_name | TEXT | Name of the visited shop |
| outcome | TEXT | Selected visit outcome |
| note | TEXT | Additional visit information |
| created_at | TEXT | Visit creation timestamp |
| sync_status | TEXT | Current synchronization status |
| retry_count | INTEGER | Number of failed synchronization attempts |
| next_retry_at | TEXT | Next eligible retry timestamp |
| last_error | TEXT | Most recent synchronization error |

Database indexes support efficient retrieval of visit records and synchronization queue entries.

### Simulated Remote Table

```text
remote_visits
```

| Column | Description |
|---|---|
| id | Unique visit identifier |
| payload | Serialized visit information |
| received_at | Simulated server receipt timestamp |

The remote_visits table acts as a simulated backend destination for demonstrating successful uploads without requiring an external server.

---

## 8. Offline-First Strategy

The application follows a local-first write strategy.

SQLite is treated as the primary source of truth for the application's visit data.

### Online Visit Creation

```text
User creates a visit
        |
        v
Validate input
        |
        v
Save visit to SQLite
        |
        v
Update dashboard immediately
        |
        v
Automatically trigger synchronization
        |
        v
Upload to simulated backend
        |
        v
Update local status to Synced
        |
        v
Notify Provider listeners
        |
        v
Refresh dashboard automatically
```

No manual refresh or synchronization button interaction is required during a successful online synchronization flow.

### Offline Visit Creation

```text
User creates a visit
        |
        v
Validate input
        |
        v
Save visit to SQLite
        |
        v
Mark visit as Pending
        |
        v
Display visit in dashboard
        |
        v
Wait for network reconnection
        |
        v
Automatically synchronize
        |
        v
Update status to Synced
```

This strategy ensures that field agents can continue recording visits without being blocked by network availability.

---

## 9. Synchronization Status Lifecycle

Every visit maintains its own synchronization status.

| Status | Description |
|---|---|
| Pending | Saved locally and awaiting synchronization |
| Syncing | Currently being uploaded |
| Synced | Successfully uploaded to the simulated backend |
| Failed | Upload failed and is eligible for a future retry |

### Status Transition

```text
                 ┌─────────────┐
                 │   Pending   │
                 └──────┬──────┘
                        │
                        ▼
                 ┌─────────────┐
          ┌──────│   Syncing   │──────┐
          │      └─────────────┘      │
          ▼                           ▼
   ┌─────────────┐             ┌─────────────┐
   │   Synced    │             │   Failed    │
   └─────────────┘             └──────┬──────┘
                                      │
                                      │ Retry
                                      ▼
                               ┌─────────────┐
                               │   Syncing   │
                               └─────────────┘
```

All synchronization status changes are persisted in SQLite.

---

## 10. Automatic Synchronization Mechanism

Automatic synchronization is triggered under the following conditions:

- After a new visit is successfully saved locally.
- When network connectivity becomes available.
- When the application starts.
- When the application resumes from the background.
- During periodic retry checks while the application is active.
- When the user manually requests synchronization.

### Concurrent Synchronization Handling

The application prevents multiple synchronization workers from processing the same queue simultaneously.

VisitProvider maintains an active synchronization operation and registers additional synchronization requests received while that operation is running.

If another visit is created during synchronization, the request is retained and processed in a subsequent synchronization pass.

This prevents newly added records from being ignored simply because an existing synchronization operation is in progress.

### Reactive UI Updates

SyncService exposes an onChanged callback that is executed after synchronization status updates.

VisitProvider reloads the latest persisted records and notifies its listeners.

As a result:

- Visit status badges update automatically.
- Dashboard statistics remain consistent with persisted data.
- Synchronization progress updates reactively.
- Manual refresh is not required to display successful synchronization.

---

## 11. Retry and Failure Handling

The application implements an exponential backoff retry strategy.

When an upload fails:

1. The visit is marked as Failed.
2. The retry count is incremented.
3. The error information is persisted.
4. The next retry timestamp is calculated.
5. The record becomes eligible for synchronization after the retry delay.

### Retry Delay Configuration

| Retry Attempt | Waiting Period |
|---|---|
| First retry | 5 seconds |
| Second retry | 10 seconds |
| Third retry | 20 seconds |
| Fourth retry | 40 seconds |
| Fifth retry | 80 seconds |
| Sixth retry | 160 seconds |
| Seventh and subsequent retries | 300 seconds |

The maximum retry delay is capped at five minutes.

A periodic timer checks for eligible records every five seconds while the application is active. Actual retry execution may occur slightly later than the configured delay.

Manual synchronization can bypass the scheduled retry delay when explicitly requested by the user.

### Request Timeout

Each upload attempt has a timeout of 15 seconds.

This prevents an unresponsive upload request from indefinitely blocking the synchronization queue.

### Interrupted Synchronization Recovery

If the application is terminated while a visit is marked as Syncing, the recovery mechanism resets interrupted synchronization records to Pending.

These records can then be processed again when synchronization resumes.

### Duplicate Prevention

Every visit is assigned a UUID.

The simulated backend uses the visit identifier as its primary key and ignores duplicate insertions.

This provides idempotent behavior for repeated uploads to the local stub.

A production backend would need to enforce equivalent server-side idempotency.

---

## 12. Network Connectivity Handling

The application uses the connectivity_plus package to monitor available network connections.

Connectivity monitoring supports:

- Wi-Fi connectivity.
- Mobile data connectivity.
- Offline detection.
- Connectivity restoration.
- Automatic synchronization triggers.

Connectivity Plus detects network interface availability rather than guaranteeing internet or backend reachability.

Upload errors and timeouts are therefore handled separately by the synchronization service.

---

## 13. Simulated Backend Implementation

The assignment uses a local API stub instead of a production backend.

The SyncApi abstraction defines the upload contract, while LocalStubSyncApi provides a simulated implementation.

### Stub Capabilities

- Simulated network latency.
- Network availability checks.
- Successful upload simulation.
- Optional first-attempt failure simulation.
- Persistent simulated remote records.
- Duplicate upload prevention.

### Normal Synchronization Mode

The default application configuration disables intentional first-attempt failures.

```dart
simulateFirstFailure: false,
```

This allows newly created visits to synchronize automatically when connectivity is available.

### Failure Demonstration Mode

To demonstrate automatic retry behavior, temporarily change the configuration in main.dart:

```dart
simulateFirstFailure: true,
```

With this configuration, the first upload attempt for a newly created visit intentionally fails, allowing the retry mechanism to be demonstrated.

Restore the configuration to false for normal application usage.

### Production Integration

The SyncApi interface allows the simulated implementation to be replaced with a real REST API client without requiring significant changes to the presentation or state management layers.

---

## 14. State Management

Provider was selected because it provides a lightweight and maintainable approach to reactive state management.

The application uses:

- ChangeNotifier
- ChangeNotifierProvider
- Consumer or context.watch
- context.read
- context.select
- notifyListeners

### Benefits

- Separation of business logic from UI components.
- Centralized state management.
- Reactive UI updates.
- Reduced unnecessary widget rebuilds through selective state subscriptions.
- Constructor-based dependency injection.
- Improved testability.
- Minimal architectural overhead.

VisitProvider also manages connectivity subscriptions, periodic timers, and application lifecycle events.

Resources are released during disposal to avoid unnecessary background activity and potential memory leaks.

---

## 15. Getting Started

### Development Environment

The application is developed using the following environment:

| Technology | Version / Configuration |
|---|---|
| Flutter SDK | 3.35.7 (Stable) |
| Dart SDK | Bundled with Flutter 3.35.7 |
| State Management | Provider |
| Local Database | SQLite (Sqflite) |
| Design System | Material Design 3 |
| Target Platforms | Android and iOS |
| Development Tools | Visual Studio Code / Android Studio |

### Prerequisites

- Flutter SDK 3.35.7 (recommended for consistent compatibility).
- Dart SDK bundled with Flutter.
- Android Studio or Visual Studio Code.
- Android SDK and emulator or a physical Android device.
- Xcode and CocoaPods for iOS development on macOS.
- Git.

### Step 1 – Verify Flutter Installation

```bash
flutter --version
flutter doctor -v
```

The recommended Flutter version for this project is **3.35.7 (Stable)**.

### Step 2 – Clone the Repository

```bash
git clone [<repository-url>](https://github.com/joesaniya/Field-track.git)
cd fieldtrack
```

### Step 3 – Install Dependencies

```bash
flutter pub get
```

### Step 4 – Verify Available Devices

```bash
flutter devices
```

### Step 5 – Run the Application

```bash
flutter run
```

### Step 6 – Run Static Code Analysis

```bash
flutter analyze
```

### Step 7 – Execute Automated Test Cases

```bash
flutter test --reporter expanded
```

To execute synchronization-specific unit tests:

```bash
flutter test test/sync_service_test.dart
```

### Step 8 – Generate Test Coverage

```bash
flutter test --coverage
```

The coverage report will be generated at `coverage/lcov.info`.

### Step 9 – Build the Release APK

```bash
flutter build apk --release
```

The generated APK will be available at:

`build/app/outputs/flutter-apk/app-release.apk`

### Compatibility Note

Flutter 3.35.7 is the reference SDK version for this project. Using the same version is recommended to minimize dependency conflicts and ensure a consistent development environment.

---

## 16. Android Configuration

The following permissions are included in AndroidManifest.xml:

```xml
<uses-permission
    android:name="android.permission.INTERNET" />

<uses-permission
    android:name="android.permission.ACCESS_NETWORK_STATE" />
```

File location:

```text
android/app/src/main/AndroidManifest.xml
```

These permissions support network communication and connectivity monitoring.

The current implementation does not require camera, location, or external storage permissions.

---

## 17. Automated Testing

The project includes unit tests for the synchronization service.

Test file:

```text
test/sync_service_test.dart
```

The tests focus on the application's most critical business logic: reliable synchronization, offline behavior, failure recovery, and retry management.

### Testing Approach

The synchronization service is tested independently using fake repository and API implementations.

This allows synchronization behavior to be validated without depending on:

- A real backend server.
- An actual internet connection.
- A physical mobile device.
- A production database.
- External API credentials.

The service also supports clock injection, allowing retry timing to be tested deterministically.

### Automated Test Scenarios

| ID | Test Scenario | Expected Result |
|---|---|---|
| TC-01 | Synchronization while offline | No upload is performed; records remain pending |
| TC-02 | Successful online synchronization | Visit status changes to Synced |
| TC-03 | Upload failure and retry | Failed visit is retried and can synchronize successfully |
| TC-04 | Retry backoff calculation | Correct retry delay is calculated |
| TC-05 | Repeated synchronization | Successfully synced records are not uploaded again |
| TC-06 | Interrupted synchronization recovery | Interrupted records are recovered and processed |
| TC-07 | Concurrent synchronization requests | Overlapping service executions are prevented |
| TC-08 | Maximum retry delay | Retry delay does not exceed 300 seconds |

These scenarios describe the intended synchronization test coverage. Actual pass or fail results are determined by executing the test suite.

---

## 18. How to Run Test Cases

Run the following commands from the project root directory.

### Run All Tests

```bash
flutter test
```

### Run Synchronization Tests Only

```bash
flutter test test/sync_service_test.dart
```

### Run Tests with Detailed Output

```bash
flutter test --reporter expanded
```

This displays individual test descriptions and execution results.

### Run a Specific Test

```bash
flutter test test/sync_service_test.dart --plain-name "test description"
```

Replace test description with the actual test name or matching description from the test file.

### Generate Test Coverage

```bash
flutter test --coverage
```

The generated coverage report is available at:

```text
coverage/lcov.info
```

### Static Code Analysis

```bash
flutter analyze
```

### Format the Source Code

```bash
dart format lib test
```

### Complete Validation Workflow

```bash
flutter clean
flutter pub get
dart format lib test
flutter analyze
flutter test --reporter expanded
```

The project should be submitted after resolving relevant analyzer errors and verifying that the automated tests pass.

---

## 19. Manual Testing Scenarios

In addition to automated service tests, the following scenarios should be verified on an emulator or physical mobile device.

| ID | Scenario | Expected Behavior |
|---|---|---|
| MT-01 | Create a visit while online | Visit automatically synchronizes |
| MT-02 | Create a visit while offline | Visit is saved locally as Pending |
| MT-03 | Restore connectivity | Pending visits synchronize automatically |
| MT-04 | Restart the application while offline | Previously saved records remain available |
| MT-05 | Restart with pending visits and connectivity | Pending visits are automatically processed |
| MT-06 | Create multiple visits during synchronization | Additional visits are processed in subsequent sync passes |
| MT-07 | Simulate an upload failure | Visit is marked as Failed |
| MT-08 | Wait for the retry delay | Failed visit is retried automatically |
| MT-09 | Trigger manual synchronization | Eligible records are processed |
| MT-10 | Submit an empty shop name | Validation error is displayed |
| MT-11 | Submit without selecting an outcome | Validation error is displayed |
| MT-12 | Tap Save repeatedly | Duplicate submissions are prevented while saving |
| MT-13 | Filter synchronized visits | Only matching visits are displayed |
| MT-14 | Filter pending visits | Unsynchronized visits are displayed |
| MT-15 | Resume the application | Connectivity and visit information are refreshed |
| MT-16 | Open dashboard without visits | Empty-state illustration is displayed |

---

## 20. Demonstration Guide

### Scenario A – Online Automatic Synchronization

1. Enable Wi-Fi or mobile data.
2. Launch FieldTrack.
3. Select Log a New Visit.
4. Enter a shop name.
5. Select a visit outcome.
6. Enter optional notes.
7. Save the visit.
8. Observe the visit appearing on the dashboard.
9. Observe the status automatically transitioning from Pending to Syncing to Synced.

No manual refresh or synchronization button interaction should be required.

### Scenario B – Offline Data Persistence

1. Disable Wi-Fi and mobile data.
2. Create a new visit.
3. Verify that the visit appears with Pending status.
4. Completely close the application.
5. Reopen the application while still offline.
6. Verify that the previously recorded visit remains available.

### Scenario C – Network Reconnection

1. Create one or more visits while offline.
2. Return to the dashboard.
3. Enable Wi-Fi or mobile data.
4. Observe the pending visits automatically synchronizing.
5. Verify that dashboard statistics update accordingly.

### Scenario D – Failure and Automatic Retry

1. Enable simulateFirstFailure in main.dart.
2. Restart the application.
3. Create a new visit while online.
4. Observe the first upload attempt failing.
5. Wait for the configured retry delay.
6. Observe the automatic retry.
7. Verify that the visit eventually reaches Synced status.
8. Restore simulateFirstFailure to false.

---

## 21. Error Handling and Reliability

The application incorporates defensive programming practices to improve reliability.

Key mechanisms include:

- Local persistence before remote synchronization.
- Form validation.
- Unique record identification.
- Duplicate submission prevention.
- Network availability checks.
- Upload request timeouts.
- Exponential backoff retries.
- Persistent failure information.
- Interrupted synchronization recovery.
- Concurrent synchronization protection.
- Stale database query protection.
- Safe state notifications after asynchronous operations.
- Timer and stream subscription disposal.
- Separation of UI refresh failures from upload processing.

These mechanisms are designed to reduce data loss, inconsistent synchronization states, and unnecessary network operations.

---

## 22. Performance Considerations

The application incorporates the following performance-oriented practices:

- Lazy rendering of visit history using SliverList.
- Selective Provider subscriptions.
- Asynchronous database operations.
- Non-blocking synchronization after local persistence.
- Indexed database queries.
- Single active synchronization worker.
- Reusable UI components.
- Lightweight CustomPainter illustrations.
- Avoidance of unnecessary external image assets.
- Protection against stale asynchronous database results.
- Proper disposal of controllers, timers, and subscriptions.

The local-first write strategy allows the user to return to the dashboard without waiting for remote upload completion.

---

## 23. Security and Privacy

The current assignment implementation does not require API keys, authentication tokens, or external backend credentials.

Security considerations include:

- No hardcoded production credentials.
- No sensitive credentials committed to the repository.
- Parameterized database queries where applicable.
- Input validation.
- Application sandbox storage.
- Unique record identifiers.

SQLite data is not encrypted by default in this implementation.

For production usage, authentication, encrypted local storage where necessary, HTTPS communication, secure token storage, and appropriate data access controls should be implemented.

---

## 24. Technical Decisions and Trade-offs

### Why Flutter?

Flutter enables cross-platform mobile development using a single codebase while providing flexible UI customization and consistent application behavior.

### Why Provider?

Provider provides sufficient state management capabilities for the assignment's scope without introducing unnecessary complexity.

### Why SQLite?

SQLite provides structured, persistent local storage with query capabilities, indexing, and reliable record updates.

It is particularly suitable for offline-first applications that need to maintain synchronization metadata.

### Why Repository Pattern?

The repository pattern separates data access from business logic and allows fake implementations to be used during automated testing.

### Why a Simulated Backend?

The assignment focuses primarily on offline persistence, synchronization behavior, and failure recovery.

A simulated backend allows these concepts to be demonstrated without requiring external infrastructure or credentials.

### Why Exponential Backoff?

Exponential backoff reduces unnecessary repeated upload attempts during persistent failures and provides a controlled recovery strategy.

### Why Local-First Writes?

Saving locally before attempting remote synchronization ensures that field agents can continue recording visits even when network conditions are unreliable.

### Why Foreground Synchronization?

Foreground synchronization provides a predictable and lightweight implementation within the assignment's scope.

Operating-system-managed background synchronization can be introduced in a production version.

---

## 25. Assignment Requirements Coverage

| Requirement | Implementation |
|---|---|
| Today's visits screen | Implemented |
| Add visit screen | Implemented |
| Shop name input | Implemented |
| Visit outcome selection | Implemented |
| Visit notes | Implemented |
| Offline visit creation | Implemented |
| Persistent local storage | Implemented |
| Data retention after restart | Implemented through SQLite |
| Individual synchronization status | Implemented |
| Simulated API endpoint | Implemented using a local stub |
| Automatic online synchronization | Implemented |
| Synchronization after reconnection | Implemented |
| Retry mechanism | Implemented |
| Manual synchronization | Implemented |
| Provider state management | Implemented |
| Automated synchronization tests | Included |
| Professional responsive UI | Implemented |
| Photo attachment | Future enhancement |
| OS-level background synchronization | Future enhancement |
| Screen recording | To be attached before submission |

Implementation coverage is separate from verified test execution results.

---

## 26. Screenshots

Add application screenshots to the repository using the following structure:

```text
docs/
└── screenshots/
    ├── dashboard.png
    ├── add_visit.png
    ├── offline_mode.png
    └── synced_visits.png
```

Once screenshots are added, they can be displayed in this README using Markdown image references.

Recommended screenshots:

- Today's Visits Dashboard.
- Add Visit Screen.
- Offline Mode with Pending Visits.
- Online Mode with Successfully Synced Visits.

---

## 27. Screen Recording

A short application demonstration should cover:

- Dashboard overview.
- Online visit creation and automatic synchronization.
- Offline visit creation.
- Data persistence after application restart.
- Automatic synchronization after reconnecting.
- Failure and retry behavior.

**Demo Video:** To be added before submission.

---

## 28. AI-Assisted Development

AI-assisted development was used to support implementation planning, architecture discussions, UI refinement, synchronization logic, and testing strategy.

The assignment's requested Codex workflow should be documented based on actual usage, including:

- Implementation assistance.
- Code review.
- Synchronization edge-case analysis.
- Test case generation or review.
- Static analysis and debugging assistance.

Final code validation, test execution, and submission review remain the developer's responsibility.

---

## 29. Current Limitations

- The backend is simulated locally rather than hosted remotely.
- Synchronization runs while the application is active and when it resumes.
- Synchronization is not guaranteed while the application is terminated.
- Connectivity availability does not guarantee actual internet reachability.
- User authentication and role-based access are not included.
- Photo attachments are not implemented.
- Production-grade database encryption is not included.
- Flutter Web support is not configured.
- Automated tests primarily focus on synchronization service logic.
- Full widget and integration test coverage is a future improvement.

These limitations reflect the defined scope of the assignment.

---

## 30. Future Enhancements

With additional development time, the following improvements could be introduced:

### Backend Integration

- Replace the local API stub with a production REST API.
- Implement server-side idempotency.
- Add authentication and authorization.
- Introduce centralized error monitoring.

### Advanced Offline Synchronization

- OS-managed background synchronization using WorkManager and appropriate iOS background task APIs.
- Batch synchronization.
- Retry jitter.
- Server-side conflict resolution.
- Incremental data synchronization.
- Improved internet reachability detection.

### Field Agent Features

- Shop photo attachments.
- GPS location capture.
- Visit scheduling.
- Shop search and filtering.
- Historical visit reports.
- Agent performance analytics.
- Export functionality.

### Security

- Encrypted local storage.
- Secure authentication token management.
- Role-based permissions.
- Secure production API communication.

### Testing and Deployment

- Provider-level unit tests.
- Widget tests.
- SQLite integration tests.
- End-to-end offline synchronization tests.
- CI/CD pipelines using GitHub Actions.
- Automated Android and iOS builds.
- Firebase Crashlytics integration.

---

## 31. Conclusion

FieldTrack demonstrates a practical offline-first mobile application architecture designed to address real-world field operations.

The application prioritizes data persistence, reliable synchronization, reactive state management, and a professional user experience.

By combining Flutter, Provider, SQLite, repository abstractions, and a resilient synchronization service, the project establishes a maintainable foundation that can be extended into a production-ready field management platform.

---



