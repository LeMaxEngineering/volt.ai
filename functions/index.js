const functions = require("firebase-functions");
// TODO: temp comment

const admin = require("firebase-admin");
const vision = require("@google-cloud/vision");
const { VertexAI } = require("@google-cloud/vertexai");

admin.initializeApp();

const visionClient = new vision.ImageAnnotatorClient();
const db = admin.firestore();
const firebaseConfig = process.env.FIREBASE_CONFIG
  ? JSON.parse(process.env.FIREBASE_CONFIG)
  : {};
const DEFAULT_BUCKET =
  firebaseConfig.storageBucket || `${process.env.GCLOUD_PROJECT}.appspot.com`;
const VERTEX_PROJECT_ID = firebaseConfig.projectId || process.env.GCLOUD_PROJECT;
const VERTEX_LOCATION =
  process.env.VERTEX_LOCATION || process.env.VERTEXAI_LOCATION || "us-central1";
const VERTEX_MODEL = process.env.VERTEX_MODEL || "gemini-1.5-flash";
const VERTEX_EMBED_MODEL =
  process.env.VERTEX_EMBED_MODEL || "text-embedding-004";
const KNOWLEDGE_COLLECTION = "nec_knowledge_base";
let vertexClient = null;

const NEC_SEED_SNIPPETS = [
  {
    title: "Motor Branch-Circuit Sizing",
    article: "NEC 430.22",
    source: "Volt.AI Manual",
    content:
      "Size motor branch-circuit conductors at 125% of the motor full-load current so the wiring can withstand starting inrush and continuous duty.",
  },
  {
    title: "Breaker Selection for Motors",
    article: "NEC 430.52",
    source: "Volt.AI Manual",
    content:
      "Instantaneous-trip or inverse-time breakers are typically sized between 175% and 250% of the motor FLC. Start at the lower end and increase only if the motor fails to start without tripping.",
  },
  {
    title: "Equipment Grounding Conductors",
    article: "NEC 250.122",
    source: "Volt.AI Manual",
    content:
      "Select the equipment grounding conductor based on the rating of the largest overcurrent device protecting the circuit. Copper EGC sizes follow Table 250.122.",
  },
  {
    title: "Voltage Drop Planning",
    article: "NEC 210.19(A) Informational Note",
    source: "Volt.AI Manual",
    content:
      "Keep feeder plus branch-circuit voltage drop within 5% (3% for individual runs) to maintain motor torque and prevent nuisance trips.",
  },
  {
    title: "Disconnecting Means",
    article: "NEC 430.102",
    source: "Volt.AI Manual",
    content:
      "Provide a disconnect within sight of the motor and driven machinery so maintenance personnel can lock out equipment safely.",
  },
];

const STANDARD_BREAKER_SIZES = [
  15,
  20,
  25,
  30,
  35,
  40,
  45,
  50,
  60,
  70,
  80,
  90,
  100,
  110,
  125,
  150,
  175,
  200,
  225,
  250,
  300,
  350,
  400,
  450,
  500,
  600,
  700,
  800,
];
const TABLE_250_122 = {
  copper: {
    15: "14",
    20: "12",
    60: "10",
    100: "8",
    200: "6",
    300: "4",
    400: "3",
    500: "2",
    600: "1",
    800: "1/0",
    1000: "2/0",
    1200: "3/0",
    1600: "4/0",
    2000: "250",
    2500: "350",
    3000: "400",
    4000: "500",
    5000: "700",
    6000: "800",
  },
};
const TABLE_310_16_COPPER = {
  "14": 20,
  "12": 25,
  "10": 35,
  "8": 50,
  "6": 65,
  "4": 85,
  "3": 100,
  "2": 115,
  "1": 130,
  "1/0": 150,
  "2/0": 175,
  "3/0": 200,
  "4/0": 230,
  "250": 255,
  "300": 285,
  "350": 310,
  "400": 335,
  "500": 380,
  "600": 420,
  "750": 475,
  "1000": 545,
};
const AWG_CIRCULAR_MILS = {
  "14": 4110,
  "12": 6530,
  "10": 10380,
  "8": 16510,
  "6": 26240,
  "4": 41740,
  "3": 52620,
  "2": 66360,
  "1": 83690,
  "1/0": 105600,
  "2/0": 133100,
  "3/0": 167800,
  "4/0": 211600,
  "250": 250000,
  "300": 300000,
  "350": 350000,
  "400": 400000,
  "500": 500000,
  "600": 600000,
  "750": 750000,
  "1000": 1000000,
};
const EMT_CONDUIT_AREA = [
  { trade: '1/2"', area: 0.122 },
  { trade: '3/4"', area: 0.213 },
  { trade: '1"', area: 0.346 },
  { trade: '1-1/4"', area: 0.598 },
  { trade: '1-1/2"', area: 0.864 },
  { trade: '2"', area: 1.342 },
  { trade: '2-1/2"', area: 2.258 },
  { trade: '3"', area: 3.356 },
  { trade: '3-1/2"', area: 4.6 },
  { trade: '4"', area: 5.967 },
];

exports.parseUnifilarDiagramV2 = functions.https.onCall(async (data, context) => {
  // SECURITY: Verify user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be authenticated to parse diagrams."
    );
  }

  const { scanId, projectId } = data || {};
  if (!scanId || !projectId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "scanId and projectId are required."
    );
  }

  // SECURITY: Use authenticated user's UID, not client-provided uid
  const uid = context.auth.uid;

  console.log("parseUnifilarDiagramV2 called");
  console.log("  UID:", uid);
  console.log("  Project ID:", projectId);
  console.log("  Scan ID:", scanId);

  const scanPath = `users/${uid}/projects/${projectId}/diagram_scans/${scanId}`;
  console.log("  Scan path:", scanPath);

  const scanRef = db
    .collection("users")
    .doc(uid)
    .collection("projects")
    .doc(projectId)
    .collection("diagram_scans")
    .doc(scanId);

  const snapshot = await scanRef.get();
  if (!snapshot.exists) {
    console.error("Scan document not found at path:", scanPath);
    throw new functions.https.HttpsError(
      "not-found",
      `Scan document not found at path: ${scanPath}`
    );
  }

  console.log("Scan document found, processing...");

  const scanData = snapshot.data() || {};
  const fileName = scanData.file_name;
  const diagramUrl = scanData.diagram_url;
  const manualFields = scanData.manual_fields || {};
  const gcsUri = buildGcsUri({ uid, projectId, fileName, diagramUrl });

  if (!gcsUri) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      "Unable to determine the storage location for this diagram."
    );
  }

  try {
    const analysis = await analyzeDiagram(gcsUri);
    const { enriched, missingFields } = enrichEntities(
      analysis.rawText,
      analysis.entities,
      new Set(analysis.missingFields),
      manualFields,
    );
    const processedAt = admin.firestore.FieldValue.serverTimestamp();

    await scanRef.update({
      status: missingFields.length ? "needsReview" : "completed",
      completeness_score: analysis.completenessScore,
      completenessScore: analysis.completenessScore,
      entities: enriched,
      missing_fields: missingFields,
      missingFields: missingFields,
      raw_text: analysis.rawText,
      insights: buildSummary(enriched, missingFields),
      processed_at: processedAt,
      processedAt,
    });

    console.log(`Scan ${scanId} processed successfully`);
    return {
      success: true,
      scanId,
      status: missingFields.length ? "needsReview" : "completed",
    };
  } catch (err) {
    console.error("Failed to process scan:", err);
    await scanRef.update({ status: "failed", failure_reason: err.message });
    throw new functions.https.HttpsError(
      "internal",
      "AI parsing failed",
      err.message
    );
  }
});

function buildGcsUri({ uid, projectId, fileName, diagramUrl }) {
  if (fileName) {
    return `gs://${DEFAULT_BUCKET}/users/${uid}/projects/${projectId}/diagrams/${fileName}`;
  }

  if (!diagramUrl) return null;

  try {
    const bucket = diagramUrl.split("/b/")[1]?.split("/")[0];
    const encodedPath = diagramUrl.split("/o/")[1]?.split("?")[0];
    if (!bucket || !encodedPath) return null;
    const path = decodeURIComponent(encodedPath);
    return `gs://${bucket}/${path}`;
  } catch (e) {
    console.error("Failed to parse diagramUrl", e);
    return null;
  }
}

async function analyzeDiagram(gcsUri) {
  console.log("Analyzing diagram at", gcsUri);
  const [result] = await visionClient.documentTextDetection({
    image: { source: { imageUri: gcsUri } },
  });

  const rawText = result.fullTextAnnotation?.text || "";
  if (!rawText.trim()) {
    return {
      rawText,
      entities: [],
      missingFields: ["diagram text unreadable"],
      completenessScore: 0,
      summary: "No readable text detected in the diagram.",
    };
  }

  const normalized = rawText.toLowerCase();
  const rules = [
    { keyword: "panel", type: "Panel", missingLabel: "panel annotations" },
    { keyword: "breaker", type: "Breaker", missingLabel: "breaker ratings" },
    { keyword: "transformer", type: "Transformer", missingLabel: "transformer specs" },
    { keyword: "ground", missingLabel: "grounding details" },
    { keyword: "conduit", missingLabel: "conduit sizes" },
    { keyword: "load", missingLabel: "load labels" },
  ];

  const entities = [];
  const missingSet = new Set();

  rules.forEach((rule) => {
    if (normalized.includes(rule.keyword)) {
      if (rule.type) {
        const snippet = extractSnippet(rawText, rule.keyword);
        entities.push({
          id: `${rule.type.toLowerCase()}-${entities.length + 1}`,
          type: rule.type,
          label: snippet || rule.type,
          confidence: 0.8,
          bbox: null,
          attributes: buildAttributesFromSnippet(snippet),
        });
      }
    } else if (rule.missingLabel) {
      missingSet.add(rule.missingLabel);
    }
  });

  const completenessScore =
    rules.length === 0
      ? 0
      : (rules.length - missingSet.size) / rules.length;

  const summary = buildSummary(entities, Array.from(missingSet));

  return {
    rawText,
    entities,
    missingFields: Array.from(missingSet),
    completenessScore: Number(completenessScore.toFixed(2)),
    summary,
  };
}

function extractSnippet(text, keyword) {
  const regex = new RegExp(`(.{0,40}${keyword}.{0,40})`, "i");
  const match = text.match(regex);
  if (!match) return "";
  return match[0].replace(/\s+/g, " ").trim();
}

function buildAttributesFromSnippet(snippet) {
  if (!snippet) return {};
  const attributes = { snippet };

  const voltage = snippet.match(/(\d{2,4})\s?V/i);
  if (voltage) attributes.voltage = `${voltage[1]}V`;

  const amperage = snippet.match(/(\d{2,4})\s?A/i);
  if (amperage) attributes.amperage = `${amperage[1]}A`;

  const kva = snippet.match(/(\d{1,4})\s?kVA/i);
  if (kva) attributes.kVA = `${kva[1]}kVA`;

  return attributes;
}

function enrichEntities(rawText, entities, missingSet) {
  const enriched = entities.map((entity) => {
    const snippet = entity.attributes?.snippet || '';
    const data = extractDataFromSnippet(snippet, rawText);
    const calculations = computeCalculations(data);

    if (calculations.breakerAmp) {
      missingSet.delete('breaker ratings');
    }
    if (calculations.egcSizeAwg) {
      missingSet.delete('grounding details');
    }
    if (calculations.conduitTradeSize) {
      missingSet.delete('conduit sizes');
    }
    if (calculations.wireSizeAwg) {
      missingSet.delete('panel annotations');
    }
    if (calculations.voltageDropPercent != null) {
      missingSet.delete('load labels');
    }

    return {
      ...entity,
      attributes: {
        ...entity.attributes,
        length_ft: entity.attributes?.length_ft ?? data.lengthFt ?? null,
      },
      calculations,
    };
  });

  return { enriched, missingFields: Array.from(missingSet) };
}

function extractDataFromSnippet(snippet, rawText) {
  const source = snippet && snippet.length > 6 ? snippet : rawText;
  const ampsMatch = source.match(/(\d+(?:\.\d+)?)\s*(amps|amp|a\b)/i);
  const hpMatch = source.match(/(\d+(?:\.\d+)?)\s*(hp|horse)/i);
  const voltageMatch = source.match(/(\d+(?:\.\d+)?)\s*(v|volts)/i);
  const lengthMatch = source.match(/(\d+(?:\.\d+)?)\s*(ft|feet|'|foot)/i);
  const phaseMatch = source.match(/(3\s?phase|three\s?phase|3φ|1\s?phase)/i);

  return {
    amps: ampsMatch ? parseFloat(ampsMatch[1]) : null,
    hp: hpMatch ? parseFloat(hpMatch[1]) : null,
    voltage: voltageMatch ? parseFloat(voltageMatch[1]) : null,
    lengthFt: lengthMatch ? parseFloat(lengthMatch[1]) : null,
    phase: phaseMatch
      ? phaseMatch[0].toLowerCase().includes('3')
        ? 3
        : 1
      : null,
  };
}

function computeCalculations({ amps, hp, voltage, lengthFt, phase }) {
  const assumedVoltage = voltage || (phase === 3 ? 480 : 240);
  const assumedPhase = phase || 3;
  const loadAmps = amps || hpToAmps(hp, assumedVoltage, assumedPhase);

  if (!loadAmps) {
    return {};
  }

  const designAmps = loadAmps * 1.25;
  const breakerAmp = nextStandardBreaker(designAmps);
  const wire = pickWireSize(designAmps);
  const egcSizeAwg = pickEgcSize(breakerAmp);
  const conduit = wire ? pickConduitSize(wire.size, assumedPhase === 3 ? 3 : 2) : null;
  const voltageDropPercent =
    lengthFt && wire
      ? calculateVoltageDrop({
          amps: loadAmps,
          lengthFt,
          voltage: assumedVoltage,
          phase: assumedPhase,
          wireSize: wire.size,
        })
      : null;

  return {
    loadAmps: Number(loadAmps.toFixed(2)),
    designAmps: Number(designAmps.toFixed(2)),
    breakerAmp,
    wireSizeAwg: wire?.size ?? null,
    wireAmpacity: wire?.ampacity ?? null,
    egcSizeAwg,
    conduitTradeSize: conduit?.trade ?? null,
    conduitFillPct: conduit?.fillPct ?? null,
    voltageDropPercent:
      voltageDropPercent != null
        ? Number(voltageDropPercent.toFixed(2))
        : null,
    lengthFt: lengthFt ?? null,
    voltageUsed: assumedVoltage,
    phaseUsed: assumedPhase,
  };
}

function hpToAmps(hp, voltage, phase = 3) {
  if (!hp || !voltage) return null;
  const eff = 0.95;
  const pf = 0.9;
  const watts = hp * 746;
  const denominator = phase === 3 ? Math.sqrt(3) * voltage * pf * eff : voltage * pf * eff;
  return watts / denominator;
}

function nextStandardBreaker(value) {
  for (const size of STANDARD_BREAKER_SIZES) {
    if (size >= value) return size;
  }
  return STANDARD_BREAKER_SIZES[STANDARD_BREAKER_SIZES.length - 1];
}

function pickWireSize(requiredAmpacity) {
  if (!requiredAmpacity) return null;
  const entries = Object.entries(TABLE_310_16_COPPER);
  for (const [size, ampacity] of entries) {
    if (ampacity >= requiredAmpacity) {
      return { size, ampacity };
    }
  }
  return entries.length ? { size: entries[entries.length - 1][0], ampacity: entries[entries.length - 1][1] } : null;
}

function pickEgcSize(breakerAmp) {
  if (!breakerAmp) return null;
  const keys = Object.keys(TABLE_250_122.copper)
    .map((k) => Number(k))
    .sort((a, b) => a - b);
  for (const key of keys) {
    if (breakerAmp <= key) {
      return TABLE_250_122.copper[key];
    }
  }
  return TABLE_250_122.copper[keys[keys.length - 1]];
}

function pickConduitSize(awg, conductorCount = 3) {
  if (!awg || !AWG_CIRCULAR_MILS[awg]) return null;
  const cmil = AWG_CIRCULAR_MILS[awg];
  const sqInPerConductor = (cmil * Math.PI) / (4 * 1e6);
  const totalArea = sqInPerConductor * conductorCount;
  for (const entry of EMT_CONDUIT_AREA) {
    const allowable = entry.area * 0.4; // 40% fill
    if (allowable >= totalArea) {
      return {
        trade: entry.trade,
        fillPct: Number(((totalArea / entry.area) * 100).toFixed(1)),
      };
    }
  }
  const last = EMT_CONDUIT_AREA[EMT_CONDUIT_AREA.length - 1];
  return {
    trade: last.trade,
    fillPct: Number(((totalArea / last.area) * 100).toFixed(1)),
  };
}

function calculateVoltageDrop({ amps, lengthFt, voltage, phase, wireSize }) {
  if (!amps || !lengthFt || !voltage || !wireSize) return null;
  const cmil = AWG_CIRCULAR_MILS[wireSize];
  if (!cmil) return null;
  const k = 12.9; // copper constant
  const numerator = phase === 3 ? 1.732 * k * amps * lengthFt : 2 * k * amps * lengthFt;
  const dropVolts = numerator / cmil;
  return (dropVolts / voltage) * 100;
}

function buildSummary(entities, missing) {
  const entitySummary = entities.length
    ? `Detected ${entities.length} key components (${entities
        .map((e) => e.type)
        .join(", ")}).`
    : "No major components detected.";

  const missingSummary =
    missing.length > 0
      ? `Missing details: ${missing.join(", " )}.`
      : "All required details detected."

  return `${entitySummary} ${missingSummary}`.trim();
}