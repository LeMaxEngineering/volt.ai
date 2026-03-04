---
title: AI Blueprint Scanner Roadmap
date: 2026-02-24
author: Volt.AI Engineering
---

## Vision
Enable Volt.AI to ingest electrical blueprints/unifilar diagrams, extract feeders/circuits/wires automatically, and run NEC-compliant calculations plus compliance checks.

---

## Phase 0 – Foundations (Current Sprint)
1. **Data model prep**
   - Extend `ProjectRecord` children to store: `diagramAssets`, `parsedGraph`, `aiFindings`.
2. **Storage contracts**
   - Cloud Storage buckets: `/users/{uid}/projects/{projectId}/diagrams/{fileId}`.
   - Firestore doc `projects/{projectId}/ai_scans/{scanId}` storing metadata + JSON graph stub.
3. **SDK wiring**
   - Add `FirebaseService.uploadDiagram` and `ProjectProvider.addDiagram()` placeholders.

Deliverable: backend/client stubs + schema doc.

---

## Phase 1 – Capture & Pre-processing
1. **UI Flow**: “Scan Blueprint” button inside Project Dashboard.
2. **Acquisition**:
   - Mobile: camera capture + gallery import.
   - Desktop/Web: PDF upload & drag/drop.
3. **Pre-processing** (Cloud Function `preprocessDiagram`):
   - Deskew, denoise, convert to high-contrast grayscale.
   - Split PDFs into pages, convert to PNG.
4. **Manual markup preview**: allow user to crop / rotate before upload.

Deliverable: user can upload diagram assets tied to a project.

---

## Phase 2 – Symbol & Text Extraction (MVP AI)
1. **Model stack**:
   - Symbol detection: YOLOv8 (custom) trained on breakers, transformers, ATS, loads, meters.
   - OCR: PaddleOCR or Vertex OCR for conductor labels and amperages.
2. **Function `parseUnifilarDiagram`**:
   - Input: preprocessed PNG.
   - Output: JSON list of detected objects `{type, bbox, confidence, attributes}`.
3. **Data completeness validator**:
   - Analyze extracted entities to determine missing critical fields per NEC requirements:
     - Feeders: voltage, phase, load (kW/A), conductor size/material, length, OCP rating.
     - Motors: HP, voltage, phase, service factor, insulation temp.
     - Circuits: load type, amperage, wire gauge, conduit type.
   - Generate completeness score (0-100%) and list of missing/ambiguous fields.
4. **Verification & enrichment UI**:
   - Overlay bounding boxes on diagram with color-coded confidence (green/yellow/red).
   - Show completeness report card with missing fields highlighted.
   - Provide inline forms to manually add/correct missing data (dropdowns, text inputs).
   - Allow user to confirm/edit detected text (amp rating, wire size, breaker ID).
5. **Feedback loop**: store corrections for model retraining dataset.

Deliverable: structured list of components with completeness assessment and human-in-the-loop enrichment.

---

## Phase 3 – Graph Assembly, Calculations & Project Integration
1. **Graph builder service**:
   - Convert detections to directed graph (buses → feeders → loads).
   - Resolve conductor attributes (phase, wire material) and link text labels.
   - Flag incomplete nodes for user attention.
2. **Calculation engine integration**:
   - Auto-fill existing NEC calculators with extracted data (only if completeness ≥ threshold, e.g., 80%).
   - Write results back under `projects/{projectId}/calculations`.
3. **AI procedure narrative**:
   - Call existing `generateAIProcedure` per feeder for installation notes.
4. **Project linking workflow**:
   - After validation/enrichment, present options:
     - **"Add to Existing Project"**: picker to select from user's projects, attach diagram + calculations.
     - **"Create New Project"**: pre-fill project name from diagram metadata (e.g., "Main Panel - Building A"), create project + attach.
     - **"Save as Draft"**: store scan results without project association for later review.
   - Update `ProjectRecord.calculationCount` and link diagram asset reference.
5. **Batch processing**: if multiple diagrams uploaded, process sequentially with progress indicator.

Deliverable: automatic creation of feeder/motor/voltage-drop calculations from diagram, with project association and draft management.

---

## Phase 4 – Compliance & Audit Engine Tie-In
1. **Rule set**: define NEC checks (ampacity, OCP sizing, voltage drop thresholds).
2. **Cloud Function `runComplianceAudit`**:
   - Input: parsed graph + calculations.
   - Output: findings, severity, citations.
3. **Report UX**:
   - Show audit summary inside Project Workspace.
   - Export PDF with diagram snapshot, extracted data, compliance report.

Deliverable: end-to-end AI-driven audit per project.

---

## Technical Needs
- **Datasets**: curated labeled unifilar diagrams (initial bootstrap from public standards + user opt-in uploads).
- **Infra**: GPU-enabled Cloud Functions or Vertex AI for model inference; Cloud Storage for raw assets; Firestore for metadata.
- **Security**: all uploads require authenticated user, optional encryption flag for sensitive plans.

---

## Next Steps
1. Implement Phase 0 schema/stubs in codebase.
2. Set up data labeling pipeline (Labelbox/Roboflow) for symbol detection.
3. Draft Cloud Function scaffolding (TypeScript) for preprocessing and parsing.
4. Design UI wireframes for “Scan Blueprint” flow and verification overlay.
