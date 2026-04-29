# Data Services

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [control.dart](file://lib/models/control.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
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
10. [Appendices](#appendices)

## Introduction
This document explains the data services and persistence layer of the AMANI Security Coach application. It focuses on:
- Loading and processing the primary JSON asset via AppDataService
- Persisting user-specific data using LocalStorageService backed by SharedPreferences
- Merging base data with user overrides and maintaining derived state
- Asynchronous initialization, dependency injection patterns, and singleton implementations
- Error handling, validation, and recovery strategies
- Performance optimization and security considerations

The application is offline-first and stores only user assessment state locally while keeping the base control catalog in a bundled JSON asset.

## Project Structure
The data layer spans three main areas:
- Services: AppDataService for asset loading and LocalStorageService for persistence
- Models: Strongly typed data models for AppData, AppSettings, Control, and LearningPath
- Providers: AppController orchestrates loading, merging, filtering, scoring, and recommendations

```mermaid
graph TB
subgraph "App Initialization"
MAIN["main.dart<br/>runApp(ChangeNotifierProvider)"]
end
subgraph "State Provider"
AC["AppController<br/>loadData(), filters, scoring, recommendations"]
end
subgraph "Data Services"
ADS["AppDataService<br/>Singleton, cache JSON"]
LSS["LocalStorageService<br/>Singleton, SharedPreferences"]
end
subgraph "Models"
AD["AppData"]
AS["AppSettings"]
CTL["Control"]
LP["LearningPath"]
end
subgraph "Engines"
SE["ScoringEngine"]
RE["RecommendationEngine"]
end
subgraph "Assets"
JSON["assets/data/amani-ui-ready.json"]
end
MAIN --> AC
AC --> ADS
AC --> LSS
AC --> SE
AC --> RE
ADS --> JSON
ADS --> AD
AD --> AS
AD --> LP
AD --> CTL
LSS --> AS
LSS --> CTL
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

**Section sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)
- [README.md:1-45](file://README.md#L1-L45)

## Core Components
- AppDataService: Singleton responsible for loading and caching the base AppData from the bundled JSON asset. It trims strings recursively and validates the JSON structure.
- LocalStorageService: Singleton managing SharedPreferences-backed persistence for user statuses, exclusions, settings, and control overrides.
- AppController: Orchestrates data loading, merges base data with user overrides, rebuilds derived state (filters, scores, recommendations), and exposes APIs for import/export/reset.
- Engines: ScoringEngine calculates the security score; RecommendationEngine builds prioritized recommendations.

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

## Architecture Overview
The data lifecycle begins at app startup, where the provider initializes AppController and triggers loadData. AppDataService loads the base dataset from assets and caches it. LocalStorageService retrieves user-specific overrides. AppController merges base controls with user overrides, applies filters, recalculates derived metrics, and updates the UI.

```mermaid
sequenceDiagram
participant App as "App (main.dart)"
participant Provider as "AppController"
participant Ads as "AppDataService"
participant Lss as "LocalStorageService"
participant SP as "SharedPreferences"
App->>Provider : create()..loadData()
Provider->>Ads : loadAppData()
Ads->>SP : rootBundle.loadString("assets/data/amani-ui-ready.json")
SP-->>Ads : JSON string
Ads->>Ads : jsonDecode + trim + AppData.fromJson
Ads-->>Provider : AppData (cached)
Provider->>Lss : loadStatuses()
Lss->>SP : getString("amani_user_statuses")
SP-->>Lss : JSON string or null
Lss-->>Provider : Map<String,String>
Provider->>Lss : loadExcluded()
Lss->>SP : getString("amani_excluded")
SP-->>Lss : JSON string or null
Lss-->>Provider : Map<String,bool>
Provider->>Lss : loadSettings()
Lss->>SP : getString("amani_settings")
SP-->>Lss : JSON string or null
Lss-->>Provider : AppSettings?
Provider->>Lss : loadControlOverrides()
Lss->>SP : getString("amani_control_overrides")
SP-->>Lss : JSON string or null
Lss-->>Provider : List<Control>
Provider->>Provider : merge base + user overrides
Provider->>Provider : _rebuildDerived()
Provider-->>App : notifyListeners()
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Component Analysis

### AppDataService
Responsibilities:
- Load base AppData from assets/data/amani-ui-ready.json
- Cache the parsed AppData in memory
- Trim strings recursively to normalize whitespace and keys
- Validate JSON structure and raise a dedicated exception on failure

Key behaviors:
- Singleton pattern via a private constructor and a public static instance
- Uses rootBundle.loadString with caching enabled
- Throws AppDataException on parse or structure errors

```mermaid
classDiagram
class AppDataService {
-AppData? _cache
+static AppDataService instance
+loadAppData() Future~AppData~
-_trimJson(value) dynamic
}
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
+fromJson(json) AppData
}
AppDataService --> AppData : "parses"
```

**Diagram sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [amani-ui-ready.json:1-200](file://assets/data/amani-ui-ready.json#L1-L200)

### LocalStorageService
Responsibilities:
- Persist and retrieve user-specific data using SharedPreferences
- Keys: user statuses, excluded flags, settings, and control overrides
- Encodes/decodes JSON for storage and validates types during decode

Key behaviors:
- Singleton pattern via a private constructor and a public static instance
- Provides load/save for statuses (Map<String,String>), excluded (Map<String,bool>), AppSettings, and control overrides (List<Control>)
- Reset assessment removes user statuses and exclusions

```mermaid
classDiagram
class LocalStorageService {
-static const _statusesKey
-static const _excludedKey
-static const _settingsKey
-static const _controlOverridesKey
+static LocalStorageService instance
+loadStatuses() Future~Map~String,String~~
+loadExcluded() Future~Map~String,bool~~
+loadSettings() Future~AppSettings?~
+loadControlOverrides() Future~Control[]~
+saveStatuses(Map~String,String~) Future~void~
+saveExcluded(Map~String,bool~) Future~void~
+saveSettings(AppSettings) Future~void~
+saveControlOverrides(Control[]) Future~void~
+resetAssessment() Future~void~
}
LocalStorageService --> AppSettings : "loads/saves"
LocalStorageService --> Control : "loads/saves"
```

**Diagram sources**
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)

**Section sources**
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

### AppController (Data Orchestration)
Responsibilities:
- Initialize services and engines
- Load base AppData and user overrides
- Merge base controls with user overrides and compute effective status/exclusions
- Rebuild derived state: filters, security score, dashboard progress, recommendations
- Expose CRUD-like operations for statuses, exclusions, settings, and control overrides
- Export/import controls and reset assessments

Asynchronous operation handling:
- loadData performs concurrent loads for statuses, exclusions, settings, and overrides
- Saves are awaited per operation to ensure consistency
- Uses ChangeNotifier to notify UI of state changes

```mermaid
flowchart TD
Start(["loadData"]) --> SetLoading["Set loading=true, clear error"]
SetLoading --> LoadBase["Load AppData via AppDataService"]
LoadBase --> LoadUser["Load user statuses, exclusions, settings, overrides"]
LoadUser --> Merge["Merge base controls with user overrides"]
Merge --> SaveOverrides["Persist control overrides"]
SaveOverrides --> Rebuild["_rebuildDerived()"]
Rebuild --> Done(["Notify listeners, loading=false"])
LoadBase --> |Error| HandleErr["Set error, loading=false"]
LoadUser --> |Error| HandleErr
Merge --> |Error| HandleErr
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

### Models: AppData, AppSettings, Control, LearningPath
- AppData aggregates dashboard metadata, settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary statistics. It exposes a flattened list of controls.
- AppSettings encapsulates UI and behavioral preferences with safe parsing helpers and JSON serialization.
- Control defines the assessment unit with localized fields, metadata, risk score, user status, exclusions, and UI toggles. It normalizes effective status and exclusion flags.
- LearningPath and BeginnerPath define curated sequences of controls.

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
}
class AppSettings {
+String theme
+String language
+bool showRiskScore
+... : UI flags
+String accentColor
+String backgroundColor
+bool enableControlEditing
+fromJson(json) AppSettings
+toJson() Map
+copyWith(...)
}
class Control {
+String id
+String title
+String titleAr
+String description
+String descriptionAr
+String domain
+String platformEnvironment
+String controlType
+String controlLevel
+String priority
+String effort
+String complexity
+int riskScore
+String userStatus
+bool quickWin
+String[] tags
+String[] threats
+String[] auditSteps
+String[] fixSteps
+String family
+String? parent
+bool duplicateCandidate
+String? duplicateGroup
+bool isGrouped
+double? recommendationScore
+String uxLabel
+bool excluded
+ControlUi ui
+String? localStatus
+bool localExcluded
+bool isExpanded
+effectiveStatus : String
+effectiveExcluded : bool
+fromJson(json) Control
+toJson() Map
+copyWith(...)
}
class LearningPath {
+String id
+String goal
+Control[] steps
+fromJson(json) LearningPath
+copyWithSteps(steps) LearningPath
}
class BeginnerPath {
+String title
+Control[] steps
+fromJson(json) BeginnerPath
+copyWithSteps(steps) BeginnerPath
}
AppData --> AppSettings
AppData --> LearningPath
AppData --> Control
LearningPath --> Control
BeginnerPath --> Control
```

**Diagram sources**
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)

**Section sources**
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)

### Engines: ScoringEngine and RecommendationEngine
- ScoringEngine computes a normalized security score based on risk scores and status weights, excluding overridden exclusions.
- RecommendationEngine ranks non-compliant, non-excluded controls by priority, effort, and risk score, producing critical actions and recommended next steps.

```mermaid
classDiagram
class ScoringEngine {
+calculateSecurityScore(controls) double
}
class RecommendationEngine {
+build(controls) RecommendationResult
-_score(control) double
-_reason(control) String
}
class RecommendationResult {
+RecommendationItem[] criticalNow
+RecommendationItem[] quickWins
+RecommendationItem[] nextSteps
+isEmpty : bool
}
class RecommendationItem {
+Control control
+double score
+String reason
}
RecommendationEngine --> RecommendationResult
RecommendationEngine --> RecommendationItem
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
```

**Diagram sources**
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_controller.dart:39-41](file://lib/providers/app_controller.dart#L39-L41)

**Section sources**
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

## Dependency Analysis
- AppController depends on AppDataService and LocalStorageService singletons and uses ScoringEngine and RecommendationEngine instances.
- AppDataService depends on rootBundle and the AppData model.
- LocalStorageService depends on SharedPreferences and the model types for serialization/deserialization.
- Models are pure data structures with factories and serializers.

```mermaid
graph LR
AC["AppController"] --> ADS["AppDataService"]
AC --> LSS["LocalStorageService"]
AC --> SE["ScoringEngine"]
AC --> RE["RecommendationEngine"]
ADS --> AD["AppData"]
AD --> AS["AppSettings"]
AD --> LP["LearningPath"]
AD --> CTL["Control"]
LSS --> AS
LSS --> CTL
```

**Diagram sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)

**Section sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

## Performance Considerations
- Asset caching: AppDataService caches the parsed AppData after the first load, avoiding repeated decoding and parsing.
- Efficient merging: AppController merges base and user overrides in a single pass, using maps for O(1) lookups and appending new overrides not present in base data.
- Minimal recomputation: Derived state (filters, score, progress, recommendations) is rebuilt only when underlying data changes.
- Asynchronous IO: Loads and saves are performed asynchronously to avoid blocking the UI thread.
- JSON trimming: Recursive trimming reduces unnecessary whitespace and normalizes keys, improving robustness and reducing accidental mismatches.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and recovery strategies:
- Invalid or corrupted JSON asset
  - Symptom: AppDataException thrown during load
  - Recovery: Verify assets/data/amani-ui-ready.json integrity; ensure it decodes to an object with expected fields
  - Related code paths: AppDataService.loadAppData, AppData.fromJson
- SharedPreferences deserialization failures
  - Symptom: Empty maps returned for statuses/exclusions; settings revert to defaults
  - Recovery: Clear app data or reset assessment; ensure stored JSON encodings match expected structures
  - Related code paths: LocalStorageService load methods, AppSettings.fromJson, Control.fromJson
- Import errors
  - Symptom: FormatException when importing controls JSON
  - Recovery: Validate JSON structure and presence of a controls array; ensure each control has a non-empty id
  - Related code paths: AppController.importControlsJson
- UI not updating after changes
  - Symptom: Status or exclusion updates not reflected
  - Recovery: Confirm notifyListeners() is called after state changes; verify save operations complete
  - Related code paths: AppController.updateStatus, updateSettings, toggleExclude, saveControl

**Section sources**
- [app_data_service.dart:25-27](file://lib/services/app_data_service.dart#L25-L27)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)

## Conclusion
The AMANI Security Coach employs a clean separation of concerns:
- AppDataService centralizes asset loading and normalization
- LocalStorageService manages user-specific persistence with clear keys and robust decoding
- AppController coordinates orchestration, merging, and derived computations
- Engines encapsulate scoring and recommendations

This design supports offline-first operation, predictable state updates, and maintainable data handling.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Service Initialization Patterns and Dependency Injection
- Singleton services: AppDataService and LocalStorageService use a private constructor and a public static instance for global access.
- Provider-based DI: AppController is instantiated by ChangeNotifierProvider in main.dart and passed around implicitly via its public fields.
- Engine composition: ScoringEngine and RecommendationEngine are instantiated inside AppController for cohesive orchestration.

**Section sources**
- [app_data_service.dart:8-9](file://lib/services/app_data_service.dart#L8-L9)
- [local_storage_service.dart:9-10](file://lib/services/local_storage_service.dart#L9-L10)
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)

### Asynchronous Operation Handling
- loadData uses Future and await to coordinate multiple asynchronous loads and ensure UI updates occur after completion.
- Save operations are awaited individually to guarantee persistence order and reduce race conditions.

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)

### Data Validation and Error Handling
- AppDataService validates root JSON type and throws a structured exception on failure.
- LocalStorageService validates decoded types and gracefully handles missing keys by returning defaults.
- AppController wraps load operations in try/catch and sets error messages for UI feedback.

**Section sources**
- [app_data_service.dart:20-27](file://lib/services/app_data_service.dart#L20-L27)
- [local_storage_service.dart:21-23](file://lib/services/local_storage_service.dart#L21-L23)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)

### Security Considerations, Encryption, and Backup/Restore
- Current implementation: SharedPreferences is used for storing user assessments and settings. No explicit encryption is implemented in the codebase.
- Recommendations:
  - Consider encrypting sensitive user data (e.g., statuses, overrides) before storing in SharedPreferences.
  - Implement import/export with encryption/decryption for backup/restore across devices.
  - Add integrity checks (checksums/signatures) for exported JSON to detect tampering.
  - Enforce secure storage policies on Android/iOS (e.g., biometric prompts for sensitive operations).

[No sources needed since this section provides general guidance]

### Data Loading Workflows and Examples
- Base data load: AppDataService.loadAppData reads and parses the JSON asset, caches the result, and returns AppData.
- User overrides load: LocalStorageService.loadStatuses, loadExcluded, loadSettings, and loadControlOverrides retrieve persisted data.
- Merge and derive: AppController merges base controls with user overrides, computes effective status/exclusions, and rebuilds derived state.
- Example import/export:
  - Export: AppController.exportControlsJson produces a JSON string suitable for sharing or backup.
  - Import: AppController.importControlsJson validates and replaces current controls with imported data.

**Section sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:249-280](file://lib/providers/app_controller.dart#L249-L280)