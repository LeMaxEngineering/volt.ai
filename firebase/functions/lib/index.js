"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.analyzeNameplate = exports.generateProcedure = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const openai_1 = __importDefault(require("openai"));
const vision_1 = require("@google-cloud/vision");
const params_1 = require("firebase-functions/params");
admin.initializeApp();
// Define OpenAI API Key as a secret
const openaiApiKey = (0, params_1.defineSecret)('OPENAI_API_KEY');
// Initialize OpenAI client lazily to avoid startup errors
let openai = null;
function getOpenAIClient() {
    if (!openai) {
        const apiKey = openaiApiKey.value();
        if (!apiKey) {
            throw new Error('OPENAI_API_KEY secret is not set');
        }
        openai = new openai_1.default({ apiKey });
    }
    return openai;
}
const visionClient = new vision_1.ImageAnnotatorClient();
/**
 * Generates NEC-compliant installation procedure using AI
 * This function creates detailed step-by-step instructions
 * based on the motor parameters and NEC 2023 code requirements
 */
exports.generateProcedure = functions
    .runWith({ secrets: [openaiApiKey] })
    .https.onCall(async (data, context) => {
    var _a, _b;
    // Verify user is authenticated
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated to generate procedures.');
    }
    const motorData = data;
    // Validate required fields
    if (!motorData.hp || !motorData.voltage || !motorData.flc) {
        throw new functions.https.HttpsError('invalid-argument', 'Missing required motor parameters (hp, voltage, flc).');
    }
    try {
        // Calculate derived values
        const requiredAmpacity = motorData.flc * 1.25;
        const breakerAmps = parseInt(motorData.breakerSize) || Math.ceil(motorData.flc * 2.5);
        const systemPrompt = `You are an expert electrical engineer and NEC 2023 code specialist. 
Generate a detailed, professional installation procedure for a motor circuit.

The procedure must:
1. Reference specific NEC 2023 articles and tables
2. Include safety warnings and compliance notes
3. Provide step-by-step installation instructions
4. Be written in the language specified by the user
5. Include verification and testing steps

Format the output in Markdown with clear sections and bullet points.`;
        const userPrompt = `Generate an installation procedure for the following motor circuit:

MOTOR SPECIFICATIONS:
- Horsepower: ${motorData.hp} HP
- Voltage: ${motorData.voltage}V
- Phase: ${motorData.phase}-Phase
- Full Load Current (FLC): ${motorData.flc}A (from NEC Table 430.250)

CIRCUIT DESIGN (NEC 2023 Compliant):
- Conductor Size: ${motorData.wireSize} (sized at 125% of FLC = ${requiredAmpacity.toFixed(1)}A, Art. 430.22)
- Breaker Size: ${motorData.breakerSize} (250% of FLC = ${breakerAmps}A, Art. 430.52)
- Conduit: ${motorData.conduitSize} (${motorData.conduitType})
- Ground Wire: ${motorData.groundWire} (per Table 250.122)
- Material: ${motorData.material}
- Insulation: ${motorData.insulationType}

Please provide:
1. Applicable NEC articles and tables
2. Pre-installation verification steps
3. Detailed installation procedure
4. Safety notes and warnings
5. Testing and commissioning steps
6. Final inspection checklist

Language: ${data.language || 'Spanish'} (es/en/fr)`;
        // Call OpenAI API
        const openai = getOpenAIClient();
        const completion = await openai.chat.completions.create({
            model: 'gpt-4-turbo-preview',
            messages: [
                { role: 'system', content: systemPrompt },
                { role: 'user', content: userPrompt }
            ],
            temperature: 0.7,
            max_tokens: 2000,
        });
        const procedure = (_b = (_a = completion.choices[0]) === null || _a === void 0 ? void 0 : _a.message) === null || _b === void 0 ? void 0 : _b.content;
        if (!procedure) {
            throw new Error('No procedure generated');
        }
        // Log the generation for analytics
        await admin.firestore().collection('procedure_generations').add({
            userId: context.auth.uid,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
            motorData: motorData,
            language: data.language || 'es',
        });
        return {
            procedure: procedure,
            generatedAt: new Date().toISOString(),
            model: 'gpt-4-turbo-preview',
        };
    }
    catch (error) {
        console.error('Error generating procedure:', error);
        // Return fallback procedure if AI fails
        return {
            procedure: generateFallbackProcedure(motorData, data.language || 'es'),
            generatedAt: new Date().toISOString(),
            model: 'fallback',
            warning: 'AI generation failed, using template-based procedure',
        };
    }
});
exports.analyzeNameplate = functions
    .runWith({ timeoutSeconds: 120, memory: '1GB' })
    .https.onCall(async (data, context) => {
    var _a, _b, _c, _d, _e;
    const imageBase64 = typeof (data === null || data === void 0 ? void 0 : data.imageBase64) === 'string' ? data.imageBase64 : null;
    if (!imageBase64) {
        throw new functions.https.HttpsError('invalid-argument', 'imageBase64 (base64 string) is required.');
    }
    try {
        const [visionResult] = await visionClient.documentTextDetection({
            image: { content: Buffer.from(imageBase64, 'base64') },
        });
        const rawText = ((_a = visionResult.fullTextAnnotation) === null || _a === void 0 ? void 0 : _a.text) ||
            ((_c = (_b = visionResult.textAnnotations) === null || _b === void 0 ? void 0 : _b[0]) === null || _c === void 0 ? void 0 : _c.description) ||
            '';
        if (!rawText.trim()) {
            throw new functions.https.HttpsError('failed-precondition', 'No readable text detected in the supplied image.');
        }
        functions.logger.info('Vision OCR text length', {
            length: rawText.length,
        });
        const extracted = parseNameplateValues(rawText);
        functions.logger.info('Extracted nameplate data', extracted);
        await admin.firestore().collection('nameplate_scans').add({
            userId: (_e = (_d = context.auth) === null || _d === void 0 ? void 0 : _d.uid) !== null && _e !== void 0 ? _e : null,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            summary: extracted,
            textSample: rawText.substring(0, 500),
        });
        return {
            data: extracted,
            rawText,
        };
    }
    catch (error) {
        console.error('analyzeNameplate failed', error);
        throw new functions.https.HttpsError('internal', 'Failed to analyze the nameplate image.');
    }
});
function parseNameplateValues(text) {
    const normalized = text.replace(/\r/g, '\n');
    const collapsed = normalized.replace(/\s+/g, ' ');
    const lines = normalized
        .split(/\n+/)
        .map((line) => line.trim())
        .filter(Boolean);
    const hp = firstMatch(collapsed, [
        /(?:HORSEPOWER|H\.?P\.?|HP)[^\d]*(\d+(?:\.\d+)?)/i,
        /(\d+(?:\.\d+)?)\s*(?:HP|H\.?P\.?)/i,
    ]) || findValueInLines(lines, /(\d+(?:\.\d+)?)/, ['HP', 'H.P']);
    const voltage = cleanVoltage(firstMatch(collapsed, [
        /(?:VOLTS?|VOLTAGE)[^\d]*(\d{3,4}(?:\s*[\/|-]\s*\d{3,4})*)/i,
        /(\d{3,4}(?:\s*[\/|-]\s*\d{3,4})*)\s*(?:V|VOLTS?)/i,
    ]) || findValueInLines(lines, /(\d{3,4}(?:\s*[\/|-]\s*\d{3,4})*)/, ['VOLT', 'VOLTS', 'VOLTAGE']));
    const rawPhase = firstMatch(collapsed, [
        /(\d)\s*(?:PH|PHASES?)/i,
        /PHASES?[^\d]*(\d)/i,
    ]) || detectPhaseFromLines(lines);
    const phase = clampPhase(rawPhase);
    const rpm = firstMatch(collapsed, [
        /(\d{3,5})\s*(?:RPM|R\.?P\.?M\.?(?:\b|$))/i,
    ]) || findValueInLines(lines, /(\d{3,5})/, ['RPM', 'R.P.M']);
    const frame = detectFrame(collapsed) || detectFrameFromLines(lines);
    const rawAmps = firstMatch(collapsed, [
        /(?:FLC|FLA|AMP(?:S)?|AMPS?)[^\d]*(\d+(?:\.\d+)?(?:\s*[\/|]\s*\d+(?:\.\d+)?)*)/i,
        /(\d+(?:\.\d+)?(?:\s*[\/|]\s*\d+(?:\.\d+)?)*)[^A-Z]+AMP(?:S)?/i,
    ]) || findValueInLines(lines, /(\d+(?:\.\d+)?(?:\s*[\/|]\s*\d+(?:\.\d+)?)*)/, ['AMP', 'AMPS', 'FLC', 'FLA']);
    const amps = selectHighestCurrent(rawAmps);
    const efficiency = firstMatch(collapsed, [
        /(?:EFF|EFFICIENCY|NEMA NOM\.?(?: EFF\.?)?)[^\d]*(\d{2,3}(?:\.\d+)?)/i,
        /(\d{2,3}(?:\.\d+)?)%/i,
    ]) || findValueInLines(lines, /(\d{2,3}(?:\.\d+)?)/, ['EFF', 'EFFIC']);
    return {
        hp,
        voltage,
        phase,
        rpm,
        frame,
        amps,
        efficiency,
    };
}
function firstMatch(text, patterns) {
    for (const regex of patterns) {
        const match = text.match(regex);
        if (match && match[1]) {
            return match[1].trim();
        }
    }
    return '';
}
function findValueInLines(lines, valueRegex, keywords) {
    for (const line of lines) {
        const upper = line.toUpperCase();
        if (keywords.some((keyword) => upper.includes(keyword))) {
            const valueMatch = line.match(valueRegex);
            if (valueMatch && valueMatch[1]) {
                return valueMatch[1].trim();
            }
        }
    }
    return '';
}
function cleanVoltage(value) {
    if (!value)
        return '';
    return value.replace(/\s+/g, '').replace('--', '-');
}
function detectPhaseFromLines(lines) {
    for (const line of lines) {
        const normalized = line.toUpperCase();
        if (/3\s*[- ]?PHASE/.test(normalized) || /PHASE\s*[:\-]?\s*3/.test(normalized) || /~\s*3/.test(normalized)) {
            return '3';
        }
        if (/1\s*[- ]?PHASE/.test(normalized) || /PHASE\s*[:\-]?\s*1/.test(normalized)) {
            return '1';
        }
    }
    return '';
}
function clampPhase(value) {
    const numeric = parseInt(value, 10);
    if (Number.isNaN(numeric)) {
        return value;
    }
    if (numeric >= 3) {
        return '3';
    }
    return '1';
}
function detectFrame(collapsed) {
    return (firstMatch(collapsed, [
        /(?:FRAME|FRM)[^0-9A-Z]*([0-9][A-Z0-9\-]+)/i,
    ]) || '');
}
function detectFrameFromLines(lines) {
    for (const line of lines) {
        const match = line.match(/FRAME(?:\s+NO\.?)?\s*[:\-]?\s*([0-9][A-Z0-9\-]+)/i);
        if (match && match[1]) {
            return match[1];
        }
    }
    return '';
}
function selectHighestCurrent(value) {
    if (!value)
        return '';
    const candidates = value
        .split(/[\s,/|]+/)
        .map((token) => parseFloat(token))
        .filter((num) => !Number.isNaN(num) && num > 0);
    if (!candidates.length) {
        return value;
    }
    const max = Math.max(...candidates);
    return formatDecimal(max);
}
function formatDecimal(value) {
    return Number.isInteger(value) ? value.toString() : value.toFixed(1).replace(/\.0$/, '');
}
/**
 * Fallback procedure generator when AI is unavailable
 */
function generateFallbackProcedure(data, language) {
    const isSpanish = language === 'es';
    const isFrench = language === 'fr';
    if (isFrench) {
        return generateFrenchProcedure(data);
    }
    // Default to Spanish (or English if specified)
    if (isSpanish) {
        return generateSpanishProcedure(data);
    }
    return generateEnglishProcedure(data);
}
function generateSpanishProcedure(data) {
    const requiredAmpacity = data.flc * 1.25;
    return `## Procedimiento de Instalación - Motor ${data.hp}HP ${data.voltage}V

### Artículos NEC 2023 Aplicables
- **Art. 430.250**: Corrientes a plena carga
- **Art. 430.22**: Conductores de circuito derivado (125% de FLC)
- **Art. 430.52**: Dispositivos de protección (250% de FLC)
- **Art. 250.122**: Conductor de puesta a tierra

### Especificaciones del Circuito
- **HP**: ${data.hp}
- **Voltaje**: ${data.voltage}V
- **FLC**: ${data.flc}A
- **Ampacidad Requerida**: ${requiredAmpacity.toFixed(1)}A
- **Conductor**: ${data.wireSize}
- **Disyuntor**: ${data.breakerSize}
- **Conduit**: ${data.conduitSize}

### Pasos de Instalación

**1. Verificación Pre-Instalación**
- Verifique placa de datos del motor
- Confirme voltaje y fases del suministro
- Localice panel de distribución

**2. Instalación del Circuito**
- Instale conductor ${data.wireSize} desde panel hasta motor
- Use conduit ${data.conduitSize} (${data.conduitType})
- Instale cable de tierra ${data.groundWire}

**3. Protección**
- Instale disyuntor ${data.breakerSize} en panel
- Verifique coordinación de protecciones

**4. Conexiones**
- Conecte según diagrama del motor
- Apriete terminales al torque especificado
- Verifique rotación correcta

**5. Pruebas**
- Prueba de aislamiento (megger)
- Verificación de voltaje
- Prueba de operación sin carga

⚠️ **ADVERTENCIA**: Este procedimiento es una guía. Consulte un ingeniero electricista licenciado antes de la instalación.`;
}
function generateEnglishProcedure(data) {
    const requiredAmpacity = data.flc * 1.25;
    return `## Installation Procedure - ${data.hp}HP ${data.voltage}V Motor

### Applicable NEC 2023 Articles
- **Art. 430.250**: Full-load currents
- **Art. 430.22**: Branch circuit conductors (125% of FLC)
- **Art. 430.52**: Branch circuit protection (250% of FLC)
- **Art. 250.122**: Equipment grounding conductor

### Circuit Specifications
- **HP**: ${data.hp}
- **Voltage**: ${data.voltage}V
- **FLC**: ${data.flc}A
- **Required Ampacity**: ${requiredAmpacity.toFixed(1)}A
- **Conductor**: ${data.wireSize}
- **Breaker**: ${data.breakerSize}
- **Conduit**: ${data.conduitSize}

### Installation Steps

**1. Pre-Installation Verification**
- Verify motor nameplate data
- Confirm supply voltage and phases
- Locate distribution panel

**2. Circuit Installation**
- Install ${data.wireSize} conductor from panel to motor
- Use ${data.conduitSize} ${data.conduitType} conduit
- Install ${data.groundWire} ground wire

**3. Protection**
- Install ${data.breakerSize} breaker in panel
- Verify protection coordination

**4. Connections**
- Connect per motor wiring diagram
- Tighten terminals to specified torque
- Verify correct rotation

**5. Testing**
- Insulation resistance test (megger)
- Voltage verification
- No-load operation test

⚠️ **WARNING**: This is a guideline only. Consult a licensed electrical engineer before installation.`;
}
function generateFrenchProcedure(data) {
    const requiredAmpacity = data.flc * 1.25;
    return `## Procédure d'Installation - Moteur ${data.hp}HP ${data.voltage}V

### Articles NEC 2023 Applicables
- **Art. 430.250**: Courants à pleine charge
- **Art. 430.22**: Conducteurs de circuit dérivé (125% de FLC)
- **Art. 430.52**: Dispositifs de protection (250% de FLC)
- **Art. 250.122**: Conducteur de mise à la terre

### Spécifications du Circuit
- **HP**: ${data.hp}
- **Tension**: ${data.voltage}V
- **FLC**: ${data.flc}A
- **Ampacité Requise**: ${requiredAmpacity.toFixed(1)}A
- **Conducteur**: ${data.wireSize}
- **Disjoncteur**: ${data.breakerSize}
- **Conduit**: ${data.conduitSize}

### Étapes d'Installation

**1. Vérification Pré-Installation**
- Vérifiez la plaque signalétique du moteur
- Confirmez la tension et les phases
- Localisez le panneau de distribution

**2. Installation du Circuit**
- Installez le conducteur ${data.wireSize}
- Utilisez le conduit ${data.conduitSize} (${data.conduitType})
- Installez le fil de terre ${data.groundWire}

**3. Protection**
- Installez le disjoncteur ${data.breakerSize}
- Vérifiez la coordination des protections

**4. Connexions**
- Connectez selon le schéma du moteur
- Serrez les bornes au couple spécifié
- Vérifiez le sens de rotation

**5. Essais**
- Test de résistance d'isolement
- Vérification de la tension
- Test de fonctionnement à vide

⚠️ **AVERTISSEMENT**: Ceci est un guide. Consultez un ingénieur électricien agréé avant l'installation.`;
}
//# sourceMappingURL=index.js.map