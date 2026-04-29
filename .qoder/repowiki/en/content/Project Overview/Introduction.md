# Introduction

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
- [lib/main.dart](file://lib/main.dart)
- [lib/providers/app_controller.dart](file://lib/providers/app_controller.dart)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/models/control.dart](file://lib/models/control.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/theme/app_theme.dart](file://lib/theme/app_theme.dart)
- [lib/screens/home_screen.dart](file://lib/screens/home_screen.dart)
- [lib/screens/controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
- [lib/screens/dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [lib/screens/shell_screen.dart](file://lib/screens/shell_screen.dart)
- [assets/data/amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [amani-scoring-config.json](file://amani-scoring-config.json)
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
AMANI Security Coach is an Arabic-language, offline-first cybersecurity assessment application built with Flutter. It enables security professionals and organizations to evaluate their cybersecurity posture without relying on backend services or external APIs. The application loads its entire dataset locally from an embedded JSON file, stores user-assessment states and preferences locally, and provides a complete assessment experience entirely on-device.

Key capabilities:
- Displays security controls as interactive cards with localized Arabic content.
- Calculates a security score based on control statuses and risk weights.
- Provides intelligent recommendations prioritized by risk, effort, and urgency.
- Supports filtering by domain, priority, status, level, effort, complexity, type, and platform.
- Offers a dark-first theme with customizable accent and background colors.
- Allows excluding controls from assessment and resetting local states.

The project’s mission is to deliver a reliable, privacy-preserving assessment tool that can be deployed anywhere, even in environments without network connectivity.

**Section sources**
- [README.md:1-45](file://README.md#L1-L45)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Project Structure
The project follows a layered structure:
- Presentation: Screens and widgets under lib/screens and lib/widgets.
- State and orchestration: Provider-based AppController under lib/providers.
- Business logic: ScoringEngine and RecommendationEngine under lib/engine.
- Data model: Control and related models under lib/models.
- Services: AppDataService for loading local JSON and LocalStorageService for preferences and statuses.
- Theming: A centralized theme definition under lib/theme.
- Assets: Local JSON dataset under assets/data.

```mermaid
graph TB
subgraph "Presentation Layer"
HS["HomeScreen"]
CLS["ControlsListScreen"]
DS["DashboardScreen"]
SS["ShellScreen"]
end
subgraph "State & Orchestration"
AC["AppController"]
end
subgraph "Business Logic"
SE["ScoringEngine"]
RE["RecommendationEngine"]
end
subgraph "Data Model"
CTRL["Control"]
end
subgraph "Services"
ADS["AppDataService"]
end
subgraph "Theming"
AT["AppTheme"]
end
subgraph "Assets"
JSON["amani-ui-ready.json"]
end
SS --> HS
SS --> CLS
SS --> DS
HS --> AC
CLS --> AC
DS --> AC
AC --> SE
AC --> RE
AC --> CTRL
AC --> ADS
ADS --> JSON
HS --> AT
CLS --> AT
DS --> AT
```

**Diagram sources**
- [lib/main.dart:10-59](file://lib/main.dart#L10-L59)
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [lib/engine/recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [lib/models/control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [lib/services/app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [assets/data/amani-ui-ready.json:1-120](file://assets/data/amani-ui-ready.json#L1-L120)

**Section sources**
- [README.md:24-45](file://README.md#L24-L45)
- [lib/main.dart:10-59](file://lib/main.dart#L10-L59)
- [lib/providers/app_controller.dart:36-106](file://lib/providers/app_controller.dart#L36-L106)

## Core Components
- AppController: Central state manager that loads data, merges user overrides, applies filters, computes derived metrics (security score, dashboard progress, recommendations), and exposes getters for UI.
- ScoringEngine: Computes the overall security score using risk scores and status multipliers.
- RecommendationEngine: Builds prioritized recommendations based on control attributes and configuration.
- Control model: Rich data model representing each security control with Arabic localization and UI toggles.
- AppDataService: Loads the local JSON dataset and caches it.
- Themes: Dark-first theme with accent/background customization and typography tokens.
- Screens: Home, Controls List, Dashboard, and Settings screens with bottom navigation.

What the app displays and how it works:
- Security controls are presented as cards with localized titles, descriptions, threats, audit steps, and fix steps.
- Users can mark controls as compliant/partial/non-compliant, exclude them from assessment, and filter by multiple criteria.
- The security score is calculated from included controls and their statuses.
- Recommendations are generated to guide immediate actions and next steps.

**Section sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [lib/engine/recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [lib/models/control.dart:18-306](file://lib/models/control.dart#L18-L306)
- [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [lib/screens/home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [lib/screens/controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [lib/screens/dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)
- [lib/screens/shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Architecture Overview
The app is fully offline-first. Data loading and rendering are handled locally, while user preferences and assessment states are persisted locally.

```mermaid
sequenceDiagram
participant App as "AmaniSecurityCoachApp"
participant Shell as "ShellScreen"
participant Home as "HomeScreen"
participant AC as "AppController"
participant ADS as "AppDataService"
participant JSON as "amani-ui-ready.json"
participant SE as "ScoringEngine"
participant RE as "RecommendationEngine"
App->>AC : "runApp(ChangeNotifierProvider)"
AC->>ADS : "loadAppData()"
ADS->>JSON : "rootBundle.loadString()"
JSON-->>ADS : "raw JSON"
ADS-->>AC : "AppData"
AC->>AC : "merge statuses/exclusions/settings"
AC->>SE : "calculateSecurityScore(controls)"
AC->>RE : "build(controls)"
AC-->>Home : "notifyListeners()"
Home-->>Shell : "render bottom nav + screens"
```

**Diagram sources**
- [lib/main.dart:10-59](file://lib/main.dart#L10-L59)
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [assets/data/amani-ui-ready.json:1-120](file://assets/data/amani-ui-ready.json#L1-L120)
- [lib/engine/scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [lib/engine/recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Detailed Component Analysis

### Offline-first Data Loading and Storage
- Local dataset: Loaded via AppDataService from assets/data/amani-ui-ready.json.
- Local storage: User statuses, exclusions, settings, and control overrides are stored locally and merged with base controls.
- No backend or API dependencies; all data and logic remain on-device.

```mermaid
flowchart TD
Start(["App start"]) --> LoadData["AppController.loadData()"]
LoadData --> LoadJSON["AppDataService.loadAppData()"]
LoadJSON --> ParseJSON["Parse JSON to AppData"]
LoadData --> LoadLocal["Load local statuses/exclusions/settings"]
LoadLocal --> Merge["Merge base controls with local overrides"]
Merge --> Rebuild["Rebuild derived state<br/>filters, score, progress, recommendations"]
Rebuild --> UI["Notify UI listeners"]
UI --> End(["Render screens"])
```

**Diagram sources**
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [assets/data/amani-ui-ready.json:1-120](file://assets/data/amani-ui-ready.json#L1-L120)

**Section sources**
- [README.md:41-45](file://README.md#L41-L45)
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

### Security Score Calculation
- The security score is computed as the ratio of achieved risk reduction to total risk across included controls.
- Status multipliers normalize compliance levels to numeric values before aggregation.
- Excluded controls are omitted from both numerator and denominator.

```mermaid
flowchart TD
SStart(["Calculate Security Score"]) --> Filter["Filter out excluded controls"]
Filter --> Loop{"For each included control"}
Loop --> |Yes| Accumulate["Accumulate:<br/>Total risk += riskScore<br/>Achieved += riskScore * statusValue"]
Loop --> |No| Done["Compute: (achieved/totalRisk)*100"]
Done --> SEnd(["Return score"])
```

**Diagram sources**
- [lib/engine/scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [lib/providers/app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)

**Section sources**
- [lib/engine/scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [amani-scoring-config.json:25-30](file://amani-scoring-config.json#L25-L30)

### Intelligent Recommendations
- Recommendations are built from non-compliant, non-excluded controls.
- Priority and effort weights influence recommendation scores.
- The system categorizes recommendations into critical actions and next steps, with reasons derived from risk thresholds.

```mermaid
flowchart TD
RStart(["Build Recommendations"]) --> FilterR["Filter non-compliant and non-excluded controls"]
FilterR --> Score["Compute recommendation score per control"]
Score --> Sort["Sort by score and risk"]
Sort --> Categorize["Categorize:<br/>Critical Now<br/>Next Steps"]
Categorize --> REnd(["Return RecommendationResult"])
```

**Diagram sources**
- [lib/engine/recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [lib/providers/app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)

**Section sources**
- [lib/engine/recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)
- [amani-scoring-config.json:6-7](file://amani-scoring-config.json#L6-L7)

### Filtering, Theming, and Evaluation Exclusions
- Filtering: Domain, priority, status, level, effort, complexity, type, platform, and completion view (all/completed/remaining).
- Theming: Dark-first theme with customizable accent and background colors; RTL layout and Arabic localization.
- Evaluation exclusions: Controls can be excluded from assessment; local overrides persist user-defined statuses and exclusions.

```mermaid
classDiagram
class AppController {
+Control[] controls
+Control[] filteredControls
+double securityScore
+setDomainFilter(value)
+setStatusFilter(value)
+setPriorityFilter(value)
+setLevelFilter(value)
+setEffortFilter(value)
+setComplexityFilter(value)
+setTypeFilter(value)
+setPlatformFilter(value)
+setCompletionView(value)
+toggleExclude(controlId)
+updateStatus(controlId, status)
+applyFilters()
}
class Control {
+String id
+String domain
+String priority
+String userStatus
+bool excluded
+bool effectiveExcluded
+String effectiveStatus
}
AppController --> Control : "manages"
```

**Diagram sources**
- [lib/providers/app_controller.dart:292-382](file://lib/providers/app_controller.dart#L292-L382)
- [lib/providers/app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [lib/models/control.dart:18-105](file://lib/models/control.dart#L18-L105)

**Section sources**
- [lib/providers/app_controller.dart:292-421](file://lib/providers/app_controller.dart#L292-L421)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [lib/screns/controls_list_screen.dart:65-121](file://lib/screns/controls_list_screen.dart#L65-L121)

### Screens and Navigation
- Bottom navigation with five tabs: Home, Controls, Recommendations, Dashboard, Settings.
- Home screen highlights suggested actions, overall score, and domain snapshots.
- Controls list screen provides horizontal filter bar and skeleton loading.
- Dashboard screen shows aggregated statistics and domain progress.

```mermaid
graph TB
Shell["ShellScreen"] --> Home["HomeScreen"]
Shell --> Controls["ControlsListScreen"]
Shell --> Rec["RecommendationsScreen"]
Shell --> Dash["DashboardScreen"]
Shell --> Settings["SettingsScreen"]
Home --> Controls
Home --> Dash
Controls --> Detail["ControlDetailScreen"]
```

**Diagram sources**
- [lib/screns/shell_screen.dart:22-28](file://lib/screns/shell_screen.dart#L22-L28)
- [lib/screns/home_screen.dart:17-162](file://lib/screns/home_screen.dart#L17-L162)
- [lib/screns/controls_list_screen.dart:15-63](file://lib/screns/controls_list_screen.dart#L15-L63)
- [lib/screns/dashboard_screen.dart:13-104](file://lib/screns/dashboard_screen.dart#L13-L104)

**Section sources**
- [lib/screns/shell_screen.dart:12-85](file://lib/screns/shell_screen.dart#L12-L85)
- [lib/screns/home_screen.dart:17-162](file://lib/screns/home_screen.dart#L17-L162)
- [lib/screns/controls_list_screen.dart:15-63](file://lib/screns/controls_list_screen.dart#L15-L63)
- [lib/screns/dashboard_screen.dart:13-104](file://lib/screns/dashboard_screen.dart#L13-L104)

## Dependency Analysis
External dependencies include Flutter SDK, Provider for state management, shared_preferences for local storage, and lucide_icons for UI icons. The app declares the local JSON asset and avoids backend integrations.

```mermaid
graph LR
App["Amani Security Coach"] --> Flutter["Flutter SDK"]
App --> Provider["Provider"]
App --> SharedPreferences["shared_preferences"]
App --> Icons["lucide_icons"]
App --> Material["Material Design"]
App -.-> JSON["assets/data/amani-ui-ready.json"]
```

**Diagram sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)

**Section sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)

## Performance Considerations
- Local JSON parsing and caching minimize latency and avoid network overhead.
- Efficient filtering and derived-state rebuilds reduce recomputation costs.
- UI animations and theme rendering are optimized for smooth interactions on-device.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Data load failures: AppDataService throws a descriptive exception when the local JSON cannot be loaded or parsed. Check the asset path and JSON structure.
- Empty or missing controls: Verify that the JSON contains the expected keys and arrays.
- UI not updating after changes: Ensure AppController notifies listeners after state updates (filters, statuses, exclusions).

**Section sources**
- [lib/services/app_data_service.dart:40-47](file://lib/services/app_data_service.dart#L40-L47)
- [lib/providers/app_controller.dart:188-193](file://lib/providers/app_controller.dart#L188-L193)

## Conclusion
AMANI Security Coach delivers a robust, offline-first cybersecurity assessment experience in Arabic. By combining a rich local dataset, a flexible filtering system, intelligent scoring, and a clean, dark-themed UI, it empowers security professionals to assess and improve organizational posture reliably and privately—without backend dependencies.

[No sources needed since this section summarizes without analyzing specific files]