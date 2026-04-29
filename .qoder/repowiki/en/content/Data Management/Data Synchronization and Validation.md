# Data Synchronization and Validation

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [control.dart](file://lib/models/control.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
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
This document explains the data synchronization mechanisms in AMANI Security Coach. It focuses on how AppDataService loads static JSON data, how LocalStorageService persists user modifications, and how AppController coordinates state, validation, filtering, scoring, and recommendations. It also documents the data flow from asset loading through AppController to UI rendering, real-time synchronization patterns, validation strategies, duplicate handling, conflict resolution, merge precedence, consistency checks, error propagation and recovery, and performance optimizations for large datasets.

## Project Structure
The application follows a layered architecture:
- Entry point initializes the app and Provider-based state management.
- Services handle asset loading and local storage.
- Models define the data structures and normalization rules.
- Engines compute derived metrics and recommendations.
- Screens render the UI and react to state changes.

```mermaid
graph TB
Entry["main.dart<br/>App bootstrap"] --> Provider["ChangeNotifierProvider<br/>AppController"]
Provider --> Controller["AppController<br/>State & orchestration"]
Controller --> DataService["AppDataService<br/>Static JSON load"]
Controller --> Storage["LocalStorageService<br/>Preferences"]
Controller --> Engines["ScoringEngine<br/>RecommendationEngine"]
Controller --> UI["ShellScreen<br/>Navigation & routing"]
DataService --> JSON["assets/data/amani-ui-ready.json"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [shell_screen.dart:32-83](file://lib/screens/shell_screen.dart#L32-L83)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:32-83](file://lib/screens/shell_screen.dart#L32-L83)

## Core Components
- AppDataService: Loads and caches the static JSON dataset from assets and validates top-level structure.
- LocalStorageService: Persists and restores user-assessment statuses, exclusions, settings, and control overrides.
- AppController: Central state manager that merges static and local data, applies filters, computes scores and recommendations, and exposes derived data to UI.
- Models: Define typed structures and normalization (e.g., Control effective status, AppSettings defaults).
- Engines: ScoringEngine and RecommendationEngine derive metrics and suggestions from control states.

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

## Architecture Overview
The runtime data flow:
1. App bootstraps and creates AppController.
2. AppController loads static AppData via AppDataService and restores user preferences via LocalStorageService.
3. Static controls are merged with user-assessment data and control overrides.
4. Derived state (filters, score, progress, recommendations) is rebuilt.
5. UI subscribes to AppController and re-renders on change notifications.

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant Provider as "ChangeNotifierProvider"
participant Controller as "AppController"
participant DataSvc as "AppDataService"
participant Store as "LocalStorageService"
participant Engines as "Engines"
Entry->>Provider : "create AppController()..loadData()"
Provider->>Controller : "loadData()"
Controller->>DataSvc : "loadAppData()"
DataSvc-->>Controller : "AppData"
Controller->>Store : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
Store-->>Controller : "Maps/lists"
Controller->>Controller : "Merge static + local + overrides"
Controller->>Engines : "calculateScore(), buildRecommendations()"
Controller-->>Provider : "notifyListeners()"
Provider-->>Entry : "MaterialApp with ShellScreen"
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Detailed Component Analysis

### AppDataService: Asset Loading and Validation
Responsibilities:
- Load static JSON from assets with caching.
- Validate root structure and trim strings recursively.
- Wrap errors in a dedicated exception type.

Key behaviors:
- Uses rootBundle to load the JSON file synchronously and decodes it.
- Validates that the decoded value is a Map and constructs AppData via AppData.fromJson.
- Trims keys and string values to normalize whitespace and casing.
- Caches the parsed AppData to avoid repeated IO.

```mermaid
flowchart TD
Start(["loadAppData"]) --> CheckCache{"Cached?"}
CheckCache --> |Yes| ReturnCache["Return cached AppData"]
CheckCache --> |No| LoadJSON["rootBundle.loadString()"]
LoadJSON --> Decode["jsonDecode(raw)"]
Decode --> Validate{"Is Map?"}
Validate --> |No| ThrowErr["Throw AppDataException"]
Validate --> |Yes| Parse["AppData.fromJson(trimmed)"]
Parse --> Cache["_cache = AppData"]
Cache --> ReturnNew["Return AppData"]
ThrowErr --> End(["End"])
ReturnCache --> End
ReturnNew --> End
```

**Diagram sources**
- [app_data_service.dart:13-38](file://lib/services/app_data_service.dart#L13-L38)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)

**Section sources**
- [app_data_service.dart:13-38](file://lib/services/app_data_service.dart#L13-L38)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)

### LocalStorageService: Persistence and Merge Inputs
Responsibilities:
- Persist and restore:
  - User-assessment statuses per control ID.
  - Exclusions per control ID.
  - App settings.
  - Control overrides (user-specified Control records).
- Reset assessment by removing status and exclusion entries.

Key behaviors:
- Uses SharedPreferences to store JSON-encoded maps/lists.
- Robust parsing: returns empty/default when missing or malformed.
- Encodes control overrides as a list of Control JSON.

```mermaid
classDiagram
class LocalStorageService {
+loadStatuses() Map<String,String>
+loadExcluded() Map<String,bool>
+loadSettings() AppSettings?
+loadControlOverrides() List<Control>
+saveStatuses(map)
+saveExcluded(map)
+saveSettings(settings)
+saveControlOverrides(list)
+resetAssessment()
}
```

**Diagram sources**
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)

**Section sources**
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)

### AppController: State Management, Merging, Filtering, and Derivations
Responsibilities:
- Load and merge data from AppDataService and LocalStorageService.
- Apply user-assessment updates and exclusions in real time.
- Maintain derived state: filters, score, progress, recommendations.
- Export/import control sets and reset assessments.

Data merging precedence:
- Static userStatus and excluded are overridden by localStatus and localExcluded when present.
- Control overrides (user-created or imported) take precedence over static controls with the same ID.
- New overrides not present in static dataset are appended.

Real-time synchronization:
- Each mutation triggers rebuild of derived state and notifies listeners.
- UI reacts via Consumer<AppController>.

Validation and conflict resolution:
- Effective status normalization ensures missing/not_assessed becomes non-compliant.
- Effective exclusion combines static excluded with local localExcluded.
- Duplicate handling:
  - Static controls may have duplicateCandidate and duplicateGroup markers.
  - Overrides are merged by ID; new overrides are appended.

```mermaid
flowchart TD
LoadStart(["loadData"]) --> FetchAll["Fetch AppData + Statuses + Exclusions + Settings + Overrides"]
FetchAll --> Merge["Map static controls -> merged list"]
Merge --> ApplyLocal["Apply localStatus/localExcluded"]
ApplyLocal --> ApplyOverrides["Override with controlOverrides by ID"]
ApplyOverrides --> AppendNew["Append new overrides not in static"]
AppendNew --> Rebuild["Rebuild derived state"]
Rebuild --> Notify["notifyListeners()"]
subgraph "Effective Resolution"
A["effectiveStatus = localStatus ?? userStatus"] --> N["Normalize empty/not_assessed -> non-compliant"]
B["effectiveExcluded = excluded || localExcluded"]
end
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

### ScoringEngine and RecommendationEngine
ScoringEngine:
- Computes a normalized security score based on risk scores and effective statuses, excluding effectiveExcluded items.

RecommendationEngine:
- Builds recommendations from non-compliant, non-excluded controls.
- Uses priority and effort weights, with riskScore tie-breaker.
- Returns criticalNow and nextSteps lists with fixed caps.

```mermaid
classDiagram
class ScoringEngine {
+calculateSecurityScore(controls) double
}
class RecommendationEngine {
+build(controls) RecommendationResult
}
class RecommendationResult {
+criticalNow : RecommendationItem[]
+quickWins : RecommendationItem[]
+nextSteps : RecommendationItem[]
}
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
RecommendationEngine --> RecommendationResult : "produces"
```

**Diagram sources**
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

**Section sources**
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

### UI Rendering and Real-time Updates
- The app bootstraps with ChangeNotifierProvider wrapping AppController.
- A Consumer listens to AppController to configure theme, locale, and pass derived state to screens.
- ShellScreen provides tabbed navigation and animated transitions between screens.

```mermaid
sequenceDiagram
participant Boot as "main.dart"
participant Provider as "Consumer<AppController>"
participant UI as "ShellScreen"
Boot->>Provider : "wrap MaterialApp"
Provider->>UI : "pass AppController state"
UI-->>UI : "Render current tab"
AppController-->>Provider : "notifyListeners()"
Provider-->>UI : "Rebuild with new state"
```

**Diagram sources**
- [main.dart:20-58](file://lib/main.dart#L20-L58)
- [shell_screen.dart:32-83](file://lib/screens/shell_screen.dart#L32-L83)

**Section sources**
- [main.dart:20-58](file://lib/main.dart#L20-L58)
- [shell_screen.dart:32-83](file://lib/screens/shell_screen.dart#L32-L83)

## Dependency Analysis
High-level dependencies:
- AppController depends on AppDataService (static data), LocalStorageService (user data), and engines (derivations).
- Models are consumed by AppController and engines.
- UI depends on AppController via Provider.

```mermaid
graph LR
Controller["AppController"] --> DataService["AppDataService"]
Controller --> Storage["LocalStorageService"]
Controller --> Models["Models (AppData, Control, AppSettings)"]
Controller --> Engines["ScoringEngine, RecommendationEngine"]
UI["ShellScreen"] --> Controller
```

**Diagram sources**
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [app_data_service.dart:7-12](file://lib/services/app_data_service.dart#L7-L12)
- [local_storage_service.dart:8-16](file://lib/services/local_storage_service.dart#L8-L16)
- [scoring_engine.dart:3-4](file://lib/engine/scoring_engine.dart#L3-L4)
- [recommendation_engine.dart:1-2](file://lib/engine/recommendation_engine.dart#L1-L2)
- [shell_screen.dart:32-83](file://lib/screens/shell_screen.dart#L32-L83)

**Section sources**
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [app_data_service.dart:7-12](file://lib/services/app_data_service.dart#L7-L12)
- [local_storage_service.dart:8-16](file://lib/services/local_storage_service.dart#L8-L16)
- [scoring_engine.dart:3-4](file://lib/engine/scoring_engine.dart#L3-L4)
- [recommendation_engine.dart:1-2](file://lib/engine/recommendation_engine.dart#L1-L2)
- [shell_screen.dart:32-83](file://lib/screens/shell_screen.dart#L32-L83)

## Performance Considerations
- Static JSON caching: AppDataService caches the parsed AppData to avoid repeated IO during the app lifecycle.
- Efficient merging:
  - Build an ID-to-control map for O(1) lookup when applying overrides.
  - Use toSet to detect duplicates before appending new overrides.
- Derived state recomputation:
  - _rebuildDerived consolidates filter, score, progress, and recommendations to minimize redundant work.
- UI updates:
  - Provider notifies only when state changes, avoiding unnecessary rebuilds.
- Large datasets:
  - Consider pagination or virtualization in UI components for long lists.
  - Lazy-load heavy UI sections (e.g., recommendations) only when needed.
- Memory management:
  - Avoid retaining large intermediate collections longer than needed.
  - Prefer immutable copies for state updates to simplify change detection.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Invalid static JSON:
  - AppDataService throws a dedicated exception if the root is not a Map or decoding fails. Ensure assets/data/amani-ui-ready.json is valid JSON.
- Malformed local storage:
  - LocalStorageService returns defaults when stored data is missing or not parseable. Clearing preferences resolves persistent corruption.
- Import failures:
  - AppController.importControlsJson validates the payload shape and rejects empty or invalid arrays. Verify the imported file structure.
- Effective status anomalies:
  - Effective status normalizes empty/not_assessed to non-compliant. Confirm whether this is expected or if user status should be set explicitly.
- Exclusion conflicts:
  - Effective exclusion considers both static and local flags. If a control appears unexpectedly included, check localExcluded values.

Error propagation and recovery:
- AppController wraps load phase errors in a string error field and stops loading until resolved.
- On successful load, error is cleared and UI proceeds normally.
- Reset assessment clears user statuses and exclusions, restoring baseline state.

**Section sources**
- [app_data_service.dart:20-27](file://lib/services/app_data_service.dart#L20-L27)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)

## Conclusion
AMANI Security Coach implements a robust, layered synchronization pipeline:
- Static JSON provides the authoritative base dataset.
- Local preferences and user edits are persisted and merged with deterministic precedence.
- AppController orchestrates validation, normalization, filtering, scoring, and recommendations.
- Engines encapsulate domain logic for performance and clarity.
- UI remains reactive and efficient through Provider-driven change notifications.

This design supports real-time synchronization, handles duplicates and conflicts gracefully, and provides clear recovery paths for data integrity.