# Testing Strategy

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [control_card.dart](file://lib/widgets/control_card.dart)
- [widget_test.dart](file://test/widget_test.dart)
- [pubspec.yaml](file://pubspec.yaml)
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
This document defines a comprehensive testing strategy for AMANI Security Coach, focusing on unit, widget, integration, and quality assurance practices tailored to an offline-first, JSON-driven, security assessment application. It covers:
- Unit testing for AppController, engine algorithms, and model serialization
- Widget testing for UI components, screen interactions, and user workflows
- Integration testing for component interactions, data flow, and cross-platform compatibility
- Quality assurance processes, test data management, and automated testing strategies
- Challenges specific to offline-first apps, JSON validation, and security scoring verification
- Guidelines for writing effective tests and maintaining coverage

## Project Structure
The application is a Flutter app with a layered architecture:
- Entry point initializes providers and theme
- Providers manage state and orchestrate engines and services
- Engines implement scoring and recommendation logic
- Services handle data loading and persistence
- Models define data structures and serialization
- Screens and widgets compose UI with navigation and interactions
- Tests validate models, engines, controllers, and widgets

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart"]
end
subgraph "Providers"
AC["lib/providers/app_controller.dart"]
end
subgraph "Engines"
SE["lib/engine/scoring_engine.dart"]
RE["lib/engine/recommendation_engine.dart"]
end
subgraph "Services"
ADS["lib/services/app_data_service.dart"]
LSS["lib/services/local_storage_service.dart"]
end
subgraph "Models"
CTRL["lib/models/control.dart"]
APPDATA["lib/models/app_data.dart"]
APPSET["lib/models/app_settings.dart"]
end
subgraph "Screens & Widgets"
SHELL["lib/screens/shell_screen.dart"]
CCARD["lib/widgets/control_card.dart"]
end
TEST["test/widget_test.dart"]
MAIN --> AC
AC --> SE
AC --> RE
AC --> ADS
AC --> LSS
AC --> CTRL
AC --> APPDATA
AC --> APPSET
SHELL --> CCARD
TEST --> CTRL
TEST --> APPDATA
TEST --> APPSET
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)
- [widget_test.dart:5-37](file://test/widget_test.dart#L5-L37)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Core Components
This section outlines the primary components under test and their roles:
- AppController: orchestrates data loading, filtering, scoring, recommendations, and persistence
- Engines: ScoringEngine and RecommendationEngine implement security calculations and prioritized recommendations
- Models: Control, AppData, AppSettings define data structures and JSON serialization/deserialization
- Services: AppDataService loads embedded JSON; LocalStorageService persists assessments
- Screens and Widgets: ShellScreen manages navigation; ControlCard renders assessment cards

Key testing targets:
- AppController methods for data merging, filtering, scoring, and export/import
- Engine algorithms for correctness and edge cases
- Model serialization/deserialization robustness against malformed JSON
- Services for offline resilience and error handling
- UI components for accessibility semantics, gestures, and visual states

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)

## Architecture Overview
The testing strategy aligns with the layered architecture:
- Unit tests validate pure logic in engines and models
- Widget tests validate UI behavior and interactions
- Integration tests validate provider-service interactions and data flow
- Cross-platform tests validate Android/iOS/Web behavior

```mermaid
sequenceDiagram
participant Test as "Test Runner"
participant AC as "AppController"
participant ADS as "AppDataService"
participant LSS as "LocalStorageService"
participant SE as "ScoringEngine"
participant RE as "RecommendationEngine"
Test->>AC : "loadData()"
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
AC->>AC : "_rebuildDerived()"
AC->>SE : "calculateSecurityScore(controls)"
SE-->>AC : "score"
AC->>RE : "build(controls)"
RE-->>AC : "RecommendationResult"
AC-->>Test : "State updated"
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Component Analysis

### AppController Testing
Focus areas:
- Data loading and merging: validate merge of remote and local data, overrides, and exclusion flags
- Filtering pipeline: domain, priority, status, level, effort, complexity, type, platform, and completion view
- State mutations: status updates, exclusions, settings, and control saves
- Export/import: JSON encoding/decoding and validation
- Derived computations: score calculation, dashboard progress, recommendations

Recommended tests:
- loadData(): simulate service failures, empty caches, and partial local data
- updateStatus()/toggleExclude(): verify persistence and derived recomputation
- applyFilters(): verify combinations of filters and completion view modes
- exportControlsJson()/importControlsJson(): validate round-trip and error conditions
- _rebuildDerived(): verify recalculations after state changes

```mermaid
flowchart TD
Start(["AppController.loadData"]) --> CheckLoading["Check loading flag"]
CheckLoading --> |Loading| ReturnEarly["Return early"]
CheckLoading --> |Not Loading| SetLoading["Set loading=true"]
SetLoading --> LoadAppData["Load AppData via AppDataService"]
LoadAppData --> LoadStatuses["Load statuses via LocalStorageService"]
LoadStatuses --> LoadExcluded["Load exclusions via LocalStorageService"]
LoadExcluded --> LoadSettings["Load settings via LocalStorageService"]
LoadSettings --> LoadOverrides["Load control overrides via LocalStorageService"]
LoadOverrides --> MergeData["Merge controls with local overrides and exclusions"]
MergeData --> Rebuild["Recompute derived state"]
Rebuild --> Done(["Notify listeners"])
ReturnEarly --> Done
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:463-468](file://lib/providers/app_controller.dart#L463-L468)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:223-247](file://lib/providers/app_controller.dart#L223-L247)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

### Engine Algorithm Validation
Focus areas:
- ScoringEngine: weighted aggregation of risk scores and status values
- RecommendationEngine: candidate selection, sorting, and reasoning

Recommended tests:
- ScoringEngine: zero-risk edge case, mixed excluded/non-excluded, normalization
- RecommendationEngine: candidate filtering, sorting tie-breakers, priority/effort weights, reasoning text

```mermaid
flowchart TD
SStart(["ScoringEngine.calculateSecurityScore"]) --> FilterExcluded["Filter excluded controls"]
FilterExcluded --> Sum["Sum risk x status_value per control"]
Sum --> TotalRisk{"totalRisk > 0?"}
TotalRisk --> |No| Zero["Return 0"]
TotalRisk --> |Yes| Score["(achieved/totalRisk)*100"]
Score --> SEnd(["Return score"])
Zero --> SEnd
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

**Section sources**
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

### Model Serialization Testing
Focus areas:
- Control.fromJson/toJson: robust parsing, fallbacks, and normalization
- AppData.fromJson: nested lists and maps handling
- AppSettings.fromJson/toJson: boolean/string parsing and defaults

Recommended tests:
- Control: missing keys, wrong types, empty strings, arrays, and nulls
- AppData: missing sections, wrong types, non-lists
- AppSettings: invalid booleans/strings, missing keys

```mermaid
classDiagram
class Control {
+fromJson(json)
+toJson()
+displayTitle
+effectiveStatus
+effectiveExcluded
}
class AppData {
+fromJson(json)
+controls
}
class AppSettings {
+fromJson(json)
+toJson()
+themeMode
}
Control <.. AppData : "used by"
AppSettings <.. AppData : "used by"
```

**Diagram sources**
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)

**Section sources**
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [control.dart:221-260](file://lib/models/control.dart#L221-L260)
- [app_data.dart:32-43](file://lib/models/app_data.dart#L32-L43)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)
- [app_settings.dart:84-106](file://lib/models/app_settings.dart#L84-L106)

### Widget Testing Implementation
Focus areas:
- ShellScreen: bottom navigation, animated transitions, tab switching
- ControlCard: semantics, tooltips, gestures, visual feedback, badges

Recommended tests:
- ShellScreen: tap destinations, verify active tab, transition animations
- ControlCard: semantic labels, tooltip messages, gesture callbacks, priority/excluded badges

```mermaid
sequenceDiagram
participant Driver as "WidgetTester"
participant Shell as "ShellScreen"
participant Home as "HomeScreen"
participant List as "ControlsListScreen"
Driver->>Shell : "tap destination 1"
Shell->>Shell : "setState(index=1)"
Shell-->>Driver : "AnimatedSwitcher rebuild"
Driver->>List : "find by key"
Driver->>Shell : "tap destination 0"
Shell->>Shell : "setState(index=0)"
Shell-->>Driver : "AnimatedSwitcher rebuild"
Driver->>Home : "find by key"
```

**Diagram sources**
- [shell_screen.dart:19-83](file://lib/screens/shell_screen.dart#L19-L83)

**Section sources**
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)
- [widget_test.dart:5-37](file://test/widget_test.dart#L5-L37)

### Integration Testing
Focus areas:
- Provider-service interactions: AppController with AppDataService and LocalStorageService
- Data flow validation: from asset load to UI rendering
- Cross-platform compatibility: Android/iOS/Web differences in asset loading and storage

Recommended tests:
- loadData integration: mock AppDataService and LocalStorageService, assert state changes
- Filter and recomputation: simulate user actions and verify derived state
- Offline-first behavior: simulate network/storage failures and verify graceful degradation

```mermaid
sequenceDiagram
participant Test as "Integration Test"
participant AC as "AppController"
participant MockADS as "Mock AppDataService"
participant MockLSS as "Mock LocalStorageService"
Test->>AC : "loadData()"
AC->>MockADS : "loadAppData()"
MockADS-->>AC : "AppData"
AC->>MockLSS : "loadStatuses()"
MockLSS-->>AC : "Map<String,String>"
AC->>MockLSS : "loadExcluded()"
MockLSS-->>AC : "Map<String,bool>"
AC->>MockLSS : "loadSettings()"
MockLSS-->>AC : "AppSettings?"
AC->>MockLSS : "loadControlOverrides()"
MockLSS-->>AC : "List<Control>"
AC->>AC : "_rebuildDerived()"
AC-->>Test : "State updated"
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Dependency Analysis
Testing dependencies and coupling:
- AppController depends on engines, services, and models; isolate these during unit tests
- Engines depend only on models; easy to test in isolation
- Models encapsulate JSON parsing/validation; test constructors and helpers
- Services abstract platform-specific storage and asset loading; mock for deterministic tests

```mermaid
graph LR
AC["AppController"] --> SE["ScoringEngine"]
AC --> RE["RecommendationEngine"]
AC --> ADS["AppDataService"]
AC --> LSS["LocalStorageService"]
SE --> CTRL["Control"]
RE --> CTRL
ADS --> APPDATA["AppData"]
LSS --> CTRL
LSS --> APPSET["AppSettings"]
```

**Diagram sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [scoring_engine.dart:1-2](file://lib/engine/scoring_engine.dart#L1-L2)
- [recommendation_engine.dart:1-2](file://lib/engine/recommendation_engine.dart#L1-L2)
- [app_data_service.dart:5-6](file://lib/services/app_data_service.dart#L5-L6)
- [local_storage_service.dart:5-7](file://lib/services/local_storage_service.dart#L5-L7)
- [control.dart:18-54](file://lib/models/control.dart#L18-L54)
- [app_data.dart:6-25](file://lib/models/app_data.dart#L6-L25)
- [app_settings.dart:3-24](file://lib/models/app_settings.dart#L3-L24)

**Section sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [scoring_engine.dart:1-2](file://lib/engine/scoring_engine.dart#L1-L2)
- [recommendation_engine.dart:1-2](file://lib/engine/recommendation_engine.dart#L1-L2)
- [app_data_service.dart:5-6](file://lib/services/app_data_service.dart#L5-L6)
- [local_storage_service.dart:5-7](file://lib/services/local_storage_service.dart#L5-L7)
- [control.dart:18-54](file://lib/models/control.dart#L18-L54)
- [app_data.dart:6-25](file://lib/models/app_data.dart#L6-L25)
- [app_settings.dart:3-24](file://lib/models/app_settings.dart#L3-L24)

## Performance Considerations
- Prefer small, focused tests to reduce flakiness and improve speed
- Use deterministic mocks for services to avoid real I/O
- Cache expensive computations in engines where appropriate
- Minimize widget tree traversal in widget tests by targeting specific nodes
- Run unit tests in parallel where state isolation is ensured

## Troubleshooting Guide
Common issues and resolutions:
- JSON parsing failures: validate keys and types; use fallbacks and defaults
- Offline failures: mock services to return cached or empty data
- State inconsistencies: ensure notifyListeners() is called after state changes
- Import/export errors: validate JSON structure and control IDs

**Section sources**
- [app_data_service.dart:20-27](file://lib/services/app_data_service.dart#L20-L27)
- [local_storage_service.dart:21-23](file://lib/services/local_storage_service.dart#L21-L23)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)

## Conclusion
This testing strategy emphasizes isolating logic in engines and models, validating provider-service interactions, and ensuring robust UI behavior. By focusing on offline-first constraints, JSON validation, and security scoring accuracy, the suite maintains reliability across platforms while keeping tests maintainable and fast.

## Appendices

### Automated Testing Strategies
- Unit tests: run frequently; focus on pure logic and model parsing
- Widget tests: validate UI interactions and accessibility semantics
- Integration tests: validate provider-service interactions and data flow
- CI pipeline: run unit and widget tests on pull requests; run integration tests on scheduled runs

### Test Data Management
- Use representative JSON fixtures for controls and app data
- Parameterize tests with minimal datasets to exercise edge cases
- Snapshot tests for UI where appropriate to detect regressions

### Writing Effective Tests
- Use descriptive test names indicating intent and outcome
- Isolate dependencies with mocks/fakes
- Assert preconditions, behavior, and postconditions
- Keep tests independent and order-independent