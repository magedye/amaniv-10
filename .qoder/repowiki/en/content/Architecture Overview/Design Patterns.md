# Design Patterns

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
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [control_card.dart](file://lib/widgets/control_card.dart)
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
This document explains the design patterns implemented across AMANI Security Coach and how they contribute to a maintainable, reactive, and extensible architecture. It focuses on:
- Provider pattern for state management using ChangeNotifier
- Singleton pattern for service instances
- Factory pattern for JSON deserialization in the Control model
- Strategy pattern for pluggable engines (ScoringEngine, RecommendationEngine)
- Observer pattern for reactive UI updates
- MVVM-like structure enabling clean separation of concerns

## Project Structure
The application follows a layered structure:
- UI layer: Screens and widgets
- Presentation layer: AppController provider
- Domain layer: Engines (ScoringEngine, RecommendationEngine)
- Data layer: Services (AppDataService, LocalStorageService)
- Model layer: Data classes (Control, AppData, AppSettings)

```mermaid
graph TB
UI["Screens and Widgets"] --> Provider["AppController (ChangeNotifier)"]
Provider --> Engines["Engines<br/>ScoringEngine, RecommendationEngine"]
Provider --> Services["Services<br/>AppDataService, LocalStorageService"]
Services --> Models["Models<br/>Control, AppData, AppSettings"]
UI --> Observer["Consumer widgets observe state"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)

## Core Components
- AppController: Central state container implementing ChangeNotifier, orchestrating data loading, filtering, scoring, and recommendations.
- AppDataService and LocalStorageService: Singletons managing app data and persistent storage.
- ScoringEngine and RecommendationEngine: Pluggable strategies for computation.
- Control and related models: Immutable data with factory constructors for JSON deserialization.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

## Architecture Overview
The app uses a Provider-based reactive architecture:
- AppController holds state and exposes getters and methods to mutate state.
- UI observes state via Consumer widgets and rebuilds reactively.
- Services encapsulate data access and persistence.
- Engines encapsulate domain logic for scoring and recommendations.

```mermaid
classDiagram
class AppController {
+loadData()
+updateStatus()
+toggleExclude()
+updateSettings()
+saveControl()
+exportControlsJson()
+importControlsJson()
+resetLocalAssessment()
+set*Filter()
+clearFilters()
+applyFilters()
+calculateScore()
+buildDashboardProgress()
+buildRecommendations()
-_rebuildDerived()
}
class AppDataService {
+instance
+loadAppData()
-_cache
-_trimJson()
}
class LocalStorageService {
+instance
+loadStatuses()
+loadExcluded()
+loadSettings()
+loadControlOverrides()
+saveStatuses()
+saveExcluded()
+saveSettings()
+saveControlOverrides()
+resetAssessment()
}
class ScoringEngine {
+calculateSecurityScore()
}
class RecommendationEngine {
+build()
-_score()
-_reason()
}
class Control {
+fromJson()
+toJson()
+copyWith()
+effectiveStatus
+effectiveExcluded
}
AppController --> AppDataService : "uses"
AppController --> LocalStorageService : "uses"
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
AppDataService --> Control : "creates via fromJson()"
LocalStorageService --> Control : "reads/writes via fromJson()/toJson()"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

## Detailed Component Analysis

### Provider Pattern with ChangeNotifier (State Management)
- AppController extends ChangeNotifier and exposes state via private fields and public getters.
- UI subscribes via Consumer widgets; state changes trigger rebuilds.
- Benefits:
  - Clear ownership of state
  - Reactive UI updates
  - Testable state transitions

Implementation highlights:
- State initialization and mutation methods
- notifyListeners() invocation after state changes
- UI consumption via Consumer<AppController>

**Section sources**
- [app_controller.dart:36-84](file://lib/providers/app_controller.dart#L36-L84)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:196-228](file://lib/providers/app_controller.dart#L196-L228)
- [app_controller.dart:230-247](file://lib/providers/app_controller.dart#L230-L247)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [app_controller.dart:292-353](file://lib/providers/app_controller.dart#L292-L353)
- [app_controller.dart:355-381](file://lib/providers/app_controller.dart#L355-L381)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [main.dart:33-58](file://lib/main.dart#L33-L58)

### Singleton Pattern for Service Instances
- AppDataService and LocalStorageService define a private constructor and expose a single shared instance.
- Ensures centralized, consistent access to data and persistence.
- Benefits:
  - Controlled instantiation
  - Shared state across the app
  - Simplified dependency injection

Implementation highlights:
- Static instance field and private constructor
- AppDataService caches loaded data
- LocalStorageService persists and retrieves user-specific data

**Section sources**
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)

### Factory Pattern for JSON Deserialization in Control Model
- Control.fromJson constructs immutable instances from JSON maps.
- Helper functions normalize and convert values robustly.
- Benefits:
  - Encapsulated parsing logic
  - Type safety and defaults
  - Easy maintenance and validation

Implementation highlights:
- Control.fromJson with robust normalization
- Helper functions for strings, booleans, integers, doubles, lists
- Control.copyWith for immutable updates

**Section sources**
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [control.dart:263-305](file://lib/models/control.dart#L263-L305)
- [control.dart:147-219](file://lib/models/control.dart#L147-L219)
- [control.dart:221-260](file://lib/models/control.dart#L221-L260)
- [app_data.dart:32-43](file://lib/models/app_data.dart#L32-L43)
- [app_settings.dart:57-82](file://lib/models/app_settings.dart#L57-L82)

### Strategy Pattern for Pluggable Engines
- ScoringEngine and RecommendationEngine encapsulate distinct algorithms.
- AppController delegates computations to engines, enabling easy swapping or extension.
- Benefits:
  - Separation of concerns
  - Extensibility and testability
  - Independent evolution of algorithms

Implementation highlights:
- ScoringEngine.calculateSecurityScore
- RecommendationEngine.build with internal scoring and reasoning
- AppController invokes engines and stores results

**Section sources**
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_controller.dart:423-461](file://lib/providers/app_controller.dart#L423-L461)

### Observer Pattern for Reactive UI Updates
- AppController notifies listeners upon state changes.
- UI widgets wrap their build logic with Consumer to subscribe to state.
- Benefits:
  - Automatic UI refresh on state changes
  - Decoupled presentation and logic
  - Predictable reactivity

Implementation highlights:
- notifyListeners() after mutations
- Consumer<AppController> in AmaniSecurityCoachApp
- Widget-level observers (e.g., ControlCard) consume state from inherited providers

**Section sources**
- [app_controller.dart:152-193](file://lib/providers/app_controller.dart#L152-L193)
- [app_controller.dart:205-221](file://lib/providers/app_controller.dart#L205-L221)
- [app_controller.dart:227-247](file://lib/providers/app_controller.dart#L227-L247)
- [main.dart:33-58](file://lib/main.dart#L33-L58)
- [control_card.dart:11-25](file://lib/widgets/control_card.dart#L11-L25)

### MVVM-like Structure and Clean Separation of Concerns
- View: Screens and widgets render UI and delegate actions to the controller.
- ViewModel: AppController manages UI state and orchestrates data transformations.
- Model: Immutable models (Control, AppData, AppSettings) and services (AppDataService, LocalStorageService) encapsulate data and persistence.
- Benefits:
  - Clear roles and responsibilities
  - Easier testing and maintenance
  - Scalable feature additions

```mermaid
sequenceDiagram
participant UI as "UI Screen/Widget"
participant Provider as "AppController"
participant Engine as "Engines"
participant Service as "Services"
UI->>Provider : "User action (e.g., updateStatus)"
Provider->>Service : "Persist changes"
Service-->>Provider : "Success/Failure"
Provider->>Engine : "Recompute derived state"
Engine-->>Provider : "New results"
Provider->>UI : "notifyListeners()"
UI-->>UI : "Rebuild with new state"
```

**Diagram sources**
- [app_controller.dart:196-228](file://lib/providers/app_controller.dart#L196-L228)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)

## Dependency Analysis
- AppController depends on AppDataService and LocalStorageService for data and persistence.
- Engines depend only on models and pure computations.
- Models depend only on primitive types and helper functions.
- UI depends on AppController via Provider.

```mermaid
graph LR
UI["UI Screens/Widgets"] --> Provider["AppController"]
Provider --> Svc1["AppDataService"]
Provider --> Svc2["LocalStorageService"]
Provider --> Eng1["ScoringEngine"]
Provider --> Eng2["RecommendationEngine"]
Svc1 --> Models["Models"]
Svc2 --> Models
Eng1 --> Models
Eng2 --> Models
```

**Diagram sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

**Section sources**
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [app_data_service.dart:7-28](file://lib/services/app_data_service.dart#L7-L28)
- [local_storage_service.dart:8-85](file://lib/services/local_storage_service.dart#L8-L85)
- [scoring_engine.dart:3-26](file://lib/engine/scoring_engine.dart#L3-L26)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)

## Performance Considerations
- Minimize unnecessary rebuilds by grouping state changes and calling notifyListeners less frequently.
- Cache computed results (e.g., AppDataService cache) to avoid repeated parsing.
- Keep engine computations efficient; consider memoization for repeated inputs.
- Persist only essential data to reduce IO overhead.

## Troubleshooting Guide
- State not updating in UI:
  - Ensure notifyListeners() is called after mutating state in AppController.
  - Verify Consumer<AppController> wraps the widget subtree.
- JSON parsing errors:
  - Confirm Control.fromJson receives valid maps; rely on helper functions for normalization.
  - Validate asset JSON structure and keys.
- Persistence failures:
  - Check LocalStorageService key names and JSON encoding/decoding.
  - Ensure SharedPreferences availability on target platform.

**Section sources**
- [app_controller.dart:152-193](file://lib/providers/app_controller.dart#L152-L193)
- [control.dart:107-145](file://lib/models/control.dart#L107-L145)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Conclusion
AMANI Security Coach leverages well-established design patterns to achieve a clean, maintainable, and reactive architecture:
- Provider + ChangeNotifier for predictable state management
- Singleton services for controlled data access
- Factory pattern for robust JSON parsing
- Strategy pattern for modular, pluggable algorithms
- Observer pattern for responsive UI
- MVVM-like separation of concerns across layers

These patterns collectively improve testability, scalability, and developer productivity while keeping the UI synchronized with application state.