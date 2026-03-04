# Development Plan – Volt.AI NEC Assistant

This plan translates the guidance from `Docs/Initial_document.pdf`, the NEC reference set, and the current Flutter/Firebase codebase in `volt_ai/` into a concrete execution roadmap.

## 🎯 Product Vision & Current Status
- **Mission**: Deliver an independent NEC-focused copilot that generates compliant installation procedures, audits existing circuits, and documents decisions with article-level citations.
- **Architecture Direction**: Retrieval-Augmented Generation (RAG) over NEC/NFPA sources, math handled by deterministic code (e.g., `NECCalculator`), AI focuses on narrative + validation.
- **What Exists Today**
  - Flutter shell with Firebase initialization, Provider state, dark UI theme, splash/results screens, Markdown rendering, and NEC table fallbacks in `NECCalculator`.
  - Reference curation (`volt_ai/docs/nec_references.md`) pointing to NEC 2023 articles (430.6, 430.22, 310.16, 250.122, etc.).
  - `results_screen.dart` already prototypes compliance cards, NEC/NFPA citations, and Markdown procedures generated from AI or local templates.
  - `services/firebase_service.dart` includes local procedure generation logic referencing NEC tables, demonstrating desired output structure.
- **Dependencies & Tooling**: Flutter 3.x, Firebase (Auth, Firestore, Storage, Cloud Functions), Python ingestion scripts (PyPDF2/pdfplumber) for table extraction, Vertex AI or OpenAI for LLM/vision layers.

## 📚 Reference Stack
- `Docs/nec70_2023.pdf` (primary NEC source)
- `Docs/NEC.OVERVIEW.pdf` (quick reference)
- `Docs/NFPA 70-HB-2017.pdf` (maintenance)
- `Docs/nfpa.70E.2015_ch.pdf` (safety/PPE)
- `Docs/nfpa70b-guide-book-mz029008en-en-us.pdf`, `Docs/GCE337_2015_NFPA_70B_Mantenimiento_a_eq.pdf`, `Docs/ESW-2023-18.pdf` (supporting guidance)
- `Docs/Initial_document.pdf` (product requirements & architecture blueprint) → extracted text stored at `Docs/Initial_document_extracted.txt` for quick access.

## 🛣️ Phase Roadmap

### Phase 0 – Baseline (✅ Complete)
1. Flutter skeleton with Firebase bootstrap, theming, Provider wiring.
2. NEC calculator fallback tables embedded for 430.250 / 310.16 / 250.122.
3. Results screen with Markdown rendering, NEC/NFPA references, export placeholder.
4. Documentation of key NEC references (`volt_ai/docs/nec_references.md`).

### Phase 1 – Data Ingestion & Structured Knowledge (🚧 In progress)
Deliverables:
1. Python ingestion scripts (PyPDF2/pdfplumber + pandas) to extract NEC tables 310.16, 430.250, 250.122 into JSON (`nec_tables_2023`).
2. Firestore collections:
   - `nec_tables` (structured ampacity/motor/grounding data)
   - `nec_articles_vector` (RAG fragments w/ embeddings)
   - `nec_metadata` (editions, change logs)
3. Bulk uploader (Node.js Firebase Admin) to push parsed JSON into Firestore with version tags.
4. Linting & tests for ingestion scripts; add README section documenting data pipeline.

### Phase 2 – Backend Orchestration & AI Guardrails
Deliverables:
1. Cloud Function `generateElectricalProcedure` (Node.js or Python) that:
   - Validates input, fetches NEC table rows, performs deterministic calculations (FLC, 125% ampacity, breaker sizing, conduit fill).
   - Builds rigid AI prompt using system instructions from the initial document.
   - Calls LLM (OpenAI GPT-4o / Claude / Vertex) with NEC citations and returns Markdown procedure + warnings.
2. Cloud Function `auditInstallation` for “Is my installation compliant?” flow.
3. Audit logging collection (`user_calculations`) storing inputs, outputs, edition, and references for traceability.
4. Centralized disclaimer & jurisdiction handling (legal text + edition toggle) exposed via Config service.

### Phase 3 – Flutter UX Foundation
Deliverables:
1. Project setup/onboarding screens enforcing disclaimer acceptance and NEC edition/material selection.
2. Guided Stepper form (Load → Environment → Conduit) using validated inputs, chips, sliders, and inline warnings as defined in the initial document.
3. State management (Provider/BLoC) for calculation requests and result handling; integration tests covering edge inputs.
4. Results HUD revamp: spec grid, Markdown report, article evidence button, PDF export (via `pdf` package) with watermark.
5. Interactive NEC tables explorer (filter chips, highlight, reverse lookup) backed by Firestore data.

### Phase 4 – Vision & Automation Layer
Deliverables:
1. Camera workflow (image_picker/camera) with overlay, preview, and confirmation loop.
2. Cloud Function `analyzeMotorNameplate` using Vertex AI Gemini 1.5 Flash or GPT-4o mini for JSON extraction (hp, voltage, phase, FLC, RPM).
3. Auto-fill + user confirmation UI for scanned data, highlighting pending confirmation.
4. Telemetry + retry mechanisms for image uploads (temporary Storage buckets, signed URLs, cleanup job).

### Phase 5 – Compliance, Packaging & Release
Deliverables:
1. Legal/disclaimer surfaces (onboarding, PDF watermark, report footer) referencing NEC trademarks and usage limits.
2. Edition toggle & jurisdiction presets (US states adopting NEC 2020 vs 2023).
3. Offline/low-signal contingencies (local cache of common tables, queued submissions).
4. Beta program with certified electricians; collect accuracy metrics and iterate prompts/calculations.
5. Launch collateral: documentation, tutorial videos, onboarding wizard.

## 📆 Sprint-Level Execution (10-week baseline)

### Sprint 1 – Data Backbone
- [ ] Finalize ingestion scripts for tables 310.16 / 430.250 / 250.122.
- [ ] Generate JSON assets & run spot checks vs NEC PDFs.
- [ ] Implement Firestore uploader & schema validation tests.
- [ ] Document ingestion pipeline (`Docs/data_ingestion.md`).

### Sprint 2 – Cloud Functions & Deterministic Math
- [ ] Scaffold Cloud Functions project with lint/tests.
- [ ] Implement `generateElectricalProcedure` (includes prompt template, article list injection, deterministic math).
- [ ] Implement `auditInstallation` flow returning compliance verdict + mitigation steps.
- [ ] Add telemetry + logging dashboards for AI responses.

### Sprint 3 – Flutter UX Stepper & Result HUD
- [ ] Build onboarding + project setup screens with legal acceptance.
- [ ] Create stepper-based form with validation (load/environment/conduit) and Provider/BLoC wiring.
- [ ] Integrate Cloud Function calls; handle loading, retries, and cached copies.
- [ ] Upgrade results screen with HUD cards, evidence links, PDF export MVP.

### Sprint 4 – Vision Capture & Auto-Fill
- [ ] Build camera capture flow with overlay + preview confirmation.
- [ ] Implement `analyzeMotorNameplate` Cloud Function and integrate with form controllers.
- [ ] Add human-in-the-loop confirmation states and error fallbacks.
- [ ] Log extraction accuracy metrics and create feedback UI.

### Sprint 5 – Compliance Hardening & Beta Readiness
- [ ] Embed disclaimer surfaces, watermark PDFs, add “book” evidence button linking to NEC citations.
- [ ] Implement edition toggle + quick presets per jurisdiction.
- [ ] Add beta telemetry (accuracy, latency, rejection reasons).
- [ ] Prepare release checklist (CI/CD, Firebase rules, analytics events, support docs).

## 🧱 Technical Architecture Snapshot
- **Frontend (Flutter)**: Modular clean architecture (`core`, `data`, `domain`, `presentation` folders already scaffolded). Dark “industrial tech” theme, Markdown renderer, PDF exporter, interactive tables, camera integration, Provider/BLoC state management.
- **Backend (Firebase)**:
  - Firestore: `nec_tables`, `nec_articles_vector`, `user_calculations`, `projects`, `audit_logs`.
  - Cloud Functions: deterministic calculators, AI orchestrators, vision processing, scheduled updates.
  - Storage: temporary bucket for nameplate images, PDF exports.
- **AI Layer**: Vertex AI / OpenAI via strict system prompts (cite article/table, safety emphasis, deterministic math precomputed).
- **Tooling**: Python scripts for ingestion, Node.js admin utilities, CI/CD pipelines for Flutter + Functions, monitoring via Firebase + Cloud Logging.

## ⚠️ Risks & Mitigations
| Risk | Impact | Mitigation |
| --- | --- | --- |
| Incorrect NEC data ingestion | Non-compliant recommendations | Automated validation tests comparing JSON outputs vs known NEC values; manual spot checks; edition tagging. |
| AI hallucinations or missing citations | Legal/technical liability | Deterministic math upstream, rigid prompts requiring citations, fallback templates (`firebase_service.dart`), human confirmation steps. |
| Vision misreads nameplates | Incorrect calculations | Confidence thresholds, manual confirmation UI, logging misreads for retraining. |
| Jurisdictional differences (NEC 2020 vs 2023) | Misaligned guidance | Edition selection per project, metadata in Firestore, ability to swap table sets. |
| Sensitive data exposure | Compliance issues | Temporary Storage lifetimes, signed URLs, delete jobs, clear privacy statement. |

## ✅ Immediate Next Actions
1. Finish verifying the extracted text (`Docs/Initial_document_extracted.txt`) and convert NEC tables 310.16/430.250/250.122 into JSON.
2. Stand up Firestore collections + uploader script; seed with sample data for integration testing.
3. Define Cloud Function contracts (input/output schema) and add mock implementations so Flutter screens can integrate early.
4. Expand `docs/nec_references.md` with NFPA 70E/70B citations for safety procedures referenced in Initial_document.

---

This plan supersedes the prior Shinning Pools roadmap and should be revisited after each sprint review to ensure alignment with NEC updates and beta feedback.