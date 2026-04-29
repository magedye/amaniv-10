# Project Overview

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
- [lib/main.dart](file://lib/main.dart)
- [lib/providers/app_controller.dart](file://lib/providers/app_controller.dart)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [lib/models/app_data.dart](file://lib/models/app_data.dart)
- [lib/models/control.dart](file://lib/models/control.dart)
- [lib/models/app_settings.dart](file://lib/models/app_settings.dart)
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
10. [Appendices](#appendices)

## Introduction
AMANI Security Coach is an Arabic-language, offline-first cybersecurity assessment application built with Flutter. It enables security professionals and organizations to evaluate and improve security posture using a curated set of controls organized by security domains and control types. The application:
- Operates entirely offline with no backend or external APIs
- Loads security controls from a local JSON asset
- Persists user assessment state locally via SharedPreferences
- Computes a Security Score and generates actionable recommendations
- Supports filtering, theming, and localization for Arabic and English

This overview explains the project’s purpose, architecture, data model, and usage patterns for both beginners and experienced developers.

## Project Structure
The project follows a layered Flutter architecture:
- Entry point initializes the app, theme, and localization
- Provider-based state management coordinates data loading, filtering, scoring, and recommendations
- Engines encapsulate scoring and recommendation logic
- Services handle asset loading and local persistence
- Models define the data structures for controls, settings, and derived app data
- Screens implement the UI with bottom navigation and animated transitions

```mermaid
graph TB
subgraph "App Layer"
Main["lib/main.dart"]
Shell["lib/screens/shell_screen.dart"]
end
subgraph "State & Business Logic"
Provider["lib/providers/app_controller.dart"]
ScoreEngine["lib/engine/scoring_engine.dart"]
RecEngine["lib/engine/recommendation_engine.dart"]
end
subgraph "Data Access"
DataService["lib/services/app_data_service.dart"]
Storage["lib/services/local_storage_service.dart"]
end
subgraph "Models"
AppDataModel["lib/models/app_data.dart"]
ControlModel["lib/models/control.dart"]
SettingsModel["lib/models/app_settings.dart"]
end
subgraph "Assets"
JSON["assets/data/amani-ui-ready.json"]
Config["amani-scoring-config.json"]
end
Main --> Shell
Shell --> Provider
Provider --> DataService
Provider --> Storage
Provider --> ScoreEngine
Provider --> RecEngine
DataService --> JSON
Provider --> AppDataModel
AppDataModel --> ControlModel
Provider --> SettingsModel
Storage --> SettingsModel
Storage --> ControlModel
```

**Diagram sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/screens/shell_screen.dart:1-85](file://lib/screens/shell_screen.dart#L1-L85)
- [lib/providers/app_controller.dart:1-481](file://lib/providers/app_controller.dart#L1-L481)
- [lib/engine/scoring_engine.dart:1-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [lib/engine/recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)
- [lib/services/app_data_service.dart:1-47](file://lib/services/app_data_service.dart#L1-L47)
- [lib/services/local_storage_service.dart:1-86](file://lib/services/local_storage_service.dart#L1-L86)
- [lib/models/app_data.dart:1-75](file://lib/models/app_data.dart#L1-L75)
- [lib/models/control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [lib/models/app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)
- [amani-scoring-config.json:1-42](file://amani-scoring-config.json#L1-L42)

**Section sources**
- [README.md:1-45](file://README.md#L1-L45)
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/screens/shell_screen.dart:1-85](file://lib/screens/shell_screen.dart#L1-L85)

## Core Components
- App entry and theme: Initializes RTL layout, localization, dark theme, and shell navigation
- AppController: Central state manager orchestrating data loading, filtering, scoring, and recommendations
- Engines: ScoringEngine computes Security Score; RecommendationEngine builds prioritized recommendations
- Services: AppDataService loads controls from assets; LocalStorageService persists user state
- Models: AppData aggregates dashboard, settings, learning paths, and controls; Control captures assessment metadata; AppSettings manages UI and display preferences
- Screens: ShellScreen provides tabbed navigation among Home, Controls, Recommendations, Dashboard, and Settings

Key capabilities:
- Load and merge base controls with user overrides and exclusions
- Compute Security Score from risk scores and status values
- Build recommendations by priority and effort/risk ratio
- Filter controls by domain, priority, status, level, effort, complexity, type, and platform
- Persist user assessments and settings locally

**Section sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/providers/app_controller.dart:1-481](file://lib/providers/app_controller.dart#L1-L481)
- [lib/engine/scoring_engine.dart:1-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [lib/engine/recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)
- [lib/services/app_data_service.dart:1-47](file://lib/services/app_data_service.dart#L1-L47)
- [lib/services/local_storage_service.dart:1-86](file://lib/services/local_storage_service.dart#L1-L86)
- [lib/models/app_data.dart:1-75](file://lib/models/app_data.dart#L1-L75)
- [lib/models/control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [lib/models/app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)
- [lib/screens/shell_screen.dart:1-85](file://lib/screens/shell_screen.dart#L1-L85)

## Architecture Overview
AMANI Security Coach is an offline-first Flutter app with a clean separation of concerns:
- Offline-first: All data is bundled locally; no network calls
- Asset-driven: Controls and settings are loaded from a JSON asset
- Local persistence: User statuses, exclusions, and settings stored via SharedPreferences
- Reactive state: Provider notifies UI of changes across filters, scoring, and recommendations
- Engine-driven logic: Scoring and recommendations computed independently for testability

```mermaid
sequenceDiagram
participant User as "User"
participant UI as "ShellScreen"
participant Provider as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
participant Engine as "ScoringEngine"
User->>UI : Open app
UI->>Provider : runApp() with ChangeNotifierProvider
Provider->>DataSvc : loadAppData()
DataSvc-->>Provider : AppData (controls, settings)
Provider->>Storage : loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()
Storage-->>Provider : Merged user state
Provider->>Provider : Merge base controls with user overrides/exclusions
Provider->>Engine : calculateSecurityScore(controls)
Engine-->>Provider : securityScore
Provider-->>UI : Notify listeners (filters, progress, recommendations)
UI-->>User : Render dashboard, controls, recommendations
```

**Diagram sources**
- [lib/main.dart:10-26](file://lib/main.dart#L10-L26)
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [lib/services/local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [lib/engine/scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

## Detailed Component Analysis

### AppController: State Orchestration
Responsibilities:
- Load base AppData from assets and merge with user-assessed statuses, exclusions, and settings
- Apply filters and derive filtered controls, dashboard progress, and recommendations
- Compute Security Score and rebuild derived state after updates
- Persist user actions and settings locally

Key flows:
- loadData(): fetches AppData, user state, and control overrides; merges and normalizes effective status/exclusions
- updateStatus()/toggleExclude(): update local state and persist changes
- applyFilters(): filter controls by domain, completion view, priority, status, level, effort, complexity, type, and platform
- calculateScore(): delegates to ScoringEngine
- buildRecommendations(): delegates to RecommendationEngine

```mermaid
classDiagram
class AppController {
+bool loading
+String? error
+double securityScore
+Control[] controls
+Control[] filteredControls
+DashboardProgress[] dashboardProgress
+RecommendationResult recommendations
+Future~void~ loadData()
+Future~void~ updateStatus(id,status)
+Future~void~ toggleExclude(id)
+Future~void~ updateSettings(AppSettings)
+Future~void~ saveControl(Control)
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
+void applyFilters()
+void calculateScore()
+void buildDashboardProgress()
+void buildRecommendations()
}
class ScoringEngine {
+double calculateSecurityScore(Control[])
}
class RecommendationEngine {
+RecommendationResult build(Control[])
}
AppController --> ScoringEngine : "uses"
AppController --> RecommendationEngine : "uses"
```

**Diagram sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L3-L27)
- [lib/engine/recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L30-L98)

**Section sources**
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/providers/app_controller.dart:196-228](file://lib/providers/app_controller.dart#L196-L228)
- [lib/providers/app_controller.dart:223-290](file://lib/providers/app_controller.dart#L223-L290)
- [lib/providers/app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [lib/providers/app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

### ScoringEngine: Security Score Calculation
- Computes a normalized Security Score from risk scores weighted by effective status values
- Excludes controls marked as excluded
- Uses predefined status values for compliant/partial/non-compliant/not_assessed

```mermaid
flowchart TD
Start(["calculateSecurityScore"]) --> Init["Initialize totalRisk=0, achieved=0"]
Init --> Iterate["For each included control"]
Iterate --> Risk["risk = control.riskScore"]
Risk --> StatusVal["statusValue = statusValues[effectiveStatus]"]
StatusVal --> Sum["achieved += risk * statusValue<br/>totalRisk += risk"]
Sum --> Next{"More controls?"}
Next --> |Yes| Iterate
Next --> |No| Calc["If totalRisk==0 return 0 else (achieved/totalRisk)*100"]
Calc --> End(["Return score"])
```

**Diagram sources**
- [lib/engine/scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

**Section sources**
- [lib/engine/scoring_engine.dart:3-27](file://lib/engine/scoring_engine.dart#L1-L27)
- [amani-scoring-config.json:25-30](file://amani-scoring-config.json#L25-L30)

### RecommendationEngine: Recommendations Logic
- Builds recommendations excluding compliant and excluded controls
- Scores items by priority and effort/risk ratio, with fallback to recommendationScore if present
- Sorts by score and risk score, then slices top results for critical and next steps
- Generates localized reasons based on risk thresholds

```mermaid
flowchart TD
Start(["build(controls)"]) --> Filter["Filter non-compliant and non-excluded"]
Filter --> Score["Compute score per control"]
Score --> Sort["Sort by score desc, then riskScore desc"]
Sort --> Slice["Take top N per category"]
Slice --> Result["Return RecommendationResult"]
```

**Diagram sources**
- [lib/engine/recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [lib/engine/recommendation_engine.dart:78-96](file://lib/engine/recommendation_engine.dart#L78-L96)

**Section sources**
- [lib/engine/recommendation_engine.dart:15-28](file://lib/engine/recommendation_engine.dart#L15-L28)
- [lib/engine/recommendation_engine.dart:30-98](file://lib/engine/recommendation_engine.dart#L1-L98)

### AppDataService and LocalStorageService: Data Access
- AppDataService loads AppData from assets and caches it; trims keys/values for robustness
- LocalStorageService persists and retrieves user statuses, exclusions, settings, and control overrides using SharedPreferences

```mermaid
sequenceDiagram
participant Provider as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
Provider->>DataSvc : loadAppData()
DataSvc-->>Provider : AppData (controls, settings)
Provider->>Storage : loadStatuses(), loadExcluded(), loadSettings(), loadControlOverrides()
Storage-->>Provider : Merged user state
Provider->>Storage : saveStatuses(), saveExcluded(), saveSettings(), saveControlOverrides()
```

**Diagram sources**
- [lib/services/app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [lib/services/local_storage_service.dart:17-78](file://lib/services/local_storage_service.dart#L17-L78)

**Section sources**
- [lib/services/app_data_service.dart:1-47](file://lib/services/app_data_service.dart#L1-L47)
- [lib/services/local_storage_service.dart:1-86](file://lib/services/local_storage_service.dart#L1-L86)

### Models: Data Structures
- AppData: aggregates dashboard metrics, settings, learning paths, standalone controls, starter pack, beginner path, UX labels, and summary
- Control: comprehensive security control with metadata, multilingual fields, UX flags, and effective status/exclusion logic
- AppSettings: theme mode, language, visibility toggles for UI columns and content, and color customization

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
+bool excluded
+double? recommendationScore
+String uxLabel
+ControlUi ui
+String effectiveStatus
+bool effectiveExcluded
}
class AppSettings {
+String theme
+String language
+bool showRiskScore
+bool showTags
+bool showThreats
+bool showAuditSteps
+bool showFixSteps
+Map~String,dynamic~ toJson()
}
AppData --> Control : "contains"
AppData --> AppSettings : "contains"
```

**Diagram sources**
- [lib/models/app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [lib/models/control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [lib/models/app_settings.dart:3-106](file://lib/models/app_settings.dart#L3-L106)

**Section sources**
- [lib/models/app_data.dart:1-75](file://lib/models/app_data.dart#L1-L75)
- [lib/models/control.dart:1-306](file://lib/models/control.dart#L1-L306)
- [lib/models/app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)

### Screens: Navigation and UX
- ShellScreen implements bottom navigation with animated transitions and five primary views: Home, Controls, Recommendations, Dashboard, Settings
- Localization and RTL directionality are configured at the app level

```mermaid
graph LR
Home["HomeScreen"] --- Controls["ControlsListScreen"]
Controls --- Rec["RecommendationsScreen"]
Rec --- Dash["DashboardScreen"]
Dash --- Settings["SettingsScreen"]
Settings --- Home
```

**Diagram sources**
- [lib/screens/shell_screen.dart:22-82](file://lib/screens/shell_screen.dart#L22-L82)
- [lib/main.dart:33-58](file://lib/main.dart#L33-L58)

**Section sources**
- [lib/screens/shell_screen.dart:1-85](file://lib/screens/shell_screen.dart#L1-L85)
- [lib/main.dart:28-59](file://lib/main.dart#L28-L59)

## Dependency Analysis
External dependencies and assets:
- Flutter SDK and Material/Widgets/Localization
- Provider for reactive state management
- shared_preferences for local persistence
- lucide_icons for UI icons
- assets/data/amani-ui-ready.json for controls and settings
- amani-scoring-config.json for scoring formula weights and filters

```mermaid
graph TB
App["amani_security_coach (pubspec.yaml)"]
Flutter["flutter (sdk)"]
Localizations["flutter_localizations (sdk)"]
Provider["provider ^6.1.0"]
SPrefs["shared_preferences ^2.2.0"]
Icons["lucide_icons ^0.257.0"]
JSON["assets/data/amani-ui-ready.json"]
Config["amani-scoring-config.json"]
App --> Flutter
App --> Localizations
App --> Provider
App --> SPrefs
App --> Icons
App -.-> JSON
App -.-> Config
```

**Diagram sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)
- [assets/data/amani-ui-ready.json:1-800](file://assets/data/amani-ui-ready.json#L1-L800)
- [amani-scoring-config.json:1-42](file://amani-scoring-config.json#L1-L42)

**Section sources**
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Performance Considerations
- Asset caching: AppDataService caches parsed AppData to avoid repeated decoding
- Efficient filtering: Filters are applied in-memory on the merged control list; keep control count reasonable for large datasets
- Minimal recomputation: Derived state (score, progress, recommendations) is recalculated only when inputs change
- UI updates: Provider notifies listeners selectively to minimize rebuilds

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Asset load failures: AppDataService throws a descriptive exception if the JSON is malformed or missing; verify asset path and structure
- Local storage corruption: LocalStorageService decodes stored JSON safely; invalid entries are ignored and treated as empty
- Status normalization: Effective status defaults to non-compliant for not_assessed or empty values
- Reset assessment: Use resetLocalAssessment to clear user statuses and exclusions

**Section sources**
- [lib/services/app_data_service.dart:20-27](file://lib/services/app_data_service.dart#L20-L27)
- [lib/services/local_storage_service.dart:17-55](file://lib/services/local_storage_service.dart#L17-L55)
- [lib/models/control.dart:293-297](file://lib/models/control.dart#L293-L297)
- [lib/providers/app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)

## Conclusion
AMANI Security Coach delivers a robust, offline-first cybersecurity assessment experience tailored for Arabic-speaking users. Its modular architecture, JSON-backed data model, and engine-driven scoring and recommendations make it suitable for both security practitioners and organizations seeking a portable, configurable evaluation tool. The app’s design supports extensibility, maintainability, and clear separation of concerns across layers.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Security Domains and Controls Overview
The dataset organizes controls across multiple domains (apps, communication, data, devices, human, identity, incident_response, network, physical) with metadata for platform environments, control types, priorities, effort, and complexity. Users can filter by domain and other attributes to tailor assessments.

**Section sources**
- [assets/data/amani-ui-ready.json:4-50](file://assets/data/amani-ui-ready.json#L4-L50)

### Scoring Configuration
The scoring configuration defines formulas and weights for risk, priority, and recommendation calculations, and enumerates filterable fields for UI and queries.

**Section sources**
- [amani-scoring-config.json:1-42](file://amani-scoring-config.json#L1-L42)

### Usage Patterns for Security Professionals and Organizations
- Conduct baseline assessments: Load controls, review domains, and mark statuses to compute Security Score
- Focus on high impact: Use recommendations to prioritize critical and quick-win controls
- Customize views: Toggle UI columns and filters to align with organizational needs
- Export/import: Export current assessment state for sharing or archival; import to resume work
- Compliance tracking: Use dashboard progress to monitor completion rates per domain

**Section sources**
- [lib/providers/app_controller.dart:249-280](file://lib/providers/app_controller.dart#L249-L280)
- [lib/providers/app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290)
- [lib/models/app_settings.dart:26-44](file://lib/models/app_settings.dart#L26-L44)