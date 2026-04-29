# Development Guidelines

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [analysis_options.yaml](file://analysis_options.yaml)
- [README.md](file://README.md)
- [lib/main.dart](file://lib/main.dart)
- [lib/providers/app_controller.dart](file://lib/providers/app_controller.dart)
- [lib/schemas/app_data.dart](file://lib/schemas/app_data.dart)
- [lib/schemas/app_settings.dart](file://lib/schemas/app_settings.dart)
- [lib/schemas/control.dart](file://lib/schemas/control.dart)
- [lib/schemas/learning_path.dart](file://lib/schemas/learning_path.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [lib/screens/shell_screen.dart](file://lib/screens/shell_screen.dart)
- [lib/theme/app_theme.dart](file://lib/theme/app_theme.dart)
- [test/widget_test.dart](file://test/widget_test.dart)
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
9. [Contributing Guidelines](#contributing-guidelines)
10. [Testing Requirements](#testing-requirements)
11. [Debugging Strategies](#debugging-strategies)
12. [Documentation Standards](#documentation-standards)
13. [Cross-Platform Compatibility](#cross-platform-compatibility)
14. [Technology Stack Rationale](#technology-stack-rationale)
15. [Future Development Roadmap](#future-development-roadmap)
16. [Conclusion](#conclusion)

## Introduction
This document provides comprehensive development guidelines for contributors working on the AMANI Security Coach project. It establishes coding standards for Dart/Flutter development, outlines architectural conventions aligned with Clean Architecture, and documents best practices for state management using the Provider pattern. It also covers project conventions for naming, file organization, contribution workflows, debugging, performance optimization, testing, documentation, and cross-platform compatibility.

## Project Structure
The project follows a layered, feature-oriented structure that aligns with Clean Architecture principles. The main directories and their responsibilities are:

- lib/: Core application code
  - engine/: Business logic engines for scoring and recommendations
  - models/: Data models and schemas
  - providers/: State management with Provider pattern
  - screens/: UI shell and screen implementations
  - services/: Data access and persistence services
  - theme/: Theming and design tokens
  - utils/: Utility helpers
  - widgets/: Reusable UI components
- assets/: Static assets (JSON data)
- test/: Widget tests
- android/, ios/, web/, windows/: Platform-specific configurations

```mermaid
graph TB
subgraph "lib/"
subgraph "providers/"
AC["AppController<br/>State management"]
end
subgraph "engine/"
SE["ScoringEngine<br/>Business logic"]
RE["RecommendationEngine<br/>Business logic"]
end
subgraph "services/"
ADS["AppDataService<br/>Data access"]
LSS["LocalStorageService<br/>Persistence"]
end
subgraph "screens/"
SS["ShellScreen<br/>Navigation shell"]
end
subgraph "models/"
AD["AppData<br/>Data schema"]
AS["AppSettings<br/>Settings schema"]
C["Control<br/>Control schema"]
LP["LearningPath<br/>Learning path schema"]
end
subgraph "theme/"
AT["AppTheme<br/>Design tokens & themes"]
end
end
AC --> SE
AC --> RE
AC --> ADS
AC --> LSS
AC --> AD
AC --> AS
AC --> C
AC --> LP
SS --> AC
AT --> AC
```

**Diagram sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [lib/schemas/app_data.dart](file://lib/schemas/app_data.dart)
- [lib/schemas/app_settings.dart](file://lib/schemas/app_settings.dart)
- [lib/schemas/control.dart](file://lib/schemas/control.dart)
- [lib/schemas/learning_path.dart](file://lib/schemas/learning_path.dart)
- [lib/screens/shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

**Section sources**
- [README.md:24-45](file://README.md#L24-L45)
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)

## Core Components
This section documents the core building blocks of the application and their roles in the overall architecture.

- AppController (Provider): Central state manager orchestrating data loading, filtering, scoring, recommendations, and persistence. It exposes getters for derived state and provides methods to mutate state and trigger rebuilds.
- ScoringEngine: Computes security score based on control statuses.
- RecommendationEngine: Builds recommendation categories (critical now, quick wins, next steps).
- AppDataService: Loads application data from assets.
- LocalStorageService: Persists and retrieves user assessments, exclusions, settings, and control overrides.
- AppData/AppSettings/Control/LearningPath: Typed data models representing application state and configuration.
- ShellScreen: Navigation shell with animated transitions and bottom navigation.
- AppTheme: Dark-first theme with design tokens and Material 3 configuration.

**Section sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [lib/schemas/app_data.dart](file://lib/schemas/app_data.dart)
- [lib/schemas/app_settings.dart](file://lib/schemas/app_settings.dart)
- [lib/schemas/control.dart](file://lib/schemas/control.dart)
- [lib/schemas/learning_path.dart](file://lib/schemas/learning_path.dart)
- [lib/screens/shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

## Architecture Overview
The application adheres to Clean Architecture principles with distinct layers:

- Presentation Layer: Screens and widgets consume state from AppController via Provider.
- Domain Layer: Engines encapsulate business logic for scoring and recommendations.
- Data Layer: Services handle data loading and persistence.

```mermaid
graph TB
UI["Screens & Widgets<br/>Presentation"] --> Provider["AppController<br/>Provider"]
Provider --> Engines["Engines<br/>Scoring & Recommendations"]
Provider --> Services["Services<br/>Data Access & Persistence"]
Services --> Models["Models<br/>Data Schemas"]
Provider --> Models
UI --> Theme["AppTheme<br/>Design System"]
```

**Diagram sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [lib/schemas/app_data.dart](file://lib/schemas/app_data.dart)
- [lib/schemas/app_settings.dart](file://lib/schemas/app_settings.dart)
- [lib/schemas/control.dart](file://lib/schemas/control.dart)
- [lib/schemas/learning_path.dart](file://lib/schemas/learning_path.dart)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

## Detailed Component Analysis

### AppController Analysis
AppController is the central state container implementing ChangeNotifier. It manages:
- Loading and error states
- Controls list with effective status/exclusions
- Filters (domain, priority, status, level, effort, complexity, type, platform)
- Completion view modes (all, remaining, completed)
- Derived computations (score, progress, recommendations)
- Persistence of settings, statuses, exclusions, and control overrides
- Import/export of assessment data

```mermaid
classDiagram
class AppController {
-AppDataService _dataService
-LocalStorageService _storage
-ScoringEngine _scoringEngine
-RecommendationEngine _recommendationEngine
-AppData _appData
-Control[] _controls
-Map~String,Control~ _controlOverrides
-Control[] _filteredControls
-DashboardProgress[] _dashboardProgress
-RecommendationResult _recommendations
-double _securityScore
-AppSettings _settings
+loadData()
+updateStatus(id,status)
+toggleExclude(id)
+updateSettings(settings)
+saveControl(control)
+exportControlsJson()
+importControlsJson(raw)
+resetLocalAssessment()
+applyFilters()
+calculateScore()
+buildDashboardProgress()
+buildRecommendations()
-_rebuildDerived()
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
+loadStatuses() Map~String,String~
+loadExcluded() Map~String,bool~
+loadSettings() AppSettings
+loadControlOverrides() Control[]
+saveStatuses(map)
+saveExcluded(map)
+saveSettings(settings)
+saveControlOverrides(list)
+resetAssessment()
}
AppController --> ScoringEngine
AppController --> RecommendationEngine
AppController --> AppDataService
AppController --> LocalStorageService
```

**Diagram sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)

```mermaid
sequenceDiagram
participant UI as "ShellScreen"
participant Provider as "AppController"
participant DataSvc as "AppDataService"
participant Storage as "LocalStorageService"
UI->>Provider : loadData()
Provider->>Provider : set loading=true
Provider->>DataSvc : loadAppData()
DataSvc-->>Provider : AppData
Provider->>Storage : loadStatuses()
Storage-->>Provider : Map<String,String>
Provider->>Storage : loadExcluded()
Storage-->>Provider : Map<String,bool>
Provider->>Storage : loadSettings()
Storage-->>Provider : AppSettings
Provider->>Storage : loadControlOverrides()
Storage-->>Provider : List<Control>
Provider->>Provider : merge data, apply overrides
Provider->>Provider : _rebuildDerived()
Provider-->>UI : notifyListeners()
```

**Diagram sources**
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)

**Section sources**
- [lib/providers/app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

### State Management with Provider Pattern
The application uses Provider for reactive state updates:
- AppController is provided at the root and consumed by screens/widgets.
- Consumers subscribe to specific properties via Consumer or by accessing Provider.of(context).
- notifyListeners() triggers rebuilds for affected subtrees.

```mermaid
sequenceDiagram
participant Root as "AmaniSecurityCoachApp"
participant Provider as "ChangeNotifierProvider<AppController>"
participant Screen as "ShellScreen"
participant Controller as "AppController"
Root->>Provider : create AppController()
Provider->>Controller : loadData()
Controller-->>Provider : notifyListeners()
Provider-->>Screen : rebuild with new state
Screen->>Controller : updateStatus()/toggleExclude()/filters
Controller-->>Provider : notifyListeners()
Provider-->>Screen : rebuild with updated state
```

**Diagram sources**
- [lib/main.dart:20-26](file://lib/main.dart#L20-L26)
- [lib/providers/app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [lib/screens/shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

**Section sources**
- [lib/main.dart:1-60](file://lib/main.dart#L1-L60)
- [lib/providers/app_controller.dart:36-84](file://lib/providers/app_controller.dart#L36-L84)

### Scoring Engine Implementation
The ScoringEngine computes a security score based on control statuses and exclusions. It operates on the current controls list managed by AppController.

```mermaid
flowchart TD
Start(["Start"]) --> GetControls["Get Controls from AppController"]
GetControls --> FilterExcluded["Filter Excluded Controls"]
FilterExcluded --> Compute["Compute Score Based on Status Weights"]
Compute --> SetScore["Set Security Score in AppController"]
SetScore --> End(["End"])
```

**Diagram sources**
- [lib/providers/app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)

**Section sources**
- [lib/providers/app_controller.dart:423-425](file://lib/providers/app_controller.dart#L423-L425)
- [lib/engine/scoring_engine.dart](file://lib/engine/scoring_engine.dart)

### Recommendation Engine Implementation
The RecommendationEngine builds recommendation categories from the current controls list.

```mermaid
flowchart TD
Start(["Start"]) --> GetControls["Get Controls from AppController"]
GetControls --> Build["Build Recommendation Categories"]
Build --> SetRecs["Set Recommendations in AppController"]
SetRecs --> End(["End"])
```

**Diagram sources**
- [lib/providers/app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)

**Section sources**
- [lib/providers/app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)
- [lib/engine/recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)

### Data Services and Persistence
AppDataService loads application data from assets, while LocalStorageService persists user assessments and settings locally.

```mermaid
classDiagram
class AppDataService {
+loadAppData() AppData
}
class LocalStorageService {
+loadStatuses() Map~String,String~
+loadExcluded() Map~String,bool~
+loadSettings() AppSettings
+loadControlOverrides() Control[]
+saveStatuses(map)
+saveExcluded(map)
+saveSettings(settings)
+saveControlOverrides(list)
+resetAssessment()
}
```

**Diagram sources**
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)

**Section sources**
- [lib/services/app_data_service.dart](file://lib/services/app_data_service.dart)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)

### UI Shell and Navigation
ShellScreen implements bottom navigation with animated transitions and routes to five primary screens.

```mermaid
flowchart TD
Init(["Init"]) --> BuildUI["Build Scaffold with AnimatedSwitcher"]
BuildUI --> Nav["NavigationBar with 5 Destinations"]
Nav --> Select["onDestinationSelected(index)"]
Select --> Switch["Switch to Selected Screen"]
Switch --> Animate["Fade + Slide Transition"]
Animate --> Render["Render Screen Content"]
```

**Diagram sources**
- [lib/screens/shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

**Section sources**
- [lib/screens/shell_screen.dart:12-85](file://lib/screens/shell_screen.dart#L12-L85)

### Theming and Design System
AppTheme defines a dark-first design system with color schemes, typography, spacing, and component themes.

```mermaid
classDiagram
class AppTheme {
+amaniDarkTheme(settings) ThemeData
+amaniLightTheme() ThemeData
+design tokens (colors, spacing, typography)
}
```

**Diagram sources**
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

**Section sources**
- [lib/theme/app_theme.dart:1-364](file://lib/theme/app_theme.dart#L1-L364)

## Dependency Analysis
The project uses a focused set of dependencies aligned with Flutter and clean architecture:

- Flutter SDK and localization
- Provider for state management
- Shared preferences for local storage
- Lucide Icons for UI icons

```mermaid
graph TB
App["Amani Security Coach"] --> Flutter["Flutter SDK"]
App --> Provider["Provider ^6.1.0"]
App --> SharedPreferences["shared_preferences ^2.2.0"]
App --> Lucide["lucide_icons ^0.257.0"]
App --> FlutterTest["flutter_test (dev)"]
App --> FlutterLints["flutter_lints ^6.0.0 (dev)"]
```

**Diagram sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)

**Section sources**
- [pubspec.yaml:1-27](file://pubspec.yaml#L1-L27)

## Performance Considerations
- Prefer immutable data structures and copyWith patterns to minimize unnecessary rebuilds.
- Use efficient filtering and derived computations; cache computed results when appropriate.
- Avoid excessive notifyListeners() calls; batch updates when modifying multiple properties.
- Leverage AnimatedSwitcher for smooth transitions without heavy animations.
- Keep asset sizes reasonable; optimize JSON data and images.
- Use lazy loading for large lists and defer expensive computations to background tasks when possible.

## Troubleshooting Guide
Common issues and resolutions:
- State not updating: Ensure notifyListeners() is called after state mutations in AppController.
- Data not persisting: Verify LocalStorageService keys and ensure asynchronous writes complete.
- Theme inconsistencies: Confirm AppTheme is applied at the root and settings are passed correctly.
- Navigation glitches: Check AnimatedSwitcher keys and ensure proper screen routing in ShellScreen.

**Section sources**
- [lib/providers/app_controller.dart:196-228](file://lib/providers/app_controller.dart#L196-L228)
- [lib/services/local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)
- [lib/screens/shell_screen.dart:32-53](file://lib/screens/shell_screen.dart#L32-L53)

## Contributing Guidelines
Workflow for contributions:
- Fork and branch from develop/main
- Make commits atomic and descriptive
- Run analysis and tests before submitting
- Open a Pull Request with a clear description and acceptance criteria
- Address review feedback promptly

Code submission standards:
- Follow Flutter style and lints configured in analysis_options.yaml
- Add unit/widget tests for new features
- Update documentation and README as needed
- Keep PRs focused and small for easier review

**Section sources**
- [analysis_options.yaml:10-33](file://analysis_options.yaml#L10-L33)
- [README.md:16-22](file://README.md#L16-L22)

## Testing Requirements
Testing strategy:
- Widget tests for UI components and screen interactions
- Unit tests for business logic in engines and services
- State tests for AppController methods (mock services where applicable)
- Test coverage targets: >80% for critical paths

```mermaid
graph TB
Tests["Test Suite"] --> Widget["Widget Tests"]
Tests --> Unit["Unit Tests"]
Tests --> State["State Tests"]
Widget --> Screens["Screens & Widgets"]
Unit --> Engines["Engines & Services"]
State --> Provider["Provider Logic"]
```

**Diagram sources**
- [test/widget_test.dart](file://test/widget_test.dart)

**Section sources**
- [test/widget_test.dart](file://test/widget_test.dart)

## Debugging Strategies
Effective debugging techniques:
- Use Flutter DevTools for profiling and inspecting state
- Add targeted logs during state mutations in AppController
- Isolate UI vs. state issues using minimal reproducible examples
- Validate data flow from services to controllers and then to UI
- Test on multiple platforms to catch platform-specific issues

## Documentation Standards
Documentation expectations:
- Document public APIs with clear descriptions and parameter details
- Keep README updated with installation, running, and architecture notes
- Add inline comments for complex logic in engines and controllers
- Maintain diagrams for major flows and state transitions

**Section sources**
- [README.md:1-45](file://README.md#L1-L45)

## Cross-Platform Compatibility
Supported platforms:
- Android, iOS, Web, Windows
- Ensure Material 3 theming works consistently across platforms
- Test navigation and transitions on different screen sizes
- Validate asset loading and localization support

**Section sources**
- [pubspec.yaml:23-27](file://pubspec.yaml#L23-L27)
- [lib/main.dart:38-56](file://lib/main.dart#L38-L56)

## Technology Stack Rationale
- Flutter: Single codebase across mobile, web, and desktop.
- Provider: Simple, reactive state management suitable for this app size.
- shared_preferences: Lightweight local persistence for user settings and assessments.
- Lucide Icons: Consistent, open-source iconography.
- Material 3: Modern UI toolkit with strong theming support.

**Section sources**
- [pubspec.yaml:9-27](file://pubspec.yaml#L9-L27)
- [lib/theme/app_theme.dart:234-364](file://lib/theme/app_theme.dart#L234-L364)

## Future Development Roadmap
Planned enhancements:
- Expand testing coverage and CI pipeline
- Modularize models and services for better maintainability
- Introduce repository abstraction for data layer
- Add analytics and telemetry
- Enhance accessibility and internationalization support

## Conclusion
These guidelines establish a consistent foundation for developing AMANI Security Coach. By following Clean Architecture, Provider state management, and Flutter best practices, contributors can deliver reliable, maintainable features that scale with the project’s growth.