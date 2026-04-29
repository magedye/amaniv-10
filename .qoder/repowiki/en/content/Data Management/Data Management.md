# Data Management

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [control.dart](file://lib/models/control.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [GeneratedPluginRegistrant.java](file://android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java)
- [GeneratedPluginRegistrant.m](file://ios/Runner/GeneratedPluginRegistrant.m)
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
This document describes the data management architecture of AMANI Security Coach. It focuses on:
- JSON-based static control data via a single asset file
- SharedPreferences-backed user preferences and state persistence
- Data loading, caching, and processing pipeline
- Offline-first data handling and UI rendering flow
- Data validation strategies and error handling
- Data lifecycle, retention, and performance considerations for large datasets

## Project Structure
The data layer centers around three primary areas:
- Static JSON asset containing the complete dataset
- Services for loading and persisting data
- Strongly typed models for parsing and validation

```mermaid
graph TB
A["main.dart<br/>App bootstrap"] --> B["AppController<br/>(not shown here)"]
B --> C["AppDataService<br/>loadAppData()"]
C --> D["assets/data/amani-ui-ready.json<br/>Static JSON"]
C --> E["AppData<br/>Models"]
B --> F["LocalStorageService<br/>SharedPreferences"]
F --> G["User Preferences & State<br/>JSON-encoded keys"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [amani-ui-ready.json:1-50](file://assets/data/amani-ui-ready.json#L1-L50)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [local_storage_service.dart:17-85](file://lib/services/local_storage_service.dart#L17-L85)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [amani-ui-ready.json:1-50](file://assets/data/amani-ui-ready.json#L1-L50)
- [local_storage_service.dart:17-85](file://lib/services/local_storage_service.dart#L17-L85)

## Core Components
- AppDataService: Loads and parses the static JSON asset, caches the parsed result, and exposes strongly typed models.
- LocalStorageService: Encapsulates SharedPreferences access for user-assessment statuses, exclusions, settings, and control overrides.
- Models: Define the shape of the static dataset and user state, including robust parsing and normalization helpers.

Key responsibilities:
- AppDataService: Asset loading, JSON decoding, trimming, caching, and error propagation.
- LocalStorageService: Safe serialization/deserialization of user data and settings.
- Models: Validation, defaults, and convenience getters for UI consumption.

**Section sources**
- [app_data_service.dart:1-46](file://lib/services/app_data_service.dart#L1-L46)
- [local_storage_service.dart:1-85](file://lib/services/local_storage_service.dart#L1-L85)
- [app_data.dart:1-75](file://lib/models/app_data.dart#L1-L75)
- [app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)
- [control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [learning_path.dart:1-60](file://lib/models/learning_path.dart#L1-L60)

## Architecture Overview
The data flow begins at app startup, where the controller triggers data loading. The static JSON is loaded and parsed into models. User-specific data is merged from SharedPreferences. The resulting dataset powers UI rendering.

```mermaid
sequenceDiagram
participant App as "App (main.dart)"
participant Controller as "AppController"
participant DataService as "AppDataService"
participant Asset as "amani-ui-ready.json"
participant Models as "AppData/Models"
participant Storage as "LocalStorageService"
App->>Controller : runApp() with Provider
Controller->>DataService : loadAppData()
DataService->>Asset : loadString("assets/data/amani-ui-ready.json")
Asset-->>DataService : JSON string
DataService->>DataService : trim/parse JSON
DataService->>Models : AppData.fromJson(...)
Models-->>DataService : Parsed AppData
DataService-->>Controller : AppData (cached)
Controller->>Storage : loadSettings()/loadStatuses()/...
Storage-->>Controller : User data
Controller-->>App : Ready for UI
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [amani-ui-ready.json:1-50](file://assets/data/amani-ui-ready.json#L1-L50)
- [app_data.dart:32-43](file://lib/models/app_data.dart#L32-L43)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)

## Detailed Component Analysis

### AppDataService
Responsibilities:
- Load the static JSON asset from the app bundle
- Decode and normalize whitespace in JSON values
- Parse into strongly typed models
- Cache the parsed result for subsequent access
- Propagate errors with localized messages

Processing logic:
- Checks cache before loading
- Uses rootBundle to load the asset with caching enabled
- Validates top-level JSON type
- Traverses and trims strings recursively
- Constructs AppData and nested models

```mermaid
flowchart TD
Start(["loadAppData()"]) --> CheckCache{"Cached?"}
CheckCache --> |Yes| ReturnCache["Return cached AppData"]
CheckCache --> |No| LoadAsset["Load JSON from assets/data/amani-ui-ready.json"]
LoadAsset --> Decode["jsonDecode(...)"]
Decode --> ValidateRoot{"Is root a Map?"}
ValidateRoot --> |No| ThrowFormat["Throw AppDataException"]
ValidateRoot --> |Yes| Trim["Trim strings recursively"]
Trim --> Parse["AppData.fromJson(...)"]
Parse --> Cache["Store in memory cache"]
Cache --> ReturnNew["Return new AppData"]
ThrowFormat --> End(["Error"])
ReturnCache --> End
ReturnNew --> End
```

**Diagram sources**
- [app_data_service.dart:13-38](file://lib/services/app_data_service.dart#L13-L38)

**Section sources**
- [app_data_service.dart:1-46](file://lib/services/app_data_service.dart#L1-L46)

### LocalStorageService
Responsibilities:
- Persist and retrieve user assessment statuses per control ID
- Persist and retrieve user-defined exclusions per control ID
- Persist and retrieve user settings
- Persist and retrieve control overrides
- Reset assessment data

SharedPreferences keys:
- User statuses: a JSON-encoded map of control ID to status
- Exclusions: a JSON-encoded map of control ID to boolean exclusion flag
- Settings: a JSON-encoded settings object
- Control overrides: a JSON-encoded list of control objects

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
- [local_storage_service.dart:17-85](file://lib/services/local_storage_service.dart#L17-L85)

**Section sources**
- [local_storage_service.dart:1-85](file://lib/services/local_storage_service.dart#L1-L85)

### Models and Data Validation
Model layer enforces data integrity and provides defaults:
- AppData aggregates dashboard, settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary
- AppSettings defines UI and theme preferences with safe parsing and defaults
- Control encapsulates all control metadata, with robust parsing helpers and effective status normalization
- DashboardData and DashboardDomain define dashboard metrics
- LearningPath and BeginnerPath define curated sequences of controls

Validation and normalization highlights:
- Safe casting and fallbacks for missing or malformed fields
- Trimming and normalization of strings and lists
- Effective status normalization for UI consistency
- Convenience getters for Arabic-language display fallbacks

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
+controls : Control[]
}
class AppSettings {
+theme : String
+language : String
+showRiskScore : bool
+... : ...
+toJson() Map
+copyWith(...) AppSettings
}
class Control {
+id : String
+title : String
+titleAr : String
+domain : String
+riskScore : int
+effectiveStatus : String
+effectiveExcluded : bool
+displayTitle : String
+displayDescription : String
+displayThreats : String[]
+displayAuditSteps : String[]
+displayFixSteps : String[]
+toJson() Map
}
class DashboardData {
+totalControls : int
+DashboardDomain[] domains
}
class DashboardDomain {
+name : String
+count : int
+completionRate : double
}
class LearningPath {
+id : String
+goal : String
+Control[] steps
+copyWithSteps(steps) LearningPath
}
class BeginnerPath {
+title : String
+Control[] steps
+copyWithSteps(steps) BeginnerPath
}
AppData --> AppSettings
AppData --> DashboardData
AppData --> LearningPath
AppData --> BeginnerPath
AppData --> Control : "controls"
LearningPath --> Control
BeginnerPath --> Control
AppData --> DashboardDomain : "domains"
```

**Diagram sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-44](file://lib/models/app_settings.dart#L3-L44)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [dashboard_data.dart:1-42](file://lib/models/dashboard_data.dart#L1-L42)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)

**Section sources**
- [app_data.dart:1-75](file://lib/models/app_data.dart#L1-L75)
- [app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)
- [control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [learning_path.dart:1-60](file://lib/models/learning_path.dart#L1-L60)

### Data Flow: From Asset to UI Rendering
- App bootstraps with a Provider wrapping the controller
- Controller invokes AppDataService to load and parse the static dataset
- Controller merges user data from LocalStorageService
- UI subscribes to reactive state and renders views based on models

```mermaid
sequenceDiagram
participant Boot as "main.dart"
participant Prov as "ChangeNotifierProvider"
participant Ctrl as "AppController"
participant DS as "AppDataService"
participant LS as "LocalStorageService"
participant UI as "ShellScreen/UI"
Boot->>Prov : runApp()
Prov->>Ctrl : create controller
Ctrl->>DS : loadAppData()
DS-->>Ctrl : AppData
Ctrl->>LS : loadSettings()/loadStatuses()/...
LS-->>Ctrl : User data
Ctrl-->>UI : Notify listeners
UI-->>UI : Render with AppData + User data
```

**Diagram sources**
- [main.dart:20-26](file://lib/main.dart#L20-L26)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)

**Section sources**
- [main.dart:20-26](file://lib/main.dart#L20-L26)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)

### Data Synchronization Mechanisms
- Static JSON is bundled and loaded at runtime; no network synchronization is implemented in the analyzed code.
- User data is persisted locally via SharedPreferences and can be reset programmatically.
- No explicit merge or conflict resolution logic is present for user-assessment statuses or exclusions.

Implications:
- Predictable offline-first behavior
- No real-time updates from external sources
- Local-only state persistence

**Section sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:80-85](file://lib/services/local_storage_service.dart#L80-L85)

### Data Import/Export Capabilities
- Export: Controls and settings are serialized to JSON for storage in SharedPreferences. There is no explicit export endpoint in the analyzed code.
- Import: The static dataset is imported from a bundled JSON asset. There is no explicit import mechanism for user data in the analyzed code.
- File handling: No external file picker or write operations are present in the analyzed code.

Recommendations:
- To implement import/export, add JSON serialization/deserialization for user data and integrate platform-specific file APIs for reading/writing files.

**Section sources**
- [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)
- [control.dart:221-260](file://lib/models/control.dart#L221-L260)
- [app_settings.dart:84-106](file://lib/models/app_settings.dart#L84-L106)

### Data Lifecycle and Retention Policies
- Static dataset: Loaded once at startup, cached in memory for the app lifecycle.
- User data: Persists across sessions until explicitly cleared or reset.
- Retention: No automatic cleanup logic is present in the analyzed code.

Operational guidance:
- Use resetAssessment to clear user statuses and exclusions when needed.
- Consider adding periodic cleanup for very large datasets if memory becomes a concern.

**Section sources**
- [app_data_service.dart:11-14](file://lib/services/app_data_service.dart#L11-L14)
- [local_storage_service.dart:80-85](file://lib/services/local_storage_service.dart#L80-L85)

## Dependency Analysis
External dependencies and integrations:
- SharedPreferences plugin registration on Android and iOS
- Flutter rootBundle for asset loading
- Dart JSON encoding/decoding for serialization

```mermaid
graph TB
A["AppDataService"] --> B["rootBundle (Flutter)"]
A --> C["AppData/Models"]
D["LocalStorageService"] --> E["SharedPreferences (Android/iOS)"]
D --> C
F["Android Plugin Registrar"] --> E
G["iOS Plugin Registrar"] --> E
```

**Diagram sources**
- [app_data_service.dart:17-18](file://lib/services/app_data_service.dart#L17-L18)
- [local_storage_service.dart:17-19](file://lib/services/local_storage_service.dart#L17-L19)
- [GeneratedPluginRegistrant.java:17-23](file://android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java#L17-L23)
- [GeneratedPluginRegistrant.m:17-19](file://ios/Runner/GeneratedPluginRegistrant.m#L17-L19)

**Section sources**
- [GeneratedPluginRegistrant.java:17-23](file://android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java#L17-L23)
- [GeneratedPluginRegistrant.m:17-19](file://ios/Runner/GeneratedPluginRegistrant.m#L17-L19)

## Performance Considerations
- Large datasets: The static JSON is large (multiple MB). Loading and parsing can be expensive on older devices.
  - Mitigations: Keep the current caching strategy; avoid re-parsing by checking the cache first.
- Memory footprint: AppData and nested lists can consume significant RAM.
  - Mitigations: Consider lazy loading UI segments; avoid rendering all controls at once.
- JSON parsing: Trimming and recursive traversal add overhead.
  - Mitigations: Keep the existing trim pass; ensure minimal redundant parsing.
- UI responsiveness: Prefer asynchronous loading and progressive rendering.
  - Mitigations: Continue to load data during splash or initial route; render skeleton UI while data loads.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Asset load failures
  - Symptoms: App fails to start or shows empty data
  - Causes: Asset path mismatch, build misconfiguration
  - Resolution: Verify asset path and ensure the file is included in the build
- JSON format errors
  - Symptoms: AppDataException thrown during load
  - Causes: Malformed JSON or unexpected structure
  - Resolution: Validate JSON schema against models; check for trailing commas or invalid types
- SharedPreferences corruption
  - Symptoms: Settings or statuses appear garbled
  - Causes: Corrupted stored JSON
  - Resolution: Reset assessment or clear app data; add defensive parsing
- Platform plugin registration
  - Symptoms: SharedPreferences operations fail silently
  - Causes: Missing plugin registration
  - Resolution: Ensure plugin registrants are present and registered

**Section sources**
- [app_data_service.dart:25-27](file://lib/services/app_data_service.dart#L25-L27)
- [local_storage_service.dart:17-24](file://lib/services/local_storage_service.dart#L17-L24)
- [GeneratedPluginRegistrant.java:17-23](file://android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java#L17-L23)
- [GeneratedPluginRegistrant.m:17-19](file://ios/Runner/GeneratedPluginRegistrant.m#L17-L19)

## Conclusion
AMANI Security Coach employs a clean, offline-first data architecture:
- Static JSON provides a comprehensive baseline dataset
- Strong models enforce validation and normalization
- SharedPreferences persists user preferences and state
- A simple, cache-friendly loading pipeline supports responsive UI rendering

Future enhancements could include import/export capabilities, optional cloud sync, and incremental loading for very large datasets.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Data Model Reference
- AppData: Aggregates dashboard, settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary
- AppSettings: Theme, language, visibility toggles, and color preferences
- Control: Complete control definition with multilingual fields, UX labels, and effective status/exclusion logic
- DashboardData/DashboardDomain: Summary counts and completion rates
- LearningPath/BeginnerPath: Sequences of controls for guided workflows

**Section sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-44](file://lib/models/app_settings.dart#L3-L44)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [dashboard_data.dart:1-42](file://lib/models/dashboard_data.dart#L1-L42)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)