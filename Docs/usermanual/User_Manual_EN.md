# VOLT.AI User Manual
## Electrical Calculation Assistant for NEC 2023

---

## Table of Contents

1. [Introduction](#introduction)
2. [Getting Started](#getting-started)
3. [App Navigation](#app-navigation)
4. [Features](#features)
   - [Motor Circuit Calculator](#motor-circuit-calculator)
   - [Feeder Calculations](#feeder-calculations)
   - [Voltage Drop Analysis](#voltage-drop-analysis)
   - [Blueprint Analysis](#blueprint-analysis)
5. [Configuration](#configuration)
6. [Understanding Results](#understanding-results)
7. [Account & Security](#account--security)
8. [Safety & Compliance](#safety--compliance)
9. [Troubleshooting](#troubleshooting)
10. [Technical Specifications](#technical-specifications)

---

## Introduction

VOLT.AI is a professional electrical calculation application designed for electricians, electrical engineers, and contractors. The app provides NEC 2023-compliant calculations for motor circuits, feeders, and voltage drop analysis, with AI-generated procedural documentation.

### Key Features

- **NEC 2023 Compliant**: All calculations follow the National Electrical Code 2023 edition
- **Multi-language Support**: Available in English, Spanish, and French
- **AI-Generated Procedures**: Step-by-step installation procedures based on NEC articles
- **Blueprint Analysis**: Cloud Vision + NEC sizing overlay for uploaded or scanned diagrams
- **Camera Integration**: Scan motor nameplates for automatic data extraction
- **Technical Reports**: Generate detailed PDF reports with calculations
- **Offline Capability**: Core calculations work without internet connection

---

## Getting Started

### System Requirements

- **iOS**: iOS 14.0 or later
- **Android**: Android 8.0 (API 26) or later
- **Storage**: 150 MB available space

### Installation

1. Download VOLT.AI from the App Store (iOS) or Google Play Store (Android)
2. Open the application
3. Review and accept the legal disclaimer
4. Configure your default settings (NEC edition, conductor material)

### First Launch

On first launch, you will see:
1. **Splash Screen**: App branding and initialization
2. **Welcome Screen**: Legal disclaimer and terms of use
3. **Configuration Screen**: Set your preferences

---

## App Navigation

### Main Screens

| Screen | Description |
|--------|-------------|
| **Splash** | Loading screen with app logo |
| **Welcome** | Legal disclaimer acceptance |
| **Configuration** | NEC edition and material preferences |
| **Task Selection** | Dashboard for choosing calculation types |
| **Motor Input** | Enter motor parameters or scan nameplate |
| **Results** | View calculation results and technical report |

### Navigation Flow

```
Splash → Welcome → Configuration → Task Selection
                                      ↓
                           ┌─────────┼─────────┐
                           ↓         ↓         ↓
                       Motors    Feeders   Voltage Drop
                           ↓
                      Motor Input
                           ↓
                        Results
```

---

## Features

### Motor Circuit Calculator

Calculate complete motor branch circuit requirements based on NEC Article 430.

#### Input Parameters

| Parameter | Options | Description |
|-----------|---------|-------------|
| **Horsepower** | 0.5 - 200 HP | Motor nameplate HP rating |
| **Voltage** | 208V, 230V, 460V, 575V | System voltage |
| **Phase** | 1-Phase, 3-Phase | Power system type |
| **Insulation Type** | THHN, THWN, XHHW | Conductor insulation |
| **Conduit Type** | EMT, PVC, IMC | Raceway type |

#### Calculation Outputs

1. **Full Load Current (FLC)**: From NEC Table 430.250
2. **Conductor Size**: Sized at 125% of FLC (Art. 430.22)
3. **Breaker Size**: Sized at 250% of FLC (Art. 430.52)
4. **Ground Wire**: From NEC Table 250.122
5. **Conduit Size**: Based on conductor fill

#### Using Camera Scan

1. Tap the camera icon on the Motor Input screen
2. Position the motor nameplate within the frame
3. Ensure good lighting and clear text
4. The app will extract: HP, Voltage, Phase, FLC, RPM
5. Review extracted data and confirm

### Feeder Calculations

Perform Article 215/220 demand calculations with automatic conductor, neutral, and protection sizing.

#### Input Parameters

| Parameter | Options | Description |
|-----------|---------|-------------|
| **Total Load (kVA)** | Numeric entry | Sum of connected loads or auto-filled from scans. |
| **Load Category** | General, Dwelling, Lighting | Applies the appropriate NEC demand factors and continuous multipliers. |
| **Continuous Load Toggle** | On / Off | Adds the 125% multiplier for continuous portions of the load. |
| **Voltage & Phase** | 120/208/240/277/480 V • 1Ø / 3Ø | Defines the base current that drives ampacity selection. |
| **Insulation Type** | THHN, THWN-2, XHHW-2 | Selects the ampacity column from Table 310.16. |
| **Conduit Type** | EMT, PVC, IMC | Used for conduit sizing and derating guidance. |

#### Calculation Outputs

1. Base amperes and demand-adjusted amperes with Article 215.2 multipliers.
2. Required feeder conductor and optional neutral size per Table 310.16.
3. Overcurrent protective device recommendation referencing Articles 240 & 215.
4. Equipment grounding conductor size from Table 250.122.
5. Conduit sizing and conductor configuration summary.
6. Exportable PDF report containing NEC/NFPA citations and the new disclosure block.

### Voltage Drop Analysis

Size branch or feeder conductors to satisfy the informational notes of NEC FPN 210.19(A) and 215.2(A)(3).

#### Input Parameters

| Parameter | Options | Description |
|-----------|---------|-------------|
| **Load Type** | Amps, kVA, kW, HP | Model distribution, lighting, or motor loads without manual conversion. |
| **Load Value** | Numeric entry | Automatic validation ensures positive values. |
| **Voltage & Phase** | 120/208/240/277/480 V • 1Ø / 3Ø | Determines impedance constants and phase factor. |
| **Conductor Run Length** | Feet / meters toggle | Includes round-trip distance with on-screen unit switch. |
| **Allowable Drop Slider** | 1–8% slider with 3%/5% shortcuts | Aligns with NEC informational notes for branch and feeder limits. |
| **Auto Size Conductors** | Enabled by default | When disabled, evaluate a specific AWG from the dropdown. |
| **Insulation & Conduit** | THHN/THWN/XHHW • EMT/PVC/IMC | Influences resistance constants and installation notes. |

#### Calculation Outputs

1. Calculated voltage drop (volts and percent) versus the allowable target.
2. Status badge (Pass / Needs Attention) with recommended conductor size.
3. Evaluation table comparing multiple AWG options.
4. AI-generated procedure with NEC references for installation sequencing.
5. PDF technical report that now embeds the legal disclaimer and professional sign-off reminder.

### Blueprint Analysis

Create a digital review of single-line diagrams, panel schedules, or field sketches and receive NEC sizing suggestions enriched with Cloud Vision insights.

#### Upload & Scan Workflow

1. Open **Projects → Blueprint Analysis** and upload a PDF/JPG/PNG or capture a photo.
2. Once the file reaches Firebase Storage the **parseUnifilarDiagramV2** cloud function extracts entities (breakers, feeders, conductors, notes).
3. Each entity is enriched with NEC-calculated breakers, conductors, equipment grounding conductors (EGCs), conduit fill, and voltage-drop estimates when sufficient context exists.
4. Results stream back into the project detail drawer where every entity lists attributes plus a highlighted **NEC CALCULATIONS** panel.
5. Tap **Re-analyze** to re-run the cloud function after updating icon/diagram files without re-uploading.

#### Data Display

- **Status & Completeness**: Automatic scoring indicates whether the diagram needs manual review.
- **Entity Cards**: Show extracted text, NEC sizing, and confidence percentage.
- **Missing Fields**: Identifies gaps (e.g., conductor length, breaker label) so field teams know what to capture next.
- **View Original**: Opens the source file for visual verification.

#### Best Practices

- Use well-lit, high-resolution captures (minimum 8 MP) with perfectly flat diagrams.
- Include conductor length annotations to unlock voltage-drop suggestions.
- Use the **Delete** button to remove obsolete scans so the project stays organized.

---

## Configuration

Access settings via the gear icon or during initial setup.

### Available Settings

| Setting | Options | Default |
|---------|---------|---------|
| **NEC Edition** | NEC 2020, NEC 2023, NEC 2026 | NEC 2023 |
| **Conductor Material** | Copper, Aluminum | Copper |
| **Temperature Rating** | 60°C, 75°C, 90°C | 75°C |
| **Language** | English, Español, Français | System |

---

## Understanding Results

### Results Screen Layout

1. **Compliance Status**: Green checkmark for NEC-compliant results
2. **Quick Specs**: Wire size, breaker, conduit, ground wire
3. **AI Procedure**: Step-by-step installation guide
4. **Calculation Details**: Breakdown of all calculations

### Sample Output

```
Motor: 10 HP, 460V, 3-Phase

Circuit Specifications:
• FLC: 14.0 A (Table 430.250)
• Conductor: 14 AWG THHN Cu
• Breaker: 35 A (250% of FLC)
• Conduit: 1/2" EMT
• Ground: 10 AWG Cu

Calculation Basis:
• Conductor: 14.0 × 1.25 = 17.5 A → 14 AWG (20A @ 75°C)
• Breaker: 14.0 × 2.5 = 35 A → 35 A standard size
```

### Export Options

- **Share**: Send results via email/message
- **PDF Report**: Generate detailed technical document
- **Save**: Store calculation for later reference

---

## Account & Security

VOLT.AI requires secure authentication before any cloud interaction.

- **Google Sign-In**: Supports workplace-managed Google accounts for quick access.
- **Session Persistence**: Mobile sessions persist across app restarts; if you sign out intentionally, the splash screen will route you back to the welcome flow.
- **Firebase Security**: Firestore and Storage enforce user-scoped rules so only the project owner (authenticated UID) can read/write their diagrams.
- **Manual Re-authentication**: If background token refresh fails, revisit the Welcome screen and sign in again to continue syncing calculations and blueprints.
- **Data Residency**: Projects, diagrams, and calculations are stored within the `voltai-e42e7` Firebase project (us-central1).

---

## Safety & Compliance

### Important Disclaimers

⚠️ **WARNING**: This application is a calculation aid only. Always verify all calculations and consult a licensed electrical engineer or inspector before installation.

- All calculations follow NEC 2023 standards
- Local amendments may vary from NEC
- Always check with your local Authority Having Jurisdiction (AHJ)
- Field conditions may require adjustments
- Technical reports remain informational until reviewed and signed by a licensed professional electrical engineer

### Code Compliance

VOLT.AI references the following NEC tables and articles:

- **Table 430.250**: Full-load currents for motors
- **Table 310.16**: Conductor ampacities
- **Table 250.122**: Grounding conductor sizing
- **Article 430**: Motors and motor controllers
- **Article 310**: Conductors for general wiring

### PDF & Field Disclosures

Every exported PDF now includes a "Legal & Field Disclaimer" block that reiterates:

- Calculations must be validated by a licensed engineer and AHJ before construction.
- Local amendments and equipment listings can change the final conductor/protection selection.
- Field conditions (bundling, ambient temperature, harmonics) may require derating.
- NFPA 70E practices apply—de-energize circuits, verify absence of voltage, and wear appropriate PPE before work.

---

## Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| Camera not focusing | Clean lens, ensure adequate lighting |
| Nameplate scan fails | Try manual input, ensure text is clear |
| Calculation seems wrong | Verify input parameters match nameplate |
| App crashes on launch | Update to latest version, restart device |
| Results not saving | Check storage permissions |
| Blueprint analysis missing calculations | Tap **Re-analyze** in the scan drawer or upload a new photo with clearer labels |
| New app icon not visible | Uninstall the previous build before sideloading the latest APK to clear cached launcher assets |

### Contact Support

- Email: support@voltai.app
- Website: https://voltai.app/support

---

## Technical Specifications

### Calculation Engine

- **Standard**: NEC 2023 Edition
- **Tables**: 430.250, 310.16, 250.122
- **Accuracy**: Values rounded to standard NEC requirements

### AI Engine

- **Procedure Generation**: Based on NEC article requirements
- **Validation**: Cross-referenced against code tables
- **Language**: Natural language generation for procedures

### Data Storage

- **Local**: User preferences, recent calculations
- **Cloud**: (Optional) Backup and sync with Firebase
- **Privacy**: No personal data shared without consent

---

## Version Information

**VOLT.AI Version**: 1.1.0  
**NEC Edition**: 2023  
**Last Updated**: March 2026

---

*© 2026 VOLT.AI. All rights reserved.*  
*National Electrical Code® and NEC® are registered trademarks of the National Fire Protection Association (NFPA).*
