# Recommendation Engine

<cite>
**Referenced Files in This Document**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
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
This document explains the RecommendationEngine component that powers the Action Center in the Amani Security Coach application. It describes how controls are transformed into actionable recommendations, prioritized by risk, effort, and implementation feasibility, and categorized into three buckets: critical immediate actions, quick wins, and strategic next steps. It also documents the underlying data models, filtering pipeline, and current configuration options that influence recommendation generation.

## Project Structure
The RecommendationEngine lives in the engine layer alongside the ScoringEngine. It consumes Control entities produced by the data service and integrates with the AppController to rebuild derived state after data loads or user interactions. The RecommendationsScreen renders the final categorized recommendations to the user.

```mermaid
graph TB
subgraph "Engine Layer"
RE["RecommendationEngine<br/>lib/engine/recommendation_engine.dart"]
SE["ScoringEngine<br/>lib/engine/scoring_engine.dart"]
end
subgraph "Models"
CTRL["Control<br/>lib/models/control.dart"]
end
subgraph "Providers"
AC["AppController<br/>lib/providers/app_controller.dart"]
end
subgraph "Screens"
RS["RecommendationsScreen<br/>lib/screens/recommendations_screen.dart"]
end
AC --> RE
AC --> SE
RE --> CTRL
AC --> CTRL
RS --> AC
```

**Diagram sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

**Section sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

## Core Components
- RecommendationEngine: Computes recommendation scores, filters eligible controls, sorts by score and risk, and partitions results into criticalNow, quickWins, and nextSteps categories.
- Control: The data model representing security controls with priority, effort, riskScore, effectiveStatus, effectiveExcluded, and optional recommendationScore.
- AppController: Orchestrates data loading, merges local overrides, applies filters, calculates scores, builds progress, and triggers recommendation generation.
- RecommendationsScreen: Renders the three recommendation categories to the user interface.

Key behaviors:
- Eligibility: Controls must not be compliant and not excluded to qualify for recommendations.
- Sorting: Primary sort by recommendation score (descending), secondary by riskScore (descending).
- Categorization: 
  - criticalNow: priority equals critical AND effectiveStatus equals non-compliant
  - nextSteps: priority equals high AND effectiveStatus equals non-compliant
  - quickWins: placeholder in current implementation

**Section sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

## Architecture Overview
The recommendation pipeline begins after AppController loads and normalizes control data. It then delegates to RecommendationEngine to compute scores and produce RecommendationResult, which the UI reads to render the Action Center.

```mermaid
sequenceDiagram
participant DS as "Data Service"
participant LS as "Local Storage"
participant AC as "AppController"
participant RE as "RecommendationEngine"
participant UI as "RecommendationsScreen"
DS-->>AC : "Load app data"
LS-->>AC : "Load statuses, exclusions, settings"
AC->>AC : "Merge and normalize controls"
AC->>AC : "applyFilters(), calculateScore()"
AC->>RE : "build(controls)"
RE->>RE : "_score(control), _reason(control)"
RE-->>AC : "RecommendationResult"
AC->>UI : "Expose recommendations"
UI-->>UI : "Render criticalNow, quickWins, nextSteps"
```

**Diagram sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

## Detailed Component Analysis

### RecommendationEngine
Responsibilities:
- Filter controls that are not compliant and not excluded.
- Compute a recommendation score per control using priority and effort weights, or fall back to a stored recommendationScore.
- Sort candidates by score and riskScore.
- Partition into criticalNow, quickWins, and nextSteps.

Algorithm highlights:
- Score calculation: If a control has a positive recommendationScore, use it; otherwise compute (riskScore × priorityWeight) / effortWeight.
- Priority weights: critical > high > medium > low.
- Effort weights: low < medium < high (higher effort reduces score).
- Sorting: Primary by score descending; tiebreak by riskScore descending.
- Categorization:
  - criticalNow: priority == critical AND effectiveStatus == non-compliant (limit 12)
  - nextSteps: priority == high AND effectiveStatus == non-compliant (limit 18)
  - quickWins: empty placeholder

```mermaid
classDiagram
class RecommendationEngine {
+build(controls) RecommendationResult
-_score(control) double
-_reason(control) String
-_priorityWeights Map
-_effortWeights Map
}
class RecommendationItem {
+control Control
+score double
+reason String
}
class RecommendationResult {
+criticalNow RecommendationItem[]
+quickWins RecommendationItem[]
+nextSteps RecommendationItem[]
+isEmpty bool
}
class Control {
+priority String
+effort String
+riskScore int
+effectiveStatus String
+effectiveExcluded bool
+recommendationScore double?
}
RecommendationEngine --> RecommendationItem : "produces"
RecommendationResult --> RecommendationItem : "contains"
RecommendationEngine --> Control : "consumes"
```

**Diagram sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)

**Section sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)

### Control Model
Key fields influencing recommendations:
- priority: categorical weight source for scoring.
- effort: denominator weight for scoring.
- riskScore: base risk factor.
- effectiveStatus: eligibility filter (non-compliant excludes compliant).
- effectiveExcluded: eligibility filter (excluded controls are ignored).
- recommendationScore: optional override for recommendation ordering.

Normalization and eligibility helpers:
- effectiveStatus normalizes not_assessed to non-compliant for evaluation.
- effectiveExcluded combines global and local exclusion flags.

**Section sources**
- [control.dart](file://lib/models/control.dart)

### AppController Integration
- Loads data and merges local overrides for statuses and exclusions.
- Applies filters (domain, priority, status, level, effort, complexity, type, platform).
- Recalculates security score and dashboard progress.
- Invokes RecommendationEngine via buildRecommendations() to refresh recommendations after data changes.

**Section sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)

### RecommendationsScreen Rendering
- Displays empty state when no recommendations exist.
- Renders two major sections:
  - "Critical Now": items from criticalNow
  - "Next Steps": combined items from quickWins and nextSteps

Note: quickWins is currently empty in the engine implementation.

**Section sources**
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

### Recommendation Generation Workflows

#### Workflow 1: Critical Immediate Actions
- Input: Controls with priority=critical and effectiveStatus=non-compliant.
- Output: Up to 12 items in criticalNow, sorted by score and risk.

```mermaid
flowchart TD
Start(["Start"]) --> Filter["Filter controls:<br/>effectiveStatus != compliant<br/>AND NOT effectiveExcluded"]
Filter --> Score["Compute score:<br/>if recommendationScore>0 use it<br/>else (riskScore * priorityWeight)/effortWeight"]
Score --> Sort["Sort by score desc,<br/>then riskScore desc"]
Sort --> SelectCritical["Select priority=critical<br/>AND effectiveStatus=non-compliant"]
SelectCritical --> Cap["Cap at 12"]
Cap --> Out(["criticalNow"])
```

**Diagram sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)

#### Workflow 2: Strategic Next Steps
- Input: Controls with priority=high and effectiveStatus=non-compliant.
- Output: Up to 18 items in nextSteps, sorted by score and risk.

```mermaid
flowchart TD
StartN(["Start"]) --> FilterN["Same filter as above"]
FilterN --> ScoreN["Same scoring as above"]
ScoreN --> SortN["Same sorting as above"]
SortN --> SelectHigh["Select priority=high<br/>AND effectiveStatus=non-compliant"]
SelectHigh --> CapN["Cap at 18"]
CapN --> OutN(["nextSteps"])
```

**Diagram sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)

#### Workflow 3: Quick Wins (Placeholder)
- Current implementation leaves quickWins empty; future extension could include medium-priority, low-effort, high-impact controls.

```mermaid
flowchart TD
StartQ(["Start"]) --> Placeholder["quickWins placeholder"]
Placeholder --> OutQ(["quickWins (empty)"])
```

**Diagram sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)

### Recommendation Categorization Criteria
- Risk score: Higher riskScore contributes positively to score and sorting.
- Status value: Non-compliant controls are eligible; compliant/excluded are not.
- Control dependencies: Effective status and exclusion flags determine inclusion.
- Priority weighting: Critical carries the highest weight; low the lowest.
- Effort weighting: Low effort increases recommendation score; high effort decreases it.
- Optional override: If recommendationScore exists and is positive, it overrides computed score.

**Section sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)

### Configuration Options
Current recommendation configuration is embedded in the engine:
- Priority weights: critical, high, medium, low
- Effort weights: low, medium, high
- Category caps: criticalNow (12), nextSteps (18)
- Reasoning tiers: based on riskScore thresholds

There are no runtime configuration hooks for recommendation thresholds or weights in the current code. App settings (theme, language, visibility toggles) do not affect recommendation computation.

**Section sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)

## Dependency Analysis
- RecommendationEngine depends on Control for scoring inputs and on the ScoringEngine for overall security metrics.
- AppController orchestrates data flow and triggers recommendation rebuilds after data mutations.
- RecommendationsScreen depends on AppController for current recommendations.

```mermaid
graph LR
AC["AppController"] --> RE["RecommendationEngine"]
AC --> CTRL["Control"]
RE --> CTRL
AC --> SE["ScoringEngine"]
RS["RecommendationsScreen"] --> AC
```

**Diagram sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

**Section sources**
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)

## Performance Considerations
- Filtering and sorting complexity: O(n log n) due to sorting; filtering is O(n).
- Memory: RecommendationItem list grows linearly with candidate count; caps reduce memory footprint for large datasets.
- Early exit: Excluding compliant and excluded controls reduces candidate size early.
- RecommendationScore override: Using precomputed scores avoids recomputation when present.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- No recommendations displayed:
  - Verify controls are not all compliant or excluded.
  - Confirm effectiveStatus normalization is working as expected.
- Unexpected ordering:
  - Check that recommendationScore overrides are intended and positive.
  - Review priority and effort values for controls.
- Category appears empty:
  - quickWins is intentionally empty in current implementation.
  - Ensure priority and status filters are not excluding items unintentionally.

**Section sources**
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)

## Conclusion
The RecommendationEngine provides a focused, deterministic recommendation pipeline that emphasizes high-risk, low-effort, and immediately applicable controls. Its design cleanly separates scoring, filtering, and categorization, enabling straightforward extension for additional categories like quickWins. While current configuration is hardcoded, the modular structure supports future runtime customization of thresholds and weights.