# Architecture Overview

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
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
10. [Appendices](#appendices)

## Introduction
This document describes the architecture of AMANI Security Coach, an offline-first Flutter application that presents security controls, computes a security score, and provides recommendations. The system follows Clean Architecture principles with layered separation and uses the Provider pattern for state management. It orchestrates data from local JSON assets through controllers to UI screens, while supporting cross-platform deployment via Flutter’s multi-target runtime.

Key architectural goals:
- Offline-first design with local JSON assets and SharedPreferences-backed persistence
- Clear separation between presentation, business logic, and data layers
- Provider-based state management for reactive UI updates
- Cross-platform support across Android, iOS, Web, and Windows
- Scalable and maintainable structure for future enhancements

## Project Structure
The repository is organized around a Flutter application structure with a focus on layered separation and cross-platform compatibility. The most relevant parts for architecture are:
- Presentation layer: Screens and shell navigation
- Business logic layer: AppController orchestrating engines and derived computations
- Data layer: Services for loading assets and local storage
- Assets: Local JSON dataset driving UI-ready control definitions
- Dependencies: Flutter SDK, Provider, and SharedPreferences

```mermaid
graph TB
subgraph "Presentation Layer"
Shell["ShellScreen<br/>Bottom navigation and animated transitions"]
Home["HomeScreen"]
Controls["ControlsListScreen"]
Recom["RecommendationsScreen"]
Dash["DashboardScreen"]
Settings["SettingsScreen"]
end
subgraph "Business Logic Layer"
Controller["AppController<br/>State, filters, engines, exports"]
end
subgraph "Data Layer"
DataService["AppDataService<br/>Load JSON assets"]
Storage["LocalStorageService<br/>SharedPreferences"]
end
subgraph "External Data"
JSON["amani-ui-ready.json<br/>Controls, settings, learning paths"]
end
Shell --> Controller
Home --> Controller
Controls --> Controller
Recom --> Controller
Dash --> Controller
Settings --> Controller
Controller --> DataService
Controller --> Storage
DataService --> JSON
```

**Diagram sources**
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [README.md:24-45](file://README.md#L24-L45)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)

## Core Components
- AppController: Central state manager implementing Provider pattern. It loads application data, merges local overrides, applies filters, computes derived metrics (security score, progress, recommendations), and persists user settings and assessments.
- ShellScreen: Top-level navigation container with animated transitions and bottom navigation.
- AppDataService: Loads the primary JSON dataset containing controls, settings, and learning paths.
- LocalStorageService: Persists user-specific state (statuses, exclusions, settings, control overrides) using SharedPreferences.
- JSON Asset: amani-ui-ready.json defines the control catalog, UI metadata, and initial settings.

Key responsibilities:
- Orchestration: AppController coordinates data ingestion, filtering, scoring, and recommendation building.
- Presentation: ShellScreen renders tabbed UI with animated transitions.
- Data Access: Services abstract asset loading and local persistence.
- Offline-first: All data and state are stored locally; no backend or network calls are present.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

## Architecture Overview
The system adheres to Clean Architecture with distinct layers:
- Presentation: Flutter widgets and screens
- Application/Business: AppController coordinating engines and derived computations
- Data: Services for asset loading and local storage

```mermaid
graph TB
subgraph "Presentation"
UI["Screens and Widgets"]
Shell["ShellScreen"]
end
subgraph "Application"
AC["AppController"]
Engines["ScoringEngine<br/>RecommendationEngine"]
end
subgraph "Data"
ADS["AppDataService"]
LSS["LocalStorageService"]
JSON["amani-ui-ready.json"]
end
UI --> Shell
Shell --> AC
AC --> Engines
AC --> ADS
AC --> LSS
ADS --> JSON
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

## Detailed Component Analysis

### AppController Orchestration
AppController is the central orchestrator:
- Loads base dataset and merges local overrides for statuses, exclusions, and settings
- Applies filters across multiple dimensions (domain, priority, status, level, effort, complexity, type, platform)
- Computes derived metrics: security score, dashboard progress per domain, and recommendations
- Exports/import controls and supports resetting local assessment
- Persists changes to local storage

```mermaid
classDiagram
class AppController {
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
class AppDataService {
+loadAppData()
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
AppController --> AppDataService : "loads data"
AppController --> LocalStorageService : "persists state"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

### Data Flow from JSON to UI
The data pipeline moves from assets to controllers to UI screens:

```mermaid
sequenceDiagram
participant Main as "main.dart"
participant Provider as "ChangeNotifierProvider"
participant Controller as "AppController"
participant Service as "AppDataService"
participant Storage as "LocalStorageService"
participant JSON as "amani-ui-ready.json"
participant Screen as "ShellScreen"
Main->>Provider : "wrap app with AppController"
Provider->>Controller : "create controller and call loadData()"
Controller->>Service : "loadAppData()"
Service->>JSON : "read asset"
JSON-->>Service : "dataset"
Service-->>Controller : "AppData"
Controller->>Storage : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
Storage-->>Controller : "local overrides"
Controller->>Controller : "merge, rebuild derived state"
Controller-->>Provider : "notifyListeners()"
Provider-->>Screen : "render screens"
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

### Filter Pipeline and Derived State
AppController applies filters and recomputes derived state reactively:

```mermaid
flowchart TD
Start(["User changes filter"]) --> Apply["applyFilters()"]
Apply --> Rebuild["rebuildDerived()<br/>calculateScore()<br/>buildDashboardProgress()<br/>buildRecommendations()"]
Rebuild --> Notify["notifyListeners()"]
Notify --> UI["UI re-renders via Provider"]
```

**Diagram sources**
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)

**Section sources**
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)

### Provider Pattern and State Management
Provider pattern enables reactive UI updates:
- AppController extends ChangeNotifier and exposes getters for state and computed values
- AmaniSecurityCoachApp wraps the app with ChangeNotifierProvider and Consumer to propagate state to screens
- Consumers subscribe to AppController and rebuild UI when notifyListeners() is called

```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Provider as "ChangeNotifierProvider"
participant Consumer as "Consumer<AppController>"
participant Controller as "AppController"
participant UI as "Screens"
App->>Provider : "provide controller"
Provider->>Controller : "create controller"
Provider->>Consumer : "pass controller"
Consumer->>Controller : "subscribe to changes"
Controller-->>Consumer : "notifyListeners()"
Consumer-->>UI : "rebuild widgets"
```

**Diagram sources**
- [main.dart:20-58](file://lib/main.dart#L20-L58)
- [app_controller.dart:36-84](file://lib/providers/app_controller.dart#L36-L84)

**Section sources**
- [main.dart:20-58](file://lib/main.dart#L20-L58)
- [app_controller.dart:36-84](file://lib/providers/app_controller.dart#L36-L84)

## Dependency Analysis
- Flutter SDK and Material: Provides UI toolkit and localization
- Provider: Enables reactive state management
- SharedPreferences: Local persistence for user settings and assessment state
- Lucide Icons: UI iconography
- Asset embedding: JSON dataset embedded as Flutter asset

```mermaid
graph LR
Flutter["Flutter SDK"] --> App["Amani Security Coach"]
Provider["Provider"] --> App
SP["shared_preferences"] --> App
Icons["lucide_icons"] --> App
JSON["amani-ui-ready.json"] --> App
```

**Diagram sources**
- [pubspec.yaml:9-17](file://pubspec.yaml#L9-L17)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)

**Section sources**
- [pubspec.yaml:9-17](file://pubspec.yaml#L9-L17)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)

## Performance Considerations
- Offline-first minimizes latency and improves reliability by eliminating network dependencies
- Local JSON loading avoids repeated network requests; consider lazy-loading or pagination if dataset grows significantly
- Filtering and recomputation are performed in memory; ensure efficient list operations and avoid unnecessary rebuilds
- Use immutable copies during updates to prevent accidental shared-state mutations
- Persist frequently changing state asynchronously to avoid blocking UI thread
- For large datasets, consider splitting JSON into smaller chunks or precomputing derived views

## Troubleshooting Guide
Common issues and resolutions:
- Empty or malformed JSON: Validate asset presence and structure; ensure keys match expected schema
- State not updating after changes: Confirm notifyListeners() is invoked after state mutations
- Filters not applied: Verify filter setters update internal state and call applyFilters()
- Import failures: Validate JSON format and presence of required fields; handle exceptions gracefully
- Local storage errors: Ensure SharedPreferences initialization and permissions are available on target platform

**Section sources**
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

## Conclusion
AMANI Security Coach employs a clean, layered architecture with Provider-driven state management and a strong emphasis on offline-first operation. The AppController orchestrates data ingestion, filtering, scoring, and recommendations, while ShellScreen provides a responsive navigation surface. The design cleanly separates concerns, supports cross-platform deployment, and offers a scalable foundation for future enhancements.

## Appendices

### System Context Diagram
High-level context showing the relationship between orchestration, engine processing, and UI presentation:

```mermaid
graph TB
subgraph "User"
U["User"]
end
subgraph "App"
M["main.dart"]
S["ShellScreen"]
C["AppController"]
end
subgraph "Engines"
SE["ScoringEngine"]
RE["RecommendationEngine"]
end
subgraph "Data"
DS["AppDataService"]
LS["LocalStorageService"]
J["amani-ui-ready.json"]
end
U --> S
M --> C
S --> C
C --> SE
C --> RE
C --> DS
C --> LS
DS --> J
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)