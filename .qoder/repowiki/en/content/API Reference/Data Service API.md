# Data Service API

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [control.dart](file://lib/models/control.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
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
This document provides API documentation for the AppDataService class responsible for loading and managing application data in Amani Security Coach. It focuses on the loadAppData() method for retrieving JSON asset data, error handling for missing or corrupted data files, the data loading pipeline from asset files to parsed data structures, configuration methods, caching strategies, and data validation processes. It also covers the relationship between AppDataService and AppController for data initialization and synchronization, along with platform-specific data loading considerations and asset management best practices.

## Project Structure
The application initializes the data layer through the AppController, which orchestrates loading of application data via AppDataService and merges it with locally persisted user assessments and settings. The data model hierarchy is defined under models, while services encapsulate asset loading and persistence.

```mermaid
graph TB
A["main.dart<br/>Application bootstrap"] --> B["app_controller.dart<br/>AppController.loadData()"]
B --> C["app_data_service.dart<br/>AppDataService.loadAppData()"]
C --> D["assets/data/amani-ui-ready.json<br/>Flutter rootBundle"]
C --> E["app_data.dart<br/>AppData.fromJson(...)"]
E --> F["control.dart<br/>Control.fromJson(...)"]
E --> G["app_settings.dart<br/>AppSettings.fromJson(...)"]
E --> H["dashboard_data.dart<br/>DashboardData.fromJson(...)"]
B --> I["local_storage_service.dart<br/>LocalStorageService.load*()"]
I --> J["SharedPreferences<br/>Persisted user data"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)
- [dashboard_data.dart:10-22](file://lib/models/dashboard_data.dart#L10-L22)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)
- [dashboard_data.dart:10-22](file://lib/models/dashboard_data.dart#L10-L22)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Core Components
- AppDataService: Singleton service responsible for loading application data from Flutter’s asset bundle, parsing JSON, trimming whitespace, and caching the parsed AppData instance.
- AppController: Orchestrates data loading, merges remote/local data, rebuilds derived state, and exposes reactive getters for UI consumption.
- LocalStorageService: Manages persistent storage of user-assessment statuses, exclusions, settings, and control overrides using SharedPreferences.
- AppData and supporting models: Define the shape of the loaded data, including controls, settings, learning paths, and UX labels.

Key responsibilities:
- AppDataService.loadAppData(): Loads JSON from assets, validates structure, trims strings recursively, caches the result, and throws a typed exception on failure.
- AppController.loadData(): Coordinates data loading, merges with local storage, applies overrides, and rebuilds derived state.
- LocalStorageService: Provides asynchronous load/save/reset APIs for user data and settings.

**Section sources**
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

## Architecture Overview
The data lifecycle begins at application startup, where the controller triggers data loading. AppDataService fetches the JSON asset, parses it into strongly typed models, and caches the result. AppController then merges this with user-specific data from LocalStorageService and recalculates derived metrics.

```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Provider as "ChangeNotifierProvider"
participant Controller as "AppController"
participant Service as "AppDataService"
participant Bundle as "rootBundle"
participant Parser as "AppData.fromJson(...)"
participant Storage as "LocalStorageService"
App->>Provider : "Create provider with AppController()"
Provider->>Controller : "Call loadData()"
Controller->>Service : "loadAppData()"
Service->>Bundle : "loadString(amani-ui-ready.json, cache=true)"
Bundle-->>Service : "Raw JSON string"
Service->>Service : "jsonDecode(raw)"
Service->>Service : "_trimJson(decoded)"
Service->>Parser : "AppData.fromJson(trimmed)"
Parser-->>Service : "AppData instance"
Service-->>Controller : "AppData cached and returned"
Controller->>Storage : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
Storage-->>Controller : "Local data maps/lists"
Controller->>Controller : "Merge and apply overrides"
Controller->>Controller : "_rebuildDerived()"
Controller-->>Provider : "notifyListeners()"
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Component Analysis

### AppDataService
Responsibilities:
- Load application data from the asset bundle.
- Validate and parse JSON into AppData.
- Trim strings and nested structures to normalize whitespace.
- Cache the parsed AppData instance for subsequent requests.
- Throw a typed exception on failures.

Public API:
- loadAppData(): Returns a Future<AppData>. Implements a simple in-memory cache and uses Flutter’s rootBundle to load the asset with caching enabled.

Error handling:
- Throws AppDataException when asset loading fails, JSON decoding fails, or the root element is not a Map<String, dynamic>.

Caching strategy:
- Maintains a private cache field initialized to null. On first successful load, stores the parsed AppData and returns it on subsequent calls.

Data validation:
- Validates that the root JSON is a Map<String, dynamic>.
- Recursively trims strings and normalizes keys to avoid whitespace-related parsing issues.

Platform-specific considerations:
- Uses Flutter’s rootBundle.loadString with cache: true to leverage platform asset caching.
- Asset path is fixed to assets/data/amani-ui-ready.json.

Best practices:
- Keep asset names and paths consistent.
- Ensure JSON schema aligns with AppData.fromJson expectations.
- Consider adding retry logic around asset loading for robustness.

**Section sources**
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [app_data_service.dart:40-46](file://lib/services/app_data_service.dart#L40-L46)

#### Class Diagram: AppDataService and AppDataException
```mermaid
classDiagram
class AppDataService {
-AppData? _cache
+Future~AppData~ loadAppData()
-dynamic _trimJson(value)
}
class AppDataException {
+String message
+toString() String
}
AppDataService --> AppDataException : "throws on error"
```

**Diagram sources**
- [app_data_service.dart:7-38](file://lib/services/app_data_service.dart#L7-L38)
- [app_data_service.dart:40-46](file://lib/services/app_data_service.dart#L40-L46)

### AppController
Responsibilities:
- Owns AppDataService and LocalStorageService singletons.
- Coordinates data loading and merging with local storage.
- Applies user-assessment overrides and rebuilds derived state.
- Exposes reactive getters for UI binding.

Data loading pipeline:
- Calls AppDataService.loadAppData().
- Loads local statuses, exclusions, settings, and control overrides.
- Merges user-assessment data with base controls.
- Applies control overrides and ensures uniqueness.
- Rebuilds filters, score, progress, and recommendations.

Error handling:
- Catches exceptions during data loading and sets an error message.
- Sets loading flag and notifies listeners to reflect state changes.

Configuration methods:
- updateSettings(AppSettings): Persists and updates application settings.
- saveControl(Control): Persists control overrides and updates state.
- Various filter setters and clearers for UI-driven filtering.

**Section sources**
- [app_controller.dart:36-194](file://lib/providers/app_controller.dart#L36-L194)

#### Sequence Diagram: AppController.loadData() and AppDataService.loadAppData()
```mermaid
sequenceDiagram
participant Controller as "AppController"
participant Service as "AppDataService"
participant Bundle as "rootBundle"
participant Parser as "AppData.fromJson(...)"
Controller->>Service : "loadAppData()"
alt cache exists
Service-->>Controller : "return cached AppData"
else cache miss
Service->>Bundle : "loadString(amani-ui-ready.json, cache=true)"
Bundle-->>Service : "raw JSON"
Service->>Service : "jsonDecode + _trimJson"
Service->>Parser : "AppData.fromJson"
Parser-->>Service : "AppData"
Service-->>Controller : "return AppData"
end
```

**Diagram sources**
- [app_controller.dart:148-155](file://lib/providers/app_controller.dart#L148-L155)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

### Data Model Layer
AppData aggregates dashboard metadata, settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary statistics. It exposes a flattened list of controls for downstream consumers.

Validation and normalization helpers:
- _map: Ensures a value is treated as a Map<String, dynamic>, defaulting to empty map.
- _learningPaths/_controls: Filter invalid entries and construct strongly typed lists.
- _labelMap: Normalizes label maps to lists of strings.

Control model:
- Comprehensive set of fields for display, assessment, grouping, and UX behavior.
- Includes helpers for effective status calculation and UI toggles.

AppSettings and DashboardData:
- AppSettings supports theme mode derivation and JSON serialization/deserialization.
- DashboardData structures domain-level summaries with counts and completion rates.

**Section sources**
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)

### LocalStorageService
Responsibilities:
- Persist and load user-assessment statuses, exclusions, settings, and control overrides.
- Uses SharedPreferences for cross-platform persistence.

Load methods:
- loadStatuses(): Returns a map of control ID to status string.
- loadExcluded(): Returns a map of control ID to exclusion boolean.
- loadSettings(): Returns AppSettings or null if not present.
- loadControlOverrides(): Returns a list of Control overrides.

Save methods:
- saveStatuses(), saveExcluded(), saveSettings(), saveControlOverrides(): Persist respective data structures.

Reset:
- resetAssessment(): Removes persisted assessment keys.

**Section sources**
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

## Dependency Analysis
High-level dependencies:
- AppController depends on AppDataService and LocalStorageService.
- AppDataService depends on AppData and internal trimming logic.
- AppData depends on Control, AppSettings, and DashboardData.
- AppController depends on engines for scoring and recommendations indirectly via its own logic.

```mermaid
graph LR
Controller["AppController"] --> DataService["AppDataService"]
Controller --> Storage["LocalStorageService"]
DataService --> AppDataModel["AppData"]
AppDataModel --> ControlModel["Control"]
AppDataModel --> SettingsModel["AppSettings"]
AppDataModel --> DashboardModel["DashboardData"]
```

**Diagram sources**
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [app_data_service.dart:5-6](file://lib/services/app_data_service.dart#L5-L6)
- [app_data.dart:1-5](file://lib/models/app_data.dart#L1-L5)
- [control.dart:1-2](file://lib/models/control.dart#L1-L2)
- [app_settings.dart:1](file://lib/models/app_settings.dart#L1)
- [dashboard_data.dart:1](file://lib/models/dashboard_data.dart#L1)

**Section sources**
- [app_controller.dart:36-40](file://lib/providers/app_controller.dart#L36-L40)
- [app_data_service.dart:5-6](file://lib/services/app_data_service.dart#L5-L6)
- [app_data.dart:1-5](file://lib/models/app_data.dart#L1-L5)

## Performance Considerations
- Caching: AppDataService caches the parsed AppData instance to avoid repeated asset reads and JSON parsing after the first load.
- Asset caching: rootBundle.loadString is invoked with cache: true to leverage platform-level asset caching.
- Trimming overhead: _trimJson recursively processes the JSON tree; keep assets compact to minimize traversal cost.
- Merge complexity: AppController’s merge operation iterates over controls and overrides; ensure asset sizes remain reasonable for smooth UI responsiveness.
- Persistence I/O: LocalStorageService operations are asynchronous; batch writes when possible to reduce disk I/O.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Missing asset file:
  - Symptom: AppDataException thrown during loadAppData().
  - Resolution: Verify assets/data/amani-ui-ready.json exists in the Flutter assets bundle and is correctly referenced in pubspec.yaml.
- Corrupted or invalid JSON:
  - Symptom: Format exception during decoding or AppDataException.
  - Resolution: Validate JSON structure against AppData.fromJson expectations; ensure root is an object and required fields are present.
- Unexpected data types:
  - Symptom: Parsing errors in nested lists or maps.
  - Resolution: Normalize asset data using _trimJson semantics; ensure arrays and maps contain expected types.
- Local storage conflicts:
  - Symptom: Incorrect user-assessment state after reload.
  - Resolution: Confirm LocalStorageService keys and JSON encodings match expected schemas; use resetAssessment() to clear stale data.
- UI not updating:
  - Symptom: Data appears loaded but UI remains stale.
  - Resolution: Ensure AppController notifies listeners after state changes and that widgets are consuming AppController via ChangeNotifierProvider.

Error handling patterns:
- Catch and surface AppDataException in AppController.loadData() to display user-friendly messages.
- Use try/catch around AppDataService.loadAppData() and LocalStorageService calls to isolate failures.
- Consider retry logic around asset loading for transient platform issues.

**Section sources**
- [app_data_service.dart:25-27](file://lib/services/app_data_service.dart#L25-L27)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Conclusion
AppDataService provides a focused, cache-aware mechanism for loading and validating application data from Flutter assets. Combined with AppController’s orchestration and LocalStorageService’s persistence, it delivers a robust foundation for data initialization and synchronization. Adhering to the documented error handling, caching, and validation patterns ensures reliable operation across platforms and resilient handling of missing or corrupted data.