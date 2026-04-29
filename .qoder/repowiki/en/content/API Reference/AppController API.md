# AppController API

<cite>
**Referenced Files in This Document**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [control.dart](file://lib/models/control.dart)
- [main.dart](file://lib/main.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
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
This document provides comprehensive API documentation for the AppController class, which serves as the central state management controller for Amani Security Coach. It manages application data, user-assessment state, filtering, scoring, recommendations, and persistence. The documentation covers all public methods, filter management APIs, getters for accessing application state, error handling patterns, asynchronous operation semantics, and state notification mechanisms.

## Project Structure
The AppController resides in the providers layer and orchestrates data from services and engines while exposing reactive state via ChangeNotifier. It integrates with:
- AppDataService for loading baseline application data
- LocalStorageService for persisting user assessments and settings
- ScoringEngine for computing security scores
- RecommendationEngine for generating actionable insights

```mermaid
graph TB
subgraph "Providers"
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
AS["AppSettings"]
CTRL["Control"]
end
AC --> ADS
AC --> LSS
AC --> SE
AC --> RE
AC --> AS
AC --> CTRL
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [main.dart:20-26](file://lib/main.dart#L20-L26)

## Core Components
- AppController: Central state manager extending ChangeNotifier. Manages loading lifecycle, user-assessment state, filtering, derived metrics, and notifications.
- AppDataService: Loads baseline application data from assets with caching.
- LocalStorageService: Persists and restores user statuses, exclusions, settings, and control overrides.
- ScoringEngine: Computes security score from effective control states.
- RecommendationEngine: Builds prioritized recommendations based on control attributes.
- AppSettings: User-facing preferences and UI toggles.
- Control: Assessment unit with effective status/exclusion resolution and JSON serialization.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)

## Architecture Overview
AppController coordinates data ingestion, user-driven state mutations, and derived computations. It notifies listeners to drive UI updates across screens.

```mermaid
sequenceDiagram
participant UI as "UI Screens"
participant Provider as "ChangeNotifierProvider"
participant AC as "AppController"
participant ADS as "AppDataService"
participant LSS as "LocalStorageService"
UI->>Provider : "Observe AppController"
Provider->>AC : "loadData()"
AC->>AC : "Set loading=true, clear error"
AC->>ADS : "loadAppData()"
ADS-->>AC : "AppData"
AC->>LSS : "loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()"
LSS-->>AC : "Persisted state"
AC->>AC : "Merge baseline controls with persisted overrides"
AC->>AC : "_rebuildDerived()"
AC->>UI : "notifyListeners()"
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Component Analysis

### Public Methods

#### loadData()
- Purpose: Load baseline application data, merge with persisted user state, and rebuild derived state.
- Signature: Future<void> loadData()
- Parameters: None
- Returns: Future<void>
- Behavior:
  - Prevents concurrent loads by checking internal loading flag.
  - Sets loading flag, clears error, and notifies listeners.
  - Loads AppData, user statuses, exclusions, settings, and control overrides.
  - Merges baseline controls with persisted overrides and deduplicates.
  - Rebuilds filters, score, progress, and recommendations.
- Errors:
  - Captures exceptions and stores error message; ensures loading flag is cleared and listeners notified.
- Thread Safety: Guarded by internal loading flag; prevents overlapping loads.
- Asynchronous Pattern: Uses Future chaining for IO-bound operations.
- Notifications: Emits notifyListeners() after load and on error.

Usage pattern:
- Called once during app startup to initialize state.

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [main.dart:21-24](file://lib/main.dart#L21-L24)

#### updateStatus(controlId, status)
- Purpose: Update the effective status of a single control.
- Signature: Future<void> updateStatus(String controlId, String status)
- Parameters:
  - controlId: Unique identifier of the control to update.
  - status: Target status value.
- Returns: Future<void>
- Behavior:
  - Locates control by ID and skips if unchanged.
  - Creates updated list with modified control and replaces internal list.
  - Persists statuses to storage.
  - Rebuilds derived state and notifies listeners.
- Errors: None thrown by method; persists state regardless.
- Thread Safety: Operates on a copied list snapshot; safe for UI threads.
- Asynchronous Pattern: Writes to persistent storage; method is async.
- Notifications: Emits notifyListeners() after persistence.

Usage pattern:
- Triggered when a user changes a control’s status in the UI.

**Section sources**
- [app_controller.dart:196-207](file://lib/providers/app_controller.dart#L196-L207)

#### toggleExclude(controlId)
- Purpose: Toggle the exclusion flag for a control.
- Signature: Future<void> toggleExclude(String controlId)
- Parameters:
  - controlId: Unique identifier of the control to toggle.
- Returns: Future<void>
- Behavior:
  - Toggles localExcluded flag and persists exclusions.
  - Rebuilds derived state and notifies listeners.
- Errors: None thrown by method.
- Notifications: Emits notifyListeners() after persistence.

Usage pattern:
- Used when a user excludes a control from scoring.

**Section sources**
- [app_controller.dart:209-221](file://lib/providers/app_controller.dart#L209-L221)

#### updateSettings(settings)
- Purpose: Update application settings and persist them.
- Signature: Future<void> updateSettings(AppSettings settings)
- Parameters:
  - settings: New AppSettings instance.
- Returns: Future<void>
- Behavior:
  - Skips if settings are equal to current.
  - Saves to storage and notifies listeners.
- Errors: None thrown by method.
- Notifications: Emits notifyListeners() after persistence.

Usage pattern:
- Applied when user changes UI preferences.

**Section sources**
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)

#### saveControl(control)
- Purpose: Save a control (including overrides) to persistent storage.
- Signature: Future<void> saveControl(Control control)
- Parameters:
  - control: Control to save.
- Returns: Future<void>
- Behavior:
  - Adds or replaces control in memory and override map.
  - Persists overrides to storage.
  - Rebuilds derived state and notifies listeners.
- Errors: None thrown by method.
- Notifications: Emits notifyListeners() after persistence.

Usage pattern:
- Used when editing or adding custom controls.

**Section sources**
- [app_controller.dart:230-247](file://lib/providers/app_controller.dart#L230-L247)

#### exportControlsJson()
- Purpose: Export current controls to a JSON string.
- Signature: String exportControlsJson()
- Parameters: None
- Returns: String containing serialized controls.
- Behavior:
  - Encodes current controls with metadata header.
- Errors: None thrown by method.
- Notifications: No state change.

Usage pattern:
- Used for backup or sharing assessments.

**Section sources**
- [app_controller.dart:249-256](file://lib/providers/app_controller.dart#L249-L256)

#### importControlsJson(raw)
- Purpose: Import controls from a JSON string.
- Signature: Future<void> importControlsJson(String raw)
- Parameters:
  - raw: Serialized controls payload.
- Returns: Future<void>
- Behavior:
  - Decodes JSON and validates structure.
  - Filters to valid controls with non-empty IDs.
  - Replaces internal controls and overrides; persists overrides.
  - Rebuilds derived state and notifies listeners.
- Errors:
  - Throws FormatException for invalid or empty payloads.
- Notifications: Emits notifyListeners() after import.

Usage pattern:
- Restores a previously exported assessment.

**Section sources**
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)

#### resetLocalAssessment()
- Purpose: Reset all local statuses and exclusions to defaults.
- Signature: Future<void> resetLocalAssessment()
- Parameters: None
- Returns: Future<void>
- Behavior:
  - Removes persisted statuses and exclusions.
  - Resets all controls to non-compliant and not excluded.
  - Rebuilds derived state and notifies listeners.
- Errors: None thrown by method.
- Notifications: Emits notifyListeners() after reset.

Usage pattern:
- Used to start a fresh local assessment.

**Section sources**
- [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)

### Filter Management Methods

#### setDomainFilter(value)
- Purpose: Set domain filter and reapply filters.
- Signature: void setDomainFilter(String? value)
- Parameters: value – Domain name or null.
- Returns: void
- Behavior: Updates filter and triggers re-filtering and notification.

**Section sources**
- [app_controller.dart:292-297](file://lib/providers/app_controller.dart#L292-L297)

#### setPriorityFilter(value)
- Signature: void setPriorityFilter(String? value)
- Parameters: value – Priority name or null.
- Returns: void

**Section sources**
- [app_controller.dart:299-304](file://lib/providers/app_controller.dart#L299-L304)

#### setStatusFilter(value)
- Signature: void setStatusFilter(String? value)
- Parameters: value – Status name or null.
- Returns: void

**Section sources**
- [app_controller.dart:306-311](file://lib/providers/app_controller.dart#L306-L311)

#### setLevelFilter(value)
- Signature: void setLevelFilter(String? value)
- Parameters: value – Level name or null.
- Returns: void

**Section sources**
- [app_controller.dart:313-318](file://lib/providers/app_controller.dart#L313-L318)

#### setEffortFilter(value)
- Signature: void setEffortFilter(String? value)
- Parameters: value – Effort name or null.
- Returns: void

**Section sources**
- [app_controller.dart:320-325](file://lib/providers/app_controller.dart#L320-L325)

#### setComplexityFilter(value)
- Signature: void setComplexityFilter(String? value)
- Parameters: value – Complexity name or null.
- Returns: void

**Section sources**
- [app_controller.dart:327-332](file://lib/providers/app_controller.dart#L327-L332)

#### setTypeFilter(value)
- Signature: void setTypeFilter(String? value)
- Parameters: value – Type name or null.
- Returns: void

**Section sources**
- [app_controller.dart:334-339](file://lib/providers/app_controller.dart#L334-L339)

#### setPlatformFilter(value)
- Signature: void setPlatformFilter(String? value)
- Parameters: value – Platform name or null.
- Returns: void

**Section sources**
- [app_controller.dart:341-346](file://lib/providers/app_controller.dart#L341-L346)

#### setCompletionView(value)
- Signature: void setCompletionView(String value)
- Parameters: value – 'all' | 'completed' | 'remaining'.
- Returns: void

**Section sources**
- [app_controller.dart:348-353](file://lib/providers/app_controller.dart#L348-L353)

#### clearFilters()
- Signature: void clearFilters()
- Parameters: None
- Returns: void
- Behavior: Clears all column filters and resets completion view.

**Section sources**
- [app_controller.dart:355-367](file://lib/providers/app_controller.dart#L355-L367)

#### clearColumnFilters(keepDomain)
- Signature: void clearColumnFilters({bool keepDomain = true})
- Parameters: keepDomain – Whether to retain domain filter.
- Returns: void
- Behavior: Clears column filters except optionally domain.

**Section sources**
- [app_controller.dart:369-381](file://lib/providers/app_controller.dart#L369-L381)

### Derived State Builders

#### applyFilters()
- Purpose: Apply all active filters to produce filteredControls.
- Signature: void applyFilters()
- Parameters: None
- Returns: void
- Behavior: Iterates controls and applies domain, completion view, priority, status, level, effort, complexity, type, and platform filters.

**Section sources**
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

#### calculateScore()
- Purpose: Compute security score from effective control states.
- Signature: void calculateScore()
- Parameters: None
- Returns: void
- Behavior: Delegates to ScoringEngine and updates internal score.

**Section sources**
- [app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

#### buildDashboardProgress()
- Purpose: Build per-domain progress metrics.
- Signature: void buildDashboardProgress()
- Parameters: None
- Returns: void
- Behavior: Groups controls by domain, computes counts and completion rate.

**Section sources**
- [app_controller.dart:427-457](file://lib/providers/app_controller.dart#L427-L457)

#### buildRecommendations()
- Purpose: Build recommendation groups.
- Signature: void buildRecommendations()
- Parameters: None
- Returns: void
- Behavior: Delegates to RecommendationEngine.

**Section sources**
- [app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

### Getter Properties

- loading: bool
- error: String?
- securityScore: double
- settings: AppSettings
- controls: List<Control>
- filteredControls: List<Control>
- dashboardProgress: List<DashboardProgress>
- recommendations: RecommendationResult
- domainFilter, priorityFilter, statusFilter, levelFilter, effortFilter, complexityFilter, typeFilter, platformFilter: String?
- completionView: String
- domains, priorities, statuses, levels, efforts, complexities, controlTypes, platforms: List<String>
- statusCounts: Map<String, int>
- starterPack, beginnerPath, learningPaths: Lists of curated control collections
- controlById(id): Control?

Notes:
- Getters expose derived and computed state for UI consumption.
- Effective status and exclusion are resolved via Control.effectiveStatus and Control.effectiveExcluded.

**Section sources**
- [app_controller.dart:68-127](file://lib/providers/app_controller.dart#L68-L127)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

### Typical Usage Patterns

- Loading data on app start:
  - The app initializes AppController and invokes loadData() during provider creation.

- Filtering controls:
  - UI sets filters via set*Filter() methods; filteredControls updates automatically and drives list rendering.

- Updating assessment state:
  - User actions call updateStatus() or toggleExclude(); UI observes loading and filteredControls.

- Export/import:
  - Export via exportControlsJson() and import via importControlsJson() for backup/restore.

- Resetting assessment:
  - resetLocalAssessment() clears local statuses and exclusions.

**Section sources**
- [main.dart:21-24](file://lib/main.dart#L21-L24)
- [controls_list_screen.dart:20-62](file://lib/screens/controls_list_screen.dart#L20-L62)
- [dashboard_screen.dart:18-103](file://lib/screens/dashboard_screen.dart#L18-L103)

## Dependency Analysis
AppController depends on services and engines for data and computation. It exposes reactive state via ChangeNotifier, enabling UI components to subscribe and update automatically.

```mermaid
classDiagram
class AppController {
+Future~void~ loadData()
+Future~void~ updateStatus(controlId, status)
+Future~void~ toggleExclude(controlId)
+Future~void~ updateSettings(settings)
+Future~void~ saveControl(control)
+String exportControlsJson()
+Future~void~ importControlsJson(raw)
+Future~void~ resetLocalAssessment()
+void setDomainFilter(value)
+void setPriorityFilter(value)
+void setStatusFilter(value)
+void setLevelFilter(value)
+void setEffortFilter(value)
+void setComplexityFilter(value)
+void setTypeFilter(value)
+void setPlatformFilter(value)
+void setCompletionView(value)
+void clearFilters()
+void clearColumnFilters(keepDomain)
+void applyFilters()
+void calculateScore()
+void buildDashboardProgress()
+void buildRecommendations()
+bool get loading
+String? get error
+double get securityScore
+AppSettings get settings
+Control[] get controls
+Control[] get filteredControls
+DashboardProgress[] get dashboardProgress
+RecommendationResult get recommendations
}
class AppDataService {
+Future~AppData~ loadAppData()
}
class LocalStorageService {
+Future~Map~ loadStatuses()
+Future~Map~ loadExcluded()
+Future~AppSettings?~ loadSettings()
+Future~List~ loadControlOverrides()
+Future~void~ saveStatuses(statuses)
+Future~void~ saveExcluded(excluded)
+Future~void~ saveSettings(settings)
+Future~void~ saveControlOverrides(controls)
+Future~void~ resetAssessment()
}
class ScoringEngine {
+double calculateSecurityScore(controls)
}
class RecommendationEngine {
+RecommendationResult build(controls)
}
AppController --> AppDataService : "loads AppData"
AppController --> LocalStorageService : "persists/restores"
AppController --> ScoringEngine : "scores"
AppController --> RecommendationEngine : "recommendations"
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:8-86](file://lib/services/local_storage_service.dart#L8-L86)
- [scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Performance Considerations
- Asynchronous IO: All data and persistence operations are async; avoid blocking the UI thread.
- Efficient filtering: applyFilters() iterates controls; keep filter sets minimal for large datasets.
- Derived recomputation: _rebuildDerived() recomputes filters, score, progress, and recommendations; batch UI updates via notifyListeners() occur after all derivations.
- Caching: AppDataService caches loaded AppData to avoid repeated asset reads.
- Memory: Controls lists are rebuilt on updates; consider pagination or virtualization in UI for large lists.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Loading failures:
  - loadData() captures exceptions and sets error; observe error getter in UI to display messages.
- Import errors:
  - importControlsJson() throws FormatException for invalid or empty payloads; handle in UI with user-friendly messages.
- Persistence issues:
  - LocalStorageService uses shared preferences; ensure device supports it. Verify keys and JSON encoding.
- Stale state:
  - After resetLocalAssessment(), confirm UI observes loading=false and filteredControls reflects reset.

**Section sources**
- [app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)
- [app_controller.dart:262-272](file://lib/providers/app_controller.dart#L262-L272)
- [local_storage_service.dart:80-84](file://lib/services/local_storage_service.dart#L80-L84)

## Conclusion
AppController centralizes state management for Amani Security Coach, integrating data loading, user assessment persistence, filtering, scoring, and recommendations. Its reactive design enables efficient UI updates, while careful error handling and asynchronous patterns ensure robust operation across platforms.