# Widget Library

<cite>
**Referenced Files in This Document**
- [main.dart](file://delivery/amani-security-coach-20260429-004740/lib/main.dart)
- [README.md](file://delivery/amani-security-coach-20260429-004740/README.md)
- [app_controller.dart](file://delivery/amani-security-coach-20260429-004740/lib/providers/app_controller.dart)
- [app_theme.dart](file://delivery/amani-security-coach-20260429-004740/lib/theme/app_theme.dart)
- [shell_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/shell_screen.dart)
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)
- [control_detail_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/control_detail_screen.dart)
- [recommendations_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/recommendations_screen.dart)
- [dashboard_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/dashboard_screen.dart)
- [control.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/control.dart)
- [dashboard_data.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/dashboard_data.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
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
This document describes the reusable widget library and component patterns used in the AMANI Security Coach Flutter application. The application displays security controls as cards, computes a security score, presents actionable recommendations, and supports filtering and theming. The focus is on:
- Control card widgets for displaying security controls with status indicators and metadata
- Recommendation item widgets for action-focused UI elements
- Statistics card components for progress visualization and dashboard metrics
- Filter chip widgets for interactive filtering and sorting
- Composition patterns, prop interfaces, event handling, and state management
- Reusability, customization, performance optimization, animations, responsiveness, and accessibility

## Project Structure
The application follows a layered structure with clear separation of concerns:
- Entry point initializes the app, theme, localization, and global state provider
- Screens orchestrate UI layouts and navigation
- Models define domain data structures
- Providers manage application-wide state
- Theme defines visual design tokens
- Assets provide static data for UI rendering

```mermaid
graph TB
subgraph "Entry Point"
MAIN["main.dart"]
end
subgraph "State Management"
APPCTRL["app_controller.dart"]
end
subgraph "UI Layer"
SHELL["shell_screen.dart"]
CONT_LIST["controls_list_screen.dart"]
DETAIL["control_detail_screen.dart"]
RECOMM["recommendations_screen.dart"]
DASH["dashboard_screen.dart"]
end
subgraph "Models"
CTRL["control.dart"]
DASHDATA["dashboard_data.dart"]
end
subgraph "Theme & Assets"
THEME["app_theme.dart"]
DATA["amani-ui-ready.json"]
end
MAIN --> SHELL
SHELL --> CONT_LIST
SHELL --> DETAIL
SHELL --> RECOMM
SHELL --> DASH
CONT_LIST --> CTRL
DETAIL --> CTRL
RECOMM --> CTRL
DASH --> DASHDATA
APPCTRL --> SHELL
APPCTRL --> CONT_LIST
APPCTRL --> DASH
THEME --> SHELL
DATA --> CONT_LIST
DATA --> DETAIL
DATA --> RECOMM
```

**Diagram sources**
- [main.dart:1-60](file://delivery/amani-security-coach-20260429-004740/lib/main.dart#L1-L60)
- [app_controller.dart](file://delivery/amani-security-coach-20260429-004740/lib/providers/app_controller.dart)
- [shell_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/shell_screen.dart)
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)
- [control_detail_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/control_detail_screen.dart)
- [recommendations_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/recommendations_screen.dart)
- [dashboard_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/dashboard_screen.dart)
- [control.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/control.dart)
- [dashboard_data.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/dashboard_data.dart)
- [app_theme.dart](file://delivery/amani-security-coach-20260429-004740/lib/theme/app_theme.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)

**Section sources**
- [README.md:24-45](file://delivery/amani-security-coach-20260429-004740/README.md#L24-L45)
- [main.dart:1-60](file://delivery/amani-security-coach-20260429-004740/lib/main.dart#L1-L60)

## Core Components
This section outlines the primary widget categories and their roles:
- Control Card: Displays a single security control with status, metadata, and actions
- Recommendation Item: Presents an actionable recommendation with optional CTA
- Statistics Card: Visualizes metrics and progress for dashboards
- Filter Chip: Interactive chips for filtering and sorting lists

Key implementation patterns:
- Stateless widgets for presentation and composition
- Props via constructor parameters for data and callbacks
- Event handling via callback props (onTap, onToggle, onFilterChange)
- State management via Provider for global state and reactive updates
- Theming via Material Design tokens and dark/light themes
- Accessibility via semantic labels and focus order
- Responsiveness via flexible layouts and adaptive padding/margins

## Architecture Overview
The app initializes the global state provider and applies theme and localization. Screens consume models and render widgets. Data is loaded from a local JSON asset and transformed into domain models.

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant Provider as "app_controller.dart"
participant Shell as "shell_screen.dart"
participant List as "controls_list_screen.dart"
participant Detail as "control_detail_screen.dart"
participant Recom as "recommendations_screen.dart"
participant Dash as "dashboard_screen.dart"
participant Theme as "app_theme.dart"
participant Data as "amani-ui-ready.json"
Entry->>Provider : "Create AppController and loadData()"
Entry->>Shell : "Wrap with ChangeNotifierProvider"
Shell->>Theme : "Apply light/dark theme"
Shell->>List : "Navigate to controls list"
List->>Data : "Load and parse JSON"
List->>List : "Render Control Cards"
Shell->>Detail : "Navigate to control detail"
Detail->>Data : "Load control details"
Detail->>Detail : "Render metadata and actions"
Shell->>Recom : "Navigate to recommendations"
Recom->>Data : "Load recommendations"
Recom->>Recom : "Render Recommendation Items"
Shell->>Dash : "Navigate to dashboard"
Dash->>Data : "Load metrics"
Dash->>Dash : "Render Statistics Cards"
```

**Diagram sources**
- [main.dart:10-26](file://delivery/amani-security-coach-20260429-004740/lib/main.dart#L10-L26)
- [app_controller.dart](file://delivery/amani-security-coach-20260429-004740/lib/providers/app_controller.dart)
- [shell_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/shell_screen.dart)
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)
- [control_detail_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/control_detail_screen.dart)
- [recommendations_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/recommendations_screen.dart)
- [dashboard_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/dashboard_screen.dart)
- [app_theme.dart](file://delivery/amani-security-coach-20260429-004740/lib/theme/app_theme.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)

## Detailed Component Analysis

### Control Card Widget
Purpose:
- Render a single security control with status indicator, title, description, severity, and actions
- Support navigation to detail screen and toggling exceptions

Props interface (conceptual):
- control: Control model
- onTap: Callback invoked when the card is tapped
- onExceptionToggle: Callback invoked when exception toggle changes
- showExceptionToggle: Boolean flag to show/hide exception toggle
- isSelected: Boolean flag for selection state

Behavior:
- Status indicator reflects current control state
- Metadata includes severity, category, and last updated
- Action buttons trigger navigation or exception management
- Selection state affects visual emphasis

Accessibility:
- Uses semantic labels for actionable elements
- Ensures sufficient color contrast in both light and dark themes
- Supports keyboard navigation and focus management

Performance:
- Stateless widget with minimal rebuild scope
- Efficient use of ListTile or Card layout primitives
- Avoids unnecessary deep equality checks in parent lists

Composition pattern:
- ControlCard composes smaller widgets (status badge, metadata row, action bar)
- Delegates navigation and state changes to parent via callbacks

```mermaid
classDiagram
class ControlCard {
+Control control
+bool showExceptionToggle
+bool isSelected
+onTap()
+onExceptionToggle()
}
class Control {
+String id
+String title
+String description
+String severity
+String category
+bool isException
+DateTime lastUpdated
}
ControlCard --> Control : "renders"
```

**Diagram sources**
- [control.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/control.dart)
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)

**Section sources**
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)
- [control_detail_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/control_detail_screen.dart)
- [control.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/control.dart)

### Recommendation Item Widget
Purpose:
- Present actionable recommendations with title, description, severity, and CTA
- Trigger navigation to related control or external resources

Props interface (conceptual):
- recommendation: Recommendation model
- onTap: Callback invoked when the item is tapped
- onAction: Callback invoked when the action button is pressed

Behavior:
- Displays severity and category badges
- Truncates long descriptions with expand/collapse
- Provides primary action button (e.g., "View Control")

Accessibility:
- Clear semantic labeling for buttons and content
- Focus order aligned with visual hierarchy
- Sufficient touch target sizes

Performance:
- Stateless widget optimized for list rendering
- Lazy expansion of content to reduce initial layout cost

Composition pattern:
- RecommendationItem composes text, badges, and action button
- Integrates with navigation stack for seamless UX

```mermaid
sequenceDiagram
participant List as "Recommendations Screen"
participant Item as "RecommendationItem"
participant Router as "Navigation"
participant Detail as "Control Detail Screen"
List->>Item : "Render recommendation"
Item->>Item : "User taps item"
Item->>Router : "Navigate to control detail"
Router-->>Detail : "Push detail screen"
Detail-->>List : "Back navigates"
```

**Diagram sources**
- [recommendations_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/recommendations_screen.dart)
- [control_detail_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/control_detail_screen.dart)

**Section sources**
- [recommendations_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/recommendations_screen.dart)
- [control_detail_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/control_detail_screen.dart)

### Statistics Card Component
Purpose:
- Visualize dashboard metrics such as security score, compliance percentage, and counts
- Provide progress indicators and trend highlights

Props interface (conceptual):
- title: String label
- value: Numeric or formatted value
- subtitle: Optional secondary label
- icon: Optional icon widget
- progress: Optional progress fraction (0.0–1.0)
- trend: Optional trend indicator (+/-)
- onClick: Optional callback for drill-down

Behavior:
- Displays value prominently with appropriate typography
- Progress bar or circular indicator for completion metrics
- Trend arrow or color change for positive/negative trends
- Clickable area for navigation to detailed views

Accessibility:
- Labels for screen readers
- Color choices maintain contrast thresholds
- Keyboard operable with clear focus states

Performance:
- Lightweight container with minimal recomposition
- Uses efficient progress widgets (linear or circular)

Composition pattern:
- StatisticsCard composes value label, subtitle, icon, progress, and trend
- Aggregates data from dashboard models

```mermaid
flowchart TD
Start(["Render Statistics Card"]) --> CheckProgress{"Has progress?"}
CheckProgress --> |Yes| RenderProgress["Render progress indicator"]
CheckProgress --> |No| RenderValue["Render value and subtitle"]
RenderProgress --> AddTrend["Add trend indicator"]
RenderValue --> AddTrend
AddTrend --> AddClick["Attach click handler"]
AddClick --> End(["Ready"])
```

**Diagram sources**
- [dashboard_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/dashboard_screen.dart)
- [dashboard_data.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/dashboard_data.dart)

**Section sources**
- [dashboard_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/dashboard_screen.dart)
- [dashboard_data.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/dashboard_data.dart)

### Filter Chip Widget
Purpose:
- Allow users to apply filters and sorting options (e.g., severity, category, status)
- Provide multi-select and single-select modes

Props interface (conceptual):
- options: List of selectable option labels
- selectedOption: Currently selected option
- onOptionSelected: Callback invoked when selection changes
- isMultiSelect: Boolean flag for multi-selection mode
- showCount: Boolean flag to display selection count

Behavior:
- Visual feedback for selected/unselected states
- Optional count badge indicating number of active filters
- Smooth transitions for selection changes

Accessibility:
- Clear selection state announcements
- Keyboard navigation support
- Sufficient contrast for selected state

Performance:
- Efficient list rendering with stable keys
- Minimal rebuilds on selection changes

Composition pattern:
- FilterChipGroup composes multiple FilterChip widgets
- Coordinates selection state and emits unified events

```mermaid
sequenceDiagram
participant User as "User"
participant Group as "FilterChipGroup"
participant Chip as "FilterChip"
participant List as "Controls List"
User->>Chip : "Tap option"
Chip->>Group : "Notify selection change"
Group->>List : "Apply filter to dataset"
List-->>User : "Re-render filtered list"
```

**Diagram sources**
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)

**Section sources**
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)

## Dependency Analysis
The widget library relies on:
- Provider for reactive state management
- Material Design widgets for consistent UI
- Local JSON data for static content
- Theme tokens for visual consistency

```mermaid
graph LR
Provider["Provider (state)"] --> ControlsList["Controls List Screen"]
Provider --> Dashboard["Dashboard Screen"]
ControlsList --> ControlModel["Control Model"]
Dashboard --> DashboardModel["Dashboard Data Model"]
Theme["Theme Tokens"] --> UI["Widgets"]
Data["amani-ui-ready.json"] --> ControlsList
Data --> Dashboard
```

**Diagram sources**
- [app_controller.dart](file://delivery/amani-security-coach-20260429-004740/lib/providers/app_controller.dart)
- [controls_list_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/controls_list_screen.dart)
- [dashboard_screen.dart](file://delivery/amani-security-coach-20260429-004740/lib/screens/dashboard_screen.dart)
- [control.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/control.dart)
- [dashboard_data.dart](file://delivery/amani-security-coach-20260429-004740/lib/models/dashboard_data.dart)
- [app_theme.dart](file://delivery/amani-security-coach-20260429-004740/lib/theme/app_theme.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)

**Section sources**
- [main.dart:1-60](file://delivery/amani-security-coach-20260429-004740/lib/main.dart#L1-L60)
- [app_controller.dart](file://delivery/amani-security-coach-20260429-004740/lib/providers/app_controller.dart)
- [app_theme.dart](file://delivery/amani-security-coach-20260429-004740/lib/theme/app_theme.dart)

## Performance Considerations
- Prefer lightweight, stateless widgets for repeated items (cards, chips)
- Use stable keys in lists to minimize rebuild scope
- Defer heavy computations to background threads or precompute where possible
- Cache frequently accessed data (e.g., parsed JSON) in the provider
- Use semantic highlighting and concise text to reduce layout thrash
- Avoid unnecessary deep equality checks in list builders
- Leverage theme tokens to avoid per-widget style recomputation

## Troubleshooting Guide
Common issues and resolutions:
- Widgets not updating after state changes
  - Ensure parent rebuilds when provider notifies listeners
  - Verify that callbacks update provider state rather than local state
- Excessive rebuilds in lists
  - Wrap list items with keys and isolate stateful children
  - Use separate stateful widgets only where necessary
- Accessibility regressions
  - Confirm semantic labels for actionable elements
  - Test focus order and keyboard navigation
- Theme inconsistencies
  - Apply theme tokens consistently across widgets
  - Verify dark/light theme switching behavior

**Section sources**
- [app_controller.dart](file://delivery/amani-security-coach-20260429-004740/lib/providers/app_controller.dart)
- [app_theme.dart](file://delivery/amani-security-coach-20260429-004740/lib/theme/app_theme.dart)

## Conclusion
The widget library employs clean separation of concerns, reactive state management, and consistent theming to deliver a responsive and accessible UI. By composing small, focused widgets and exposing clear prop interfaces, the library achieves high reusability and maintainability. Following the patterns outlined here ensures predictable behavior, optimal performance, and inclusive user experiences across devices and locales.