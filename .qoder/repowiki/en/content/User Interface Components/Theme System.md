# Theme System

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_theme.dart](file://lib/theme/app_theme.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [settings_screen.dart](file://lib/screens/settings_screen.dart)
- [home_screen.dart](file://lib/screens/home_screen.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [control_card.dart](file://lib/widgets/control_card.dart)
- [section_header.dart](file://lib/widgets/section_header.dart)
- [progress_row.dart](file://lib/widgets/progress_row.dart)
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
This document explains the theme system for the Amani Security Coach application. It focuses on the cyberpunk dark theme design, custom color schemes, typography, and design tokens. It also documents the theme switching mechanism, Material Design 3 integration, customization options, dynamic color support, accessibility considerations, and the relationship between light and dark themes. Implementation patterns for theme-aware widgets, conditional styling, and runtime theme changes are covered, along with Arabic RTL layout considerations and cultural design adaptations.

## Project Structure
The theme system spans several modules:
- Application bootstrap configures theme mode and delegates to theme builders.
- Theme definitions live in a dedicated theme module with design tokens and helpers.
- Settings model stores user preferences and maps to ThemeMode.
- Provider manages global state and persists settings.
- Screens and widgets consume design tokens and theme helpers for consistent visuals.

```mermaid
graph TB
Main["lib/main.dart<br/>App bootstrap"] --> Theme["lib/theme/app_theme.dart<br/>Theme builders & tokens"]
Main --> SettingsModel["lib/models/app_settings.dart<br/>ThemeMode mapping"]
Main --> Controller["lib/providers/app_controller.dart<br/>State & persistence"]
Settings["lib/screens/settings_screen.dart<br/>Theme picker UI"] --> Controller
Controller --> Theme
Screens["Screens & Widgets<br/>(home, dashboard, settings)"] --> Theme
```

**Diagram sources**
- [main.dart:28-59](file://lib/main.dart#L28-L59)
- [app_theme.dart:234-363](file://lib/theme/app_theme.dart#L234-L363)
- [app_settings.dart:46-55](file://lib/models/app_settings.dart#L46-L55)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [settings_screen.dart:27-52](file://lib/screens/settings_screen.dart#L27-L52)

**Section sources**
- [main.dart:10-59](file://lib/main.dart#L10-L59)
- [app_theme.dart:10-363](file://lib/theme/app_theme.dart#L10-L363)
- [app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)
- [app_controller.dart:36-228](file://lib/providers/app_controller.dart#L36-L228)
- [settings_screen.dart:14-323](file://lib/screens/settings_screen.dart#L14-L323)

## Core Components
- Design tokens: Centralized color, spacing, radii, icon sizes, gradients, and typography helpers.
- Theme builders: Dark-first theme with Material 3, plus a light fallback.
- Settings model: Stores theme preference and maps to ThemeMode.
- Provider: Loads persisted settings, exposes updateSettings, and notifies listeners.
- UI: Settings screen exposes theme selection and color pickers; screens and widgets consume tokens.

Key responsibilities:
- Token definition and reuse across the app.
- Dynamic theme generation from user settings.
- Runtime theme updates via provider notifications.

**Section sources**
- [app_theme.dart:10-129](file://lib/theme/app_theme.dart#L10-L129)
- [app_theme.dart:234-363](file://lib/theme/app_theme.dart#L234-L363)
- [app_settings.dart:26-55](file://lib/models/app_settings.dart#L26-L55)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [settings_screen.dart:27-70](file://lib/screens/settings_screen.dart#L27-L70)

## Architecture Overview
The theme system integrates at the app root and flows through settings to theme builders and UI.

```mermaid
sequenceDiagram
participant User as "User"
participant SettingsUI as "SettingsScreen"
participant Provider as "AppController"
participant Model as "AppSettings"
participant App as "MaterialApp"
participant Theme as "Theme Builders"
User->>SettingsUI : Select theme option
SettingsUI->>Provider : updateSettings(settings.copyWith(theme=...))
Provider->>Model : Persist settings (JSON)
Provider-->>App : notifyListeners()
App->>Theme : Recreate ThemeData (amaniDarkTheme/amaniLightTheme)
Theme-->>App : ThemeData with M3 tokens
App-->>User : UI re-rendered with new theme
```

**Diagram sources**
- [settings_screen.dart:45-50](file://lib/screens/settings_screen.dart#L45-L50)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [app_settings.dart:46-55](file://lib/models/app_settings.dart#L46-L55)
- [main.dart:45-47](file://lib/main.dart#L45-L47)
- [app_theme.dart:234-363](file://lib/theme/app_theme.dart#L234-L363)

## Detailed Component Analysis

### Theme Tokens and Design System
- Color palette: Backgrounds, surfaces, glows, borders, and cyber accents.
- Typography helpers: Title and body styles with consistent weights and heights.
- Spacing and sizing: Consistent spacing, radii, tap targets, and icon sizes.
- Gradients: Background and panel gradients for depth.
- Helpers: Glow shadows, premium/decoration helpers, and 3D effects.

Implementation highlights:
- Centralized constants for colors and typography.
- Helper functions for shadows, decorations, and gradients.
- Color parsing utility for hex-based customization.

**Section sources**
- [app_theme.dart:10-98](file://lib/theme/app_theme.dart#L10-L98)
- [app_theme.dart:102-129](file://lib/theme/app_theme.dart#L102-L129)
- [app_theme.dart:133-229](file://lib/theme/app_theme.dart#L133-L229)
- [app_theme.dart:193-199](file://lib/theme/app_theme.dart#L193-L199)

### Dark-First Theme Builder (amaniDarkTheme)
- Uses Material 3 with a dark ColorScheme derived from user settings.
- Accent color and background color are configurable via settings.
- Applies consistent card, app bar, navigation bar, divider, chip, input, button, and dropdown themes.
- Includes font fallbacks for Arabic and system fonts.

Dynamic color support:
- Accent color is parsed from settings and applied across components.
- Background color is parsed and used as the primary background.

Accessibility and contrast:
- Text colors are chosen against surfaces to meet contrast guidelines.
- Interactive elements use sufficient contrast and hover/focus states.

**Section sources**
- [app_theme.dart:234-347](file://lib/theme/app_theme.dart#L234-L347)
- [app_settings.dart:42-44](file://lib/models/app_settings.dart#L42-L44)
- [app_theme.dart:193-199](file://lib/theme/app_theme.dart#L193-L199)

### Light Theme Builder (amaniLightTheme)
- Minimal light theme fallback; the app is dark-first.
- Uses Material 3 with a seed-derived ColorScheme.

**Section sources**
- [app_theme.dart:349-363](file://lib/theme/app_theme.dart#L349-L363)

### Theme Mode Mapping (AppSettings)
- Maps stored theme string to ThemeMode (system/light/dark).
- Provides defaults and serialization helpers.

**Section sources**
- [app_settings.dart:26-55](file://lib/models/app_settings.dart#L26-L55)
- [app_settings.dart:57-106](file://lib/models/app_settings.dart#L57-L106)

### Settings Screen and Runtime Theme Changes
- Presents theme selection (system/light/dark) and color pickers for accent/background.
- Updates AppSettings via AppController and persists to storage.
- Triggers rebuild of ThemeData through provider notifications.

RTL and cultural adaptation:
- The app sets locale to Arabic and wraps the app with Directionality(RTL).
- UI adapts to right-to-left layout automatically.

**Section sources**
- [settings_screen.dart:27-70](file://lib/screens/settings_screen.dart#L27-L70)
- [settings_screen.dart:316-322](file://lib/screens/settings_screen.dart#L316-L322)
- [main.dart:38-53](file://lib/main.dart#L38-L53)

### Theme-Aware Widgets and Conditional Styling
- Cards, panels, and headers use design tokens for colors, shadows, and borders.
- Progress indicators and gauges adapt color based on values.
- Domain-specific colors and icons are mapped for contextual clarity.

Examples of token usage:
- Backgrounds and surfaces for containers and cards.
- Accent colors for highlights and progress bars.
- Typography helpers for consistent text styles.

**Section sources**
- [home_screen.dart:123-144](file://lib/screens/home_screen.dart#L123-L144)
- [dashboard_screen.dart:106-181](file://lib/screens/dashboard_screen.dart#L106-L181)
- [control_card.dart:68-151](file://lib/widgets/control_card.dart#L68-L151)
- [section_header.dart:26-51](file://lib/widgets/section_header.dart#L26-L51)
- [progress_row.dart:20-84](file://lib/widgets/progress_row.dart#L20-L84)

### Theme Switching Mechanism
- Settings change triggers AppController.updateSettings, which persists and notifies.
- MaterialApp rebuilds with updated theme builders and ThemeMode.
- No hot reload required; changes take effect immediately after saving.

**Section sources**
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [main.dart:45-57](file://lib/main.dart#L45-L57)
- [app_theme.dart:234-363](file://lib/theme/app_theme.dart#L234-L363)

### Relationship Between Light and Dark Themes
- Dark theme is primary; light theme is a minimal fallback.
- Both use Material 3; dark theme applies custom accent/background colors.
- Light theme relies on seed-based ColorScheme; dark theme uses explicit scheme.

**Section sources**
- [app_theme.dart:234-363](file://lib/theme/app_theme.dart#L234-L363)

### Accessibility Considerations
- Typography helpers ensure readable line heights and weights.
- Interactive elements maintain sufficient contrast against backgrounds.
- Focus and selection states use accent colors for clarity.
- RTL layout ensures proper mirroring of controls and text direction.

**Section sources**
- [app_theme.dart:102-129](file://lib/theme/app_theme.dart#L102-L129)
- [main.dart:48-53](file://lib/main.dart#L48-L53)

## Dependency Analysis
The theme system exhibits low coupling and high cohesion:
- Tokens are consumed by theme builders and UI components.
- Settings model decouples theme mode from UI.
- Provider encapsulates persistence and state updates.

```mermaid
graph LR
Tokens["Design Tokens<br/>(colors, typography, spacing)"] --> ThemeDark["amaniDarkTheme"]
Tokens --> ThemeLight["amaniLightTheme"]
Settings["AppSettings"] --> ThemeDark
Settings --> ThemeLight
Controller["AppController"] --> Settings
Controller --> ThemeDark
Controller --> ThemeLight
Screens["Screens & Widgets"] --> Tokens
Screens --> ThemeDark
Screens --> ThemeLight
```

**Diagram sources**
- [app_theme.dart:10-129](file://lib/theme/app_theme.dart#L10-L129)
- [app_theme.dart:234-363](file://lib/theme/app_theme.dart#L234-L363)
- [app_settings.dart:26-55](file://lib/models/app_settings.dart#L26-L55)
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)

**Section sources**
- [app_theme.dart:10-363](file://lib/theme/app_theme.dart#L10-L363)
- [app_settings.dart:1-165](file://lib/models/app_settings.dart#L1-L165)
- [app_controller.dart:36-228](file://lib/providers/app_controller.dart#L36-L228)

## Performance Considerations
- Theme recomputation occurs only when settings change; avoid unnecessary rebuilds by batching updates.
- Prefer reusable design tokens to minimize repeated calculations.
- Keep shadow and gradient complexity reasonable for smooth scrolling.

## Troubleshooting Guide
Common issues and resolutions:
- Theme does not update after changing settings:
  - Ensure AppController.updateSettings is called and notifyListeners is invoked.
  - Verify MaterialApp theme/darkTheme builders are receiving updated settings.
- Colors appear incorrect:
  - Confirm accent/background hex values are valid and parseable.
  - Check that colorFromHex fallbacks are acceptable.
- RTL layout anomalies:
  - Confirm Directionality wrapper is present and locale is set to Arabic.

**Section sources**
- [app_controller.dart:223-228](file://lib/providers/app_controller.dart#L223-L228)
- [main.dart:45-53](file://lib/main.dart#L45-L53)
- [app_theme.dart:193-199](file://lib/theme/app_theme.dart#L193-L199)

## Conclusion
The theme system is designed around a cohesive set of tokens, a dark-first Material 3 implementation, and user-driven customization. It supports runtime theme changes, RTL layouts, and cultural adaptations while maintaining accessibility and performance. The modular structure enables easy extension and maintenance across screens and widgets.