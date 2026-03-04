---
title: Compliance & Audit Engine Plan
date: 2026-02-24
author: Volt.AI Engineering
---

## Objective
Provide automated NEC compliance verification per project by combining AI-parsed diagrams, manual calculations, and rule-based validations into a single audit report that can be exported alongside PDF deliverables.

---

## Phase A – Rule Catalog & Data Contracts
1. **Rule Inventory**
   - Motor circuits (Art. 430): conductor ampacity, overload protection, short-circuit protection.
   - Feeders (Art. 215/220): demand factors, neutral sizing, voltage drop.
   - Voltage drop (FPN 210.19/215.2): 3% branch, 5% feeder/system thresholds.
   - Grounding/bonding basics (Art. 250) for future expansion.
2. **Data Model**
   - Extend `ProjectRecord` with `compliance_status`, `last_audit_at`.
   - Per calculation: store normalized inputs (amps, length, conductor material) plus references to diagram entities.
   - Findings schema: `{id, severity, code_ref, message, recommended_fix, linked_entities}`.
3. **Storage**
   - Firestore collection `projects/{projectId}/audit_runs/{runId}` with results + metadata.
   - Cloud Storage folder for audit attachments (annotated PDFs, diagram snapshots).

Deliverable: technical spec + JSON schema for rules & findings.

---

## Phase B – Cloud Function & Rule Engine
1. **Function `runComplianceAudit` (TypeScript / Node)**
   - Input: `projectId`, optional `calculationIds`, `diagramScanIds`.
   - Fetch project data, calculations, and latest diagram graph.
   - Execute rule modules (motor, feeder, voltage drop) returning normalized findings.
2. **Rule processor**
   - Each rule returns: `isPass`, `evidence`, `recommendation`, `severity`.
   - Aggregate severity scoring to compute project-level status (Pass / Needs Review / Critical Issues).
3. **Notifications**
   - Optional FCM/email when audit completes with summary counts.

Deliverable: deployable Cloud Function with unit tests over sample datasets.

---

## Phase C – App Integration
1. **Project Dashboard**
   - Add “Run Compliance Audit” button (visible when ≥1 calculation exists).
   - Display last audit status, timestamp, and counts of warnings/errors.
2. **Audit Detail Screen**
   - Timeline of runs with status chips.
   - Drill-down view listing findings grouped by severity/NEC article.
   - Provide CTA to open linked calculation or diagram annotation.
3. **PDF / Export**
   - Append compliance summary section to existing reports via `PdfService`.
   - Optionally generate standalone Compliance PDF with chart/table.

Deliverable: UI flows + provider hooks to call Cloud Function and persist results.

---

## Phase D – Continuous Learning & AI Assistance
1. **Finding explanations**
   - Use AI text generation to draft remedial steps with citations.
2. **User feedback**
   - Allow engineers to mark findings as accepted/overridden, capture rationale for future model training.
3. **Analytics**
   - Aggregate anonymized stats (top violations, avg resolution time) for roadmap insights.

Deliverable: enhanced audit UX and feedback loop for improving rule coverage.

---

## Dependencies & Next Actions
1. Align rule definitions with SME (electrical engineer) and legal review.
2. Stand up Firestore indexes for audit collections.
3. Implement Phase A data model changes in app + backend.
4. Begin Cloud Function scaffolding (Phase B) once diagram parser produces structured graphs.
