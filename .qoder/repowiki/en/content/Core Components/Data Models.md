# Data Models

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)
- [control.dart](file://lib/models/control.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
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
10. [Appendices](#appendices)

## Introduction
This document describes the AMANI Security Coach data models and business entities. It focuses on:
- Control model structure, Arabic localization support, and status tracking
- AppData configuration model for application settings and data structure
- LearningPath model for educational progression
- AppSettings model for user preferences
It also covers serialization/deserialization patterns, relationships between models, immutability via copyWith methods, and integration with the scoring and recommendation engines. Examples are provided as code snippet paths to guide implementation.

## Project Structure
The data model layer resides under lib/models and integrates with:
- Services for loading and persisting data
- Engines for scoring and recommendations
- Provider/controller for orchestration and UI binding
- Localization configuration in main.dart and pubspec.yaml

```mermaid
graph TB
subgraph "Models"
M_Control["Control<br/>fields, copyWith, toJson"]
M_AppData["AppData<br/>dashboard, settings, paths, controls"]
M_LearningPath["LearningPath<br/>id, goal, steps"]
M_AppSettings["AppSettings<br/>preferences, themeMode"]
M_DashboardData["DashboardData<br/>domains, totals"]
end
subgraph "Services"
S_AppDataService["AppDataService<br/>loadAppData, _trimJson"]
S_LocalStorage["LocalStorageService<br/>save/load settings/statuses"]
end
subgraph "Engines"
E_Scoring["ScoringEngine<br/>calculateSecurityScore"]
E_Recommend["RecommendationEngine<br/>build, _score, _reason"]
end
subgraph "Provider"
P_Controller["AppController<br/>loadData, updateStatus, filters"]
end
subgraph "Config"
C_Main["main.dart<br/>locale, direction, theme"]
C_Pubspec["pubspec.yaml<br/>assets, deps"]
end
C_Main --> P_Controller
C_Pubspec --> S_AppDataService
S_AppDataService --> M_AppData
S_AppDataService --> M_Control
S_AppDataService --> M_LearningPath
S_AppDataService --> M_DashboardData
S_AppDataService --> M_AppSettings
S_LocalStorage --> P_Controller
P_Controller --> M_Control
P_Controller --> M_AppData
P_Controller --> E_Scoring
P_Controller --> E_Recommend
```

**Diagram sources**
- [main.dart:28-59](file://lib/main.dart#L28-L59)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [app_data_service.dart:13-37](file://lib/services/app_data_service.dart#L13-L37)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-97](file://lib/engine/recommendation_engine.dart#L44-L97)
- [control.dart:107-260](file://lib/models/control.dart#L107-L260)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [learning_path.dart:14-25](file://lib/models/learning_path.dart#L14-L25)
- [app_settings.dart:57-106](file://lib/models/app_settings.dart#L57-L106)
- [dashboard_data.dart:10-22](file://lib/models/dashboard_data.dart#L10-L22)

**Section sources**
- [main.dart:28-59](file://lib/main.dart#L28-L59)
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)

## Core Components
This section documents the primary models and their roles.

- Control
  - Purpose: Represents a security control with multilingual fields, UX labels, risk scoring, and status tracking.
  - Key fields: identifiers, domain, platform, type, level, priority, effort, complexity, riskScore, userStatus, quickWin, tags, threats, auditSteps, fixSteps, family, parent, duplicate flags, recommendationScore, uxLabel, excluded, ui, plus local overrides (localStatus, localExcluded, isExpanded).
  - Localization: displayTitle, displayDescription, displayThreats, displayAuditSteps, displayFixSteps resolve to Arabic variants when present.
  - Status tracking: effectiveStatus normalizes empty/not_assessed to non-compliant; effectiveExcluded merges global and local exclusions.
  - Serialization: fromJson and toJson handle nested ControlUi and normalization of status/exclusions.
  - Immutability: copyWith creates new instances with updated fields.
  - Validation: internal helpers sanitize lists and booleans; effectiveStatus ensures a valid baseline.

- AppData
  - Purpose: Aggregates dashboard metrics, user settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary.
  - Composition: Contains typed fields for nested models and exposes a flattened controls collection.
  - Serialization: fromJson deserializes nested structures and validates types.

- LearningPath
  - Purpose: Defines a guided learning sequence with a goal and ordered steps (Control list).
  - Immutability: copyWithSteps returns a new path with updated steps while preserving id and goal.

- AppSettings
  - Purpose: Stores user preferences for theme, language, visibility toggles, column visibility, accent/background colors, and editing capability.
  - Serialization: fromJson and toJson convert preferences to/from JSON with defaults.
  - Computed: themeMode maps theme string to ThemeMode.

- DashboardData
  - Purpose: Provides aggregated metrics per domain for the dashboard.
  - Composition: totalControls and a list of DashboardDomain entries.

**Section sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [learning_path.dart:3-25](file://lib/models/learning_path.dart#L3-L25)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)

## Architecture Overview
The data lifecycle spans asset loading, deserialization, merging with persisted overrides, and derivation of derived state (filters, scores, recommendations).

```mermaid
sequenceDiagram
participant UI as "UI Screens"
participant Provider as "AppController"
participant Loader as "AppDataService"
participant Storage as "LocalStorageService"
participant Engine1 as "ScoringEngine"
participant Engine2 as "RecommendationEngine"
UI->>Provider : "runApp() loads app"
Provider->>Loader : "loadAppData()"
Loader-->>Provider : "AppData (fromJson)"
Provider->>Storage : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
Storage-->>Provider : "persisted maps/lists"
Provider->>Provider : "merge base controls with overrides"
Provider->>Engine1 : "calculateSecurityScore(controls)"
Engine1-->>Provider : "securityScore"
Provider->>Engine2 : "build(controls)"
Engine2-->>Provider : "RecommendationResult"
Provider-->>UI : "notifyListeners() with derived state"
```

**Diagram sources**
- [main.dart:20-26](file://lib/main.dart#L20-L26)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Detailed Component Analysis

### Control Model
- Structure and fields
  - Identifiers and taxonomy: id, domain, platformEnvironment, controlType, controlLevel.
  - Risk and prioritization: priority, effort, complexity, riskScore, recommendationScore.
  - Status and UX: userStatus, localStatus, effectiveStatus, excluded, localExcluded, effectiveExcluded, uxLabel, ui.
  - Content: title/titleAr, description/descriptionAr, tags, threats/threatsAr, auditSteps/auditStepsAr, fixSteps/fixStepsAr.
  - Grouping: family, parent, duplicateCandidate, duplicateGroup, isGrouped.
  - UI state: isExpanded (mutable flag).
- Localization and display
  - displayTitle, displayDescription, displayThreats, displayAuditSteps, displayFixSteps choose Arabic content when available.
- Status normalization
  - effectiveStatus maps empty/not_assessed to non-compliant.
  - effectiveExcluded merges excluded and localExcluded.
- Serialization/deserialization
  - fromJson uses helper functions to parse strings, numbers, booleans, lists, and nested ControlUi.
  - toJson serializes ControlUi and writes effectiveStatus and local overrides.
- Immutability and copyWith
  - copyWith returns a new Control with selectively updated fields.
- Validation rules
  - Helpers trim and coerce values; empty/null strings become fallbacks; lists are sanitized.

```mermaid
classDiagram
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
+String[] threatsAr
+String[] auditSteps
+String[] auditStepsAr
+String[] fixSteps
+String[] fixStepsAr
+String family
+String parent
+bool duplicateCandidate
+String duplicateGroup
+bool isGrouped
+double recommendationScore
+String uxLabel
+bool excluded
+ControlUi ui
+String localStatus
+bool localExcluded
+bool isExpanded
+displayTitle() String
+displayDescription() String
+displayThreats() String[]
+displayAuditSteps() String[]
+displayFixSteps() String[]
+effectiveStatus() String
+effectiveExcluded() bool
+toJson() Map
+copyWith(...)
}
class ControlUi {
+String[] collapsed
+String[] expanded
+fromJson(...)
}
Control --> ControlUi : "has"
```

**Diagram sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

**Section sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

### AppData Model
- Structure and composition
  - dashboard: DashboardData
  - settings: AppSettings
  - learningPaths: List<LearningPath>
  - standaloneControls: List<Control>
  - starterPack: List<Control>
  - beginnerPath: BeginnerPath
  - uxLabels: Map<String, List<String>>
  - summary: Map<String, dynamic>
- Derived controls
  - controls flattens learning paths and standalone controls for unified access.
- Serialization
  - fromJson deserializes nested structures and validates types; helper functions ensure safe parsing.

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
+controls() Control[]
+fromJson(...)
}
class LearningPath {
+String id
+String goal
+Control[] steps
+fromJson(...)
+copyWithSteps(...)
}
class BeginnerPath {
+String title
+Control[] steps
+fromJson(...)
+copyWithSteps(...)
}
class DashboardData {
+int totalControls
+DashboardDomain[] domains
+fromJson(...)
}
class DashboardDomain {
+String name
+int count
+double completionRate
+fromJson(...)
}
class AppSettings {
+String theme
+String language
+bool showRiskScore
+bool showTags
+bool showThreats
+bool showAuditSteps
+bool showFixSteps
+bool showColumnStatus
+bool showColumnLevel
+bool showColumnEffort
+bool showColumnComplexity
+bool showColumnType
+bool showColumnPlatform
+bool showColumnRiskScore
+bool showColumnThreats
+bool showColumnTags
+String accentColor
+String backgroundColor
+bool enableControlEditing
+themeMode() ThemeMode
+fromJson(...)
+toJson()
+copyWith(...)
}
AppData --> DashboardData : "has"
AppData --> AppSettings : "has"
AppData --> LearningPath : "contains"
AppData --> BeginnerPath : "has"
AppData --> Control : "contains"
AppData --> DashboardDomain : "contains"
```

**Diagram sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [learning_path.dart:3-25](file://lib/models/learning_path.dart#L3-L25)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

**Section sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)

### LearningPath Model
- Structure
  - id, goal, steps (List<Control>)
- Immutability
  - copyWithSteps returns a new LearningPath with updated steps while preserving id and goal.
- Serialization
  - fromJson parses id, goal, and steps using shared helpers.

```mermaid
classDiagram
class LearningPath {
+String id
+String goal
+Control[] steps
+fromJson(...)
+copyWithSteps(Control[]) LearningPath
}
class BeginnerPath {
+String title
+Control[] steps
+fromJson(...)
+copyWithSteps(Control[]) BeginnerPath
}
LearningPath --> Control : "steps"
BeginnerPath --> Control : "steps"
```

**Diagram sources**
- [learning_path.dart:3-25](file://lib/models/learning_path.dart#L3-L25)

**Section sources**
- [learning_path.dart:3-25](file://lib/models/learning_path.dart#L3-L25)

### AppSettings Model
- Structure
  - theme, language, show_* toggles, column visibility flags, accentColor, backgroundColor, enableControlEditing.
- Computed property
  - themeMode maps theme string to ThemeMode.
- Serialization
  - fromJson and toJson convert preferences to/from JSON with sensible defaults.

```mermaid
classDiagram
class AppSettings {
+String theme
+String language
+bool showRiskScore
+bool showTags
+bool showThreats
+bool showAuditSteps
+bool showFixSteps
+bool showColumnStatus
+bool showColumnLevel
+bool showColumnEffort
+bool showColumnComplexity
+bool showColumnType
+bool showColumnPlatform
+bool showColumnRiskScore
+bool showColumnThreats
+bool showColumnTags
+String accentColor
+String backgroundColor
+bool enableControlEditing
+themeMode() ThemeMode
+fromJson(...)
+toJson()
+copyWith(...)
}
```

**Diagram sources**
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

**Section sources**
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

### Integration with Engines and Persistence
- ScoringEngine
  - Uses Control.effectiveStatus and Control.effectiveExcluded to compute a normalized security score percentage.
- RecommendationEngine
  - Builds RecommendationResult from non-compliant, non-excluded controls, optionally using Control.recommendationScore or computed score based on risk/priority/effort weights.
- LocalStorageService
  - Persists and restores user statuses, exclusions, settings, and control overrides.
- AppController
  - Orchestrates loading, merging, filtering, scoring, and recommendations.
  - Exposes APIs to update status, toggle exclusion, update settings, and import/export controls.

```mermaid
flowchart TD
Start(["Load Data"]) --> LoadAssets["AppDataService.loadAppData()"]
LoadAssets --> Merge["Merge with Local Overrides"]
Merge --> Persist["LocalStorageService.save/load"]
Persist --> Derive["Rebuild Filters/Score/Recommendations"]
Derive --> Engines["ScoringEngine & RecommendationEngine"]
Engines --> UI["Notify UI"]
UI --> End(["Ready"])
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)

**Section sources**
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-97](file://lib/engine/recommendation_engine.dart#L44-L97)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)

## Dependency Analysis
- Control depends on internal helpers for type coercion and normalization.
- AppData composes LearningPath, BeginnerPath, DashboardData, AppSettings, and lists of Control.
- Engines depend on Control fields for scoring and recommendations.
- AppController orchestrates services and models, exposing reactive state to UI.
- Localization is configured globally in main.dart and pubspec.yaml.

```mermaid
graph LR
Control --> ScoringEngine
Control --> RecommendationEngine
AppData --> LearningPath
AppData --> BeginnerPath
AppData --> DashboardData
AppData --> AppSettings
AppController --> AppData
AppController --> Control
AppController --> ScoringEngine
AppController --> RecommendationEngine
AppDataService --> AppData
AppDataService --> Control
AppDataService --> LearningPath
AppDataService --> DashboardData
AppDataService --> AppSettings
LocalStorageService --> AppController
```

**Diagram sources**
- [control.dart:107-260](file://lib/models/control.dart#L107-L260)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [control.dart:107-260](file://lib/models/control.dart#L107-L260)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Performance Considerations
- Prefer immutable models and copyWith to minimize mutation overhead and simplify change detection.
- Use efficient filtering and grouping in AppController to avoid repeated recomputation.
- Cache deserialized AppData in memory to reduce repeated IO.
- Avoid unnecessary deep copies; pass lists by reference where safe.
- Keep UX label maps small and indexed for fast lookups.

## Troubleshooting Guide
- Deserialization failures
  - AppDataService.loadAppData throws a formatted error if the asset is missing or malformed.
  - AppDataService._trimJson trims strings and keys to mitigate whitespace/format issues.
- Status and exclusion mismatches
  - AppController.updateStatus and toggleExclude ensure effectiveStatus and effectiveExcluded are consistent with local overrides.
- Import/export validation
  - AppController.importControlsJson validates presence of controls array and filters invalid items.
- Settings persistence
  - LocalStorageService.loadSettings returns null if no saved settings exist; AppController falls back to AppData.settings.

**Section sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_data_service.dart:30-37](file://lib/services/app_data_service.dart#L30-L37)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [local_storage_service.dart:36-43](file://lib/services/local_storage_service.dart#L36-L43)

## Conclusion
The AMANI Security Coach data models form a cohesive, localized, and extensible foundation for managing security controls, user preferences, and learning paths. Controls encapsulate multilingual content and status tracking, AppData aggregates diverse datasets, and LearningPath organizes progression. AppSettings centralizes user preferences, while engines and services integrate seamlessly with the provider/controller layer. Immutability via copyWith and robust serialization/deserialization patterns ensure data integrity and maintainable transformations.

## Appendices

### Example Instantiation and Data Transformation Paths
- Load and merge data
  - [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- Update control status
  - [lib/providers/app_controller.dart:196-207](file://lib/providers/app_controller.dart#L196-L207)
- Toggle exclusion
  - [lib/providers/app_controller.dart:209-221](file://lib/providers/app_controller.dart#L209-L221)
- Save settings
  - [lib/providers/app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- Export controls
  - [lib/providers/app_controller.dart:249-256](file://lib/providers/app_controller.dart#L249-L256)
- Import controls
  - [lib/providers/app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- Reset assessment
  - [lib/providers/app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- Scoring calculation
  - [lib/engine/scoring_engine.dart:11-26](file://lib/engine/scoring_engine.dart#L11-L26)
- Recommendations
  - [lib/engine/recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- Asset loading
  - [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- Localization setup
  - [lib/main.dart:38-52](file://lib/main.dart#L38-L52)
  - [pubspec.yaml:25-26](file://pubspec.yaml#L25-L26)

### Data Integrity and Validation Notes
- Control.fromJson uses helper functions to coerce values safely and trim strings.
- AppData.fromJson validates types and uses safe defaults for missing fields.
- AppSettings.fromJson applies fallbacks for missing or invalid values.
- LocalStorageService decodes JSON and validates types before returning typed maps/lists.

**Section sources**
- [control.dart:107-260](file://lib/models/control.dart#L107-L260)
- [app_data.dart:32-44](file://lib/models/app_data.dart#L32-L44)
- [app_settings.dart:57-106](file://lib/models/app_settings.dart#L57-L106)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)