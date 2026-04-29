# Component Relationships

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [control.dart](file://lib/models/control.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [shell_screen.dart](file://lib/sheets/README.md)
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
This document explains the component relationships and integration patterns within AMANI Security Coach. It focuses on how AppController orchestrates engines, services, and models; how dependency injection and provider patterns are applied; and how data flows through the system. It also documents factory and strategy patterns, observer-based state management, and lifecycle management. Sequence diagrams illustrate typical interactions, and integration testing approaches are outlined.

## Project Structure
The application follows a layered structure:
- Presentation layer: Screens and shell navigation
- State and orchestration: AppController (ChangeNotifier)
- Business engines: ScoringEngine and RecommendationEngine
- Data services: AppDataService (JSON asset loader) and LocalStorageService (SharedPreferences)
- Models: Strongly typed data structures for app data, settings, controls, and learning paths

```mermaid
graph TB
subgraph "Presentation"
Shell["ShellScreen"]
Screens["Screens (Home, Controls, Recommendations, Dashboard, Settings)"]
end
subgraph "State & Orchestration"
Controller["AppController"]
end
subgraph "Engines"
Scoring["ScoringEngine"]
Rec["RecommendationEngine"]
end
subgraph "Services"
DataSvc["AppDataService"]
Storage["LocalStorageService"]
end
subgraph "Models"
AppData["AppData"]
Settings["AppSettings"]
Control["Control"]
Paths["LearningPath / BeginnerPath"]
end
Shell --> Screens
Screens --> Controller
Controller --> DataSvc
Controller --> Storage
Controller --> Scoring
Controller --> Rec
DataSvc --> AppData
AppData --> Control
AppData --> Paths
Settings --> Controller
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)

## Core Components
- AppController: Central orchestrator managing loading, filtering, scoring, recommendations, and derived state. It holds references to engines and services and exposes getters for UI bindings.
- Engines:
  - ScoringEngine: Computes security score from controls.
  - RecommendationEngine: Builds prioritized recommendations from controls.
- Services:
  - AppDataService: Loads immutable app data from a JSON asset with caching.
  - LocalStorageService: Persists and restores user-specific state via SharedPreferences.
- Models: Immutable data structures for app configuration, controls, and learning paths.

Key integration points:
- AppController depends on AppDataService and LocalStorageService for data and persistence.
- AppController composes ScoringEngine and RecommendationEngine for derived computations.
- UI screens consume AppController via Provider/Consumer.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)

## Architecture Overview
The system uses a reactive MVVM-like pattern:
- AppController acts as ViewModel/State holder, exposing observable state via ChangeNotifier.
- Provider/Consumer inject AppController into the widget tree.
- Engines encapsulate domain logic and are injected into AppController.
- Services abstract data access and persistence.

```mermaid
classDiagram
class AppController {
+loadData()
+updateStatus()
+toggleExclude()
+applyFilters()
+calculateScore()
+buildRecommendations()
+buildDashboardProgress()
}
class ScoringEngine {
+calculateSecurityScore(controls) double
}
class RecommendationEngine {
+build(controls) RecommendationResult
}
class AppDataService {
+loadAppData() AppData
}
class LocalStorageService {
+loadStatuses() Map<String,String>
+saveStatuses(map)
+loadExcluded() Map<String,bool>
+saveExcluded(map)
+loadSettings() AppSettings?
+saveSettings(settings)
+loadControlOverrides() List<Control>
+saveControlOverrides(list)
+resetAssessment()
}
class AppData {
+controls List<Control>
+settings AppSettings
+learningPaths List<LearningPath>
+beginnerPath BeginnerPath
}
class Control {
+effectiveStatus String
+effectiveExcluded bool
+copyWith(...)
+toJson()
}
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
AppController --> AppDataService : "uses"
AppController --> LocalStorageService : "uses"
AppDataService --> AppData : "returns"
AppData --> Control : "contains"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)

## Detailed Component Analysis

### AppController: Orchestration, Filters, and Derived State
Responsibilities:
- Load application data and user overrides from services.
- Merge base controls with user overrides and compute derived state.
- Expose getters for lists, filters, and computed metrics.
- Trigger recomputation after mutations.

Patterns and mechanisms:
- Observer pattern: Extends ChangeNotifier; UI subscribes via Consumer.
- Factory pattern: Constructs derived collections (e.g., learning paths) by mapping IDs to controls.
- Strategy pattern: Delegates scoring and recommendations to engines.

Lifecycle and initialization:
- Application bootstraps AppController via Provider and invokes loadData() to hydrate state.

Typical interactions:
- loadData orchestrates service calls, merges data, and rebuilds derived state.
- Mutations (status, exclusion, settings, overrides) persist via LocalStorageService and trigger notifyListeners.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [main.dart:20-25](file://lib/main.dart#L20-L25)

### Engines: Pluggable Strategy Pattern
ScoringEngine:
- Encapsulates scoring algorithm and exposes calculateSecurityScore.
- Operates purely on Control inputs.

RecommendationEngine:
- Produces RecommendationResult with prioritized items.
- Uses weights for priority and effort; sorts by score and risk.

Extensibility:
- New engines can be introduced by adding new classes and wiring them into AppController’s composition.

**Section sources**
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)

### Services: Data Access and Persistence
AppDataService:
- Singleton via private constructor and static instance.
- Loads JSON from assets with caching and sanitization.
- Throws AppDataException on failure.

LocalStorageService:
- Singleton wrapper around SharedPreferences.
- Persists user statuses, exclusions, settings, and control overrides.
- Provides resetAssessment to clear assessment state.

Integration:
- AppController delegates data loading and persistence to these services.

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)

### Models: Immutable Data Contracts
AppData:
- Aggregates dashboard metadata, settings, learning paths, standalone controls, and UX labels.
- Composes controls from learning paths and standalone lists.

Control:
- Rich domain entity with effective status/exclusion resolution and normalization.
- Provides copyWith and toJson for immutability and serialization.

LearningPath and BeginnerPath:
- Encapsulate curated sequences of controls.

**Section sources**
- [app_data.dart:6-75](file://lib/models/app_data.dart#L6-L75)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [learning_path.dart:3-60](file://lib/models/learning_path.dart#L3-L60)

### UI Shell and Navigation
ShellScreen:
- Bottom navigation with animated transitions.
- Hosts five primary screens; AppController is injected at the top-level app.

**Section sources**
- [shell_screen.dart:12-85](file://lib/sheets/README.md)

## Dependency Analysis
High-level dependencies:
- AppController depends on AppDataService and LocalStorageService.
- AppController composes ScoringEngine and RecommendationEngine.
- AppDataService depends on JSON asset loading; LocalStorageService depends on SharedPreferences.
- Models are consumed by engines and controllers but do not depend on other layers.

```mermaid
graph LR
Controller["AppController"] --> DataSvc["AppDataService"]
Controller --> Storage["LocalStorageService"]
Controller --> Scoring["ScoringEngine"]
Controller --> Rec["RecommendationEngine"]
DataSvc --> AppData["AppData"]
AppData --> Control["Control"]
Controller --> Settings["AppSettings"]
Controller --> Paths["LearningPath / BeginnerPath"]
```

**Diagram sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)

## Performance Considerations
- Caching: AppDataService caches parsed AppData to avoid repeated asset reads.
- Efficient recomputation: AppController’s _rebuildDerived consolidates filter, score, progress, and recommendations updates.
- Minimizing UI rebuilds: Use notifyListeners sparingly and batch updates where possible.
- Avoid unnecessary copies: Use copyWith judiciously and operate on immutable snapshots when building derived lists.

## Troubleshooting Guide
Common issues and handling:
- Data load failures: AppDataService throws AppDataException; wrap calls in try/catch and surface user-friendly messages.
- JSON parsing errors: AppData and Control factories normalize missing/invalid fields; validate inputs and log discrepancies.
- Local storage corruption: LocalStorageService decodes defensively; on malformed data, defaults are returned; consider migration or reset flows.
- UI not updating: Ensure AppController.notifyListeners is called after state changes and that widgets are wrapped with Consumer or listening to the controller.

**Section sources**
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Conclusion
AMANI Security Coach employs a clean separation of concerns with AppController orchestrating engines and services while models define immutable contracts. The provider-based state management enables reactive UI updates, and the strategy pattern allows engines to be swapped or extended. The architecture emphasizes low coupling, clear data flow, and maintainable integration points.

## Appendices

### Sequence Diagram: Typical Data Load and State Rebuild
```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Prov as "ChangeNotifierProvider"
participant Ctrl as "AppController"
participant DSvc as "AppDataService"
participant LSvc as "LocalStorageService"
App->>Prov : "create AppController()..loadData()"
Prov->>Ctrl : "notifyListeners() during load"
Ctrl->>DSvc : "loadAppData()"
DSvc-->>Ctrl : "AppData"
Ctrl->>LSvc : "loadStatuses()"
LSvc-->>Ctrl : "Map<String,String>"
Ctrl->>LSvc : "loadExcluded()"
LSvc-->>Ctrl : "Map<String,bool>"
Ctrl->>LSvc : "loadSettings()"
LSvc-->>Ctrl : "AppSettings?"
Ctrl->>LSvc : "loadControlOverrides()"
LSvc-->>Ctrl : "List<Control>"
Ctrl->>Ctrl : "_rebuildDerived()"
Ctrl-->>Prov : "notifyListeners()"
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

### Sequence Diagram: Status Update Flow
```mermaid
sequenceDiagram
participant UI as "Screen Widget"
participant Ctrl as "AppController"
participant LSvc as "LocalStorageService"
UI->>Ctrl : "updateStatus(id, status)"
Ctrl->>Ctrl : "mutate in-memory controls"
Ctrl->>LSvc : "saveStatuses(map)"
LSvc-->>Ctrl : "done"
Ctrl->>Ctrl : "_rebuildDerived()"
Ctrl-->>UI : "notifyListeners()"
```

**Diagram sources**
- [app_controller.dart:196-207](file://lib/providers/app_controller.dart#L196-L207)
- [local_storage_service.dart:57-60](file://lib/services/local_storage_service.dart#L57-L60)

### Sequence Diagram: Error Propagation During Data Load
```mermaid
sequenceDiagram
participant Ctrl as "AppController"
participant DSvc as "AppDataService"
Ctrl->>DSvc : "loadAppData()"
DSvc-->>Ctrl : "throws AppDataException"
Ctrl->>Ctrl : "set error, reset loading"
Ctrl-->>UI : "notifyListeners()"
```

**Diagram sources**
- [app_data_service.dart:25-27](file://lib/services/app_data_service.dart#L25-L27)
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)

### Integration Testing Approaches
- Mock services: Replace AppDataService and LocalStorageService with test doubles to simulate data loads and persistence.
- Engine tests: Test ScoringEngine and RecommendationEngine in isolation with controlled control sets.
- Controller tests: Verify derived state computation, filter application, and mutation side effects without widget dependencies.
- Snapshot tests: Compare serialized outputs (e.g., exportControlsJson) against expected baselines.

[No sources needed since this section provides general guidance]