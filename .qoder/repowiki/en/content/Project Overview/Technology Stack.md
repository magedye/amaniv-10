# Technology Stack

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [MainActivity.kt](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt)
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [index.html](file://web/index.html)
- [main.cpp](file://windows/runner/main.cpp)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Troubleshooting Guide](#troubleshooting-guide)
9. [Conclusion](#conclusion)

## Introduction
This document describes the AMANI Security Coach technology stack built with Flutter 3.4+ and Material 3. It explains how Provider manages state, shared_preferences persists data locally, flutter_localizations enables internationalization, lucide_icons supplies modern iconography, and the app supports Android, iOS, Web, and Windows. It also documents how the stack enables an offline-first architecture and provides Arabic RTL support.

## Project Structure
The project follows a conventional Flutter layout with platform-specific entries and a clean separation of concerns:
- Application entry point initializes the app, sets system UI overlays, and wraps the UI tree with Provider.
- The UI uses Material 3 theming and Directionality for RTL.
- Cross-platform support is configured via platform-specific runners and web assets.

```mermaid
graph TB
subgraph "Flutter App"
M["lib/main.dart"]
P["lib/providers/app_controller.dart"]
T["lib/theme/app_theme.dart"]
S["lib/screens/shell_screen.dart"]
L["lib/services/local_storage_service.dart"]
D["lib/models/app_data.dart"]
W["lib/models/app_settings.dart"]
end
subgraph "Android"
AK["android/app/src/.../MainActivity.kt"]
end
subgraph "iOS"
IS["ios/Runner/AppDelegate.swift"]
end
subgraph "Web"
WH["web/index.html"]
end
subgraph "Windows"
WC["windows/runner/main.cpp"]
end
subgraph "Assets"
J["assets/data/amani-ui-ready.json"]
end
M --> P
M --> T
M --> S
P --> L
P --> D
P --> W
S --> |"Lucide Icons"| LK["lucide_icons"]
M --> |"Material 3 & RTL"| T
M --> |"Localization delegates"| M
M --> |"Offline data"| J
AK --> M
IS --> M
WH --> M
WC --> M
```

**Diagram sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [index.html:1-47](file://web/index.html#L1-L47)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Core Components
- Flutter SDK 3.4+ ensures modern language features and stable engine behavior across platforms.
- Material 3 theming is enabled and customized for a dark-first cybersecurity aesthetic.
- Provider orchestrates global state, including loaded controls, filters, derived metrics, and settings.
- shared_preferences stores user assessments, exclusions, settings, and control overrides locally.
- flutter_localizations configures Arabic and English locales with Material and Cupertino delegates.
- lucide_icons provides modern, consistent iconography across screens.
- Cross-platform runners initialize the Flutter engine on Android, iOS, Web, and Windows.

**Section sources**
- [pubspec.yaml:6-27](file://pubspec.yaml#L6-L27)
- [main.dart:32-59](file://lib/main.dart#L32-L59)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [shell_screen.dart:54-84](file://lib/screens/shell_screen.dart#L54-L84)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [index.html:1-47](file://web/index.html#L1-L47)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

## Architecture Overview
The app adopts a Provider-based reactive architecture with a clear separation between data loading, state management, UI rendering, and persistence. The Provider controller loads initial data from an asset JSON file, merges it with local preferences, and exposes derived views (filters, scores, recommendations). Material 3 theming and Directionality ensure a cohesive, RTL-friendly UI.

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant Provider as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
participant UI as "ShellScreen"
Entry->>Provider : "create AppController() and loadData()"
Provider->>DataSvc : "loadAppData()"
DataSvc-->>Provider : "AppData (from assets)"
Provider->>Storage : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
Storage-->>Provider : "Local data maps/lists"
Provider->>Provider : "merge, override, rebuild derived state"
Provider-->>UI : "notifyListeners()"
UI-->>UI : "Consumer<AppController> rebuilds with theme and RTL"
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [shell_screen.dart:31-53](file://lib/screens/shell_screen.dart#L31-L53)

## Detailed Component Analysis

### Flutter SDK and Material 3 Theming
- Material 3 is enabled globally, and a dark-first theme defines color tokens, typography helpers, and component themes.
- The app’s theme adapts to user settings (accent/background) and supports system theme mode.
- Directionality is applied at the app root to enforce RTL for Arabic text.

```mermaid
classDiagram
class AppSettings {
+String theme
+String language
+bool showTags
+ThemeMode themeMode()
+toJson()
+copyWith(...)
}
class ThemeData {
+useMaterial3
+brightness
+colorScheme
+textTheme
+cardTheme
+inputDecorationTheme
}
AppSettings --> ThemeData : "influences"
```

**Diagram sources**
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

**Section sources**
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [app_settings.dart:46-55](file://lib/models/app_settings.dart#L46-L55)
- [main.dart:35-53](file://lib/main.dart#L35-L53)

### Provider State Management
- AppController centralizes loading, filtering, scoring, and recommendation building.
- It merges remote asset data with local preferences and exposes getters for UI consumption.
- It persists user actions (status updates, exclusions, settings, overrides) via LocalStorageService.

```mermaid
classDiagram
class AppController {
-AppDataService _dataService
-LocalStorageService _storage
-ScoringEngine _scoringEngine
-RecommendationEngine _recommendationEngine
+loadData()
+updateStatus(id,status)
+toggleExclude(id)
+updateSettings(settings)
+saveControl(control)
+exportControlsJson()
+importControlsJson(raw)
+resetLocalAssessment()
+applyFilters()
+calculateScore()
+buildDashboardProgress()
+buildRecommendations()
}
class LocalStorageService {
+loadStatuses()
+loadExcluded()
+loadSettings()
+loadControlOverrides()
+saveStatuses(map)
+saveExcluded(map)
+saveSettings(settings)
+saveControlOverrides(list)
+resetAssessment()
}
AppController --> LocalStorageService : "persists and restores"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

### Internationalization and RTL
- The app declares Arabic and English locales and delegates for Material and Widgets.
- Directionality is set to RTL at the root, ensuring proper text direction for Arabic content.
- The theme includes a font fallback list that includes Noto Sans Arabic for robust glyph coverage.

```mermaid
flowchart TD
Start(["App start"]) --> SetLocale["Set locale to Arabic"]
SetLocale --> SupportedLocales["Supported locales: ar, en"]
SupportedLocales --> Delegates["Material, Widgets, Cupertino delegates"]
Delegates --> Direction["Directionality(RTL)"]
Direction --> Render["Render localized UI"]
```

**Diagram sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)
- [app_theme.dart:339-345](file://lib/theme/app_theme.dart#L339-L345)

**Section sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)
- [app_theme.dart:339-345](file://lib/theme/app_theme.dart#L339-L345)

### Lucide Icons Usage
- The shell screen uses Lucide icons for navigation destinations, aligning with a modern, consistent icon set.
- Labels include Arabic translations for navigation items.

**Section sources**
- [shell_screen.dart:54-84](file://lib/screens/shell_screen.dart#L54-L84)

### Offline-First Architecture
- Initial dataset is bundled as a JSON asset and loaded at startup.
- User assessments and preferences are persisted locally via shared_preferences.
- The controller merges asset data with local overrides and recalculates derived state.

```mermaid
flowchart TD
LoadAsset["Load amani-ui-ready.json"] --> Merge["Merge with local preferences"]
Merge --> Derived["Build filters, score, progress, recommendations"]
Derived --> Persist["Persist updates via shared_preferences"]
Persist --> Rebuild["notifyListeners() triggers UI rebuild"]
```

**Diagram sources**
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)

**Section sources**
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

### Cross-Platform Support
- Android: MainActivity extends FlutterActivity to host the Flutter engine.
- iOS: AppDelegate integrates plugin registration and engine lifecycle.
- Web: index.html configures the Flutter bootstrap and manifest.
- Windows: main.cpp creates a Flutter window and runs the engine.

```mermaid
graph LR
A["Android MainActivity.kt"] --> E["Flutter Engine"]
I["iOS AppDelegate.swift"] --> E
W["Web index.html"] --> E
X["Windows main.cpp"] --> E
E --> R["App Runtime"]
```

**Diagram sources**
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [index.html:1-47](file://web/index.html#L1-L47)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

**Section sources**
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [index.html:1-47](file://web/index.html#L1-L47)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

## Dependency Analysis
The app’s dependencies are declared in pubspec.yaml and include:
- Flutter SDK 3.4+
- flutter_localizations for internationalization
- provider for state management
- shared_preferences for local persistence
- lucide_icons for icons

```mermaid
graph TB
PS["pubspec.yaml"]
SDK["Flutter SDK >=3.4,<4.0"]
LOC["flutter_localizations"]
PRV["provider ^6.1.0"]
PREF["shared_preferences ^2.2.0"]
ICON["lucide_icons ^0.257.0"]
PS --> SDK
PS --> LOC
PS --> PRV
PS --> PREF
PS --> ICON
```

**Diagram sources**
- [pubspec.yaml:6-27](file://pubspec.yaml#L6-L27)

**Section sources**
- [pubspec.yaml:6-27](file://pubspec.yaml#L6-L27)

## Performance Considerations
- Use Provider selectively: The controller rebuilds derived state after mutations; keep UI updates minimal and scoped to affected widgets.
- Optimize asset loading: The JSON dataset is large; consider lazy-loading or pagination for lists if needed.
- Avoid unnecessary notifyListeners(): Group updates and batch UI refreshes.
- Font fallbacks: The theme includes Noto Sans Arabic; ensure fonts are efficiently cached and avoid excessive custom fonts.

## Troubleshooting Guide
- Localization not applied:
  - Verify locale and supportedLocales are set and delegates include Material and Widgets.
  - Confirm Directionality is wrapping the root navigator.
- RTL issues:
  - Ensure Directionality is set to RTL and Arabic strings are present in the asset JSON.
- Icons not rendering:
  - Confirm lucide_icons is imported and used in the shell screen destinations.
- Persistence failures:
  - Check shared_preferences keys and JSON encoding/decoding in LocalStorageService.
- Platform initialization:
  - Confirm platform runners initialize the Flutter engine and plugin registrants.

**Section sources**
- [main.dart:35-53](file://lib/main.dart#L35-L53)
- [shell_screen.dart:54-84](file://lib/screens/shell_screen.dart#L54-L84)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/amani/securitycoach/amani_security_coach/MainActivity.kt#L1-L6)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [index.html:1-47](file://web/index.html#L1-L47)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

## Conclusion
The AMANI Security Coach leverages Flutter 3.4+, Material 3, Provider, shared_preferences, flutter_localizations, and lucide_icons to deliver a modern, offline-first, multilingual, and cross-platform security coaching application. The architecture cleanly separates data loading, state management, persistence, and UI rendering, enabling maintainability and scalability while supporting Arabic RTL and a cohesive dark-first design system.