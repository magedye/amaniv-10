# System Design

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [pubspec.yaml](file://pubspec.yaml)
- [README.md](file://README.md)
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
This document describes the system design of AMANI Security Coach, an offline-first Flutter application that presents security controls, computes a security score, and provides intelligent recommendations. The system follows Clean Architecture principles with clear separation between presentation, business logic, and data layers. It supports Android, iOS, Web, and Windows through Flutter’s cross-platform capabilities and maintains consistency via a centralized reactive state managed by ChangeNotifier.

Key design goals:
- Offline-first: All data and user state are stored locally.
- Cross-platform: Single codebase targets Android, iOS, Web, and Windows.
- Reactive state: UI updates automatically when underlying data changes.
- Separation of concerns: Presentation, business logic, and data are distinct layers.

## Project Structure
The application is organized into layers with explicit responsibilities:
- Presentation layer: lib/screens and lib/widgets define UI screens and reusable widgets.
- Business logic layer: lib/providers (AppController) orchestrates state, filtering, scoring, and recommendations.
- Data layer: lib/services encapsulate data loading and persistence.
- Domain engines: lib/engine contains specialized algorithms for scoring and recommendations.
- Models and assets: lib/models and assets/data define the data schema and initial dataset.

```mermaid
graph TB
subgraph "Presentation Layer"
Screens["lib/screens/*"]
Widgets["lib/widgets/*"]
end
subgraph "Business Logic Layer"
Provider["lib/providers/app_controller.dart"]
end
subgraph "Data Layer"
DataService["lib/services/app_data_service.dart"]
Storage["lib/services/local_storage_service.dart"]
end
subgraph "Domain Engines"
Scoring["lib/engine/scoring_engine.dart"]
RecEngine["lib/engine/recommendation_engine.dart"]
end
subgraph "Assets"
JSON["assets/data/amani-ui-ready.json"]
end
Screens --> Provider
Widgets --> Provider
Provider --> Scoring
Provider --> RecEngine
Provider --> DataService
Provider --> Storage
DataService --> JSON
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [scoring_engine.dart:2](file://lib/engine/scoring_engine.dart#L2)
- [recommendation_engine.dart:29](file://lib/engine/recommendation_engine.dart#L29)
- [app_data_service.dart:6](file://lib/services/app_data_service.dart#L6)
- [local_storage_service.dart:7](file://lib/services/local_storage_service.dart#L7)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [README.md:24-44](file://README.md#L24-L44)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)

## Core Components
- AppController (ChangeNotifier): Central state manager that loads data, applies filters, computes derived metrics, and exposes getters for UI consumption.
- ScoringEngine: Computes the overall security score from the current set of controls.
- RecommendationEngine: Builds prioritized recommendations (critical now, quick wins, next steps).
- AppDataService: Loads the base dataset from the local JSON asset.
- LocalStorageService: Persists and retrieves user-specific state (statuses, exclusions, settings, overrides).

Responsibilities:
- Presentation: ShellScreen hosts five primary screens with animated transitions and bottom navigation.
- Business logic: AppController merges base data with local overrides, rebuilds derived state, and exposes filtered lists and summaries.
- Data: Services abstract asset loading and SharedPreferences-backed persistence.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:2](file://lib/engine/scoring_engine.dart#L2)
- [recommendation_engine.dart:29](file://lib/engine/recommendation_engine.dart#L29)
- [app_data_service.dart:6](file://lib/services/app_data_service.dart#L6)
- [local_storage_service.dart:7](file://lib/services/local_storage_service.dart#L7)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Architecture Overview
Clean Architecture layers and their interactions:
- Presentation depends on business logic (AppController) via ChangeNotifier subscriptions.
- Business logic depends on domain engines (ScoringEngine, RecommendationEngine) and data services.
- Data services depend on assets and local storage.

```mermaid
graph TB
UI["lib/screens/*"] --> Controller["AppController (ChangeNotifier)"]
Controller --> Engines["Engines<br/>ScoringEngine, RecommendationEngine"]
Controller --> Services["Services<br/>AppDataService, LocalStorageService"]
Services --> Asset["assets/data/amani-ui-ready.json"]
Services --> Store["SharedPreferences"]
subgraph "Presentation"
UI
end
subgraph "Business Logic"
Controller
end
subgraph "Data"
Services
Asset
Store
end
subgraph "Domain Engines"
Engines
end
```

**Diagram sources**
- [main.dart:20-26](file://lib/main.dart#L20-L26)
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [scoring_engine.dart:2](file://lib/engine/scoring_engine.dart#L2)
- [recommendation_engine.dart:29](file://lib/engine/recommendation_engine.dart#L29)
- [app_data_service.dart:6](file://lib/services/app_data_service.dart#L6)
- [local_storage_service.dart:7](file://lib/services/local_storage_service.dart#L7)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

## Detailed Component Analysis

### AppController (Reactive State Management)
AppController extends ChangeNotifier and centralizes:
- Loading lifecycle: loadAppData, error handling, and loading flag.
- Data merging: base controls + user statuses + exclusions + overrides.
- Filtering pipeline: domain, priority, status, level, effort, complexity, type, platform, and completion view.
- Derived computations: security score, dashboard progress per domain, recommendations.
- Persistence: save/load settings, statuses, exclusions, and control overrides.

```mermaid
classDiagram
class AppController {
+bool loading
+String? error
+double securityScore
+AppSettings settings
+Control[] controls
+Control[] filteredControls
+DashboardProgress[] dashboardProgress
+RecommendationResult recommendations
+loadData() Future~void~
+updateStatus(id,status) Future~void~
+toggleExclude(id) Future~void~
+updateSettings(settings) Future~void~
+saveControl(control) Future~void~
+exportControlsJson() String
+importControlsJson(raw) Future~void~
+resetLocalAssessment() Future~void~
+setDomainFilter(value) void
+setPriorityFilter(value) void
+setStatusFilter(value) void
+setLevelFilter(value) void
+setEffortFilter(value) void
+setComplexityFilter(value) void
+setTypeFilter(value) void
+setPlatformFilter(value) void
+setCompletionView(value) void
+clearFilters() void
+applyFilters() void
+calculateScore() void
+buildDashboardProgress() void
+buildRecommendations() void
}
class ScoringEngine {
+calculateSecurityScore(controls) double
}
class RecommendationEngine {
+build(controls) RecommendationResult
}
class AppDataService {
+loadAppData() Future~AppData~
}
class LocalStorageService {
+loadStatuses() Future~Map~Future~String~String~~
+loadExcluded() Future~Map~Future~String~bool~~
+loadSettings() Future~AppSettings?
+loadControlOverrides() Future~Control[]~
+saveStatuses(map) Future~void~
+saveExcluded(map) Future~void~
+saveSettings(settings) Future~void~
+saveControlOverrides(list) Future~void~
+resetAssessment() Future~void~
}
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
AppController --> AppDataService : "uses"
AppController --> LocalStorageService : "uses"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:2](file://lib/engine/scoring_engine.dart#L2)
- [recommendation_engine.dart:29](file://lib/engine/recommendation_engine.dart#L29)
- [app_data_service.dart:6](file://lib/services/app_data_service.dart#L6)
- [local_storage_service.dart:7](file://lib/services/local_storage_service.dart#L7)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

### Presentation Layer: ShellScreen and Navigation
ShellScreen coordinates five primary screens with animated transitions and a bottom navigation bar. It consumes AppController via Consumer to reactively rebuild when state changes.

```mermaid
sequenceDiagram
participant User as "User"
participant Shell as "ShellScreen"
participant Nav as "BottomNavigationBar"
participant Controller as "AppController"
participant UI as "Current Screen"
User->>Nav : Tap destination
Nav->>Shell : onDestinationSelected(i)
Shell->>Shell : setState(index=i)
Shell->>UI : AnimatedSwitcher(child with KeyedSubtree)
UI-->>Controller : Consumer listens to changes
Controller-->>UI : notifyListeners() triggers rebuild
```

**Diagram sources**
- [shell_screen.dart:19-85](file://lib/screens/shell_screen.dart#L19-L85)
- [main.dart:33-58](file://lib/main.dart#L33-L58)
- [app_controller.dart:36](file://lib/providers/app_controller.dart#L36)

**Section sources**
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [main.dart:28-59](file://lib/main.dart#L28-L59)

### Data Loading and Merging Pipeline
AppController.loadData orchestrates loading base data and user overrides, then merges and rebuilds derived state.

```mermaid
flowchart TD
Start(["loadData()"]) --> SetLoading["Set loading=true<br/>notifyListeners()"]
SetLoading --> LoadBase["Load base AppData from asset"]
LoadBase --> LoadLocal["Load statuses, exclusions, settings, overrides"]
LoadLocal --> Merge["Merge base controls with local overrides"]
Merge --> SaveOverrides["Persist control overrides"]
SaveOverrides --> Rebuild["Rebuild derived state:<br/>filters, score, progress, recommendations"]
Rebuild --> Done(["loading=false<br/>notifyListeners()"])
LoadBase -. error .-> HandleError["Set error<br/>loading=false<br/>notifyListeners()"]
LoadLocal -. error .-> HandleError
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

### Offline-First and Cross-Platform Design
- Offline-first: Base dataset is embedded in assets/data/amani-ui-ready.json; user state is persisted via SharedPreferences.
- Cross-platform: Flutter runs on Android, iOS, Web, and Windows with a single codebase. The app declares platform support and assets in pubspec.yaml.
- Consistency: AppController ensures derived state remains consistent after any change by rebuilding filters, score, progress, and recommendations.

**Section sources**
- [README.md:41-44](file://README.md#L41-L44)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

## Dependency Analysis
External dependencies and their roles:
- provider: ^6.1.0 powers ChangeNotifier-based reactive state.
- shared_preferences: ^2.2.0 persists user settings, statuses, exclusions, and overrides.
- lucide_icons: ^0.257.0 provides UI icons.
- flutter_localizations: Material and Widgets localization delegates enable RTL layout and Arabic/English locales.

```mermaid
graph LR
App["AmaniSecurityCoachApp"] --> ProviderDep["provider: ^6.1.0"]
App --> Localizations["flutter_localizations"]
App --> Icons["lucide_icons: ^0.257.0"]
App --> StorageDep["shared_preferences: ^2.2.0"]
App --> EngineDeps["Engine modules"]
App --> ServicesDeps["Service modules"]
```

**Diagram sources**
- [main.dart:4-8](file://lib/main.dart#L4-L8)
- [pubspec.yaml:9-17](file://pubspec.yaml#L9-L17)

**Section sources**
- [pubspec.yaml:9-17](file://pubspec.yaml#L9-L17)

## Performance Considerations
- Efficient filtering: Filters are applied in-memory on the merged control list; keep the dataset size reasonable for smooth UI responsiveness.
- Minimal rebuilds: AppController batches state updates and calls notifyListeners once per operation to avoid excessive rebuilds.
- Asset size: The JSON dataset is large; consider lazy-loading or pagination if the dataset grows substantially.
- Avoid unnecessary copies: AppController uses immutable-like updates with spread operators; ensure derived computations reuse intermediate results where possible.

## Troubleshooting Guide
Common issues and resolutions:
- Import/Export failures: Validation checks ensure imported JSON contains valid controls; verify the file format and presence of required fields.
- Reset assessment: Use resetLocalAssessment to revert statuses and exclusions; confirm storage reset and recompute derived state.
- Filter inconsistencies: After bulk updates, call applyFilters to ensure filteredControls reflects the latest state.

Operational references:
- Import/Export: [app_controller.dart:249-280](file://lib/providers/app_controller.dart#L249-L280)
- Reset assessment: [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- Filter application: [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

**Section sources**
- [app_controller.dart:249-280](file://lib/providers/app_controller.dart#L249-L280)
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

## Conclusion
AMANI Security Coach implements Clean Architecture with a clear separation between presentation, business logic, and data layers. AppController serves as the reactive state hub, coordinating domain engines for scoring and recommendations while integrating with services that manage assets and local storage. The offline-first design and cross-platform architecture deliver a consistent user experience across Android, iOS, Web, and Windows, with robust state management ensuring UI consistency and responsiveness.