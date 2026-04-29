# Component Relationships

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [control.dart](file://lib/models/control.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)
- [settings_screen.dart](file://lib/screens/settings_screen.dart)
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
This document explains how AMANI Security Coach orchestrates its core subsystems around a central controller. AppController coordinates data loading, user preferences, filtering, scoring, recommendations, and persistence. It integrates ScoringEngine and RecommendationEngine to transform raw control data into actionable insights, and delegates data acquisition and persistence to AppDataService and LocalStorageService. The Provider pattern powers reactive UI updates across screens, while a factory-style JSON deserialization pipeline converts the local JSON asset into strongly typed models.

## Project Structure
The application follows a layered structure:
- Entry point initializes the app and the global controller.
- Providers supply reactive state to UI.
- Services handle data loading and persistence.
- Engines encapsulate domain logic for scoring and recommendations.
- Models define the data contracts and factories for JSON deserialization.
- Screens render UI and bind to the controller.

```mermaid
graph TB
Entry["lib/main.dart<br/>App bootstrap"] --> Provider["ChangeNotifierProvider<br/>AppController"]
Provider --> Controller["AppController<br/>Central orchestrator"]
Controller --> DataService["AppDataService<br/>Singleton"]
Controller --> Storage["LocalStorageService<br/>Singleton"]
Controller --> Scoring["ScoringEngine"]
Controller --> Rec["RecommendationEngine"]
Controller --> UI["Screens via Provider"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [app_data_service.dart:7-9](file://lib/services/app_data_service.dart#L7-L9)
- [local_storage_service.dart:8-10](file://lib/services/local_storage_service.dart#L8-L10)
- [scoring_engine.dart:3](file://lib/engine/scoring_engine.dart#L3)
- [recommendation_engine.dart:30](file://lib/engine/recommendation_engine.dart#L30)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)

## Core Components
- AppController: Central coordinator managing state, filters, derived metrics, and orchestration of engines. It holds singletons for data and storage, and owns transient engines for computation.
- ScoringEngine: Computes a normalized security score from controls and their statuses.
- RecommendationEngine: Builds prioritized recommendations based on control attributes and weights.
- AppDataService: Singleton responsible for loading and caching the primary JSON asset and converting it to models.
- LocalStorageService: Singleton managing user preferences, assessment overrides, and exclusions via SharedPreferences.
- Models: Strongly typed data structures with factory constructors for JSON deserialization.

Key behaviors:
- AppController composes data from AppDataService and merges persisted overrides from LocalStorageService.
- Derived state (filters, score, dashboard progress, recommendations) is recalculated after data changes.
- UI screens consume AppController via Provider to reactively render content.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)

## Architecture Overview
The system uses a Provider-based reactive architecture:
- main.dart bootstraps the app and creates a singleton AppController via ChangeNotifierProvider.
- Screens subscribe to AppController using Consumer to rebuild UI when state changes.
- AppController loads data from AppDataService and merges local overrides from LocalStorageService.
- Engines compute derived results and update controller state, which notifies listeners.

```mermaid
classDiagram
class AppController {
+loadData()
+updateStatus()
+toggleExclude()
+updateSettings()
+applyFilters()
+calculateScore()
+buildDashboardProgress()
+buildRecommendations()
}
class AppDataService {
+instance
+loadAppData()
-_cache
}
class LocalStorageService {
+instance
+loadStatuses()
+loadExcluded()
+loadSettings()
+loadControlOverrides()
+saveStatuses()
+saveExcluded()
+saveSettings()
+saveControlOverrides()
}
class ScoringEngine {
+calculateSecurityScore(controls)
}
class RecommendationEngine {
+build(controls)
}
AppController --> AppDataService : "uses"
AppController --> LocalStorageService : "uses"
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

## Detailed Component Analysis

### AppController Orchestration
AppController is the central hub:
- Holds singleton references to AppDataService and LocalStorageService.
- Owns transient ScoringEngine and RecommendationEngine instances.
- Manages loading state, errors, and derived collections (filtered controls, dashboard progress, recommendations).
- Exposes getters for UI and filter setters that trigger recomputation.

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant Provider as "ChangeNotifierProvider"
participant Controller as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
Entry->>Provider : create AppController()..loadData()
Provider->>Controller : notifyListeners()
Controller->>Controller : set loading=true, error=null
Controller->>DataSvc : loadAppData()
DataSvc-->>Controller : AppData
Controller->>Storage : loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()
Storage-->>Controller : Merged overrides
Controller->>Controller : merge data + overrides
Controller->>Controller : _rebuildDerived()
Controller-->>Provider : notifyListeners()
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

### ScoringEngine
Computes a normalized security score based on control statuses and risk scores, excluding overridden exclusions.

```mermaid
flowchart TD
Start(["calculateSecurityScore"]) --> Filter["Filter included controls (not excluded)"]
Filter --> Loop{"For each control"}
Loop --> |Yes| Accum["totalRisk += risk<br/>achieved += risk * statusValue"]
Accum --> Loop
Loop --> |No| Check{"totalRisk > 0?"}
Check --> |Yes| Score["score = (achieved/totalRisk)*100"]
Check --> |No| Zero["score = 0"]
Score --> End(["return"])
Zero --> End
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

**Section sources**
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)

### RecommendationEngine
Builds recommendations by ranking controls based on priority, effort, and risk, then categorizing them into critical actions and next steps.

```mermaid
flowchart TD
Start(["build(controls)"]) --> Filter["Filter non-compliant and not excluded"]
Filter --> Score["_score(control)"]
Score --> Reason["_reason(control)"]
Reason --> Sort["Sort by score desc, then risk desc"]
Sort --> Group["Split into criticalNow, quickWins, nextSteps"]
Group --> Result["RecommendationResult"]
Result --> End(["return"])
```

**Diagram sources**
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [recommendation_engine.dart]: [recommendation_engine.dart:78-96](file://lib/engine/recommendation_engine.dart#L78-L96)

**Section sources**
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

### AppDataService and Factory Pattern for JSON Deserialization
AppDataService loads the JSON asset and caches the parsed AppData. The models implement factory constructors that parse JSON into typed objects, trimming keys and normalizing values.

```mermaid
sequenceDiagram
participant Controller as "AppController"
participant DataSvc as "AppDataService"
participant Asset as "JSON asset"
participant Model as "Models (AppData/Control/AppSettings)"
Controller->>DataSvc : loadAppData()
DataSvc->>Asset : loadString(amani-ui-ready.json)
Asset-->>DataSvc : raw JSON
DataSvc->>DataSvc : jsonDecode(raw)
DataSvc->>Model : AppData.fromJson(trimmed)
Model-->>DataSvc : AppData
DataSvc-->>Controller : AppData
```

**Diagram sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data.dart:32-43](file://lib/models/app_data.dart#L32-L43)
- [control.dart:107-144](file://lib/models/control.dart#L107-L144)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)

### LocalStorageService Persistence
Manages user-specific data and settings using SharedPreferences. AppController persists and reloads these values during lifecycle events.

```mermaid
flowchart TD
Load["loadStatuses()/loadExcluded()/loadSettings()/loadControlOverrides()"] --> Decode["jsonDecode(raw)"]
Decode --> Validate{"Valid Map/List?"}
Validate --> |Yes| MapOut["Map<String,String>, Map<String,bool>, AppSettings, List<Control>"]
Validate --> |No| Empty["Empty defaults"]
Save["saveStatuses()/saveExcluded()/saveSettings()/saveControlOverrides()"] --> Encode["jsonEncode()"]
Encode --> Store["SharedPreferences.setString()"]
```

**Diagram sources**
- [local_storage_service.dart:17-78](file://lib/services/local_storage_service.dart#L17-L78)

**Section sources**
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

### UI Screens and Provider Pattern
Screens consume AppController via Consumer to render lists, dashboards, recommendations, and settings. Filters and actions update AppController state, which triggers recomputation and UI refresh.

```mermaid
sequenceDiagram
participant Screen as "HomeScreen/ControlsListScreen/DashboardScreen/RecommendationsScreen/SettingsScreen"
participant Provider as "Consumer<AppController>"
participant Controller as "AppController"
Screen->>Provider : listen to AppController
Provider->>Controller : getter reads (controls, filteredControls, securityScore, recommendations)
Controller-->>Provider : notifyListeners()
Provider-->>Screen : rebuild widget tree
Screen->>Controller : filter/setCompletionView/updateStatus/toggleExclude/updateSettings
Controller->>Controller : _rebuildDerived()
Controller-->>Provider : notifyListeners()
```

**Diagram sources**
- [home_screen.dart:22-152](file://lib/screens/home_screen.dart#L22-L152)
- [controls_list_screen.dart:20-62](file://lib/screens/controls_list_screen.dart#L20-L62)
- [dashboard_screen.dart:18-103](file://lib/screens/dashboard_screen.dart#L18-L103)
- [recommendations_screen.dart:20-56](file://lib/screens/recommendations_screen.dart#L20-L56)
- [settings_screen.dart:19-314](file://lib/screens/settings_screen.dart#L19-L314)
- [app_controller.dart:383-468](file://lib/providers/app_controller.dart#L383-L468)

**Section sources**
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [home_screen.dart:17-891](file://lib/screens/home_screen.dart#L17-L891)
- [controls_list_screen.dart:15-202](file://lib/screens/controls_list_screen.dart#L15-L202)
- [dashboard_screen.dart:13-197](file://lib/screens/dashboard_screen.dart#L13-L197)
- [recommendations_screen.dart:15-255](file://lib/screens/recommendations_screen.dart#L15-L255)
- [settings_screen.dart:14-658](file://lib/screens/settings_screen.dart#L14-L658)

## Dependency Analysis
- Coupling: AppController depends on AppDataService and LocalStorageService singletons and on ScoringEngine and RecommendationEngine instances. This centralization simplifies control flow but requires careful state management.
- Cohesion: Each component has a focused responsibility—data loading, persistence, scoring, recommendations, and UI binding.
- External dependencies: Flutter Provider for state management, SharedPreferences for persistence, and Flutter rootBundle for asset loading.

```mermaid
graph LR
Controller["AppController"] --> DS["AppDataService"]
Controller --> LS["LocalStorageService"]
Controller --> SE["ScoringEngine"]
Controller --> RE["RecommendationEngine"]
UI["Screens"] --> Controller
```

**Diagram sources**
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Performance Considerations
- Data caching: AppDataService caches the parsed AppData to avoid repeated decoding and parsing.
- Efficient recomputation: AppController batches derived state updates via a single rebuild method to minimize redundant work.
- UI responsiveness: Provider-based updates ensure only affected widgets rebuild.
- Filtering cost: Filtering and sorting occur on the main thread; consider virtualization and pagination for very large datasets.

## Troubleshooting Guide
Common issues and remedies:
- JSON parsing failures: AppDataService throws a dedicated exception when the asset is malformed. Validate the JSON structure and keys.
- Empty or invalid overrides: LocalStorageService returns defaults when stored data is missing or invalid; verify SharedPreferences keys and values.
- UI not updating: Ensure screens wrap their content with Consumer<AppController> and that AppController calls notifyListeners() after state changes.
- Performance regressions: Monitor rebuild frequency and consider splitting heavy computations into isolates if needed.

**Section sources**
- [app_data_service.dart:40-46](file://lib/services/app_data_service.dart#L40-L46)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

## Conclusion
AMANI Security Coach’s architecture centers on AppController as a robust orchestrator that integrates data loading, persistence, scoring, and recommendations. The Provider pattern enables reactive UI updates, while factory-based JSON deserialization ensures strong typing and resilience. The design balances simplicity and maintainability, with clear separation of concerns across services, engines, and models.