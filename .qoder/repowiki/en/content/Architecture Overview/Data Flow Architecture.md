# Data Flow Architecture

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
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
This document explains the complete data lifecycle in AMANI Security Coach, from loading the base JSON asset to building reactive derived state. It covers the three-phase processing model:
- Initial load (loadData): fetching remote assets, reading local storage, and merging data
- State mutation (updateStatus, toggleExclude, updateSettings, saveControl): updating user-assessed and user-controlled state
- Derived computation (_rebuildDerived): recomputing filters, scores, progress, and recommendations

It also documents the merge strategy for combining remote assets with local user data, control override mechanisms, error handling, and how reactive state management ensures UI consistency.

## Project Structure
The data flow spans several layers:
- Entry point initializes the reactive provider and triggers initial load
- Provider orchestrates data loading, merging, and derived state rebuild
- Services handle asset loading and persistent storage
- Models define the data structures and parsing logic
- Asset bundle provides the base JSON dataset

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart<br/>initializes AppController and triggers loadData()"]
end
subgraph "Provider Layer"
AC["lib/providers/app_controller.dart<br/>AppController.loadData()<br/>updateStatus()<br/>toggleExclude()<br/>updateSettings()<br/>saveControl()<br/>_rebuildDerived()"]
end
subgraph "Services"
ADS["lib/services/app_data_service.dart<br/>AppDataService.loadAppData()"]
LSS["lib/services/local_storage_service.dart<br/>load/save statuses/excluded/settings/overrides"]
end
subgraph "Models"
AD["lib/models/app_data.dart<br/>AppData.fromJson()"]
end
subgraph "Assets"
JSON["assets/data/amani-ui-ready.json"]
end
MAIN --> AC
AC --> ADS
AC --> LSS
ADS --> JSON
ADS --> AD
AC --> AD
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [amani-ui-ready.json:1-50](file://assets/data/amani-ui-ready.json#L1-L50)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

## Core Components
- AppController: Central state holder and orchestrator for data lifecycle. Exposes getters for reactive UI, manages filters, and rebuilds derived state after mutations.
- AppDataService: Loads and caches the base JSON asset from the app bundle, parses it into AppData, and trims whitespace for robustness.
- LocalStorageService: Persists and retrieves user-assessed statuses, exclusions, settings, and control overrides via shared preferences.
- AppData: Root model representing the parsed asset structure, including dashboard metadata, settings, learning paths, standalone controls, and UX labels.

Key responsibilities:
- loadData(): merges remote asset controls with local user data and control overrides
- updateStatus()/toggleExclude()/updateSettings()/saveControl(): mutate state and persist changes
- _rebuildDerived(): recomputes filters, score, progress, and recommendations

**Section sources**
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

## Architecture Overview
The system follows a reactive MVVM-like pattern:
- AppController extends ChangeNotifier and exposes getters consumed by widgets via Consumer
- loadData() performs asynchronous initialization and triggers a single rebuild cycle
- All subsequent mutations trigger incremental rebuilds and UI updates

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant Provider as "AppController"
participant Ads as "AppDataService"
participant Lss as "LocalStorageService"
participant Model as "AppData"
Entry->>Provider : new AppController()..loadData()
Provider->>Ads : loadAppData()
Ads-->>Provider : AppData
Provider->>Lss : loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()
Lss-->>Provider : Map<String,String>, Map<String,bool>, AppSettings?, List<Control>
Provider->>Provider : merge remote controls with local data and overrides
Provider->>Provider : _rebuildDerived() (filters, score, progress, recommendations)
Provider-->>Entry : notifyListeners() for UI update
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Component Analysis

### Phase 1: Initial Load (loadData)
The initial load pipeline:
- Fetches base AppData from AppDataService
- Reads local user-assessed statuses, exclusions, settings, and control overrides
- Merges remote controls with local data and applies user overrides
- Builds derived state and notifies listeners

```mermaid
flowchart TD
Start(["AppController.loadData()"]) --> SetLoading["Set loading=true, clear error"]
SetLoading --> LoadRemote["Load AppData from AppDataService"]
LoadRemote --> LoadLocal["Load statuses, excluded, settings, overrides from LocalStorageService"]
LoadLocal --> Merge["Merge remote controls with local statuses/exclusions"]
Merge --> ApplyOverrides["Apply control overrides and add missing overrides"]
ApplyOverrides --> Store["Store merged controls and settings"]
Store --> Rebuild["Call _rebuildDerived()"]
Rebuild --> Done(["Set loading=false, notifyListeners()"])
LoadRemote --> |Error| HandleErr["Set error message"]
LoadLocal --> |Error| HandleErr
HandleErr --> Done
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

### Phase 2: State Mutation (updateStatus, toggleExclude, updateSettings, saveControl)
Mutation handlers:
- updateStatus: updates a single control’s effective status, persists to storage, rebuilds derived state, and notifies listeners
- toggleExclude: flips a control’s excluded flag, persists, rebuilds, and notifies
- updateSettings: replaces current settings if changed, persists, and notifies
- saveControl: adds or updates a control in memory and in overrides storage; rebuilds and notifies

```mermaid
sequenceDiagram
participant UI as "Widget"
participant Provider as "AppController"
participant Storage as "LocalStorageService"
UI->>Provider : updateStatus(id, status)
Provider->>Provider : update in-memory controls
Provider->>Storage : saveStatuses(map of all controls)
Provider->>Provider : _rebuildDerived()
Provider-->>UI : notifyListeners()
UI->>Provider : toggleExclude(id)
Provider->>Provider : flip localExcluded
Provider->>Storage : saveExcluded(map of all controls)
Provider->>Provider : _rebuildDerived()
Provider-->>UI : notifyListeners()
UI->>Provider : updateSettings(newSettings)
Provider->>Storage : saveSettings(newSettings)
Provider-->>UI : notifyListeners()
UI->>Provider : saveControl(control)
Provider->>Provider : update in-memory controls and overrides
Provider->>Storage : saveControlOverrides(list)
Provider->>Provider : _rebuildDerived()
Provider-->>UI : notifyListeners()
```

**Diagram sources**
- [app_controller.dart:196-247](file://lib/providers/app_controller.dart#L196-L247)
- [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)

**Section sources**
- [app_controller.dart:196-247](file://lib/providers/app_controller.dart#L196-L247)
- [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)

### Phase 3: Derived Computation (_rebuildDerived)
Derived state rebuild pipeline:
- applyFilters: computes filteredControls based on active filters and completion view
- calculateScore: computes securityScore using scoring engine
- buildDashboardProgress: aggregates per-domain metrics
- buildRecommendations: generates recommendation groups

```mermaid
flowchart TD
Start(["_rebuildDerived()"]) --> Filters["applyFilters()"]
Filters --> Score["calculateScore()"]
Score --> Progress["buildDashboardProgress()"]
Progress --> Recs["buildRecommendations()"]
Recs --> Notify["notifyListeners()"]
```

**Diagram sources**
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-461](file://lib/providers/app_controller.dart#L423-L461)

**Section sources**
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-461](file://lib/providers/app_controller.dart#L423-L461)

### Data Transformation Pipelines
- JSON to AppData: AppDataService.loadAppData() reads the asset, decodes JSON, trims keys/values, and constructs AppData via AppData.fromJson()
- Controls extraction: AppData.controls flattens learning paths and standalone controls
- Merge pipeline: Remote controls are mapped with local statuses and exclusions; overrides are applied; missing overrides are appended
- Override mechanism: Overrides are stored separately and take precedence over remote defaults when IDs match

```mermaid
flowchart TD
A["JSON asset<br/>amani-ui-ready.json"] --> B["AppDataService.loadAppData()"]
B --> C["AppData.fromJson()<br/>parse dashboard, settings, paths, controls"]
C --> D["AppData.controls<br/>flatten learning paths + standalone"]
D --> E["Merge with local statuses/exclusions"]
E --> F["Apply control overrides"]
F --> G["Final merged controls"]
```

**Diagram sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [app_controller.dart:167-185](file://lib/providers/app_controller.dart#L167-L185)

**Section sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [app_controller.dart:167-185](file://lib/providers/app_controller.dart#L167-L185)

### Merge Strategy and Override Mechanisms
- Precedence:
  - Local user-assessed status takes precedence over remote default userStatus
  - Local exclusion flag takes precedence over remote default
  - Control overrides take precedence over both remote and local defaults
- Merge steps:
  1. Map remote controls to include localStatus and localExcluded (defaulting to remote values if absent locally)
  2. For each merged control, if an override exists, replace with override while preserving localStatus/localExcluded if present
  3. Append any overrides not present in the original remote set
- Persistence:
  - Statuses and exclusions are saved as maps keyed by control ID
  - Settings are saved as serialized AppSettings
  - Control overrides are saved as a list of Control JSON

```mermaid
flowchart TD
R["Remote controls"] --> M1["Map with localStatus/localExcluded"]
M1 --> O["Lookup override by ID"]
O --> |Override exists| OV["Replace with override<br/>preserve localStatus/localExcluded if present"]
O --> |No override| K["Keep merged control"]
OV --> U["Union with missing overrides"]
K --> U
U --> S["Persist statuses/excluded/settings/overrides"]
```

**Diagram sources**
- [app_controller.dart:167-185](file://lib/providers/app_controller.dart#L167-L185)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [app_controller.dart:167-185](file://lib/providers/app_controller.dart#L167-L185)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

### Reactive State Management and UI Consistency
- AppController extends ChangeNotifier and exposes getters for reactive consumers
- Widgets wrap UI elements with Consumer<AppController> to rebuild only when relevant state changes
- Loading and error states are tracked to drive UI feedback
- Filtering, scoring, progress, and recommendations are recomputed atomically after each mutation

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
-void _rebuildDerived()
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
}
AppController --> AppDataService : "uses"
AppController --> LocalStorageService : "uses"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

**Section sources**
- [app_controller.dart:68-84](file://lib/providers/app_controller.dart#L68-L84)
- [main.dart:33-57](file://lib/main.dart#L33-L57)

## Dependency Analysis
- AppController depends on AppDataService for base data and LocalStorageService for persistence
- AppDataService depends on the asset bundle and JSON parsing
- LocalStorageService depends on shared preferences for persistence
- AppData encapsulates the parsed asset structure and provides convenience accessors

```mermaid
graph LR
AC["AppController"] --> ADS["AppDataService"]
AC --> LSS["LocalStorageService"]
ADS --> JSON["amani-ui-ready.json"]
ADS --> AD["AppData"]
AC --> AD
```

**Diagram sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-15](file://lib/services/local_storage_service.dart#L8-L15)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [amani-ui-ready.json:1-50](file://assets/data/amani-ui-ready.json#L1-L50)

**Section sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-15](file://lib/services/local_storage_service.dart#L8-L15)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

## Performance Considerations
- Caching: AppDataService caches the parsed AppData in memory to avoid repeated asset reads
- Immutable updates: Mutations copy lists and maps, minimizing accidental shared-state bugs
- Incremental rebuilds: _rebuildDerived recomputes only derived state after each change
- Filter efficiency: applyFilters runs against the full list; consider indexing by frequently-filtered fields if datasets grow large
- JSON trimming: _trimJson reduces parse-time variance caused by whitespace in keys/values

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Asset load failures: AppDataService throws an AppDataException with a localized message when asset loading fails; check asset path and JSON validity
- Local storage corruption: loadStatuses/loadExcluded/loadSettings/loadControlOverrides return safe defaults when JSON is invalid; clearing preferences resets to defaults
- No data shown: Verify loadData() completes successfully and _error is null; ensure asset contains expected keys
- Overrides not applied: Confirm overrides are saved under the correct key and that control IDs match between remote and overrides

**Section sources**
- [app_data_service.dart:25-27](file://lib/services/app_data_service.dart#L25-L27)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)

## Conclusion
AMANI Security Coach implements a clean, reactive data lifecycle:
- Initial load merges remote assets with local user data and overrides
- Mutations update state, persist changes, and trigger atomic derived recomputation
- Reactive UI remains consistent through ChangeNotifier and Consumer
- Clear separation of concerns across provider, services, and models supports maintainability and scalability

[No sources needed since this section summarizes without analyzing specific files]