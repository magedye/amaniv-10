# API Reference

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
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
10. [Appendices](#appendices)

## Introduction
This document provides a comprehensive API reference for the AMANI Security Coach public interfaces. It focuses on:
- AppController public methods for assessment operations, state management, and data manipulation
- Control model properties, methods, and serialization interfaces
- AppDataService public APIs for data loading, asset management, and configuration access
- ScoringEngine and RecommendationEngine public interfaces with method signatures, parameter specifications, and return value descriptions
- Concrete usage patterns, error handling strategies, and integration approaches
- API versioning, backward compatibility considerations, and migration guidance for deprecated features

## Project Structure
The application follows a layered structure:
- Presentation layer: Screens and widgets consume AppController via ChangeNotifierProvider
- Business logic: AppController orchestrates data loading, filtering, scoring, and recommendations
- Services: AppDataService loads embedded assets; LocalStorageService persists user state
- Engines: ScoringEngine and RecommendationEngine encapsulate calculation logic
- Models: Strongly typed data structures with JSON serialization/deserialization

```mermaid
graph TB
subgraph "Presentation"
DSH["DashboardScreen"]
CLS["ControlsListScreen"]
end
subgraph "Business Logic"
AC["AppController"]
end
subgraph "Services"
ADS["AppDataService"]
LSS["LocalStorageService"]
end
subgraph "Engines"
SE["ScoringEngine"]
RE["RecommendationEngine"]
end
subgraph "Models"
CTRL["Control"]
APPDATA["AppData"]
APPSET["AppSettings"]
DASH["DashboardData"]
LP["LearningPath"]
end
DSH --> AC
CLS --> AC
AC --> ADS
AC --> LSS
AC --> SE
AC --> RE
ADS --> APPDATA
AC --> CTRL
AC --> APPSET
AC --> DASH
AC --> LP
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Core Components
This section documents the primary public APIs and their responsibilities.

- AppController
  - Responsibilities: Loads application data, merges user overrides, manages filters, calculates scores, builds recommendations, and exposes derived state
  - Key public members:
    - Properties: loading, error, securityScore, settings, controls, filteredControls, dashboardProgress, recommendations, filters, completionView
    - Methods: loadData, updateStatus, toggleExclude, updateSettings, saveControl, exportControlsJson, importControlsJson, resetLocalAssessment, filter setters, clearFilters, clearColumnFilters, applyFilters, calculateScore, buildDashboardProgress, buildRecommendations
- AppDataService
  - Responsibilities: Loads embedded JSON asset and caches parsed data
  - Public API: loadAppData
- LocalStorageService
  - Responsibilities: Persists and restores user-assessment state and settings
  - Public APIs: loadStatuses, loadExcluded, loadSettings, loadControlOverrides, saveStatuses, saveExcluded, saveSettings, saveControlOverrides, resetAssessment
- ScoringEngine
  - Responsibilities: Computes security score from controls
  - Public API: calculateSecurityScore
- RecommendationEngine
  - Responsibilities: Builds prioritized recommendations
  - Public API: build
- Control
  - Responsibilities: Represents a single security control with display helpers and serialization
  - Public API: copyWith, toJson, fromJson, getters for effective status/exclusions and display text
- AppData/AppSettings/DashboardData/LearningPath
  - Responsibilities: Typed containers for application data, settings, dashboard metadata, and learning paths
  - Public APIs: fromJson, toJson, copyWithSteps

**Section sources**
- [app_controller.dart:68-481](file://lib/providers/app_controller.dart#L68-L481)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-85](file://lib/services/local_storage_service.dart#L17-L85)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [control.dart:107-261](file://lib/models/control.dart#L107-L261)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [app_settings.dart:57-151](file://lib/models/app_settings.dart#L57-L151)
- [dashboard_data.dart:10-42](file://lib/models/dashboard_data.dart#L10-L42)
- [learning_path.dart:14-46](file://lib/models/learning_path.dart#L14-L46)

## Architecture Overview
The runtime flow integrates presentation, business logic, services, engines, and models.

```mermaid
sequenceDiagram
participant UI as "Screens"
participant AC as "AppController"
participant ADS as "AppDataService"
participant LSS as "LocalStorageService"
participant SE as "ScoringEngine"
participant RE as "RecommendationEngine"
UI->>AC : "loadData()"
AC->>ADS : "loadAppData()"
ADS-->>AC : "AppData"
AC->>LSS : "loadStatuses()/loadExcluded()/loadSettings()/loadControlOverrides()"
LSS-->>AC : "overrides/settings/statuses/excluded"
AC->>AC : "merge overrides and derive state"
AC->>SE : "calculateSecurityScore(controls)"
SE-->>AC : "securityScore"
AC->>RE : "build(controls)"
RE-->>AC : "RecommendationResult"
AC-->>UI : "notifyListeners() updates"
```

**Diagram sources**
- [main.dart:21-24](file://lib/main.dart#L21-L24)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Detailed Component Analysis

### AppController Public API
AppController is the central orchestrator. It exposes:
- State and derived data
- Assessment operations
- Filters and views
- Data import/export and reset
- Engines integration

Public properties:
- loading, error, securityScore, settings, controls, filteredControls, dashboardProgress, recommendations
- Filter getters: domainFilter, priorityFilter, statusFilter, levelFilter, effortFilter, complexityFilter, typeFilter, platformFilter, completionView
- Derived collections: domains, priorities, statuses, levels, efforts, complexities, controlTypes, platforms

Public methods:
- loadData(): asynchronous initialization pipeline
- updateStatus(controlId, status): updates local status and persists
- toggleExclude(controlId): toggles exclusion flag and persists
- updateSettings(settings): saves settings and notifies listeners
- saveControl(control): persists control overrides and rebuilds derived state
- exportControlsJson(): serializes current controls to JSON
- importControlsJson(raw): parses and replaces controls from JSON
- resetLocalAssessment(): clears persisted statuses/exclusions and resets control statuses
- set*Filter(value): setters that apply filters and notify listeners
- clearFilters(), clearColumnFilters(keepDomain): resets filters
- applyFilters(): applies all active filters to produce filteredControls
- calculateScore(): computes securityScore via ScoringEngine
- buildDashboardProgress(): aggregates progress per domain
- buildRecommendations(): builds recommendations via RecommendationEngine

Usage patterns:
- Screens subscribe via Consumer<AppController> and react to notifyListeners()
- Filters are applied immediately upon setter invocation
- Derived state is rebuilt after any mutation

Error handling:
- loadData() sets error string on failure and leaves state consistent
- importControlsJson() throws FormatException for invalid inputs
- AppDataService.loadAppData() throws AppDataException on asset load failures

Integration examples:
- DashboardScreen reads securityScore and statusCounts
- ControlsListScreen reads filteredControls and applies filters
- SettingsScreen triggers resetLocalAssessment() and exportControlsJson()

**Section sources**
- [app_controller.dart:68-481](file://lib/providers/app_controller.dart#L68-L481)
- [dashboard_screen.dart:18-103](file://lib/screens/dashboard_screen.dart#L18-L103)
- [controls_list_screen.dart:20-121](file://lib/screens/controls_list_screen.dart#L20-L121)
- [settings_screen.dart:287-329](file://lib/screens/settings_screen.dart#L287-L329)

### Control Model
Properties:
- Identity and taxonomy: id, domain, controlType, controlLevel, priority, effort, complexity, family, parent, duplicateCandidate, duplicateGroup, isGrouped
- Risk and UX: riskScore, recommendationScore, uxLabel, excluded, ui (ControlUi)
- Localization: title/titleAr, description/descriptionAr
- Tags and lists: tags, threats/threatsAr, auditSteps/auditStepsAr, fixSteps/fixStepsAr
- User state: userStatus, localStatus, localExcluded, isExpanded

Computed properties:
- effectiveStatus: normalized status considering local overrides
- effectiveExcluded: union of excluded and localExcluded
- Display helpers: displayTitle, displayDescription, displayThreats, displayAuditSteps, displayFixSteps

Serialization:
- Control.fromJson(json): robust parsing with defaults and normalization
- Control.toJson(): includes effectiveStatus and local flags
- Control.copyWith(...): immutable updates

Validation and normalization:
- Status normalization treats empty/not_assessed as non-compliant
- Safe parsing for strings, numbers, booleans, lists

**Section sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

### AppDataService Public API
Responsibilities:
- Load embedded JSON asset
- Parse and cache AppData
- Trim whitespace from keys/values during parsing

Public API:
- loadAppData(): returns cached or newly parsed AppData; throws AppDataException on failure

Error handling:
- Throws AppDataException with localized message on parse or IO errors

Asset management:
- Uses rootBundle.loadString with caching enabled
- Trims keys and values recursively to ensure robustness

**Section sources**
- [app_data_service.dart:13-47](file://lib/services/app_data_service.dart#L13-L47)

### LocalStorageService Public API
Responsibilities:
- Persist and restore user-assessment state and settings
- Keys: amani_user_statuses, amani_excluded, amani_settings, amani_control_overrides

Public APIs:
- loadStatuses(): Map<String, String>
- loadExcluded(): Map<String, bool>
- loadSettings(): AppSettings?
- loadControlOverrides(): List<Control>
- saveStatuses(Map<String, String>)
- saveExcluded(Map<String, bool>)
- saveSettings(AppSettings)
- saveControlOverrides(List<Control>)
- resetAssessment(): removes status and excluded keys

Error handling:
- Gracefully handles missing keys and malformed JSON by returning defaults

**Section sources**
- [local_storage_service.dart:17-85](file://lib/services/local_storage_service.dart#L17-L85)

### ScoringEngine Public API
Responsibilities:
- Calculate security score as a percentage based on risk-weighted compliance

Public API:
- calculateSecurityScore(controls): returns double (0–100)

Logic:
- Excludes controls marked excluded (including localExcluded)
- Weights each control by riskScore and effectiveStatus value
- Returns 0 if total risk is zero

**Section sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

### RecommendationEngine Public API
Responsibilities:
- Build prioritized recommendations for remediation

Public API:
- build(controls): returns RecommendationResult

Data structures:
- RecommendationItem: control, score, reason
- RecommendationResult: criticalNow, quickWins, nextSteps; isEmpty

Logic:
- Candidate selection: non-compliant and not excluded controls
- Sorting: by score descending, then by riskScore descending
- Grouping: criticalNow (top 12 critical non-compliant), nextSteps (top 18 high non-compliant)
- Scores: either precomputed recommendationScore or computed from riskScore, priority, and effort weights
- Reasons: contextual Arabic reasons based on riskScore thresholds

**Section sources**
- [recommendation_engine.dart:3-28](file://lib/engine/recommendation_engine.dart#L3-L28)
- [recommendation_engine.dart:44-97](file://lib/engine/recommendation_engine.dart#L44-L97)

### AppController State Management and Assessment Operations
Key workflows:
- Initialization: loadData merges AppData with user overrides and recalculates derived state
- Mutation: updateStatus/toggleExclude update local state, persist changes, and rebuild derived data
- Reset: resetLocalAssessment clears persisted assessments and resets control statuses
- Import/Export: importControlsJson validates and replaces controls; exportControlsJson serializes current state

```mermaid
flowchart TD
Start(["Assessment Operation"]) --> CheckOp{"Operation Type?"}
CheckOp --> |updateStatus| U1["Find control by ID<br/>Update localStatus"]
CheckOp --> |toggleExclude| E1["Toggle localExcluded"]
CheckOp --> |saveControl| S1["Upsert control override<br/>Persist overrides"]
CheckOp --> |resetAssessment| R1["Remove statuses/excluded<br/>Reset control statuses"]
CheckOp --> |importControlsJson| I1["Parse JSON<br/>Validate list"]
CheckOp --> |exportControlsJson| X1["Serialize controls"]
U1 --> P1["Persist statuses/excluded"]
E1 --> P1
S1 --> P2["Persist overrides"]
R1 --> P3["Notify listeners"]
I1 --> I2["Replace controls<br/>Persist overrides"]
X1 --> X2["Return JSON string"]
P1 --> D1["_rebuildDerived()<br/>applyFilters/calculateScore/buildDashboardProgress/buildRecommendations"]
P2 --> D1
I2 --> D1
D1 --> End(["Notify listeners"])
X2 --> End
```

**Diagram sources**
- [app_controller.dart:196-290](file://lib/providers/app_controller.dart#L196-L290)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [app_controller.dart:249-256](file://lib/providers/app_controller.dart#L249-L256)

**Section sources**
- [app_controller.dart:148-290](file://lib/providers/app_controller.dart#L148-L290)

### Data Manipulation Functions
- Filtering: set*Filter methods apply filters and notify listeners
- Views: setCompletionView switches between all/completed/remaining views
- Clearing: clearFilters and clearColumnFilters reset filters while optionally preserving domain filter

**Section sources**
- [app_controller.dart:292-381](file://lib/providers/app_controller.dart#L292-L381)

### Engine Integration Examples
- ScoringEngine integration: AppController.calculateScore delegates to ScoringEngine.calculateSecurityScore
- RecommendationEngine integration: AppController.buildRecommendations delegates to RecommendationEngine.build

**Section sources**
- [app_controller.dart:423-461](file://lib/providers/app_controller.dart#L423-L461)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Dependency Analysis
High-level dependencies:
- Screens depend on AppController via Provider
- AppController depends on AppDataService and LocalStorageService
- AppController invokes ScoringEngine and RecommendationEngine
- Models are consumed by AppController and engines

```mermaid
classDiagram
class AppController
class AppDataService
class LocalStorageService
class ScoringEngine
class RecommendationEngine
class Control
class AppData
class AppSettings
class DashboardData
class LearningPath
AppController --> AppDataService : "loads AppData"
AppController --> LocalStorageService : "persists state"
AppController --> ScoringEngine : "scores"
AppController --> RecommendationEngine : "recommends"
AppController --> Control : "manipulates"
AppController --> AppData : "consumes"
AppController --> AppSettings : "consumes"
AppController --> DashboardData : "consumes"
AppController --> LearningPath : "consumes"
```

**Diagram sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Performance Considerations
- Data loading: AppDataService caches parsed AppData to avoid repeated IO
- Filtering: applyFilters constructs filteredControls; keep filter sets minimal to reduce recomputation
- Scoring: calculateSecurityScore iterates included controls; ensure excluded flags are accurate to avoid unnecessary work
- Recommendations: build sorts candidates; limit candidate set by excluding compliant/excluded controls early
- Serialization: exportControlsJson encodes entire control list; consider incremental updates for large datasets

## Troubleshooting Guide
Common issues and resolutions:
- Asset load failures:
  - Symptom: AppDataException thrown during loadAppData
  - Resolution: Verify asset path and contents; ensure JSON is valid and trimmed
- Invalid import JSON:
  - Symptom: FormatException during importControlsJson
  - Resolution: Ensure JSON contains a list of controls or an object with a "controls" array field
- State not updating:
  - Symptom: UI does not reflect changes after updateStatus/toggleExclude/saveControl
  - Resolution: Confirm notifyListeners() is invoked after mutations; ensure Consumer<AppController> wraps widgets
- Reset assessment not taking effect:
  - Symptom: Persisted statuses remain after reset
  - Resolution: Call resetLocalAssessment and confirm LocalStorageService removed keys

**Section sources**
- [app_data_service.dart:25-27](file://lib/services/app_data_service.dart#L25-L27)
- [app_controller.dart:258-272](file://lib/providers/app_controller.dart#L258-L272)
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [local_storage_service.dart:80-84](file://lib/services/local_storage_service.dart#L80-L84)

## Conclusion
The AMANI Security Coach exposes a clean separation of concerns:
- AppController coordinates data, state, and derived computations
- AppDataService and LocalStorageService handle asset loading and persistence
- ScoringEngine and RecommendationEngine encapsulate business logic
- Models provide strong typing and robust serialization

The APIs are designed for reactive UI integration and straightforward extension for future enhancements.

## Appendices

### API Versioning and Backward Compatibility
- Versioning strategy:
  - AppDataService.exportControlsJson includes a version field in the serialized payload
  - Use this field to detect incompatible exports and guide migration
- Backward compatibility:
  - Control.fromJson supports optional fields and normalizes missing values
  - AppSettings.fromJson uses fallbacks for unknown keys
- Migration guidance:
  - When adding new fields to Control, maintain fromJson defaults so older exports remain valid
  - When extending AppSettings, preserve existing keys and provide sensible defaults
  - For breaking changes to export format, increment the version number and implement a migration path that reads old versions and upgrades to the latest schema

**Section sources**
- [app_controller.dart:249-256](file://lib/providers/app_controller.dart#L249-L256)
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)

### Example Usage Patterns
- Loading and displaying data:
  - main initializes AppController and calls loadData automatically
  - Screens consume AppController via Consumer and render loading skeletons or filtered lists
- Assessment operations:
  - Update status and exclude controls; observe immediate UI updates
  - Export/import controls for backup and sharing
- Resetting assessment:
  - Settings screen confirms and triggers resetLocalAssessment

**Section sources**
- [main.dart:21-24](file://lib/main.dart#L21-L24)
- [dashboard_screen.dart:18-103](file://lib/screens/dashboard_screen.dart#L18-L103)
- [controls_list_screen.dart:20-121](file://lib/screens/controls_list_screen.dart#L20-L121)
- [settings_screen.dart:287-329](file://lib/screens/settings_screen.dart#L287-L329)