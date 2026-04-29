# Asset Loading and Processing

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [control.dart](file://lib/models/control.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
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
This document explains the asset loading system in AMANI Security Coach, focusing on how the application loads and processes JSON assets packaged with the app. It covers the AppDataService implementation for asynchronous asset retrieval, caching, JSON parsing, sanitization, error handling, and integration with the AppController for offline-first data handling. It also provides performance guidance for large datasets and troubleshooting strategies for common asset-loading issues.

## Project Structure
The asset loading pipeline centers around a small set of services and models:
- AppDataService: Loads and caches the primary JSON asset from the app bundle.
- AppController: Orchestrates loading, merges local overrides, and rebuilds derived state.
- LocalStorageService: Provides persistent storage for user-assessment data and settings.
- Models: Parse and represent the JSON structure into strongly typed Dart objects.
- Engines: Compute scores and recommendations from loaded data.

```mermaid
graph TB
subgraph "App Startup"
MAIN["main.dart<br/>Initialize app and provider"]
end
subgraph "Asset Layer"
ADS["AppDataService<br/>loadAppData()"]
ASSET["assets/data/amani-ui-ready.json"]
end
subgraph "State Layer"
AC["AppController<br/>loadData()"]
LSS["LocalStorageService<br/>load*()"]
end
subgraph "Models"
AD["AppData"]
APP_SETTINGS["AppSettings"]
CONTROL["Control"]
LEARNING_PATH["LearningPath / BeginnerPath"]
DASHBOARD["DashboardData"]
end
subgraph "Engines"
SCORING["ScoringEngine"]
RECOMMEND["RecommendationEngine"]
end
MAIN --> AC
AC --> ADS
ADS --> ASSET
AC --> LSS
AC --> AD
AC --> APP_SETTINGS
AC --> CONTROL
AC --> LEARNING_PATH
AC --> DASHBOARD
AC --> SCORING
AC --> RECOMMEND
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [scoring_engine.dart:1-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

## Core Components
- AppDataService: Singleton responsible for loading the primary JSON asset from the app bundle, validating its structure, sanitizing whitespace, and caching the parsed result.
- AppController: Coordinates asset loading, merges local overrides from persistent storage, and rebuilds derived state (filters, scores, progress, recommendations).
- LocalStorageService: Reads/writes user-assessment data and settings via shared preferences.
- Models: Strongly typed representations of the JSON structure, including AppData, AppSettings, Control, LearningPath, BeginnerPath, and DashboardData.
- Engines: ScoringEngine computes a security score; RecommendationEngine generates prioritized recommendations.

**Section sources**
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [scoring_engine.dart:1-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)

## Architecture Overview
The asset loading architecture follows an offline-first pattern:
- On startup, the app initializes providers and triggers AppController.loadData().
- AppController fetches AppData via AppDataService and local overrides via LocalStorageService.
- AppDataService loads the JSON asset from the app bundle, validates it, sanitizes it, and caches the result.
- AppController merges remote and local data, applies filters, recalculates derived metrics, and notifies listeners.

```mermaid
sequenceDiagram
participant Main as "main.dart"
participant Provider as "AppController"
participant Service as "AppDataService"
participant Bundle as "rootBundle"
participant FS as "assets/data/amani-ui-ready.json"
participant Storage as "LocalStorageService"
Main->>Provider : "runApp(ChangeNotifierProvider(create : ...)..loadData()"
Provider->>Service : "loadAppData()"
Service->>Service : "Check cache (_cache)"
alt "Cache miss"
Service->>Bundle : "loadString('assets/data/amani-ui-ready.json', cache : true)"
Bundle-->>Service : "Raw JSON string"
Service->>Service : "jsonDecode(raw)"
Service->>Service : "_trimJson(decoded)"
Service->>Service : "AppData.fromJson(_trimJson(decoded))"
Service-->>Provider : "AppData"
else "Cache hit"
Service-->>Provider : "AppData"
end
Provider->>Storage : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
Storage-->>Provider : "Local overrides"
Provider->>Provider : "Merge and rebuild derived state"
Provider-->>Main : "notifyListeners() updates UI"
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Component Analysis

### AppDataService: Asynchronous Asset Loading and Caching
- Responsibilities:
  - Load the primary JSON asset from the app bundle.
  - Validate that the root is an object.
  - Sanitize whitespace from strings and keys recursively.
  - Cache the parsed AppData instance.
  - Wrap errors in AppDataException for centralized handling.
- Key behaviors:
  - Uses rootBundle.loadString with cache enabled to leverage Flutter’s asset caching.
  - Implements a singleton pattern with a private constructor and a public instance getter.
  - Maintains an internal cache field to avoid repeated loads.
  - Throws AppDataException on parse/validation failures.

```mermaid
flowchart TD
Start(["loadAppData()"]) --> CheckCache["Check cache (_cache != null)"]
CheckCache --> |Hit| ReturnCache["Return cached AppData"]
CheckCache --> |Miss| Load["rootBundle.loadString(asset path, cache: true)"]
Load --> Decode["jsonDecode(raw)"]
Decode --> Validate{"decoded is Map<String,dynamic>?"}
Validate --> |No| ThrowErr["Throw AppDataException"]
Validate --> |Yes| Trim["_trimJson(decoded)"]
Trim --> Parse["AppData.fromJson(trimmed)"]
Parse --> Store["_cache = AppData"]
Store --> ReturnNew["Return AppData"]
ThrowErr --> End(["Exit"])
ReturnCache --> End
ReturnNew --> End
```

**Diagram sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data_service.dart:30-37](file://lib/services/app_data_service.dart#L30-L37)

**Section sources**
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)

### _trimJson Utility: Data Sanitization
- Purpose: Recursively trims whitespace from strings and map keys to normalize incoming JSON.
- Behavior:
  - Strings are trimmed.
  - Lists are mapped recursively.
  - Maps have both keys and values trimmed recursively.
  - Non-string/map/list values pass through unchanged.
- Impact: Improves robustness against inconsistent whitespace and ensures consistent key casing.

**Section sources**
- [app_data_service.dart:30-37](file://lib/services/app_data_service.dart#L30-L37)

### AppDataException: Error Handling Strategy
- Purpose: A dedicated exception type for asset-loading failures.
- Behavior:
  - Wraps localized error messages.
  - Used by AppDataService to surface meaningful errors to callers.
- Integration:
  - AppController catches exceptions during loadData() and sets an error state for UI display.

**Section sources**
- [app_data_service.dart:40-46](file://lib/services/app_data_service.dart#L40-L46)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)

### AppController: Asset Loading Workflow and Offline-First Handling
- Responsibilities:
  - Trigger asset loading on app startup.
  - Load local overrides from persistent storage.
  - Merge remote and local data, applying user-assessment overrides.
  - Rebuild derived state (filters, scores, progress, recommendations).
  - Manage loading and error states for UI feedback.
- Key steps:
  - loadData(): orchestrates loadAppData() and load*() from LocalStorageService.
  - Merges statuses, exclusions, settings, and control overrides.
  - Applies filters and recomputes derived metrics.

```mermaid
sequenceDiagram
participant AC as "AppController"
participant ADS as "AppDataService"
participant LSS as "LocalStorageService"
AC->>AC : "loadData() enter"
AC->>ADS : "loadAppData()"
ADS-->>AC : "AppData"
AC->>LSS : "loadStatuses()"
LSS-->>AC : "Map<String,String>"
AC->>LSS : "loadExcluded()"
LSS-->>AC : "Map<String,bool>"
AC->>LSS : "loadSettings()"
LSS-->>AC : "AppSettings?"
AC->>LSS : "loadControlOverrides()"
LSS-->>AC : "List<Control>"
AC->>AC : "Merge and apply overrides"
AC->>AC : "Rebuild derived state"
AC-->>AC : "notifyListeners()"
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

### Models: JSON Parsing and Validation
- AppData.fromJson: Parses top-level sections (dashboard, settings, learning paths, standalone controls, beginner path, UX labels, summary).
- AppSettings.fromJson: Robust parsing with fallbacks for missing or invalid values.
- Control.fromJson: Comprehensive parsing with trimming and normalization helpers, including effective status computation and optional fields.
- LearningPath.fromJson and BeginnerPath.fromJson: Parse lists of Control items.
- DashboardData.fromJson: Parses domain statistics with numeric conversions.

```mermaid
classDiagram
class AppData {
+DashboardData dashboard
+AppSettings settings
+LearningPath[] learningPaths
+Control[] standaloneControls
+Control[] starterPack
+BeginnerPath beginnerPath
+Map~String,String[]~ uxLabels
+Map~String,dynamic~ summary
+Control[] controls
+fromJson(json)
}
class AppSettings {
+String theme
+String language
+bool showRiskScore
+Map~String,dynamic~ toJson()
+fromJson(json)
}
class Control {
+String id
+String effectiveStatus
+bool effectiveExcluded
+Map~String,dynamic~ toJson()
+fromJson(json)
}
class LearningPath {
+String id
+String goal
+Control[] steps
+fromJson(json)
+copyWithSteps(steps)
}
class BeginnerPath {
+String title
+Control[] steps
+fromJson(json)
+copyWithSteps(steps)
}
class DashboardData {
+int totalControls
+DashboardDomain[] domains
+fromJson(json)
}
AppData --> DashboardData : "contains"
AppData --> AppSettings : "contains"
AppData --> LearningPath : "contains"
AppData --> Control : "contains"
AppData --> BeginnerPath : "contains"
AppData --> DashboardData : "contains"
```

**Diagram sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)

**Section sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [learning_path.dart:14-25](file://lib/models/learning_path.dart#L14-L25)
- [dashboard_data.dart:10-22](file://lib/models/dashboard_data.dart#L10-L22)

### Engines: Derived Metrics and Recommendations
- ScoringEngine: Computes a normalized security score based on risk scores and effective statuses.
- RecommendationEngine: Builds prioritized recommendations considering priority, effort, and risk score.

**Section sources**
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

## Dependency Analysis
- AppController depends on AppDataService and LocalStorageService to assemble the runtime state.
- AppDataService depends on the Flutter rootBundle and the AppData model.
- Models depend on each other to form a cohesive data graph.
- Engines depend on models to compute derived metrics.

```mermaid
graph LR
AC["AppController"] --> ADS["AppDataService"]
AC --> LSS["LocalStorageService"]
ADS --> AD["AppData"]
AD --> APP_SETTINGS["AppSettings"]
AD --> CONTROL["Control"]
AD --> LEARNING_PATH["LearningPath / BeginnerPath"]
AD --> DASHBOARD["DashboardData"]
AC --> SCORING["ScoringEngine"]
AC --> RECOMMEND["RecommendationEngine"]
```

**Diagram sources**
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

**Section sources**
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

## Performance Considerations
- Caching:
  - AppDataService caches the parsed AppData instance to avoid repeated decoding and parsing.
  - rootBundle.loadString uses cache: true to leverage Flutter’s asset caching.
- Memory management:
  - Avoid retaining unnecessary intermediate structures after parsing.
  - Prefer immutable collections where possible; use growable: false for fixed-size lists when appropriate.
- Large dataset optimizations:
  - Keep JSON minimal and structured; avoid deeply nested arrays.
  - Consider lazy loading of non-critical sections if the dataset grows substantially.
  - Use efficient model parsing helpers (trimming and fallbacks) to reduce post-parse cleanup overhead.
- UI responsiveness:
  - Perform heavy parsing off the UI thread (already handled via async loading).
  - Debounce filter operations and batch UI updates using notifyListeners strategically.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Asset not found or fails to load:
  - Verify the asset path matches the declared path in the asset bundle.
  - Confirm the JSON file exists in assets/data and is included in the app bundle.
  - Check for typos in the asset path string.
- JSON format errors:
  - Ensure the root is an object and all required fields are present.
  - Validate nested arrays and objects conform to model expectations.
  - Use the error handling path in AppDataService to capture and log detailed messages.
- Whitespace or key casing inconsistencies:
  - _trimJson normalizes strings and map keys; confirm it runs before parsing.
- Local overrides not applied:
  - Confirm LocalStorageService reads and decodes persisted data correctly.
  - Verify merge logic in AppController applies overrides and recomputes derived state.
- UI does not reflect loading state:
  - Ensure AppController sets loading and error flags and calls notifyListeners().

**Section sources**
- [app_data_service.dart:16-27](file://lib/services/app_data_service.dart#L16-L27)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Conclusion
The asset loading system in AMANI Security Coach is designed for reliability and performance:
- AppDataService centralizes asset retrieval, validation, sanitization, and caching.
- AppController coordinates loading and merges offline-first data from persistent storage.
- Models provide robust parsing with fallbacks and normalization.
- Engines compute derived insights from the loaded dataset.
This architecture supports offline-first usage, responsive UI updates, and scalable handling of large JSON datasets.