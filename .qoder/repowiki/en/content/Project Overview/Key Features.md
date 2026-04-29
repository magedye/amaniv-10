# Key Features

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [control.dart](file://lib/models/control.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [dashboard_data.dart](file://lib/models/dashboard_data.dart)
- [home_screen.dart](file://lib/screns/home_screen.dart)
- [settings_screen.dart](file://lib/screns/settings_screen.dart)
- [domain_controls_screen.dart](file://lib/screns/domain_controls_screen.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Feature Analysis](#detailed-feature-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Troubleshooting Guide](#troubleshooting-guide)
9. [Conclusion](#conclusion)

## Introduction
This document details the key features of AMANI Security Coach, focusing on:
- Security assessment engine with 144 controls across nine domains
- Intelligent recommendation system with priority-based scoring
- Progress tracking dashboard with real-time metrics
- Arabic RTL interface with a cyberpunk dark theme
- Offline-first architecture with local data persistence
- Dynamic filtering and sorting capabilities
- Theme customization system

Each feature is explained with practical examples of how it enhances user experience and supports cybersecurity assessment workflows.

## Project Structure
The application follows a layered architecture:
- UI layer: Screens and widgets
- Provider/controller: Central state management and orchestration
- Engine: Business logic for scoring and recommendations
- Services: Data loading and persistence
- Models: Strongly typed data structures
- Assets: Local JSON dataset and theme definitions

```mermaid
graph TB
UI["Screens and Widgets"] --> Controller["AppController"]
Controller --> Engines["ScoringEngine<br/>RecommendationEngine"]
Controller --> Services["AppDataService<br/>LocalStorageService"]
Services --> Assets["amani-ui-ready.json"]
Controller --> Models["Control<br/>AppData<br/>DashboardData"]
UI --> Theme["Theme and Styles"]
```

**Diagram sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)
- [app_data_service.dart:1-46](file://lib/services/app_data_service.dart#L1-L46)
- [local_storage_service.dart:1-86](file://lib/services/local_storage_service.dart#L1-L86)
- [control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [app_data.dart:1-44](file://lib/models/app_data.dart#L1-L44)
- [dashboard_data.dart:1-53](file://lib/models/dashboard_data.dart#L1-L53)
- [app_theme.dart:1-364](file://lib/theme/app_theme.dart#L1-L364)

**Section sources**
- [main.dart:1-60](file://lib/main.dart#L1-L60)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Core Components
- AppController: Loads data, merges local overrides, applies filters, computes derived metrics, and exposes recommendations.
- ScoringEngine: Computes a security score based on risk scores and compliance status.
- RecommendationEngine: Builds prioritized recommendations using weights and UX labels.
- LocalStorageService: Persists user statuses, exclusions, settings, and control overrides.
- AppDataService: Loads the local dataset from assets.
- Models: Control, AppData, DashboardData define the assessment data contract.
- Theme: Defines a cyberpunk dark theme with customizable accents and backgrounds.

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)
- [local_storage_service.dart:1-86](file://lib/services/local_storage_service.dart#L1-L86)
- [app_data_service.dart:1-46](file://lib/services/app_data_service.dart#L1-L46)
- [control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [app_data.dart:1-44](file://lib/models/app_data.dart#L1-L44)
- [dashboard_data.dart:1-53](file://lib/models/dashboard_data.dart#L1-L53)
- [app_theme.dart:1-364](file://lib/theme/app_theme.dart#L1-L364)

## Architecture Overview
The app initializes the app shell, sets up localization and directionality, and wires the controller to the UI. Data is loaded from assets, merged with local preferences, and exposed to screens for rendering and interaction.

```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Shell as "ShellScreen"
participant Controller as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
App->>Shell : "Render home"
Shell->>Controller : "loadData()"
Controller->>DataSvc : "loadAppData()"
DataSvc-->>Controller : "AppData"
Controller->>Storage : "loadStatuses()/loadExcluded()/loadSettings()/loadControlOverrides()"
Storage-->>Controller : "Local overrides"
Controller->>Controller : "Merge and rebuild derived state"
Controller-->>Shell : "Notify listeners"
Shell-->>User : "Display dashboard and controls"
```

**Diagram sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)

## Detailed Feature Analysis

### Security Assessment Engine (144 controls across 9 domains)
- Dataset: The asset defines dashboard totals and domain breakdowns, and includes control metadata such as domain, priority, effort, complexity, risk score, and UX labels.
- Control model: Supports localized titles, threats, audit steps, and fix steps; tracks effective status and exclusion flags.
- Derived metrics: The controller groups controls by domain, excludes flagged items, and computes completion rates per domain.

Practical example:
- A user opens the dashboard and sees nine domains with completion percentages. Selecting a domain filters the list to controls within that domain, enabling targeted assessments.

**Section sources**
- [amani-ui-ready.json:1-120](file://assets/data/amani-ui-ready.json#L1-L120)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [app_controller.dart:427-457](file://lib/providers/app_controller.dart#L427-L457)
- [dashboard_data.dart:1-53](file://lib/models/dashboard_data.dart#L1-L53)

### Intelligent Recommendation System (priority-based scoring)
- Scoring logic: Uses priority and effort weights combined with risk scores to compute recommendation scores. Controls with explicit recommendation scores use those values.
- Categorization: Filters non-compliant, non-excluded controls and sorts by score and risk score. Produces critical-now, quick-wins, and next-steps lists.

Practical example:
- The recommendations screen surfaces critical controls first, followed by high-priority actions, helping users focus on impactful remediation quickly.

```mermaid
flowchart TD
Start(["Build Recommendations"]) --> Filter["Filter non-compliant and non-excluded controls"]
Filter --> Score["Compute recommendation score<br/>using priority/effort/risk"]
Score --> Sort["Sort by score, then risk score"]
Sort --> GroupCritical["Select top critical-now"]
Sort --> GroupNext["Select top high priority next steps"]
GroupCritical --> Output["Return RecommendationResult"]
GroupNext --> Output
```

**Diagram sources**
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [recommendation_engine.dart:78-96](file://lib/engine/recommendation_engine.dart#L78-L96)

**Section sources**
- [recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)
- [app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)

### Progress Tracking Dashboard (real-time metrics)
- Metrics: Overall security score, domain completion rates, and status distribution (compliant, partial, non-compliant, excluded).
- Rendering: Home screen displays an overall score card, progress summary, and domain snapshot with gradient bars indicating completion tiers.

Practical example:
- Users can instantly see their overall security posture and drill down into under-performing domains to take action.

```mermaid
sequenceDiagram
participant Controller as "AppController"
participant Scoring as "ScoringEngine"
participant UI as "HomeScreen"
Controller->>Scoring : "calculateSecurityScore(controls)"
Scoring-->>Controller : "securityScore"
Controller->>Controller : "buildDashboardProgress()"
Controller-->>UI : "Notify listeners"
UI-->>User : "Show score and domain progress"
```

**Diagram sources**
- [app_controller.dart:423-461](file://lib/providers/app_controller.dart#L423-L461)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [home_screen.dart:200-488](file://lib/screns/home_screen.dart#L200-L488)

**Section sources**
- [app_controller.dart:423-461](file://lib/providers/app_controller.dart#L423-L461)
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [home_screen.dart:200-488](file://lib/screns/home_screen.dart#L200-L488)

### Arabic RTL Interface with Cyberpunk Dark Theme
- Localization: The app sets the locale to Arabic and configures Material localizations delegates.
- Directionality: Wraps the app with right-to-left layout semantics.
- Theme: Implements a dark-first theme with cyber accents, glows, gradients, and typography tokens. Settings support theme mode and customizable accent/background colors.

Practical example:
- Users see Arabic labels and RTL layout, with a cohesive cyberpunk aesthetic that highlights actionable items and status.

**Section sources**
- [main.dart:31-59](file://lib/main.dart#L31-L59)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [settings_screen.dart:14-95](file://lib/screns/settings_screen.dart#L14-L95)

### Offline-First Architecture with Local Data Persistence
- Asset loading: AppDataService loads the dataset from assets with caching.
- Local persistence: LocalStorageService persists user statuses, exclusions, settings, and control overrides using shared preferences.
- Assessment lifecycle: On load, the controller merges remote data with local overrides, saves updates locally, and recalculates derived state.

Practical example:
- Users can assess controls and track progress without network connectivity, with data persisting across sessions.

```mermaid
classDiagram
class AppController {
+loadData()
+updateStatus()
+toggleExclude()
+updateSettings()
+applyFilters()
+calculateScore()
+buildDashboardProgress()
+buildRecommendations()
}
class AppDataService {
+loadAppData()
}
class LocalStorageService {
+loadStatuses()
+loadExcluded()
+loadSettings()
+saveStatuses()
+saveExcluded()
+saveSettings()
}
class Control {
+effectiveStatus
+effectiveExcluded
}
AppController --> AppDataService : "loads data"
AppController --> LocalStorageService : "persists state"
AppController --> Control : "manages list"
```

**Diagram sources**
- [app_controller.dart:148-290](file://lib/providers/app_controller.dart#L148-L290)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:17-84](file://lib/services/local_storage_service.dart#L17-L84)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

**Section sources**
- [app_data_service.dart:1-46](file://lib/services/app_data_service.dart#L1-L46)
- [local_storage_service.dart:1-86](file://lib/services/local_storage_service.dart#L1-L86)
- [app_controller.dart:148-290](file://lib/providers/app_controller.dart#L148-L290)

### Dynamic Filtering and Sorting
- Filters: Domain, priority, status, level, effort, complexity, type, platform, and completion view (all/completed/remaining).
- Implementation: A single filter pipeline checks each criterion and rebuilds the filtered list. Sorting is implicit via recommendation ordering and UI lists.
- UI integration: Domain controls screen exposes filter menus mapped to controller setters.

Practical example:
- Users can narrow controls to “remaining” or “completed,” filter by priority, and sort by risk score within recommendations.

**Section sources**
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [domain_controls_screen.dart:228-267](file://lib/screns/domain_controls_screen.dart#L228-L267)

### Theme Customization System
- Settings: Users can switch theme mode (system/light/dark), select accent and background colors, and toggle visibility options.
- Theme generation: The theme adapts dynamically to user-selected colors while preserving contrast and readability.
- Persistence: Changes are saved to local storage and applied immediately.

Practical example:
- Users personalize the interface to match their preferences while maintaining the cyberpunk aesthetic.

**Section sources**
- [settings_screen.dart:14-95](file://lib/screns/settings_screen.dart#L14-L95)
- [app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [local_storage_service.dart:67-70](file://lib/services/local_storage_service.dart#L67-L70)

## Dependency Analysis
The app’s dependencies emphasize a clean separation of concerns:
- UI depends on AppController for state and data.
- AppController orchestrates engines, services, and models.
- Services depend on shared_preferences for persistence and Flutter’s root bundle for assets.
- Models encapsulate data contracts and normalization logic.

```mermaid
graph LR
UI["UI Screens"] --> Controller["AppController"]
Controller --> Engines["Engines"]
Controller --> Services["Services"]
Services --> SP["shared_preferences"]
Services --> Bundle["Asset Bundle"]
Controller --> Models["Models"]
```

**Diagram sources**
- [pubspec.yaml:9-26](file://pubspec.yaml#L9-L26)
- [app_controller.dart:36-41](file://lib/providers/app_controller.dart#L36-L41)
- [local_storage_service.dart:3-6](file://lib/services/local_storage_service.dart#L3-L6)
- [app_data_service.dart:3-3](file://lib/services/app_data_service.dart#L3-L3)

**Section sources**
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Performance Considerations
- Efficient filtering: Single-pass filter pipeline with early exits minimizes recomputation.
- Memoization: AppDataService caches loaded data to avoid repeated asset reads.
- Minimal rebuilds: Derived state recomputed only when inputs change; listeners notified after batch updates.
- UI responsiveness: Large datasets are paginated and virtualized in list screens; heavy computations offloaded from the UI thread.

## Troubleshooting Guide
- Data load failures: AppDataService throws a descriptive exception when asset parsing fails; ensure the asset exists and is valid JSON.
- Local storage corruption: If persisted JSON is malformed, the app gracefully falls back to defaults; users can reset assessment data to recover.
- Filter anomalies: Verify filter values align with control metadata; empty or mismatched values will exclude unexpected items.

**Section sources**
- [app_data_service.dart:20-27](file://lib/services/app_data_service.dart#L20-L27)
- [local_storage_service.dart:80-84](file://lib/services/local_storage_service.dart#L80-L84)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

## Conclusion
AMANI Security Coach delivers a comprehensive, offline-first cybersecurity assessment experience. Its modular architecture, robust data models, and intuitive UI enable users to efficiently manage 144 controls across nine domains, receive prioritized recommendations, monitor progress in real time, and tailor the interface to their needs—all with an immersive Arabic RTL cyberpunk theme.