# Core Components

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [control.dart](file://lib/models/control.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [learning_path.dart](file://lib/models/learning_path.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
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
This document explains the core components of AMANI Security Coach, focusing on the central orchestrator AppController, state management via the Provider pattern, and the relationships among models, engines, services, and UI screens. It also documents the Control model’s Arabic localization support, AppData configuration, and data service implementations. The guide covers invocation patterns, integration points, common usage scenarios, configuration options, and troubleshooting approaches for component interactions.

## Project Structure
The application follows a layered structure:
- Entry point initializes global state and theme, then mounts the shell screen.
- Providers manage application-wide state and orchestrate data loading and derived computations.
- Models define business entities and localization-aware rendering.
- Engines encapsulate scoring and recommendation logic.
- Services handle data loading from assets and persistence via local storage.
- Screens implement UI navigation and views.

```mermaid
graph TB
Main["lib/main.dart<br/>App bootstrap"] --> Shell["lib/screens/shell_screen.dart<br/>Bottom navigation"]
Main --> Provider["lib/providers/app_controller.dart<br/>ChangeNotifierProvider"]
Provider --> Engines["lib/engine/*<br/>Scoring & Recommendation"]
Provider --> Services["lib/services/*<br/>Data & Storage"]
Provider --> Models["lib/models/*<br/>Entities & UX"]
Provider --> Theme["lib/theme/app_theme.dart<br/>Dark theme + tokens"]
Services --> Assets["assets/data/amani-ui-ready.json<br/>Static dataset"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Core Components
- AppController: Central orchestrator managing data lifecycle, filters, derived metrics, and user interactions. It integrates engines for scoring and recommendations and coordinates services for data loading and persistence.
- Models: Define business entities (Control, AppData, AppSettings, DashboardData, LearningPath) with robust parsing and localization support.
- Engines: ScoringEngine computes a percentage-based security score; RecommendationEngine generates prioritized recommendations.
- Services: AppDataService loads the static dataset; LocalStorageService persists user assessments and settings.
- UI Shell: Bottom-navigation host for the five main screens.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Architecture Overview
The system uses a Provider-based state container (AppController) to coordinate:
- Data ingestion from assets via AppDataService
- Local persistence via LocalStorageService
- Derived computations via ScoringEngine and RecommendationEngine
- UI updates through ChangeNotifier and Consumer widgets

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
+applyFilters()
+calculateScore()
+buildDashboardProgress()
+buildRecommendations()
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
+loadExcluded() Map<String,bool>
+loadSettings() AppSettings?
+loadControlOverrides() List<Control>
+saveStatuses(map)
+saveExcluded(map)
+saveSettings(settings)
+saveControlOverrides(list)
+resetAssessment()
}
AppController --> AppDataService : "loads AppData"
AppController --> LocalStorageService : "persists user data"
AppController --> ScoringEngine : "computes score"
AppController --> RecommendationEngine : "builds recommendations"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

## Detailed Component Analysis

### AppController: Orchestrator and State Manager
Responsibilities:
- Load application data, user statuses, exclusions, settings, and control overrides.
- Merge base dataset with user-local overrides and rebuild derived state.
- Apply filters and compute derived metrics (score, progress, recommendations).
- Persist user actions to local storage and notify listeners for UI updates.

Key behaviors:
- loadData(): Loads AppData, merges with persisted user data, applies overrides, and triggers rebuild.
- updateStatus()/toggleExclude(): Mutate control state and persist changes.
- Filters: Domain, priority, status, level, effort, complexity, type, platform, and completion view.
- Derived computations: calculateScore(), buildDashboardProgress(), buildRecommendations().
- Import/Export: exportControlsJson() and importControlsJson() for assessment portability.

Common invocation patterns:
- On startup, main.dart creates AppController and calls loadData().
- Screens subscribe via Consumer<AppController> to observe loading, error, and derived state.
- User actions call AppController methods to mutate state and persist changes.

**Section sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [app_controller.dart:230-247](file://lib/providers/app_controller.dart#L230-L247)
- [app_controller.dart:249-280](file://lib/providers/app_controller.dart#L249-L280)
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [app_controller.dart:292-353](file://lib/providers/app_controller.dart#L292-L353)
- [app_controller.dart:355-381](file://lib/providers/app_controller.dart#L355-L381)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

### Control Model: Localization and Effective State
Features:
- Dual-language fields (e.g., titleAr, descriptionAr, threatsAr, auditStepsAr, fixStepsAr) with fallbacks to English.
- Effective status and exclusion resolution: effectiveStatus normalizes empty/not_assessed to non-compliant; effectiveExcluded combines base and local flags.
- Robust parsing helpers for strings, numbers, booleans, lists, and optional doubles.

Usage patterns:
- Display methods select Arabic content when available; otherwise fall back to English.
- Engines and controllers rely on effectiveStatus and effectiveExcluded for accurate computation.

**Section sources**
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [control.dart:92-105](file://lib/models/control.dart#L92-L105)
- [control.dart:263-306](file://lib/models/control.dart#L263-L306)

### AppData and Related Models
Structure:
- AppData aggregates dashboard metadata, settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary.
- LearningPath and BeginnerPath encapsulate curated sequences of controls.
- DashboardData provides domain-level counts and completion rates.

Integration:
- AppController reads AppData to construct the canonical control list and derive UX label groups.

**Section sources**
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [learning_path.dart:3-46](file://lib/models/learning_path.dart#L3-L46)
- [dashboard_data.dart:1-54](file://lib/models/dashboard_data.dart#L1-L54)

### Engines: Scoring and Recommendations
ScoringEngine:
- Computes a weighted completion score based on risk scores and status values, excluding overridden/excluded items.
- Returns a percentage score suitable for dashboards and progress tracking.

RecommendationEngine:
- Builds RecommendationResult with critical items, quick wins, and next steps.
- Scores items by risk, priority, and effort weights; sorts by score and risk score.
- Provides localized reasons for recommendations.

```mermaid
flowchart TD
Start(["Rebuild Derived"]) --> ApplyFilters["Apply Filters"]
ApplyFilters --> CalcScore["Calculate Security Score"]
CalcScore --> BuildProgress["Build Dashboard Progress"]
BuildProgress --> BuildRecs["Build Recommendations"]
BuildRecs --> Notify["Notify Listeners"]
subgraph "ScoringEngine"
S1["For each included control"] --> S2["risk = riskScore"]
S2 --> S3["statusValue from statusValues"]
S3 --> S4["totalRisk += risk<br/>achieved += risk*statusValue"]
S4 --> S5{"totalRisk > 0?"}
S5 --> |Yes| S6["score = (achieved/totalRisk)*100"]
S5 --> |No| S7["score = 0"]
end
```

**Diagram sources**
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

**Section sources**
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

### Services: Data Loading and Persistence
AppDataService:
- Loads the static dataset from assets and caches it.
- Trims JSON keys/values to ensure robust parsing.

LocalStorageService:
- Persists and restores user statuses, exclusions, settings, and control overrides.
- Supports resetting assessments to initial state.

```mermaid
sequenceDiagram
participant MC as "main.dart"
participant Prov as "AppController"
participant DS as "AppDataService"
participant LS as "LocalStorageService"
MC->>Prov : "runApp(ChangeNotifierProvider(create : AppController..loadData()))"
Prov->>DS : "loadAppData()"
DS-->>Prov : "AppData"
Prov->>LS : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
LS-->>Prov : "persisted maps/lists"
Prov->>Prov : "merge + apply overrides"
Prov->>Prov : "_rebuildDerived()"
Prov-->>MC : "notifyListeners()"
```

**Diagram sources**
- [main.dart:20-25](file://lib/main.dart#L20-L25)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)

### UI Shell and Navigation
ShellScreen hosts five tabs: Home, Controls, Recommendations, Dashboard, Settings. It animates transitions between screens and maintains a single active index. Consumers of AppController render content based on derived state (filters, score, recommendations).

**Section sources**
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

### Theme and Localization
- AmaniSecurityCoachApp configures Arabic as the primary locale, RTL directionality, and a dark-first theme.
- AppTheme defines design tokens and builds ThemeData from AppSettings, including accent/background color customization.

**Section sources**
- [main.dart:38-57](file://lib/main.dart#L38-L57)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [app_settings.dart:26-55](file://lib/models/app_settings.dart#L26-L55)

## Dependency Analysis
High-level dependencies:
- AppController depends on AppDataService and LocalStorageService for data and persistence.
- AppController composes ScoringEngine and RecommendationEngine for derived computations.
- UI screens depend on AppController via Provider for reactive updates.
- AppTheme depends on AppSettings for dynamic color choices.

```mermaid
graph LR
UI["Screens"] --> PC["AppController"]
PC --> ADS["AppDataService"]
PC --> LSS["LocalStorageService"]
PC --> SE["ScoringEngine"]
PC --> RE["RecommendationEngine"]
UI --> THEME["AppTheme"]
THEME --> SET["AppSettings"]
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

## Performance Considerations
- Data caching: AppDataService caches the loaded AppData to avoid repeated asset reads.
- Efficient filtering: AppController applies filters once per change and stores filtered results.
- Minimal recomputation: _rebuildDerived() consolidates filter → score → progress → recommendations to reduce redundant work.
- Avoid unnecessary notifications: AppController checks equality before updating settings and notifying listeners.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Data load failures
  - Symptoms: Error state shown after startup.
  - Causes: Malformed JSON in assets or IO exceptions.
  - Resolution: Verify assets/data/amani-ui-ready.json validity; check AppDataException messages.
  - Section sources
    - [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

- Import/Export problems
  - Symptoms: Import throws format errors or yields no controls.
  - Causes: Invalid JSON structure or missing control identifiers.
  - Resolution: Ensure exported JSON contains a controls array; verify each control has a non-empty id.
  - Section sources
    - [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)

- Status persistence inconsistencies
  - Symptoms: Status resets unexpectedly or not saved.
  - Causes: SharedPreferences serialization issues or incorrect keys.
  - Resolution: Confirm saveStatuses/saveExcluded calls; verify keys and JSON encoding.
  - Section sources
    - [local_storage_service.dart:57-78](file://lib/services/local_storage_service.dart#L57-L78)

- Filter not applied
  - Symptoms: Filters appear ineffective.
  - Causes: Filters not re-applied after state changes.
  - Resolution: Call applyFilters() after setting filters; ensure notifyListeners() is invoked.
  - Section sources
    - [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

- Recommendations appear empty
  - Symptoms: RecommendationResult is empty.
  - Causes: All controls excluded/compliant or missing recommendation scores.
  - Resolution: Adjust filters to include non-compliant items; confirm recommendationScore presence or weights.
  - Section sources
    - [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

- Theme/accent color not applied
  - Symptoms: Colors differ from settings.
  - Causes: Incorrect hex values or AppSettings not propagated.
  - Resolution: Validate hex strings; ensure amaniDarkTheme receives current settings.
  - Section sources
    - [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
    - [app_settings.dart:84-106](file://lib/models/app_settings.dart#L84-L106)

## Conclusion
AMANI Security Coach centers around AppController as the orchestrator that harmonizes data loading, user-driven mutations, and derived computations. The Provider pattern enables reactive UI updates, while engines and services encapsulate domain logic and persistence. The Control model’s dual-language support and effective-state semantics ensure accurate, localized rendering. By following the documented invocation patterns and troubleshooting steps, developers can maintain a robust, configurable, and user-friendly security assessment experience.