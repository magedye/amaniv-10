# Security Assessment Engine

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_controller.dart](file://lib/providers/app_controller.dart)
- [scoring_engine.dart](file://lib/engine/scoring_engine.dart)
- [recommendation_engine.dart](file://lib/engine/recommendation_engine.dart)
- [control.dart](file://lib/models/control.dart)
- [app_data.dart](file://lib/models/app_data.dart)
- [app_settings.dart](file://lib/models/app_settings.dart)
- [app_data_service.dart](file://lib/services/app_data_service.dart)
- [local_storage_service.dart](file://lib/services/local_storage_service.dart)
- [dashboard_screen.dart](file://lib/screens/dashboard_screen.dart)
- [recommendations_screen.dart](file://lib/screens/recommendations_screen.dart)
- [control_detail_screen.dart](file://lib/screens/control_detail_screen.dart)
- [amani-ui-ready.json](file://assets/data/amani-ui-ready.json)
- [amani-scoring-config.json](file://amani-scoring-config.json)
- [amani-architecture-report.md](file://amani-architecture-report.md)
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
This document describes the Security Assessment Engine that powers the Amani Security Coach application. It focuses on two core engines:
- ScoringEngine: Computes a weighted security score across 144 controls organized into 9 domains, using risk, status, and asset values.
- RecommendationEngine: Generates prioritized recommendations categorized as critical immediate actions, quick wins, and strategic next steps.

The documentation explains the risk assessment methodology, priority weighting systems, control lifecycle management (status tracking, exclusions, duplicates), configuration options, and concrete examples drawn from the codebase.

## Project Structure
The Security Assessment Engine resides in the Flutter application under lib/engine and integrates with the provider-driven AppController for orchestration. Data is loaded from assets and persisted locally via SharedPreferences.

```mermaid
graph TB
subgraph "Presentation Layer"
UI_Dashboard["DashboardScreen"]
UI_Recommendations["RecommendationsScreen"]
UI_ControlDetail["ControlDetailScreen"]
end
subgraph "Application Orchestration"
Provider["AppController"]
end
subgraph "Engines"
Scoring["ScoringEngine"]
RecEngine["RecommendationEngine"]
end
subgraph "Models & Services"
ControlModel["Control model"]
AppDataModel["AppData model"]
SettingsModel["AppSettings model"]
DataService["AppDataService"]
Storage["LocalStorageService"]
end
UI_Dashboard --> Provider
UI_Recommendations --> Provider
UI_ControlDetail --> Provider
Provider --> Scoring
Provider --> RecEngine
Provider --> ControlModel
Provider --> AppDataModel
Provider --> SettingsModel
Provider --> DataService
Provider --> Storage
DataService --> AppDataModel
AppDataModel --> ControlModel
Storage --> SettingsModel
Storage --> ControlModel
```

**Diagram sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [recommendation_engine.dart:1-97](file://lib/engine/recommendation_engine.dart#L1-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)

**Section sources**
- [main.dart:10-60](file://lib/main.dart#L10-L60)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Core Components
- ScoringEngine: Implements a weighted security score calculation using risk scores and status multipliers, excluding controls marked as excluded.
- RecommendationEngine: Builds recommendations by scoring controls based on risk, priority, and effort weights, then categorizing them into critical immediate actions, quick wins, and next steps.
- Control model: Encapsulates control metadata, risk scores, priority, effort, status, exclusions, duplicates, and UX labels.
- AppController: Loads data, merges local overrides, applies filters, calculates score, builds dashboard progress, and generates recommendations.

**Section sources**
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [recommendation_engine.dart:1-97](file://lib/engine/recommendation_engine.dart#L1-L97)
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Architecture Overview
The engines integrate with the AppController to process the control dataset, compute derived metrics, and present actionable insights.

```mermaid
sequenceDiagram
participant UI as "UI Screens"
participant AC as "AppController"
participant DS as "AppDataService"
participant LS as "LocalStorageService"
participant SC as "ScoringEngine"
participant RE as "RecommendationEngine"
UI->>AC : loadData()
AC->>DS : loadAppData()
DS-->>AC : AppData
AC->>LS : loadStatuses()/loadExcluded()/loadSettings()
LS-->>AC : Overrides and preferences
AC->>AC : merge controls with overrides
AC->>AC : _rebuildDerived()
AC->>SC : calculateSecurityScore(controls)
SC-->>AC : securityScore
AC->>AC : buildDashboardProgress()
AC->>RE : build(controls)
RE-->>AC : RecommendationResult
AC-->>UI : notifyListeners()
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

## Detailed Component Analysis

### ScoringEngine
The ScoringEngine computes a normalized security score across included controls (excluding those marked excluded). It uses:
- Risk score per control (integer).
- Status value multiplier mapped from effective status.
- Exclusion filter applied via effectiveExcluded.

Processing logic:
- Filters out excluded controls.
- Sums total risk and achieved risk (risk × status value).
- Returns zero if total risk is zero; otherwise, achieved/total × 100.

```mermaid
flowchart TD
Start(["calculateSecurityScore Entry"]) --> Filter["Filter controls by effectiveExcluded"]
Filter --> Init["Initialize totalRisk=0, achieved=0"]
Init --> Loop{"For each included control"}
Loop --> |Yes| Calc["risk = control.riskScore<br/>statusValue = statusValues[effectiveStatus]<br/>totalRisk += risk<br/>achieved += risk*statusValue"]
Calc --> Loop
Loop --> |No| CheckZero{"totalRisk == 0?"}
CheckZero --> |Yes| ReturnZero["Return 0"]
CheckZero --> |No| Compute["Return (achieved/totalRisk)*100"]
ReturnZero --> End(["Exit"])
Compute --> End
```

**Diagram sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

**Section sources**
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)

### RecommendationEngine
The RecommendationEngine produces a RecommendationResult with three categories:
- criticalNow: Top items where priority is critical and effective status is non-compliant.
- quickWins: Placeholder list (currently empty).
- nextSteps: Items where priority is high and effective status is non-compliant.

Scoring mechanism:
- Uses control.recommendationScore if available and positive; otherwise, computes a recommendation score from riskScore, priority weight, and effort weight.
- Priority weights: critical=4.0, high=3.0, medium=2.0, low=1.0.
- Effort weights: low=1.0, medium=1.35, high=1.8.
- Sorting criteria: primary by recommendation score descending, secondary by riskScore descending.

Reasoning:
- Provides a short Arabic reason based on riskScore thresholds.

```mermaid
classDiagram
class RecommendationEngine {
+build(controls) RecommendationResult
-_score(control) double
-_reason(control) String
<<static>> _priorityWeights
<<static>> _effortWeights
}
class RecommendationResult {
+RecommendationItem[] criticalNow
+RecommendationItem[] quickWins
+RecommendationItem[] nextSteps
+isEmpty bool
}
class RecommendationItem {
+Control control
+double score
+String reason
}
RecommendationEngine --> RecommendationResult : "produces"
RecommendationResult --> RecommendationItem : "contains"
```

**Diagram sources**
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)

**Section sources**
- [recommendation_engine.dart:1-97](file://lib/engine/recommendation_engine.dart#L1-L97)

### Control Lifecycle Management
Lifecycle encompasses loading, merging overrides, filtering, updating status/exclusions, and rebuilding derived metrics.

Key operations:
- Load data from assets and local storage.
- Merge user-assigned statuses and exclusions with base controls.
- Apply filters (domain, priority, status, level, effort, complexity, type, platform, completion view).
- Update status and exclusions persistently.
- Rebuild derived metrics: filtered controls, security score, dashboard progress, recommendations.

```mermaid
sequenceDiagram
participant AC as "AppController"
participant LS as "LocalStorageService"
participant SC as "ScoringEngine"
participant RE as "RecommendationEngine"
AC->>LS : loadStatuses(), loadExcluded(), loadSettings()
LS-->>AC : statuses, excluded, settings
AC->>AC : merge controls with local overrides
AC->>AC : applyFilters()
AC->>SC : calculateSecurityScore(controls)
AC->>AC : buildDashboardProgress()
AC->>RE : build(controls)
AC-->>AC : _rebuildDerived()
```

**Diagram sources**
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)

**Section sources**
- [app_controller.dart:148-290](file://lib/providers/app_controller.dart#L148-L290)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)

### Status Tracking, Exclusions, and Duplicates
- Status tracking: effectiveStatus resolves localStatus if present, otherwise userStatus; not_assessed normalizes to non-compliant for scoring.
- Exclusions: effectiveExcluded considers both global excluded and localExcluded flags.
- Duplicates: Controls may be marked duplicateCandidate and grouped via duplicateGroup; parent-child relationships exist for grouped controls.

```mermaid
flowchart TD
A["Load Control"] --> B["Read userStatus"]
B --> C{"Has localStatus?"}
C --> |Yes| D["effectiveStatus = localStatus (normalized)"]
C --> |No| E["effectiveStatus = userStatus (normalized)"]
D --> F["effectiveExcluded = excluded OR localExcluded"]
E --> F
F --> G["Included in scoring if NOT effectiveExcluded"]
```

**Diagram sources**
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)

**Section sources**
- [control.dart:100-105](file://lib/models/control.dart#L100-L105)
- [app_controller.dart:427-457](file://lib/providers/app_controller.dart#L427-L457)

### Risk Assessment Methodology and Weighting Systems
- Risk score: integer stored per control.
- Status values: compliant=1.0, partial=0.5, non-compliant=0.0, not_assessed=0.0.
- Security score formula: sum(risk × status) / sum(risk) × 100.
- Recommendation scoring: (riskScore × priorityWeight) / effortWeight, with weights:
  - Priority: critical=4.0, high=3.0, medium=2.0, low=1.0.
  - Effort: low=1.0, medium=1.35, high=1.8.
- Quick wins: placeholder in current implementation; UX label "critical_now" exists for prioritization.

Note: The scoring configuration JSON defines formulas and weights, but the runtime engines use their own constants for recommendation scoring and status values.

**Section sources**
- [scoring_engine.dart:3-9](file://lib/engine/scoring_engine.dart#L3-L9)
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:31-42](file://lib/engine/recommendation_engine.dart#L31-L42)
- [amani-scoring-config.json:1-42](file://amani-scoring-config.json#L1-L42)

### Control Data Model and Examples
The Control model includes fields for riskScore, priority, effort, complexity, userStatus, quickWin, tags, threats, auditSteps, fixSteps, family, parent, duplicateCandidate, duplicateGroup, isGrouped, recommendationScore, uxLabel, excluded, and UI toggles.

Examples from the dataset:
- Data backup controls in duplicate group DUP-01 with riskScore 48 and ux_label "critical_now".
- Permission management controls with priority critical and effort medium.

**Section sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [amani-ui-ready.json:65-179](file://assets/data/amani-ui-ready.json#L65-L179)
- [amani-ui-ready.json:183-200](file://assets/data/amani-ui-ready.json#L183-L200)

### Configuration Options and Parameters
- ScoringEngine:
  - statusValues mapping for compliance states.
- RecommendationEngine:
  - Static priorityWeights and effortWeights.
  - RecommendationItem includes control, score, and reason.
  - RecommendationResult includes criticalNow, quickWins, nextSteps lists.
- AppSettings:
  - UI visibility toggles for risk score, tags, threats, audit steps, fix steps, and column displays.
  - Theme mode selection and accent/background colors.
- Scoring configuration JSON:
  - score_formula: risk_score, priority_score, recommendation_score.
  - priority_weights and effort_weights.
  - status_values mapping.
  - security_score: recommended_user_status_field, max_control_score_field, status_multiplier_source, suggested_formula.
  - filter_fields array.

**Section sources**
- [scoring_engine.dart:3-9](file://lib/engine/scoring_engine.dart#L3-L9)
- [recommendation_engine.dart:30-97](file://lib/engine/recommendation_engine.dart#L30-L97)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [amani-scoring-config.json:1-42](file://amani-scoring-config.json#L1-L42)

### Concrete Examples from the Codebase
- Scoring calculation:
  - See [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25) for the security score computation pipeline.
- Recommendation generation:
  - See [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76) for candidate filtering and categorization.
- Control processing workflow:
  - See [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194) for data loading and merging.
  - See [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421) for filtering logic.
  - See [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468) for rebuilding derived metrics.
- Status and exclusion updates:
  - See [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221) for status updates and persistence.
  - See [app_controller.dart:209-221](file://lib/providers/app_controller.dart#L209-L221) for toggling exclusions and persistence.

**Section sources**
- [scoring_engine.dart:11-25](file://lib/engine/scoring_engine.dart#L11-L25)
- [recommendation_engine.dart:44-76](file://lib/engine/recommendation_engine.dart#L44-L76)
- [app_controller.dart:148-194](file://lib/providers/app_controller.dart#L148-L194)
- [app_controller.dart:383-421](file://lib/providers/app_controller.dart#L383-L421)
- [app_controller.dart:423-468](file://lib/providers/app_controller.dart#L423-L468)
- [app_controller.dart:196-221](file://lib/providers/app_controller.dart#L196-L221)
- [app_controller.dart:209-221](file://lib/providers/app_controller.dart#L209-L221)

## Dependency Analysis
The engines depend on the Control model and are orchestrated by AppController, which coordinates data loading, persistence, filtering, and UI updates.

```mermaid
graph LR
Control["Control model"] --> Scoring["ScoringEngine"]
Control --> Rec["RecommendationEngine"]
AppController["AppController"] --> Scoring
AppController --> Rec
AppController --> Control
AppController --> AppData["AppData"]
AppController --> Settings["AppSettings"]
AppDataService["AppDataService"] --> AppData
LocalStorage["LocalStorageService"] --> AppController
```

**Diagram sources**
- [control.dart:18-261](file://lib/models/control.dart#L18-L261)
- [scoring_engine.dart:1-26](file://lib/engine/scoring_engine.dart#L1-L26)
- [recommendation_engine.dart:1-97](file://lib/engine/recommendation_engine.dart#L1-L97)
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)
- [app_data.dart:6-44](file://lib/models/app_data.dart#L6-L44)
- [app_settings.dart:3-151](file://lib/models/app_settings.dart#L3-L151)
- [app_data_service.dart:7-47](file://lib/services/app_data_service.dart#L7-L47)
- [local_storage_service.dart:36-85](file://lib/services/local_storage_service.dart#L36-L85)

**Section sources**
- [app_controller.dart:36-481](file://lib/providers/app_controller.dart#L36-L481)

## Performance Considerations
- Filtering and rebuilding are O(n) over controls; batching updates and minimizing rebuilds improves responsiveness.
- Recommendation sorting uses two keys; consider caching recommendation scores to avoid recomputation.
- Exclusion and status normalization occur per control; ensure minimal redundant computations during frequent UI updates.

## Troubleshooting Guide
Common issues and remedies:
- Invalid control JSON during import:
  - The import method validates JSON structure and throws formatted exceptions for invalid or empty datasets.
  - See [app_controller.dart:258-280](file://lib/providers/app_controller.dart#L258-L280).
- Resetting assessments:
  - Reset clears local statuses and exclusions, reverting to non-compliant and not excluded states.
  - See [app_controller.dart:282-290](file://lib/providers/app_controller.dart#L282-L290).
- Local storage persistence:
  - Statuses and exclusions are saved to SharedPreferences; verify keys and JSON encoding.
  - See [local_storage_service.dart:57-85](file://lib/services/local_storage_service.dart#L57-L85).
- Data loading failures:
  - AppDataService caches parsed data and throws descriptive exceptions on malformed assets.
  - See [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28).

**Section sources**
- [app_controller.dart:258-290](file://lib/providers/app_controller.dart#L258-L290)
- [local_storage_service.dart:57-85](file://lib/services/local_storage_service.dart#L57-L85)
- [app_data_service.dart:13-28](file://lib/services/app_data_service.dart#L13-L28)

## Conclusion
The Security Assessment Engine provides a robust framework for computing a weighted security score and generating prioritized recommendations across 144 controls in 9 domains. Its design emphasizes clear separation of concerns, persistent local overrides, and extensible weighting systems. The current recommendation pipeline focuses on critical and high-priority items, with placeholders for quick wins and next steps. The architecture supports future enhancements such as configurable recommendation scoring and richer UX categorization.

## Appendices

### Data Model Overview
```mermaid
erDiagram
CONTROL {
string id PK
string domain
string priority
string effort
int risk_score
string user_status
boolean quick_win
string family
string duplicate_group
boolean duplicate_candidate
boolean is_grouped
double recommendation_score
string ux_label
boolean excluded
}
```

**Diagram sources**
- [control.dart:56-86](file://lib/models/control.dart#L56-L86)

### Control Families and Duplicates Summary
- Total controls: 144.
- Duplicate groups: 7.
- Parent-child mappings documented for grouped controls.

**Section sources**
- [amani-architecture-report.md:1-45](file://amani-architecture-report.md#L1-L45)