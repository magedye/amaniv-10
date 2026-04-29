# Screen Architecture

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [settings_screen.dart](file://lib/screens/settings_screen.dart)
- [control_detail_screen.dart](file://lib/screens/control_detail_screen.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [app_formatters.dart](file://lib/utils/app_formatters.dart)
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
This document describes the screen architecture and navigation system of the application. The ShellScreen serves as the main container with a five-tab bottom navigation and animated transitions powered by AnimatedSwitcher. The five screens are:
- HomeScreen: overview and suggestions
- ControlsListScreen: detailed assessment
- RecommendationsScreen: action items
- DashboardScreen: progress monitoring
- SettingsScreen: customization

The document explains the animated transition system, screen lifecycle management, state preservation, navigation patterns, and responsive design considerations across platforms.

## Project Structure
The application follows a feature-based structure under lib/, with dedicated folders for screens, providers, models, services, theme, utils, and widgets. The entry point initializes the app with a global state controller and sets ShellScreen as the home screen.

```mermaid
graph TB
Main["lib/main.dart<br/>App bootstrap"] --> Shell["lib/screens/shell_screen.dart<br/>ShellScreen"]
Shell --> Home["lib/screens/home_screen.dart<br/>HomeScreen"]
Shell --> Controls["lib/screens/controls_list_screen.dart<br/>ControlsListScreen"]
Shell --> Recomms["lib/screens/recommendations_screen.dart<br/>RecommendationsScreen"]
Shell --> Dash["lib/screens/dashboard_screen.dart<br/>DashboardScreen"]
Shell --> Settings["lib/screens/settings_screen.dart<br/>SettingsScreen"]
Controls --> Detail["lib/screens/control_detail_screen.dart<br/>ControlDetailScreen"]
Home --> Detail
Settings --> Detail
Main --> Provider["lib/providers/app_controller.dart<br/>AppController"]
Main --> Theme["lib/theme/app_theme.dart<br/>Themes & tokens"]
Main --> Models["lib/models/app_settings.dart<br/>AppSettings"]
Main --> Utils["lib/utils/app_formatters.dart<br/>Arabic formatters"]
Home --> Widgets["lib/widgets/control_card.dart<br/>ControlCard"]
```

**Diagram sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [recommendations_screen.dart:15-56](file://lib/screens/recommendations_screen.dart#L15-L56)
- [dashboard_screen.dart:13-103](file://lib/screens/dashboard_screen.dart#L13-L103)
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [control_detail_screen.dart:14-221](file://lib/screens/control_detail_screen.dart#L14-L221)
- [app_controller.dart:36-480](file://lib/providers/app_controller.dart#L36-L480)
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [app_formatters.dart:3-156](file://lib/utils/app_formatters.dart#L3-L156)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)

**Section sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)

## Core Components
- ShellScreen: Hosts the five-tab bottom navigation and manages the current tab index. It wraps the active screen with AnimatedSwitcher to provide fade and slide transitions.
- HomeScreen: Displays summary cards, suggested controls, and domain progress. Supports pull-to-refresh and error/loading states via AppController.
- ControlsListScreen: Presents a filterable list of controls with horizontal filters and skeleton loading.
- RecommendationsScreen: Aggregates actionable items into “Critical now” and “Next steps” sections.
- DashboardScreen: Shows overall security score and per-domain progress cards.
- SettingsScreen: Provides appearance, visibility, column visibility, and control management options.
- ControlDetailScreen: Detailed view for a single control with status selector and optional editing.
- AppController: Central state manager for data, derived metrics, filters, and settings; notifies listeners on updates.
- Themes and Tokens: Dark-first theme with cyber-inspired colors and typography helpers.
- AppSettings: Persistent user preferences controlling theme mode, visibility toggles, and UI behavior.
- Utilities and Widgets: Arabic localization helpers and reusable UI components.

**Section sources**
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [recommendations_screen.dart:15-56](file://lib/screens/recommendations_screen.dart#L15-L56)
- [dashboard_screen.dart:13-103](file://lib/screens/dashboard_screen.dart#L13-L103)
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [control_detail_screen.dart:14-221](file://lib/screens/control_detail_screen.dart#L14-L221)
- [app_controller.dart:36-480](file://lib/providers/app_controller.dart#L36-L480)
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [app_formatters.dart:3-156](file://lib/utils/app_formatters.dart#L3-L156)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)

## Architecture Overview
The navigation architecture centers around a single-page shell with a bottom navigation bar. Tab switching updates the index and triggers AnimatedSwitcher to animate transitions between screens. Screens consume AppController via Consumer to render data and react to state changes. Navigation within screens uses MaterialPageRoute to push detail views.

```mermaid
sequenceDiagram
participant User as "User"
participant Shell as "ShellScreen"
participant Nav as "NavigationBar"
participant Switcher as "AnimatedSwitcher"
participant Screen as "Active Screen"
User->>Nav : Tap destination
Nav->>Shell : onDestinationSelected(i)
Shell->>Shell : setState(index=i)
Shell->>Switcher : rebuild with ValueKey(i)
Switcher->>Screen : Fade + Slide transition
Screen-->>User : Render new tab content
```

**Diagram sources**
- [shell_screen.dart:54-57](file://lib/screens/shell_screen.dart#L54-L57)
- [shell_screen.dart:33-48](file://lib/screens/shell_screen.dart#L33-L48)

**Section sources**
- [shell_screen.dart:30-84](file://lib/screens/shell_screen.dart#L30-L84)

## Detailed Component Analysis

### ShellScreen: Main Container and Animated Transitions
- Maintains a fixed list of five screens and the current index.
- Uses AnimatedSwitcher with a transition combining FadeTransition and SlideTransition for smooth cross-fade and directional slide.
- Bottom navigation updates the index, causing a rebuild keyed by the index to trigger transitions.
- The tab destinations include icons, selected icons, and localized labels.

```mermaid
classDiagram
class ShellScreen {
-int _index
-Widget[] _screens
+build(context) Widget
}
class AnimatedSwitcher {
+duration Duration
+transitionBuilder(child, animation)
}
class NavigationBar {
+selectedIndex int
+onDestinationSelected(int)
+destinations NavigationDestination[]
}
ShellScreen --> AnimatedSwitcher : "wraps active screen"
ShellScreen --> NavigationBar : "bottom navigation"
```

**Diagram sources**
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)

**Section sources**
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)

### HomeScreen: Overview and Suggestions
- Renders loading, error, and content states using Consumer<AppController>.
- Displays hero cards, domain grid, and suggested controls based on effective status and priority.
- Pull-to-refresh triggers AppController.loadData.
- Navigates to ControlDetailScreen when a control is tapped.

```mermaid
flowchart TD
Start(["HomeScreen build"]) --> CheckLoading["Check loading flag"]
CheckLoading --> |true| ShowLoading["Show loading UI"]
CheckLoading --> |false| CheckError["Check error"]
CheckError --> |has error| ShowError["Show empty/error state"]
CheckError --> |no error| BuildContent["Build content with summaries and lists"]
BuildContent --> End(["Render"])
ShowLoading --> End
ShowError --> End
```

**Diagram sources**
- [home_screen.dart:22-152](file://lib/screens/home_screen.dart#L22-L152)

**Section sources**
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)

### ControlsListScreen: Detailed Assessment
- Provides horizontal filter chips for domain, level, status, and others.
- Shows skeleton loaders while loading and empty state when no results match filters.
- Navigates to ControlDetailScreen for each control.

```mermaid
sequenceDiagram
participant User as "User"
participant Filters as "_Filters"
participant Screen as "ControlsListScreen"
participant Controller as "AppController"
participant Detail as "ControlDetailScreen"
User->>Filters : Change filter
Filters->>Controller : set*Filter(value)
Controller->>Controller : applyFilters()
Controller-->>Screen : notifyListeners()
Screen->>Screen : rebuild list
User->>Screen : Tap control
Screen->>Detail : push(MaterialPageRoute)
Detail-->>User : Detail view
```

**Diagram sources**
- [controls_list_screen.dart:65-121](file://lib/screens/controls_list_screen.dart#L65-L121)
- [app_controller.dart:292-367](file://lib/providers/app_controller.dart#L292-L367)
- [control_detail_screen.dart:14-221](file://lib/screens/control_detail_screen.dart#L14-L221)

**Section sources**
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [app_controller.dart:292-367](file://lib/providers/app_controller.dart#L292-L367)

### RecommendationsScreen: Action Items
- Displays critical actions and next steps in two sections.
- Navigates to ControlDetailScreen for each recommendation.

**Section sources**
- [recommendations_screen.dart:15-56](file://lib/screens/recommendations_screen.dart#L15-L56)

### DashboardScreen: Progress Monitoring
- Shows overall security score and per-domain progress cards.
- Adapts layout based on viewport width.

**Section sources**
- [dashboard_screen.dart:13-103](file://lib/screens/dashboard_screen.dart#L13-L103)

### SettingsScreen: Customization
- Allows theme selection, accent/background color choices, and visibility toggles.
- Provides import/export of controls and resets local assessment.
- Navigates to AboutScreen, CyberGlossaryScreen, and ControlEditorScreen.

**Section sources**
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)

### ControlDetailScreen: Detail View
- Shows control metadata, status selector, and optional editing.
- Respects user settings for what to display (threats, audit steps, fix steps, risk score, tags).

**Section sources**
- [control_detail_screen.dart:14-221](file://lib/screens/control_detail_screen.dart#L14-L221)

### AppController: State Management and Derived Data
- Loads application data, merges overrides, and persists statuses/exclusions/settings.
- Exposes derived metrics: security score, dashboard progress, recommendations, and filtered controls.
- Provides filter APIs and setters for UI-driven changes.

```mermaid
classDiagram
class AppController {
+loadData() Future
+updateStatus(id,status) Future
+toggleExclude(id) Future
+updateSettings(settings) Future
+applyFilters() void
+calculateScore() void
+buildDashboardProgress() void
+buildRecommendations() void
+filteredControls Control[]
+dashboardProgress DashboardProgress[]
+recommendations RecommendationResult
+statusCounts Map~String,int~
}
class AppSettings {
+theme String
+showTags bool
+showThreats bool
+...
}
AppController --> AppSettings : "persists & reads"
```

**Diagram sources**
- [app_controller.dart:36-480](file://lib/providers/app_controller.dart#L36-L480)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

**Section sources**
- [app_controller.dart:36-480](file://lib/providers/app_controller.dart#L36-L480)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)

### Themes and Tokens
- Defines a dark-first color palette, gradients, typography, and shadows.
- NavigationBarTheme adapts icons and labels based on selection state.
- Theme respects AppSettings for accent/background colors.

**Section sources**
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)

### Utilities and Widgets
- Arabic formatters map English terms to Arabic equivalents and provide color mappings.
- ControlCard renders interactive cards with haptics and subtle animations.

**Section sources**
- [app_formatters.dart:3-156](file://lib/utils/app_formatters.dart#L3-L156)
- [control_card.dart:11-212](file://lib/widgets/control_card.dart#L11-L212)

## Dependency Analysis
- ShellScreen depends on five screen widgets and drives navigation via index.
- Screens depend on AppController via Consumer for reactive UI updates.
- SettingsScreen and ControlDetailScreen depend on AppSettings for runtime behavior.
- Themes and tokens influence visual rendering across screens.
- Navigation uses MaterialPageRoute to push detail screens.

```mermaid
graph LR
Shell --> Home
Shell --> Controls
Shell --> Recomms
Shell --> Dash
Shell --> Settings
Controls --> Detail
Home --> Detail
Settings --> Detail
Home --> Provider
Controls --> Provider
Recomms --> Provider
Dash --> Provider
Settings --> Provider
Provider --> Models
Provider --> Services
Main --> Provider
Main --> Theme
Main --> Models
Main --> Utils
```

**Diagram sources**
- [shell_screen.dart:22-28](file://lib/screens/shell_screen.dart#L22-L28)
- [home_screen.dart:22-152](file://lib/screens/home_screen.dart#L22-L152)
- [controls_list_screen.dart:20-63](file://lib/screens/controls_list_screen.dart#L20-L63)
- [recommendations_screen.dart:20-56](file://lib/screens/recommendations_screen.dart#L20-L56)
- [dashboard_screen.dart:18-103](file://lib/screens/dashboard_screen.dart#L18-L103)
- [settings_screen.dart:19-314](file://lib/screens/settings_screen.dart#L19-L314)
- [control_detail_screen.dart:21-221](file://lib/screens/control_detail_screen.dart#L21-L221)
- [app_controller.dart:36-480](file://lib/providers/app_controller.dart#L36-L480)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)

**Section sources**
- [shell_screen.dart:22-28](file://lib/screens/shell_screen.dart#L22-L28)
- [app_controller.dart:36-480](file://lib/providers/app_controller.dart#L36-L480)

## Performance Considerations
- AnimatedSwitcher with a short duration and ease curves balances responsiveness and smoothness.
- ListView builders in list screens avoid unnecessary rebuilds; skeleton loaders improve perceived performance during data load.
- Derived computations (scores, progress, recommendations) are recalculated only when data or filters change.
- Theme recomputation is minimized by passing AppSettings to theme construction.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- If a control does not appear in detail view, verify the control ID exists in AppController’s control map.
- If filters do not apply, ensure the corresponding setter is invoked and applyFilters is called.
- If settings changes do not reflect, confirm updateSettings persists and notifyListeners is triggered.
- If transitions feel sluggish, check AnimatedSwitcher duration and curve configurations.

**Section sources**
- [control_detail_screen.dart:21-31](file://lib/screens/control_detail_screen.dart#L21-L31)
- [app_controller.dart:292-367](file://lib/providers/app_controller.dart#L292-L367)
- [settings_screen.dart:223-228](file://lib/screens/settings_screen.dart#L223-L228)

## Conclusion
The screen architecture centers on ShellScreen with a five-tab bottom navigation and animated transitions. Screens are reactive, state-driven, and navigable via MaterialPageRoute. AppController orchestrates data loading, filtering, scoring, and persistence. The design emphasizes a cohesive dark-first theme, responsive layouts, and user customization through settings.

[No sources needed since this section summarizes without analyzing specific files]