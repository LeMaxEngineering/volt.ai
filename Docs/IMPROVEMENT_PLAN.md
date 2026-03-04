# VOLT.AI — Comprehensive Improvement & Expansion Plan

**Date**: March 2026  
**Scope**: Full codebase audit, security review, competitive analysis, and new module proposals

---

## TABLE OF CONTENTS

1. [Current State Summary](#1-current-state-summary)
2. [Security Audit Findings](#2-security-audit-findings)
3. [Blueprint / Unifilar Diagram Scanner Assessment](#3-blueprint--unifilar-diagram-scanner-assessment)
4. [Competitive Landscape & Ideas to Replicate](#4-competitive-landscape--ideas-to-replicate)
5. [New Modules & Services Roadmap](#5-new-modules--services-roadmap)
6. [Electrical Panel Schedule Builder Module](#6-electrical-panel-schedule-builder-module)
7. [AI Differentiation Strategy](#7-ai-differentiation-strategy)
8. [Code Quality & Architecture Improvements](#8-code-quality--architecture-improvements)
9. [Monetization Strategy](#9-monetization-strategy)
10. [Prioritized Execution Roadmap](#10-prioritized-execution-roadmap)

---

## 1. CURRENT STATE SUMMARY

### What Exists Today

| Area | Status | Details |
|------|--------|---------|
| **Motor Calculator** | ✅ Complete | Art. 430 — FLC, conductor sizing (125%), breaker (250%), EGC, conduit. Tables 430.250, 310.16, 250.122. |
| **Feeder Calculator** | ✅ Complete | Art. 215/220 — demand factors, continuous load multiplier, neutral sizing, OCPD. |
| **Voltage Drop** | ✅ Complete | FPN 210.19/215.2 — auto-size or evaluate specific AWG, evaluation table, multi-load-type support (A/kVA/kW/HP). |
| **Blueprint Analysis** | ✅ MVP | Cloud Vision OCR + Cloud Function `parseUnifilarDiagramV2` — keyword-based entity extraction, NEC enrichment, completeness scoring. |
| **Camera Scan** | ✅ Complete | Motor nameplate capture → Cloud Function `analyzeNameplate` → auto-fill. |
| **AI Procedures** | ⚠️ Local Only | `generateAIProcedure` currently returns a local template; no live LLM call to Cloud Function yet. |
| **Project Management** | ✅ Complete | CRUD projects, attach calculations & diagram scans, per-user Firestore scoping. |
| **PDF Reports** | ✅ Complete | `PdfService` generates detailed technical reports with NEC citations and legal disclaimers. |
| **Auth** | ✅ Complete | Google, Apple, Email/Password, Guest mode. |
| **Compliance Audit** | 📋 Planned | `compliance_audit_engine_plan.md` exists but no code. |
| **Scenario Calc** | ✅ Exists | `scenario_input_screen.dart` + `scenario_results_screen.dart` — comparative scenario analysis. |

### Tech Stack

- **Frontend**: Flutter 3.x / Dart (Provider state management)
- **Backend**: Firebase (Auth, Firestore, Storage, Cloud Functions)
- **AI/Vision**: Google Cloud Vision API (OCR), local procedure templates (LLM stubs)
- **NEC Data**: JSON assets (430.250, 310.16, 250.122, feeder demand factors) with embedded fallbacks

---

## 2. SECURITY AUDIT FINDINGS

### ✅ What's Done Right

1. **Firestore rules** (`firestore.rules`) — Properly scoped: `isOwner(userId)` check on every path. Default deny (`allow read, write: if false`) for unmatched paths.
2. **Storage rules** (`storage.rules`) — Owner-only access, 10 MB upload limit, image-only content type validation.
3. **Cloud Function auth** — `parseUnifilarDiagramV2` correctly verifies `context.auth` and uses `context.auth.uid` (not client-supplied UID) to build Firestore paths. This prevents IDOR attacks.
4. **Firebase options** — API keys for Android/iOS are injected via `--dart-define` at build time, not hardcoded in source.
5. **No hardcoded secrets** in Dart code.

### ⚠️ Issues & Recommendations

| # | Severity | Issue | Location | Recommendation |
|---|----------|-------|----------|----------------|
| S1 | **HIGH** | Web API key & App ID are hardcoded as default values | `firebase_options.dart:50-55` | Remove `defaultValue` for web keys; require `--dart-define` like Android/iOS. Even though web API keys are inherently public, the App ID should not have a default. |
| S2 | **MEDIUM** | No password strength validation on email sign-up | `firebase_service.dart:241-264` | Add client-side validation (min 8 chars, mixed case, numbers) before calling `createUserWithEmailAndPassword`. Firebase only enforces 6-char minimum. |
| S3 | **MEDIUM** | No rate limiting on Cloud Functions | `functions/index.js` | Add Firebase App Check to Cloud Functions to prevent abuse. Implement per-user rate limiting for `parseUnifilarDiagramV2` and `analyzeNameplate`. |
| S4 | **MEDIUM** | Storage rules only allow `image/*` but app sends PDFs | `storage.rules:20`, `project_provider.dart:319` | The `_contentTypeForFileName` method maps `.pdf` → `application/pdf`, but storage rules reject non-image uploads. Either update storage rules to allow `application/pdf` or convert PDFs to images before upload. |
| S5 | **LOW** | Error messages leak implementation details via `debugPrint` | Multiple files | Replace `debugPrint` with structured logging (`dev.log`) in production builds. Use `kDebugMode` guards. |
| S6 | **LOW** | No input sanitization for project names/codes | `firebase_service.dart:466-468` | Trim and sanitize user input (strip HTML/scripts) before writing to Firestore to prevent XSS if data is rendered in web views. Currently only `.trim()` is applied. |
| S7 | **LOW** | Guest users can access calculators without auth | `welcome_screen.dart:33-34` | Acceptable for offline calculations, but guest-mode should clearly disable cloud features (save/export/blueprint) — currently it silently returns `null`. Consider showing a prompt to sign in when cloud features are attempted. |
| S8 | **INFO** | `_googleSignIn.signOut()` called even for non-Google users | `firebase_service.dart:268-273` | Wrap in try-catch or check provider before calling (already has try-catch, low risk). |
| S9 | **INFO** | No Firebase App Check integration | Global | Add App Check with reCAPTCHA (web) and DeviceCheck/Play Integrity (mobile) to prevent unauthorized API access. |

### Critical Action Items
1. **Fix S4** (PDF upload mismatch) — this is likely causing silent failures for PDF blueprint uploads.
2. **Add App Check** (S3 + S9) — protects against scraping and abuse of Cloud Functions.
3. **Remove web API key defaults** (S1).

---

## 3. BLUEPRINT / UNIFILAR DIAGRAM SCANNER ASSESSMENT

### Current Capability

The blueprint scanner **does exist and functions**, implementing Phases 0–2 of the `blueprint_ai_scanner.md` roadmap:

- **Upload flow**: Camera capture + gallery import on mobile; file picker on other platforms.
- **Cloud Function** (`parseUnifilarDiagramV2`): Uses Google Cloud Vision `documentTextDetection` for OCR.
- **Entity extraction**: Keyword-based detection of panels, breakers, transformers, grounding, conduit, loads.
- **NEC enrichment**: `enrichEntities()` computes breaker sizing, wire sizing (Table 310.16), EGC (Table 250.122), conduit fill (40% rule), and voltage drop when length data is available.
- **Completeness scoring**: Reports missing fields and generates a 0–100% score.
- **Manual fields**: Users can add/correct data post-scan via `updateDiagramManualFields`.

### Gaps & Improvements Needed

| Gap | Impact | Recommended Fix |
|-----|--------|-----------------|
| No real symbol detection (YOLOv8) — relies on text keywords only | Low accuracy on diagrams with symbols but minimal text | Implement Phase 2 of blueprint roadmap: train YOLOv8 on electrical symbols (breakers, transformers, ATS, meters, loads). Use Roboflow/Labelbox for labeling. |
| No graph assembly | Cannot trace power flow through the diagram | Implement Phase 3: build directed graph (bus → feeder → load), enable automated calculation chain. |
| No bounding box overlay in the UI | Users can't verify what was detected | Add interactive overlay on the uploaded image with color-coded confidence boxes (green/yellow/red). |
| Only supports single-image analysis | Multi-page PDFs are common | Split multi-page PDFs into individual pages in the Cloud Function preprocessing step. |
| No re-analysis after manual field corrections | User corrections don't trigger recalculation | After manual field update, re-run `enrichEntities` with merged data. |
| Storage rules block PDF uploads | PDFs silently fail | Update `storage.rules` to allow `application/pdf` content type. |

---

## 4. COMPETITIVE LANDSCAPE & IDEAS TO REPLICATE

### Key Competitors Analyzed

| App | Platform | Pricing | Key Features Volt.AI Should Adopt |
|-----|----------|---------|-----------------------------------|
| **Kopperfield** | iOS, Android, Web | Free + $29/mo premium | ⭐ **Panel schedule builder** with AI photo detection, **single-line diagram drawing tool**, **NEC AI chatbot**, residential load calculator, permit-ready PDF generation |
| **Electrical Calc Elite** | iOS, Android | Free / $19.99 premium | Full offline mode, save/recall calculations, power factor & efficiency tools, conduit fill calculator |
| **ElectriCalc Pro** | iOS, Android | ~$25 one-time | Deep NEC logic, voltage drop, conduit fill, wire sizing, code lookups — **strong pre-construction focus** |
| **Ugly's Electrical References** | iOS, Android | $12.99 one-time | NEC tables browser, NEMA configs, video tutorials, Ohm's Law calc |
| **PowerCalc** | Web | $39/mo subscription | Full building system calculations, arc flash analysis, breaker/feeder coordination, CAD integration |
| **Mike Holt's Toolbox** | iOS, Android | Free | NEC-compliant calculations, quick reference tools |
| **QuickBend** | iOS, Android | $6.99 one-time | Conduit bending calculator with visual overlays |
| **EasyPower** | Desktop | Enterprise | One-line diagram builder, automatic panel schedule generation, integrated analysis |

### Features to Replicate/Improve (Priority Order)

#### 🔴 Must Have — High Competitive Impact

1. **Panel Schedule Builder** (from Kopperfield)
   - Drag-and-drop breaker placement
   - AI-powered photo detection of existing panels
   - PDF circuit directory generation
   - Multi-voltage templates (split phase, 3Ø wye, 3Ø delta, hi-leg delta)

2. **NEC AI Chatbot** (from Kopperfield)
   - Natural language NEC lookup ("What's the minimum wire size for a 40A circuit?")
   - RAG-based retrieval over NEC 70/70B/70E documents
   - Contextual to current project/calculation

3. **Single-Line Diagram Drawing Tool** (from Kopperfield + EasyPower)
   - Template library for common configurations
   - Drag-and-drop electrical symbols
   - Auto-link to calculations
   - Export as PDF/SVG

4. **Conduit Bending Calculator** (from QuickBend)
   - Offset, saddle, 90° bends, compound bends
   - Visual step-by-step instructions
   - Save bender profiles

#### 🟡 Should Have — Differentiation

5. **Conduit Fill Calculator** (from Electrical Calc Elite)
   - Chapter 9 tables for actual conductor areas
   - Support mixed conductor sizes in same conduit
   - Visual fill percentage indicator

6. **Arc Flash Risk Assessment** (from PowerCalc + NFPA 70E)
   - Incident energy calculation
   - PPE category recommendation
   - Approach boundary distances
   - NFPA 70E Article 130 compliance

7. **Residential Load Calculator** (from Kopperfield)
   - NEC Article 220 Part IV dwelling calculations
   - Pre-loaded appliance database
   - Automatic demand factors for ranges, dryers, A/C

8. **Offline-First Architecture** (from Electrical Calc Elite)
   - Cache all NEC tables locally (already partially done)
   - Queue cloud operations for sync when online
   - Show clear online/offline status indicator

#### 🟢 Nice to Have — Long-term

9. **Video Tutorials / Training Module** (from Ugly's)
10. **NEMA Wiring Configuration Reference** (from Ugly's)
11. **Units Converter & Torque Specs** (from Electrician's Bible)
12. **CAD/BIM Integration** (from PowerCalc/EasyPower)

---

## 5. NEW MODULES & SERVICES ROADMAP

### Module 1: Panel Schedule Builder *(detailed in Section 6)*

### Module 2: NEC AI Chatbot
- **RAG architecture**: Ingest NEC 70 (2023), 70B, 70E PDFs into vector embeddings stored in Firestore or Pinecone.
- **Cloud Function**: `askNecQuestion` — receives natural language query, retrieves relevant chunks, calls LLM with strict system prompt requiring article citations.
- **UI**: Chat interface accessible from any screen via a floating action button.
- **Monetization**: Free tier (5 queries/day), Premium (unlimited).

### Module 3: Conduit Bending Calculator
- **Calculations**: Offset bends, saddle bends (3-point & 4-point), 90° bends, compound/segmented bends, kick bends.
- **Input**: Bender type/brand, conduit size (1/2" – 4"), obstruction dimensions.
- **Output**: Bend marks, shrink amounts, developed length, visual diagram.
- **NEC Reference**: Chapter 9, Table 2 — conduit dimensions.

### Module 4: Conduit Fill Calculator  
- **NEC Reference**: Chapter 9, Tables 1, 4, 5, 8.
- **Input**: Conduit type & size, list of conductors (type, size, quantity).
- **Output**: Total fill area, percentage, pass/fail vs 40% rule (>2 conductors), recommended conduit size.
- **Feature**: Support derating calculations when fill exceeds thresholds (Art. 310.15(C)).

### Module 5: Arc Flash / NFPA 70E Safety Module
- **Calculations**: Incident energy (cal/cm²), arc flash boundary, PPE category (1–4).
- **Input**: Available fault current, clearing time, working distance, system voltage.
- **Output**: Risk assessment, required PPE, approach boundaries (limited, restricted, prohibited).
- **NEC/NFPA Reference**: NFPA 70E Art. 130, Tables 130.5(C) and 130.7(C)(15)(a).
- **AI Enhancement**: Generate safety procedures and work permits based on assessment.

### Module 6: Residential Dwelling Load Calculator
- **NEC Reference**: Art. 220 Part III & IV.
- **Features**: Pre-loaded appliance database, automatic demand factor application for ranges (Table 220.55), dryers (Table 220.54), A/C vs heating (Art. 220.60).
- **Output**: Service entrance size recommendation, main breaker sizing.

### Module 7: Wire Pull / Pulling Tension Calculator
- **Calculations**: Maximum sidewall bearing pressure, pulling tension for straight runs and bends.
- **Input**: Conductor type/size, number of conductors, conduit type/length, number of bends, coefficient of friction.
- **NEC Reference**: Art. 300.18, manufacturer limits.

### Module 8: Transformer Sizing Module
- **Calculations**: Primary/secondary current, impedance, voltage regulation, K-factor for non-linear loads.
- **Input**: kVA rating, primary/secondary voltage, phase, load type.
- **NEC Reference**: Art. 450, Tables 450.3(A) and 450.3(B) for overcurrent protection.

### Module 9: Short-Circuit / Fault Current Calculator
- **Calculations**: Available fault current at various points in the system.
- **Input**: Utility contribution, transformer impedance, conductor impedance.
- **Output**: Fault current magnitude, X/R ratio, equipment AIC rating requirements.
- **NEC Reference**: Art. 110.9 (interrupting rating), Art. 110.10 (component protection).

### Module 10: Compliance Audit Engine *(already planned)*
- Execute the existing `compliance_audit_engine_plan.md` — automated NEC compliance verification combining diagrams, calculations, and rule-based validation.

---

## 6. ELECTRICAL PANEL SCHEDULE BUILDER MODULE

*(Addresses requirement #8 — create electrical panel based on blueprints/calculations)*

### Concept
Build panel schedules either manually, from project calculations, or from scanned blueprints. Similar to Kopperfield's panel schedule tool but integrated with Volt.AI's existing calculation engine and AI capabilities.

### Data Model

```dart
class PanelSchedule {
  String id;
  String projectId;
  String panelName;         // e.g., "Panel A", "MDP"
  String panelType;         // "Main", "Sub-Panel", "MCC"
  String nominalVoltage;    // "120/240V 1Ø", "208Y/120V 3Ø", "480Y/277V 3Ø"
  int busRating;            // Amperes (100, 200, 225, 400, 600, 800, 1200)
  int mainBreakerRating;    // Amperes
  String feedFrom;          // Parent panel or utility
  int totalSlots;           // 20, 30, 42, etc.
  List<CircuitBreaker> breakers;
  PanelSummary summary;     // Auto-calculated totals
  DateTime createdAt;
}

class CircuitBreaker {
  int slotPosition;         // 1-based, odd=left, even=right
  int poles;                // 1, 2, or 3
  int tripAmps;             // 15, 20, 30, 40, ...
  String circuitLabel;      // "Kitchen Outlets", "HVAC Unit 1"
  String loadType;          // "Lighting", "Receptacle", "Motor", "HVAC"
  double connectedLoad;     // VA or Watts
  double demandLoad;        // After demand factors applied
  String wireSize;          // Auto-calculated or manual
  String conduitSize;       // Auto-calculated
  bool isContinuous;
  String? linkedCalcId;     // Link to existing project calculation
}

class PanelSummary {
  double totalConnectedVA;
  double totalDemandVA;
  double totalAmps;
  double phaseALoad;        // For balanced load check
  double phaseBLoad;
  double phaseCLoad;        // 3Ø only
  double imbalancePercent;
  bool isBalanced;          // < 10% imbalance
}
```

### Features

1. **Manual Builder**
   - Grid UI matching physical panel layout (left/right columns)
   - Drag-and-drop breaker placement
   - Tap-to-edit breaker details (amps, label, load)
   - Auto-calculate wire size based on breaker rating and load
   - Phase balancing indicator with visual bar chart

2. **Auto-Populate from Calculations**
   - "Import from Project" button
   - Pull motor, feeder, voltage drop calculations into breaker slots
   - Auto-assign slot positions with load balancing

3. **Auto-Populate from Blueprint Scan**
   - After diagram parsing, offer "Generate Panel Schedule" option
   - Map extracted entities to breaker slots
   - Pre-fill ratings and labels from OCR data

4. **AI-Powered Photo Import**
   - Photograph an existing physical panel
   - AI detects breaker positions, amperage markings, and labels
   - Auto-populate the digital panel schedule for verification

5. **NEC Compliance Checks**
   - Art. 408.36: Overcurrent protection of panelboards
   - Art. 210.11: Branch circuit requirements
   - Art. 220: Load calculations and demand factors
   - Phase balance verification
   - Handle-tie and common-trip requirements for multi-wire branch circuits

6. **Export**
   - PDF with circuit directory (printable label for panel door)
   - PDF with full load detail for inspectors
   - Integration with existing `PdfService`

### Implementation Plan

| Phase | Deliverable | Effort |
|-------|-------------|--------|
| P1 | Data model + Firestore schema | 1 week |
| P2 | Panel grid UI (manual builder) | 2 weeks |
| P3 | NEC compliance checks + summary | 1 week |
| P4 | Import from project calculations | 1 week |
| P5 | Import from blueprint scan | 1 week |
| P6 | AI panel photo detection | 2 weeks |
| P7 | PDF export (circuit directory + load detail) | 1 week |

---

## 7. AI DIFFERENTIATION STRATEGY

Volt.AI's core differentiator vs competitors: **AI-powered circuit analysis and NEC compliance**.

### Current AI Capabilities
- Cloud Vision OCR for nameplate scanning and blueprint text extraction
- Local template-based procedure generation (no live LLM)

### Proposed AI Enhancements

| Feature | Technology | Differentiation |
|---------|------------|-----------------|
| **Live AI Procedures** | Vertex AI Gemini / OpenAI GPT-4o via Cloud Function | Context-aware installation procedures with real NEC citations, not templates |
| **NEC RAG Chatbot** | Embeddings + Vector DB + LLM | Instant NEC lookup — no competitor offers this on mobile |
| **Smart Diagram Analysis** | YOLOv8 + PaddleOCR | Actual symbol detection vs keyword matching — industry first on mobile |
| **Auto-Compliance Audit** | Rule engine + AI explanations | Automated NEC violation detection with remediation steps |
| **Predictive Load Balancing** | AI optimization | Suggest optimal breaker placement for phase balancing |
| **Voice-to-Calculation** | Speech-to-text + NLP | "Calculate wire size for a 50 HP motor at 480 volts" |
| **Multi-Language AI** | LLM with locale context | Generate procedures in English, Spanish, French with correct NEC terminology |

### AI Architecture

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────┐
│  Flutter App │────▶│  Cloud Functions  │────▶│  AI Services     │
│              │     │                  │     │                 │
│ - Input UI   │     │ - Auth + Rate    │     │ - Vertex AI     │
│ - Results    │     │   Limiting       │     │ - Cloud Vision  │
│ - Offline    │     │ - NEC Calculator │     │ - Custom YOLO   │
│   fallback   │     │ - RAG Retriever  │     │ - Vector Search │
└─────────────┘     └──────────────────┘     └─────────────────┘
```

---

## 8. CODE QUALITY & ARCHITECTURE IMPROVEMENTS

### Current Issues

| # | Issue | Impact | Fix |
|---|-------|--------|-----|
| A1 | Screens are very large (project_dashboard: 89KB, results: 53KB) | Hard to maintain, slow to understand | Break into smaller widgets: `ProjectListView`, `ProjectDetailDrawer`, `DiagramScanCard`, etc. |
| A2 | `generateAIProcedure` is a stub — never calls Cloud Function | AI procedures are static templates | Implement real Cloud Function call with LLM, keep local as fallback. |
| A3 | Duplicate NEC tables in Dart + JS Cloud Function | Maintenance burden, risk of divergence | Move tables to Firestore and have both sides read from there, or use a shared JSON asset. |
| A4 | No test coverage beyond `widget_test.dart` | Regressions go unnoticed | Add unit tests for `NECCalculator`, integration tests for Firebase operations, widget tests for screens. |
| A5 | No error reporting service | Crashes in production go unnoticed | Add Firebase Crashlytics (Flutter plugin) + Cloud Logging for Functions. |
| A6 | No CI/CD pipeline | Manual builds, risk of deployment errors | Set up GitHub Actions: lint, test, build APK/IPA, deploy Functions. |
| A7 | `withOpacity()` used extensively | Performance impact (creates new color objects every build) | Use `Color.fromRGBO()` or pre-define colors with opacity in `AppColors`. |
| A8 | No localization framework | Multi-language support mentioned but not implemented | Add `flutter_localizations` + `intl` (already in pubspec) + ARB files for EN/ES/FR. |
| A9 | No deep linking or routing library | Hard to navigate to specific screens via links | Consider `go_router` for declarative routing. |
| A10 | Provider used everywhere without separation of concerns | Business logic mixed into providers | Consider adding a repository/service layer between providers and Firebase. |

### Recommended Architecture Evolution

```
lib/
├── core/           # Theme, colors, constants, routes
├── data/
│   ├── models/     # Data classes (existing)
│   ├── services/   # Firebase, PDF, AI services
│   └── repositories/ # NEW: data access abstraction
├── domain/
│   ├── calculators/ # NECCalculator + new calculators
│   └── validators/  # Input validation, NEC compliance rules
├── presentation/
│   ├── providers/   # State management
│   ├── screens/     # Screen-level widgets
│   └── widgets/     # Reusable UI components
└── main.dart
```

---

## 9. MONETIZATION STRATEGY

### Tiered Model

| Tier | Price | Features |
|------|-------|----------|
| **Free** | $0 | Motor calc, voltage drop, 3 saves/month, offline calcs |
| **Pro** | $9.99/mo or $79.99/yr | All calculators, unlimited saves, PDF export, panel schedule builder, blueprint scan (5/month) |
| **Enterprise** | $29.99/mo or $249.99/yr | Unlimited everything, AI chatbot, compliance audit, team sharing, priority support, API access |

### Additional Revenue Streams
- **One-time purchases**: Individual calculator modules ($4.99 each)
- **In-app purchases**: Extra blueprint scans ($0.99/scan beyond quota)
- **White-label**: Offer the engine to electrical supply companies
- **Training/Certification**: Partner with NEC training providers for in-app courses

---

## 10. PRIORITIZED EXECUTION ROADMAP

### Phase 1: Foundation & Security (Weeks 1–3)
- [ ] Fix security issues S1–S4 (critical: PDF storage rules, web API keys)
- [ ] Add Firebase App Check + Crashlytics
- [ ] Implement password strength validation
- [ ] Add structured error logging
- [ ] Set up CI/CD pipeline (GitHub Actions)
- [ ] Add unit tests for `NECCalculator` (all 3 calculators)

### Phase 2: Core AI Upgrade (Weeks 4–6)
- [ ] Implement real `generateAIProcedure` Cloud Function with LLM
- [ ] Build NEC RAG pipeline (ingest PDFs → embeddings → vector search)
- [ ] Deploy NEC AI Chatbot (Cloud Function + Flutter chat UI)
- [ ] Upgrade blueprint scanner: fix PDF upload, add re-analysis after manual edits

### Phase 3: Panel Schedule Builder (Weeks 7–10)
- [ ] Implement data model + Firestore schema
- [ ] Build panel grid UI (manual builder with drag-and-drop)
- [ ] Add import from project calculations
- [ ] Add NEC compliance checks for panels
- [ ] Build PDF export (circuit directory + load detail)
- [ ] Add import from blueprint scan results

### Phase 4: New Calculator Modules (Weeks 11–14)
- [ ] Conduit fill calculator (Chapter 9 tables)
- [ ] Conduit bending calculator
- [ ] Residential dwelling load calculator (Art. 220 Part IV)
- [ ] Transformer sizing module (Art. 450)

### Phase 5: Advanced AI & Differentiation (Weeks 15–18)
- [ ] Train & deploy YOLOv8 symbol detection for blueprints
- [ ] Implement graph assembly from detected symbols
- [ ] Build compliance audit engine (execute existing plan)
- [ ] AI-powered panel photo detection
- [ ] Voice-to-calculation prototype

### Phase 6: Polish & Launch (Weeks 19–22)
- [ ] Implement localization (EN/ES/FR)
- [ ] Arc flash / NFPA 70E safety module
- [ ] Single-line diagram drawing tool
- [ ] Monetization implementation (in-app purchases / subscriptions)
- [ ] Beta program with licensed electricians
- [ ] App Store / Play Store submission

---

## SUMMARY

Volt.AI already has a **solid foundation** with working NEC calculators (motor, feeder, voltage drop), blueprint analysis via Cloud Vision, project management, and PDF reports. The app's key differentiator — **AI-powered circuit analysis** — is currently underutilized (local templates only, no live LLM).

**Top 5 priorities to maximize impact:**

1. **Fix security issues** — especially the PDF upload mismatch in storage rules and hardcoded web API keys.
2. **Activate real AI** — connect to an LLM for procedures and build the NEC RAG chatbot. This is the #1 differentiator vs every competitor.
3. **Build the Panel Schedule module** — this fills the biggest feature gap vs Kopperfield (the closest competitor) and directly addresses the blueprint-to-panel workflow.
4. **Add conduit fill + bending calculators** — these are table-stakes features that every competitor offers and Volt.AI lacks.
5. **Upgrade the blueprint scanner** — move from keyword-based OCR to actual symbol detection (YOLOv8) for meaningful diagram analysis.

The competitive landscape shows that **no existing mobile app combines NEC calculations + AI diagram analysis + panel schedule builder + NEC chatbot**. Volt.AI is uniquely positioned to own this space if these features are delivered.
