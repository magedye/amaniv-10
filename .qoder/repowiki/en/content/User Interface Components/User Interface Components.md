# User Interface Components

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [shell_screen.dart](file://lib/screens/shell_screen.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
- [controls_list_screen.dart](file://lib/screens/controls_list_screen.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [settings_screen.dart](file://lib/screens/settings_screen.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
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
This document describes the User Interface Components of the Amani Security Coach application. It focuses on the screen architecture centered around ShellScreen as the main container, the navigation structure, lifecycle management, and the theme system with a cyberpunk dark aesthetic. It also documents reusable widget patterns, UI component hierarchy, styling conventions, and screen-specific implementations for HomeScreen, ControlsListScreen, and RecommendationsScreen. Accessibility, internationalization, and responsive design patterns are addressed, along with component states, animations, transitions, and cross-platform UI consistency.

## Project Structure
The UI is organized into:
- Entry point initializes the app, sets locale and directionality, and wires the theme provider.
- Screens define the main views and navigation destinations.
- Theme defines design tokens and theme builders.
- Providers manage global state and derive computed data.
- Models encapsulate settings and configuration.
- Widgets provide reusable UI primitives used across screens.

```mermaid
graph TB
Main["lib/main.dart<br/>App bootstrap, locale, directionality"] --> Shell["lib/screens/shell_screen.dart<br/>ShellScreen with bottom nav"]
Shell --> Home["lib/screens/home_screen.dart<br/>HomeScreen"]
Shell --> Controls["lib/screens/controls_list_screen.dart<br/>ControlsListScreen"]
Shell --> Recom["lib/screens/recommendations_screen.dart<br/>RecommendationsScreen"]
Shell --> Dashboard["lib/screens/dashboard_screen.dart<br/>DashboardScreen"]
Shell --> Settings["lib/screens/settings_screen.dart<br/>SettingsScreen"]
Main --> Theme["lib/theme/app_theme.dart<br/>Design tokens & theme builders"]
Main --> Provider["lib/providers/app_controller.dart<br/>Global state & derived data"]
Provider --> Models["lib/models/app_settings.dart<br/>AppSettings model"]
```

**Diagram sources**
- [main.dart:28-59](file://lib/main.dart#L28-L59)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [app_theme.dart:100-364](file://lib/theme/app_theme.dart#L100-L364)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)

**Section sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)

## Core Components
- ShellScreen: Bottom navigation shell hosting five screens with animated transitions.
- HomeScreen: Overview with hero cards, suggested controls, and domain summaries.
- ControlsListScreen: Filterable list of security controls with horizontal filter chips.
- RecommendationsScreen: Actionable recommendations grouped by priority.
- DashboardScreen: Security score visualization and domain progress.
- SettingsScreen: Theme, appearance, visibility toggles, and control management.
- Theme system: Design tokens, color scheme customization, typography, and shadows.
- AppController: Centralized state management, filtering, scoring, and recommendation building.
- AppSettings: Persisted UI preferences and theme mode mapping.

**Section sources**
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [app_theme.dart:10-364](file://lib/theme/app_theme.dart#L10-L364)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)

## Architecture Overview
The app follows a layered architecture:
- Presentation layer: Screens and widgets.
- State layer: AppController with ChangeNotifier pattern.
- Model layer: AppSettings and derived data structures.
- Theme layer: Design tokens and theme builders.

```mermaid
graph TB
subgraph "Presentation"
Shell
Home
Controls
Recom
Dashboard
Settings
end
subgraph "State"
Controller["AppController"]
end
subgraph "Model"
SettingsModel["AppSettings"]
end
subgraph "Theme"
ThemeTokens["Design tokens & helpers"]
ThemeBuilder["Theme builders"]
end
Shell --> Home
Shell --> Controls
Shell --> Recom
Shell --> Dashboard
Shell --> Settings
Home --> Controller
Controls --> Controller
Recom --> Controller
Dashboard --> Controller
Settings --> Controller
Controller --> SettingsModel
ThemeTokens --> ThemeBuilder
ThemeBuilder --> Shell
ThemeBuilder --> Home
ThemeBuilder --> Controls
ThemeBuilder --> Recom
ThemeBuilder --> Dashboard
ThemeBuilder --> Settings
```

**Diagram sources**
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [app_theme.dart:100-364](file://lib/theme/app_theme.dart#L100-L364)

## Detailed Component Analysis

### ShellScreen: Navigation and Transitions
- Bottom navigation with five destinations mapped to Home, Controls, Recommendations, Dashboard, and Settings.
- AnimatedSwitcher with FadeTransition and SlideTransition for smooth screen transitions.
- Keyed subtree ensures proper rebuild semantics per selected index.

```mermaid
sequenceDiagram
participant U as "User"
participant S as "ShellScreen"
participant Nav as "NavigationBar"
participant Body as "AnimatedSwitcher"
U->>Nav : Tap destination
Nav->>S : onDestinationSelected(i)
S->>S : setState(index=i)
S->>Body : Rebuild with ValueKey(i)
Body->>Body : FadeTransition + SlideTransition
Body-->>U : New screen visible
```

**Diagram sources**
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)

**Section sources**
- [shell_screen.dart:19-84](file://lib/screens/shell_screen.dart#L19-L84)

### Theme System: Design Tokens and Customization
- Design tokens for backgrounds, glows, text, borders, and cyber accents.
- Typography helpers for titles, bodies, and labels.
- Shadow and decoration helpers for premium and subtle panels.
- Dynamic theme builder that reads AppSettings for accent/background colors and applies Material 3 color schemes.
- Font fallback list including Noto Sans Arabic for RTL languages.

```mermaid
classDiagram
class AppSettings {
+string theme
+string language
+bool showRiskScore
+bool showTags
+bool showThreats
+bool showAuditSteps
+bool showFixSteps
+bool showColumnStatus
+bool showColumnLevel
+bool showColumnEffort
+bool showColumnComplexity
+bool showColumnType
+bool showColumnPlatform
+bool showColumnRiskScore
+bool showColumnThreats
+bool showColumnTags
+string accentColor
+string backgroundColor
+bool enableControlEditing
+themeMode get
+toJson() Map
+fromJson(json) AppSettings
+copyWith(...) AppSettings
}
class ThemeTokens {
<<constants>>
+Color kBackground
+Color kSurface
+Color kCardBg
+Color kCyberTeal
+Color kCyberRed
+Color kCyberOrange
+Color kCyberGold
+Color kCyberBlue
+Color kCyberPurple
+TextStyle kTitleLarge(...)
+TextStyle kTitleMedium(...)
+TextStyle kBody(...)
+TextStyle kLabel(...)
+BoxShadow[] glowShadow(...)
+BoxDecoration premiumCardDecoration(...)
+BoxDecoration subtlePanelDecoration(...)
+Color colorFromHex(string, fallback)
}
class ThemeBuilders {
<<functions>>
+ThemeData amaniDarkTheme(AppSettings)
+ThemeData amaniLightTheme()
}
AppSettings --> ThemeBuilders : "drives theme"
ThemeTokens --> ThemeBuilders : "provides tokens"
```

**Diagram sources**
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [app_theme.dart:10-364](file://lib/theme/app_theme.dart#L10-L364)

**Section sources**
- [app_theme.dart:10-364](file://lib/theme/app_theme.dart#L10-L364)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)

### HomeScreen: Overview and Suggestions
- Loading and error states via Consumer<AppController>.
- Hero cards for overall score, progress summary, and domain snapshot.
- Responsive grid layout for domain cards with adaptive column counts.
- Suggested controls list filtered by priority and status.
- Semantic labels for accessibility.
- RefreshIndicator integration with controller.loadData.

```mermaid
flowchart TD
Start(["HomeScreen build"]) --> CheckLoading["Controller loading?"]
CheckLoading --> |Yes| ShowLoading["Show loading screen"]
CheckLoading --> |No| CheckError["Controller error?"]
CheckError --> |Yes| ShowError["Show empty state with error"]
CheckError --> |No| ComputeSuggested["Filter suggested controls"]
ComputeSuggested --> RenderSections["Render hero cards + domain grid"]
RenderSections --> End(["Done"])
```

**Diagram sources**
- [home_screen.dart:22-162](file://lib/screens/home_screen.dart#L22-L162)

**Section sources**
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)

### ControlsListScreen: Detailed Assessment
- AppBar with horizontal filter chips for domain, level, and status.
- Skeleton loader while loading; empty state when no filtered results.
- ListView.builder rendering ControlCard entries.
- Semantic labeling for filters and actionable items.

```mermaid
sequenceDiagram
participant U as "User"
participant Filters as "_Filters"
participant Menu as "_Menu"
participant C as "AppController"
participant List as "ListView.builder"
U->>Filters : Scroll horizontally
Filters->>Menu : Dropdown selection
Menu->>C : setDomainFilter/setLevelFilter/setStatusFilter
C->>C : applyFilters()
C-->>List : notifyListeners()
List->>U : Rebuild filtered list
```

**Diagram sources**
- [controls_list_screen.dart:65-121](file://lib/screens/controls_list_screen.dart#L65-L121)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

**Section sources**
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [controls_list_screen.dart:65-121](file://lib/screens/controls_list_screen.dart#L65-L121)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)

### RecommendationsScreen: Action Items
- Sections for “Critical now” and “Next steps” combined.
- Premium cards with accent bars and mini badges for domain, level, and score.
- Semantic labels for accessibility.
- Navigation to ControlDetailScreen from action items.

```mermaid
sequenceDiagram
participant U as "User"
participant R as "RecommendationsScreen"
participant C as "AppController"
participant Card as "_ActionCard"
U->>R : Open RecommendationsScreen
R->>C : Read recommendations
R->>Card : Render sections with items
U->>Card : Tap "Action"
Card->>U : Navigate to ControlDetailScreen
```

**Diagram sources**
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [recommendations_screen.dart:93-218](file://lib/screens/recommendations_screen.dart#L93-L218)

**Section sources**
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [recommendations_screen.dart:93-218](file://lib/screens/recommendations_screen.dart#L93-L218)

### DashboardScreen: Stats and Progress
- Hero score circle and grid of status cards.
- Domain progress cards with color-coded completion rates.
- Responsive grid based on viewport width.

```mermaid
flowchart TD
DStart(["DashboardScreen build"]) --> ReadCounts["Read statusCounts"]
ReadCounts --> RenderHero["Render ScoreCircle"]
RenderHero --> RenderStats["Render status cards grid"]
RenderStats --> RenderDomains["Render domain progress cards"]
RenderDomains --> DEnd(["Done"])
```

**Diagram sources**
- [dashboard_screen.dart:18-104](file://lib/screens/dashboard_screen.dart#L18-L104)

**Section sources**
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)

### SettingsScreen: Appearance and Behavior
- Theme mode selector and color pickers for accent/background.
- Language section indicating Arabic is active.
- Visibility toggles for risk score, tags, threats, audit steps, and fix steps.
- Column visibility toggles for control lists.
- Control editing enablement and management actions (export/import, editor, glossary, about).
- Danger zone to reset local assessment with confirmation dialog.

```mermaid
sequenceDiagram
participant U as "User"
participant S as "SettingsScreen"
participant C as "AppController"
participant Storage as "LocalStorageService"
U->>S : Toggle visibility switch
S->>C : updateSettings(copyWith(...))
C->>Storage : saveSettings(settings)
C-->>S : notifyListeners()
S-->>U : UI updates with new theme/appearance
```

**Diagram sources**
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)

**Section sources**
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)

### State Management and Lifecycle
- AppController holds:
  - Raw controls and overrides
  - Derived filtered list, progress, recommendations, and security score
  - Settings and filters
- Methods handle loading, status updates, exclusions, settings persistence, and data import/export.
- Filtering pipeline applied on state changes; derived data recalculated via _rebuildDerived.

```mermaid
flowchart TD
Load["loadData()"] --> Merge["Merge remote + local + overrides"]
Merge --> ApplyFilters["applyFilters()"]
ApplyFilters --> CalcScore["calculateScore()"]
CalcScore --> BuildProgress["buildDashboardProgress()"]
BuildProgress --> BuildRecom["buildRecommendations()"]
BuildRecom --> Notify["notifyListeners()"]
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Dependency Analysis
- ShellScreen depends on five screen widgets and NavigationBar.
- Screens depend on AppController via Consumer for reactive UI updates.
- Theme constants and helpers are consumed across screens for consistent styling.
- SettingsScreen updates AppSettings, which drives theme recomputation.
- AppController depends on engines and services for data processing and persistence.

```mermaid
graph LR
Shell --> Home
Shell --> Controls
Shell --> Recom
Shell --> Dashboard
Shell --> Settings
Home --> Controller
Controls --> Controller
Recom --> Controller
Dashboard --> Controller
Settings --> Controller
Controller --> SettingsModel
ThemeTokens --> ThemeBuilder
ThemeBuilder --> Shell
ThemeBuilder --> Home
ThemeBuilder --> Controls
ThemeBuilder --> Recom
ThemeBuilder --> Dashboard
ThemeBuilder --> Settings
```

**Diagram sources**
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [home_screen.dart:17-162](file://lib/screens/home_screen.dart#L17-L162)
- [controls_list_screen.dart:15-63](file://lib/screens/controls_list_screen.dart#L15-L63)
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [dashboard_screen.dart:13-104](file://lib/screens/dashboard_screen.dart#L13-L104)
- [settings_screen.dart:14-314](file://lib/screens/settings_screen.dart#L14-L314)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_settings.dart:3-165](file://lib/models/app_settings.dart#L3-L165)
- [app_theme.dart:100-364](file://lib/theme/app_theme.dart#L100-L364)

**Section sources**
- [shell_screen.dart:12-84](file://lib/screens/shell_screen.dart#L12-L84)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_theme.dart:100-364](file://lib/theme/app_theme.dart#L100-L364)

## Performance Considerations
- AnimatedSwitcher with FadeTransition and SlideTransition provides lightweight transitions between screens.
- ListView.builder and SliverList optimize rendering for long lists.
- Semantic widgets improve accessibility and reduce unnecessary hit testing overhead.
- Debounce or minimal rebuilds via ValueKey ensure efficient transitions.
- Avoid heavy work in build; compute derived data in AppController and expose getters.

## Troubleshooting Guide
- Theme not updating after changing settings:
  - Verify AppController.updateSettings persists and notifies listeners.
  - Confirm AmaniSecurityCoachApp reads settings and passes them to amaniDarkTheme.
- Filters not applying:
  - Ensure set*Filter methods call applyFilters() and notifyListeners().
- Export/Import failures:
  - Check ControlFileService availability and permissions.
  - Validate JSON format and keys during import.
- Accessibility issues:
  - Confirm semantic labels and toggled states are set on interactive widgets.

**Section sources**
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [settings_screen.dart:324-413](file://lib/screens/settings_screen.dart#L324-L413)
- [main.dart:38-59](file://lib/main.dart#L38-L59)

## Conclusion
The UI architecture centers on ShellScreen with robust navigation and animated transitions, a cohesive theme system with customizable design tokens, and a centralized AppController managing state and derived computations. Screens are structured for responsiveness, accessibility, and maintainability, with reusable widgets and consistent styling. The SettingsScreen enables deep customization while preserving a cyberpunk dark aesthetic suitable for security dashboards.