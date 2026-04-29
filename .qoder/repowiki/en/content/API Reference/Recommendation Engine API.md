# Recommendation Engine API

<cite>
**Referenced Files in This Document**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)
- [control.dart](file://lib/models/control.dart)
- [app_formatters.dart](file://lib/utils/app_formatters.dart)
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
This document provides API documentation for the RecommendationEngine class that powers priority-based recommendations for security improvements in Amani Security Coach. It explains the build() method that processes control data and returns RecommendationResult objects containing criticalNow, quickWins, and nextSteps lists. The documentation covers recommendation categorization logic, priority assignment algorithms, filtering mechanisms, integration with AppController for dynamic updates, and performance considerations for real-time recommendation generation.

## Project Structure
The recommendation system spans three primary areas:
- Engine: Core recommendation logic and data models
- Providers: Application state management and integration
- Screens: UI consumption of recommendations

```mermaid
graph TB
subgraph "Engine Layer"
RE["RecommendationEngine<br/>build(), _score(), _reason()"]
RI["RecommendationItem<br/>control, score, reason"]
RR["RecommendationResult<br/>criticalNow, quickWins, nextSteps"]
end
subgraph "Providers Layer"
AC["AppController<br/>buildRecommendations()"]
end
subgraph "UI Layer"
RS["RecommendationsScreen<br/>renders recommendations"]
end
subgraph "Models"
CTRL["Control<br/>priority, effort, riskScore,<br/>effectiveStatus, effectiveExcluded"]
end
AC --> RE
RE --> RI
RE --> RR
AC --> RR
RS --> RR
RI --> CTRL
```

**Diagram sources**
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_controller.dart:36-461](file://lib/providers/app_controller.dart#L36-L461)
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)

**Section sources**
- [recommendation_engine.dart:1-98](file://lib/engine/recommendation_engine.dart#L1-L98)
- [app_controller.dart:1-481](file://lib/providers/app_controller.dart#L1-L481)
- [recommendations_screen.dart:1-255](file://lib/screens/recommendations_screen.dart#L1-L255)
- [control.dart:18-306](file://lib/models/control.dart#L18-L306)

## Core Components
This section documents the primary classes and their roles in the recommendation pipeline.

- RecommendationItem: Represents a single recommendation with associated control, computed score, and rationale.
- RecommendationResult: Aggregates recommendations into three categories: criticalNow, quickWins, nextSteps.
- RecommendationEngine: Implements the recommendation algorithm and categorization logic.
- AppController: Orchestrates data loading, filtering, scoring, progress calculation, and recommendation building.
- Control: Domain model representing security controls with priority, effort, riskScore, and status fields.

Key behaviors:
- RecommendationItem holds the control instance, a numeric score, and a localized reason string.
- RecommendationResult exposes three recommendation lists and an isEmpty property for UI checks.
- RecommendationEngine filters controls by compliance and exclusion, computes scores, sorts candidates, and partitions them into categories.
- AppController integrates the engine into the reactive state lifecycle and exposes recommendations to the UI.

**Section sources**
- [recommendation_engine.dart:3-28](file://lib/engine/recommendation_engine.dart#L3-L28)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_controller.dart:36-75](file://lib/providers/app_controller.dart#L36-L75)
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)

## Architecture Overview
The recommendation pipeline follows a clean separation of concerns:
- Data ingestion: AppController loads controls and merges local overrides.
- Filtering: Controls are filtered by domain, priority, status, level, effort, complexity, type, and platform.
- Scoring: Security score is calculated separately; recommendations use a dedicated scoring algorithm.
- Recommendation building: RecommendationEngine processes filtered controls into prioritized lists.
- UI rendering: RecommendationsScreen consumes RecommendationResult and displays actionable items.

```mermaid
sequenceDiagram
participant UI as "RecommendationsScreen"
participant AC as "AppController"
participant RE as "RecommendationEngine"
participant CTRL as "Control"
UI->>AC : Access recommendations
AC->>RE : build(controls)
RE->>CTRL : Filter by effectiveStatus and effectiveExcluded
RE->>RE : Compute score per control
RE->>RE : Sort candidates by score and riskScore
RE-->>AC : RecommendationResult(criticalNow, quickWins, nextSteps)
AC-->>UI : Render recommendations
```

**Diagram sources**
- [recommendations_screen.dart:20-56](file://lib/screens/recommendations_screen.dart#L20-L56)
- [app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

## Detailed Component Analysis

### RecommendationEngine API
The RecommendationEngine class provides a single public method, build(), which transforms a list of Control objects into a RecommendationResult. Internally, it defines:
- Priority and effort weight constants for scoring.
- A scoring function that either uses a precomputed recommendationScore or calculates a weighted score based on riskScore, priority, and effort.
- A reason generator that produces category-specific rationale messages.

```mermaid
classDiagram
class RecommendationEngine {
+build(controls) RecommendationResult
-_score(control) double
-_reason(control) String
-_priorityWeights Map
-_effortWeights Map
}
class RecommendationResult {
+criticalNow RecommendationItem[]
+quickWins RecommendationItem[]
+nextSteps RecommendationItem[]
+isEmpty bool
}
class RecommendationItem {
+control Control
+score double
+reason String
}
class Control {
+priority String
+effort String
+riskScore int
+effectiveStatus String
+effectiveExcluded bool
+recommendationScore double?
}
RecommendationEngine --> RecommendationResult : "produces"
RecommendationEngine --> RecommendationItem : "creates"
RecommendationResult --> RecommendationItem : "contains"
RecommendationItem --> Control : "references"
```

**Diagram sources**
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [recommendation_engine.dart:15-28](file://lib/engine/recommendation_engine.dart#L15-L28)
- [recommendation_engine.dart:3-13](file://lib/engine/recommendation_engine.dart#L3-L13)
- [control.dart:56-105](file://lib/models/control.dart#L56-L105)

#### build() Method
Processing logic:
- Filters controls where effectiveStatus is not compliant and effectiveExcluded is false.
- Computes a score for each candidate using _score().
- Sorts candidates by descending score, then by descending riskScore as a tiebreaker.
- Partitions sorted candidates into:
  - criticalNow: Items with priority 'critical' and effectiveStatus 'non-compliant', limited to 12 items.
  - quickWins: Placeholder list (currently empty).
  - nextSteps: Items with priority 'high' and effectiveStatus 'non-compliant', limited to 18 items.

```mermaid
flowchart TD
Start(["build(controls)"]) --> Filter["Filter controls by effectiveStatus != 'compliant'<br/>and effectiveExcluded == false"]
Filter --> Score["Compute score per control using _score()"]
Score --> Sort["Sort by score desc, then riskScore desc"]
Sort --> Partition["Partition into:<br/>criticalNow (priority='critical', status='non-compliant', limit=12)<br/>quickWins (empty)<br/>nextSteps (priority='high', status='non-compliant', limit=18)"]
Partition --> Result["Return RecommendationResult"]
```

**Diagram sources**
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

**Section sources**
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

#### Scoring and Reasoning
Scoring algorithm:
- If recommendationScore is present and positive, it is used directly.
- Otherwise, the score equals (riskScore × priorityWeight) / effortWeight, where weights are:
  - Priority weights: critical=4.0, high=3.0, medium=2.0, low=1.0
  - Effort weights: low=1.0, medium=1.35, high=1.8

Reason generation:
- High-impact rationale for riskScore ≥ 45
- Significant impact rationale for riskScore ≥ 40
- Gradual improvement rationale otherwise

**Section sources**
- [recommendation_engine.dart:78-96](file://lib/engine/recommendation_engine.dart#L78-L96)

### RecommendationResult and RecommendationItem
RecommendationResult aggregates three recommendation lists:
- criticalNow: Immediate actions for critical priority non-compliant controls.
- quickWins: Placeholder for short-term wins (currently empty).
- nextSteps: Strategic next steps for high priority non-compliant controls.

RecommendationItem encapsulates:
- control: The underlying Control instance
- score: Numeric priority score used for sorting
- reason: Category-specific rationale message

**Section sources**
- [recommendation_engine.dart:15-28](file://lib/engine/recommendation_engine.dart#L15-L28)
- [recommendation_engine.dart:3-13](file://lib/engine/recommendation_engine.dart#L3-L13)

### Integration with AppController
AppController orchestrates the recommendation pipeline:
- Loads application data, merges local statuses and exclusions, and applies control overrides.
- Applies filters (domain, priority, status, level, effort, complexity, type, platform).
- Recalculates derived metrics (security score, dashboard progress).
- Invokes RecommendationEngine.build() to produce RecommendationResult.
- Exposes recommendations via a getter consumed by the UI.

```mermaid
sequenceDiagram
participant AC as "AppController"
participant RE as "RecommendationEngine"
participant UI as "RecommendationsScreen"
AC->>AC : loadData()
AC->>AC : applyFilters()
AC->>AC : calculateScore()
AC->>AC : buildDashboardProgress()
AC->>RE : build(controls)
RE-->>AC : RecommendationResult
AC-->>UI : recommendations getter
UI-->>UI : render lists
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-457](file://lib/providers/app_controller.dart#L423-L457)
- [app_controller.dart:459-461](file://lib/providers/app_controller.dart#L459-L461)
- [recommendations_screen.dart:20-56](file://lib/screens/recommendations_screen.dart#L20-L56)

**Section sources**
- [app_controller.dart:36-75](file://lib/providers/app_controller.dart#L36-L75)
- [app_controller.dart:148-290](file://lib/providers/app_controller.dart#L148-L290)
- [app_controller.dart:383-468](file://lib/providers/app_controller.dart#L383-L468)

### UI Consumption in RecommendationsScreen
RecommendationsScreen renders:
- An empty state when recommendations are complete
- Two action sections:
  - "Critical Now": Displays criticalNow items
  - "Next Steps": Concatenates quickWins and nextSteps
Each item card shows:
- Control title and domain/level badges
- Computed score badge
- Reason text
- Action button to open control details

**Section sources**
- [recommendations_screen.dart:15-57](file://lib/screens/recommendations_screen.dart#L15-L57)
- [recommendations_screen.dart:59-218](file://lib/screens/recommendations_screen.dart#L59-L218)
- [app_formatters.dart:3-156](file://lib/utils/app_formatters.dart#L3-L156)

## Dependency Analysis
The recommendation system exhibits clear layering:
- Engine depends on models/control.dart for data structures.
- Providers depend on engine/recommendation_engine.dart and models/control.dart for state orchestration.
- UI depends on providers/app_controller.dart and engine/recommendation_engine.dart for rendering.

```mermaid
graph LR
CTRL["models/control.dart"] --> RE["engine/recommendation_engine.dart"]
CTRL --> AC["providers/app_controller.dart"]
RE --> AC
AC --> RS["screens/recommendations_screen.dart"]
AC --> AF["utils/app_formatters.dart"]
```

**Diagram sources**
- [control.dart:18-145](file://lib/models/control.dart#L18-L145)
- [recommendation_engine.dart:1-2](file://lib/engine/recommendation_engine.dart#L1-L2)
- [app_controller.dart:5-12](file://lib/providers/app_controller.dart#L5-L12)
- [recommendations_screen.dart:1-10](file://lib/screens/recommendations_screen.dart#L1-L10)
- [app_formatters.dart:1-2](file://lib/utils/app_formatters.dart#L1-L2)

**Section sources**
- [recommendation_engine.dart:1-2](file://lib/engine/recommendation_engine.dart#L1-L2)
- [app_controller.dart:5-12](file://lib/providers/app_controller.dart#L5-L12)
- [recommendations_screen.dart:1-10](file://lib/screens/recommendations_screen.dart#L1-L10)

## Performance Considerations
Real-time recommendation generation involves:
- Filtering: O(n) pass over controls
- Scoring: O(n) pass with constant-time operations
- Sorting: O(m log m) where m is the number of candidates
- Partitioning: O(m) to create criticalNow and nextSteps lists

Optimization opportunities:
- Precompute recommendationScore in Control when available to avoid repeated calculations.
- Cache sorted candidate lists during filter changes to minimize recomputation.
- Limit initial candidate set by pre-filtering on priority/status to reduce sort workload.
- Consider lazy evaluation of quickWins when populated later.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- No recommendations displayed:
  - Verify that controls are loaded and not fully compliant or excluded.
  - Confirm that AppController.buildRecommendations() is invoked after data changes.
- Unexpected empty quickWins:
  - quickWins is intentionally empty in current implementation; populate as part of future enhancements.
- Incorrect prioritization:
  - Ensure priority and effort values match supported enumerations.
  - Validate that riskScore values are reasonable and non-negative.
- UI not updating:
  - Confirm that AppController.notifyListeners() is called after rebuilding recommendations.

**Section sources**
- [app_controller.dart:459-468](file://lib/providers/app_controller.dart#L459-L468)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Conclusion
The RecommendationEngine provides a focused, extensible foundation for generating priority-based recommendations. Its build() method efficiently filters, scores, sorts, and partitions controls into actionable categories. Integration with AppController ensures dynamic updates, while the UI layer delivers clear, localized guidance. Future enhancements can include populated quickWins, configurable limits, and richer categorization criteria.