# State Management

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [control.dart](file://lib/models/control.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
- [control_card.dart](file://lib/widgets/control_card.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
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
This document explains the AMANI Security Coach state management system centered around the AppController, which acts as the single source of truth for application-wide state. It leverages Flutter’s Provider pattern with ChangeNotifier to deliver a reactive architecture that synchronizes UI state, manages loading and error conditions, and coordinates data flows across screens and engines. The AppController orchestrates data loading, filtering, scoring, recommendations, and persistence, ensuring consistency and responsiveness across the app.

## Project Structure
The state management layer is organized around a small set of cohesive modules:
- Providers: AppController is the central orchestrator.
- Services: Data loading and persistence via AppDataService and LocalStorageService.
- Engines: Computation for scoring and recommendations.
- Models: Strongly typed data structures for app data, settings, controls, and dashboard metrics.
- Screens and Widgets: UI consumers of the controller’s reactive state.

```mermaid
graph TB
subgraph "Presentation Layer"
Shell["ShellScreen<br/>Bottom navigation"]
Home["HomeScreen<br/>Dashboard summary"]
Controls["ControlsListScreen<br/>Filtered list"]
Widgets["ControlCard<br/>Interactive card"]
end
subgraph "State Layer"
Controller["AppController<br/>ChangeNotifier"]
end
subgraph "Services"
DataSvc["AppDataService<br/>Asset loader"]
StorageSvc["LocalStorageService<br/>SharedPreferences"]
end
subgraph "Engines"
Score["ScoringEngine<br/>Security score"]
Rec["RecommendationEngine<br/>Recommendations"]
end
subgraph "Models"
AppData["AppData"]
Settings["AppSettings"]
Control["Control"]
Dash["DashboardData"]
end
Shell --> Home
Shell --> Controls
Home --> Widgets
Controls --> Widgets
Home --> Controller
Controls --> Controller
Widgets --> Controller
Controller --> DataSvc
Controller --> StorageSvc
Controller --> Score
Controller --> Rec
DataSvc --> AppData
StorageSvc --> Settings
StorageSvc --> Control
Controller --> Dash
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-84](file://lib/providers/app_controller.dart#L36-L84)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-45](file://lib/models/app_settings.dart#L3-L45)
- [control.dart:18-91](file://lib/models/control.dart#L18-L91)
- [dashboard_data.dart:1-22](file://lib/models/dashboard_data.dart#L1-L22)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [home_screen.dart:17-153](file://lib/screens/home_screen.dart#L17-L153)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [control_card.dart:11-25](file://lib/widgets/control_card.dart#L11-L25)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)

## Core Components
- AppController (ChangeNotifier): Central state orchestrator. Manages:
  - Application data, settings, and derived collections (filters, scores, progress, recommendations).
  - Loading and error flags.
  - Reactive notifications to UI via notifyListeners().
  - Persistence of user assessments and settings.
- AppDataService: Loads immutable app data from assets.
- LocalStorageService: Persists and restores user-specific state (statuses, exclusions, settings, overrides).
- ScoringEngine: Computes overall security score from control statuses.
- RecommendationEngine: Builds prioritized recommendations based on risk, priority, and effort.
- Models: AppData, AppSettings, Control, DashboardData define the data contract and normalization helpers.

Key reactive patterns:
- Consumers subscribe via Consumer<AppController> to rebuild only when relevant state changes.
- State mutations are atomic and followed by notifyListeners() to propagate changes.
- Derived state is recalculated via _rebuildDerived() after mutations.

**Section sources**
- [app_controller.dart:36-84](file://lib/providers/app_controller.dart#L36-L84)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-45](file://lib/models/app_settings.dart#L3-L45)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [dashboard_data.dart:1-22](file://lib/models/dashboard_data.dart#L1-L22)

## Architecture Overview
The AppController initializes state by loading app data and restoring user preferences, then exposes getters for UI consumers. Filtering, scoring, and recommendations are derived from the loaded dataset and user overrides. Changes to user assessments trigger persistence and recomputation, keeping the UI synchronized.

```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Provider as "ChangeNotifierProvider"
participant Controller as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
App->>Provider : create AppController()..loadData()
Provider->>Controller : constructor
Controller->>Controller : _loading = true; notifyListeners()
Controller->>DataSvc : loadAppData()
Controller->>Storage : loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()
DataSvc-->>Controller : AppData
Storage-->>Controller : Map<String,String>, Map<String,bool>, AppSettings?, List<Control>
Controller->>Controller : merge data + overrides
Controller->>Controller : _rebuildDerived()
Controller->>Controller : _loading = false; notifyListeners()
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

## Detailed Component Analysis

### AppController: Central Orchestrator
Responsibilities:
- Load and merge app data with user-local overrides.
- Persist user assessments and settings.
- Compute derived state: filtered controls, dashboard progress, security score, recommendations.
- Manage filters and completion views.
- Expose getters and mutation methods for UI.

Reactive state architecture:
- Loading and error flags drive skeleton/error UI in consumers.
- notifyListeners() triggers rebuilds for subscribed widgets.
- Atomic mutations ensure UI consistency.

Common state mutations:
- updateStatus: Updates a control’s status, persists, and rebuilds derived state.
- toggleExclude: Toggles exclusion flag and persists.
- updateSettings: Saves settings and notifies listeners.
- saveControl: Adds or updates a control override and persists.
- importControlsJson/exportControlsJson: Bulk import/export of assessment data.
- resetLocalAssessment: Resets user statuses and exclusions.

Filtering pipeline:
- Filter setters update internal filter fields and call applyFilters(), then notifyListeners().
- applyFilters() computes filteredControls from controls using domain, completion view, priority, status, level, effort, complexity, type, and platform filters.

Scoring and recommendations:
- calculateScore delegates to ScoringEngine.
- buildDashboardProgress groups by domain and computes completion rates.
- buildRecommendations delegates to RecommendationEngine.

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
+Future~void~ loadData()
+Future~void~ updateStatus(id,status)
+Future~void~ toggleExclude(id)
+Future~void~ updateSettings(settings)
+Future~void~ saveControl(control)
+Future~void~ importControlsJson(raw)
+String exportControlsJson()
+Future~void~ resetLocalAssessment()
+void setDomainFilter(v)
+void setPriorityFilter(v)
+void setStatusFilter(v)
+void setLevelFilter(v)
+void setEffortFilter(v)
+void setComplexityFilter(v)
+void setTypeFilter(v)
+void setPlatformFilter(v)
+void setCompletionView(v)
+void clearFilters()
+void clearColumnFilters(keepDomain)
+void applyFilters()
+void calculateScore()
+void buildDashboardProgress()
+void buildRecommendations()
-void _rebuildDerived()
}
class ScoringEngine {
+double calculateSecurityScore(controls)
}
class RecommendationEngine {
+RecommendationResult build(controls)
}
class AppDataService {
+Future~AppData~ loadAppData()
}
class LocalStorageService {
+Future~Map~ loadStatuses()
+Future~Map~ loadExcluded()
+Future~AppSettings?~ loadSettings()
+Future~List~ loadControlOverrides()
+Future~void~ saveStatuses(map)
+Future~void~ saveExcluded(map)
+Future~void~ saveSettings(settings)
+Future~void~ saveControlOverrides(list)
+Future~void~ resetAssessment()
}
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
AppController --> AppDataService : "loads"
AppController --> LocalStorageService : "persists/restores"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)

### UI State Synchronization and Consumers
- AmaniSecurityCoachApp wraps the app tree with ChangeNotifierProvider and passes a Consumer<AppController> to configure theme and pass the controller to screens.
- HomeScreen subscribes to the controller to render loading skeletons, error states, summaries, and domain snapshots.
- ControlsListScreen subscribes to provide a filter bar and a list backed by filteredControls.
- ControlCard renders a single control and reacts to controller-driven state changes.

```mermaid
sequenceDiagram
participant UI as "HomeScreen"
participant Consumer as "Consumer<AppController>"
participant Controller as "AppController"
participant Engine as "ScoringEngine"
UI->>Consumer : build(context, controller)
Consumer->>Controller : read loading/error/statusCounts
alt loading
UI-->>UI : show skeleton/loading
else error
UI-->>UI : show empty/error state
else ready
UI->>Controller : read securityScore, dashboardProgress
UI->>Engine : calculateSecurityScore(controls)
Engine-->>Controller : score
Controller-->>UI : notifyListeners() -> rebuild
end
```

**Diagram sources**
- [main.dart:33-58](file://lib/main.dart#L33-L58)
- [home_screen.dart:22-153](file://lib/screens/home_screen.dart#L22-L153)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

**Section sources**
- [main.dart:28-59](file://lib/main.dart#L28-L59)
- [home_screen.dart:22-153](file://lib/screens/home_screen.dart#L22-L153)
- [controls_list_screen.dart:20-63](file://lib/screens/controls_list_screen.dart#L20-L63)
- [control_card.dart:35-156](file://lib/widgets/control_card.dart#L35-L156)

### Filtering Pipeline
The filtering system supports domain, priority, status, level, effort, complexity, type, platform, and a completion view (all/completed/remaining). Each filter setter updates the corresponding field and re-applies filters atomically.

```mermaid
flowchart TD
Start(["Filter Setter Called"]) --> UpdateField["Update Internal Filter Field"]
UpdateField --> Apply["applyFilters()"]
Apply --> BuildFiltered["Build filteredControls from controls"]
BuildFiltered --> Notify["notifyListeners()"]
Notify --> End(["Consumers Rebuild"])
```

**Diagram sources**
- [app_controller.dart:292-353](file://lib/providers/app_controller.dart#L292-L353)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

**Section sources**
- [app_controller.dart:292-353](file://lib/providers/app_controller.dart#L292-L353)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

### Data Synchronization Patterns
- Initial load: loadData() sets loading, fetches data and user overrides, merges, persists overrides, and rebuilds derived state.
- User actions: updateStatus, toggleExclude, saveControl persist immediately and trigger recomputation.
- Settings: updateSettings persists and notifies listeners; theme adapts via Consumer<AppController> in the app wrapper.
- Bulk import/export: importControlsJson validates and replaces dataset; exportControlsJson serializes current state.

```mermaid
sequenceDiagram
participant Controller as "AppController"
participant Storage as "LocalStorageService"
participant Engine as "RecommendationEngine"
Controller->>Storage : saveStatuses({id : status})
Controller->>Controller : _rebuildDerived()
Controller->>Engine : build(controls)
Engine-->>Controller : RecommendationResult
Controller-->>Controller : notifyListeners()
```

**Diagram sources**
- [app_controller.dart:196-207](file://lib/providers/app_controller.dart#L196-L207)
- [app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:196-207](file://lib/providers/app_controller.dart#L196-L207)
- [app_controller.dart:230-247](file://lib/providers/app_controller.dart#L230-L247)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)

## Dependency Analysis
- AppController depends on:
  - AppDataService for initial data.
  - LocalStorageService for user preferences and assessments.
  - ScoringEngine and RecommendationEngine for derived computations.
- UI screens depend on AppController via Provider/Consumer.
- Theme adapts to AppSettings exposed by the controller.

```mermaid
graph LR
Controller["AppController"] --> DataSvc["AppDataService"]
Controller --> StorageSvc["LocalStorageService"]
Controller --> Score["ScoringEngine"]
Controller --> Rec["RecommendationEngine"]
Home["HomeScreen"] --> Controller
Controls["ControlsListScreen"] --> Controller
Theme["Theme from AppSettings"] --> Controller
```

**Diagram sources**
- [app_controller.dart:37-40](file://lib/providers/app_controller.dart#L37-L40)
- [home_screen.dart:22-30](file://lib/screens/home_screen.dart#L22-L30)
- [controls_list_screen.dart:20-30](file://lib/screens/controls_list_screen.dart#L20-L30)
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)

**Section sources**
- [app_controller.dart:37-40](file://lib/providers/app_controller.dart#L37-L40)
- [home_screen.dart:22-30](file://lib/screens/home_screen.dart#L22-L30)
- [controls_list_screen.dart:20-30](file://lib/screens/controls_list_screen.dart#L20-L30)
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)

## Performance Considerations
- Immutable updates: Mutations clone lists and replace internal state to avoid accidental shared-state bugs.
- Derived recomputation: _rebuildDerived() consolidates recomputation after mutations to minimize redundant work.
- Efficient filtering: applyFilters() uses a single pass with early exits per condition.
- Scoring: calculateScore() iterates included controls once; avoid repeated scans by caching derived metrics if needed.
- UI rebuild scope: Consumer<AppController> limits rebuilds to widgets that actually read controller state.
- Persistence batching: Multiple saves occur per mutation; consider debouncing if frequent user edits are expected.
- Asset caching: AppDataService caches loaded AppData to avoid repeated asset reads.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Stuck loading: Verify loadData() sets loading to false in finally block and that notifyListeners() is called after error handling.
- Filters not applying: Ensure filter setters call applyFilters() and notifyListeners().
- Scores not updating: Confirm calculateScore() is invoked via _rebuildDerived() after mutations.
- Missing persisted data: Check LocalStorageService keys and JSON encoding/decoding for statuses, exclusions, settings, and overrides.
- Theme not changing: Ensure Consumer<AppController> is present in the app wrapper and that AppSettings are saved and restored correctly.

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:292-353](file://lib/providers/app_controller.dart#L292-L353)
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)
- [main.dart:33-58](file://lib/main.dart#L33-L58)

## Conclusion
The AppController serves as the backbone of AMANI’s reactive state management. By encapsulating data loading, merging user overrides, computing derived metrics, and exposing a clean API for consumers, it ensures a consistent, responsive UI while maintaining separation of concerns. The Provider/ChangeNotifier pattern, combined with targeted listeners and efficient recomputation, delivers a scalable foundation for future enhancements such as offline sync, advanced analytics, and richer filtering.