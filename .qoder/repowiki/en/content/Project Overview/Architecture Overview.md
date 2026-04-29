# Architecture Overview

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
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
This document describes the architecture of AMANI Security Coach as a Flutter application implementing clean architecture with layered separation. The system is organized into:
- Presentation layer: Screens and widgets
- Business logic layer: Controllers and engines
- Data layer: Services and models
- Infrastructure layer: Platform-specific code and asset loading

It explains how JSON assets are loaded via a service, processed by a controller, and rendered into UI screens. It also documents technical decisions such as the Provider pattern for state management, JSON-based data storage, and an offline-first design.

## Project Structure
The application follows a conventional Flutter layout with a clear separation of concerns:
- lib/main.dart initializes the app, sets up localization and themes, and bootstraps the root provider
- lib/providers holds the AppController, which orchestrates state and business logic
- lib/services encapsulates data access and asset loading
- lib/screens define the UI shell and tabbed navigation
- assets/data contains the JSON dataset used for UI-ready data

```mermaid
graph TB
subgraph "Presentation Layer"
Shell["ShellScreen<br/>Bottom navigation and animated transitions"]
end
subgraph "Business Logic Layer"
Controller["AppController<br/>State and orchestration"]
Engines["ScoringEngine<br/>RecommendationEngine"]
end
subgraph "Data Layer"
DataService["AppDataService<br/>Asset loader"]
Storage["LocalStorageService<br/>Preferences/Isolate"]
end
subgraph "Infrastructure Layer"
Flutter["Flutter SDK<br/>Material widgets, localization"]
Assets["JSON Assets<br/>amani-ui-ready.json"]
end
Shell --> Controller
Controller --> Engines
Controller --> DataService
Controller --> Storage
DataService --> Assets
Flutter --> Shell
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Core Components
- AppController: Central state container and orchestrator. It loads data, merges local overrides, applies filters, computes derived metrics, and exposes getters consumed by UI.
- AppDataService: Singleton asset loader that reads and parses the JSON dataset from assets, with caching and trimming utilities.
- ShellScreen: Root screen with bottom navigation and animated transitions, hosting the five primary screens.

Key responsibilities:
- State management: Provider-based ChangeNotifier pattern
- Offline-first: All initial data comes from bundled JSON
- Filtering and derivation: Domain-level progress, status counts, and recommendations
- Persistence: Local overrides and settings persisted via LocalStorageService

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Architecture Overview
Clean architecture layers and their interactions:
- Presentation depends on business logic via AppController
- Business logic depends on data services and models
- Data services depend on infrastructure (Flutter rootBundle) and assets
- UI renders based on AppController’s reactive state

```mermaid
graph TB
UI["Screens<br/>ShellScreen + Tabbed Screens"] --> Controller["AppController"]
Controller --> Engines["Engines<br/>ScoringEngine + RecommendationEngine"]
Controller --> DataSvc["AppDataService"]
Controller --> Storage["LocalStorageService"]
DataSvc --> Assets["Assets Bundle<br/>amani-ui-ready.json"]
UI --> FlutterSDK["Flutter SDK<br/>Material, Localization"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Detailed Component Analysis

### AppController: State Management and Orchestration
Responsibilities:
- Load and merge app data, local statuses, exclusions, and control overrides
- Compute derived state: filtered controls, dashboard progress, security score, recommendations
- Expose getters for UI consumption and filter setters for user-driven filtering
- Persist updates to local storage and notify listeners

```mermaid
classDiagram
class AppController {
+bool loading
+String? error
+double securityScore
+AppSettings settings
+Control[] controls
+Control[] filteredControls
+DashboardProgress[] dashboardProgress
+RecommendationResult recommendations
+Future~void~ loadData()
+Future~void~ updateStatus(id,status)
+Future~void~ toggleExclude(id)
+Future~void~ updateSettings(settings)
+Future~void~ saveControl(control)
+Future~void~ resetLocalAssessment()
+void setDomainFilter(value)
+void setStatusFilter(value)
+void setPriorityFilter(value)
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
}
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

### AppDataService: Asset Loading and Parsing
Responsibilities:
- Load JSON from assets using rootBundle
- Parse and construct AppData model
- Trim whitespace recursively for robust parsing
- Cache parsed data and surface errors with localized messages

```mermaid
sequenceDiagram
participant Controller as "AppController"
participant Service as "AppDataService"
participant Assets as "Asset Bundle"
participant Model as "AppData"
Controller->>Service : loadAppData()
Service->>Assets : rootBundle.loadString(amani-ui-ready.json)
Assets-->>Service : raw JSON
Service->>Service : jsonDecode(raw)
Service->>Service : _trimJson()
Service->>Model : AppData.fromJson(trimmed)
Model-->>Service : AppData
Service-->>Controller : AppData
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

**Section sources**
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)

### ShellScreen: Navigation and Transitions
Responsibilities:
- Hosts bottom navigation with five destinations
- Manages animated transitions between screens
- Serves as the root screen for Home, Controls, Recommendations, Dashboard, and Settings

```mermaid
flowchart TD
Start(["App Start"]) --> InitProvider["Initialize Provider<br/>AppController"]
InitProvider --> BuildApp["Build MaterialApp<br/>Localization, Themes"]
BuildApp --> Shell["Render ShellScreen"]
Shell --> Nav["Bottom Navigation"]
Nav --> Home["HomeScreen"]
Nav --> Controls["ControlsListScreen"]
Nav --> Recom["RecommendationsScreen"]
Nav --> Dash["DashboardScreen"]
Nav --> Settings["SettingsScreen"]
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

**Section sources**
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

### Data Flow: From JSON to UI
End-to-end flow:
- JSON asset is loaded by AppDataService
- AppController merges remote-like data with local overrides and settings
- Derived state (filters, progress, recommendations) is computed
- UI consumes AppController via Provider and rebuilds accordingly

```mermaid
sequenceDiagram
participant UI as "ShellScreen"
participant Controller as "AppController"
participant Service as "AppDataService"
participant Storage as "LocalStorageService"
participant Assets as "amani-ui-ready.json"
UI->>Controller : Consumer rebuild
Controller->>Service : loadAppData()
Service->>Assets : read JSON
Assets-->>Service : JSON payload
Service-->>Controller : AppData
Controller->>Storage : loadStatuses()/loadExcluded()/loadSettings()
Storage-->>Controller : Merged local state
Controller->>Controller : merge + derive state
Controller-->>UI : notifyListeners()
UI-->>UI : rebuild with new state
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

**Section sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

## Dependency Analysis
High-level dependencies:
- Presentation depends on AppController for state
- AppController depends on AppDataService and LocalStorageService
- AppDataService depends on Flutter rootBundle and JSON parsing
- UI depends on Flutter SDK for rendering and Material widgets

```mermaid
graph LR
UI["ShellScreen"] --> Controller["AppController"]
Controller --> DataSvc["AppDataService"]
Controller --> Storage["LocalStorageService"]
DataSvc --> Flutter["Flutter RootBundle"]
UI --> Flutter
```

**Diagram sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

**Section sources**
- [main.dart:10-26](file://lib/main.dart#L10-L26)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

## Performance Considerations
- Offline-first reduces network latency and improves reliability
- JSON trimming and caching minimize parsing overhead
- Reactive state via Provider avoids unnecessary rebuilds when state is unchanged
- Filtering and derived computations are scoped to lists, keeping UI responsive

## Troubleshooting Guide
Common issues and diagnostics:
- JSON parsing failures: AppDataService throws a localized error when the asset cannot be loaded or decoded
- Empty or invalid imports: AppController validates imported JSON and rejects empty control sets
- State not updating: Ensure notifyListeners() is called after mutating state in AppController
- Localization and theme: Verify locales and dark theme setup in main bootstrap

**Section sources**
- [app_data_service.dart:20-27](file://lib/services/app_data_service.dart#L20-L27)
- [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280)
- [main.dart:38-56](file://lib/main.dart#L38-L56)

## Conclusion
AMANI Security Coach employs a clean architecture with clear separation between presentation, business logic, data, and infrastructure layers. The Provider pattern enables reactive UI updates, JSON-based assets support offline-first usage, and the AppController centralizes orchestration of data, filtering, and derived state. The ShellScreen provides a cohesive navigation experience, while AppDataService and LocalStorageService handle asset loading and persistence respectively.