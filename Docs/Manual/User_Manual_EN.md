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
5. [Configuration](#configuration)
6. [Understanding Results](#understanding-results)
7. [Safety & Compliance](#safety--compliance)
8. [Troubleshooting](#troubleshooting)
9. [Technical Specifications](#technical-specifications)

---

## Introduction

VOLT.AI is a professional electrical calculation application designed for electricians, electrical engineers, and contractors. The app provides NEC 2023-compliant calculations for motor circuits, feeders, and voltage drop analysis, with AI-generated procedural documentation.

### Key Features

- **NEC 2023 Compliant**: All calculations follow the National Electrical Code 2023 edition
- **Multi-language Support**: Available in English, Spanish, and French
- **AI-Generated Procedures**: Step-by-step installation procedures based on NEC articles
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

## Account Management & Sign-In

### Sign-In Options

- **Continue as Guest**: Explore calculators without cloud sync.
- **Email & Password**: Unlock project saving and password management.
- **Google Sign-In**: Works on Android, iOS, and Web using Firebase's popup flow.

> **Tip**: Right after the legal disclaimer on the Welcome Screen, tap **Continue with Google** or **Continue with Email** to authenticate. Google Sign-In now works on web builds without editing `index.html` because Firebase hosts the OAuth flow.

### Changing Your Password (Email Users)

1. Sign in with your email/password account.
2. Tap the **gear icon** on any screen to open the Gear Modal.
3. Under **Account Actions**, choose **Change password**.
4. Enter your current password, then the new password twice (minimum 8 characters).
5. Tap **Update**. A confirmation snackbar appears when successful.

If the current password is incorrect or the confirmation does not match, the dialog shows inline guidance so you can retry. Google-only accounts do not display the Change Password action.

### Signing Out

Open the Gear Modal and tap **Log out securely**. The app returns to the Splash/Welcome flow so you can reauthenticate or switch accounts.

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

*(Coming in future update)*

### Voltage Drop Analysis

*(Coming in future update)*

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

## Safety & Compliance

### Important Disclaimers

⚠️ **WARNING**: This application is a calculation aid only. Always verify all calculations and consult a licensed electrical engineer or inspector before installation.

- All calculations follow NEC 2023 standards
- Local amendments may vary from NEC
- Always check with your local Authority Having Jurisdiction (AHJ)
- Field conditions may require adjustments

### Code Compliance

VOLT.AI references the following NEC tables and articles:

- **Table 430.250**: Full-load currents for motors
- **Table 310.16**: Conductor ampacities
- **Table 250.122**: Grounding conductor sizing
- **Article 430**: Motors and motor controllers
- **Article 310**: Conductors for general wiring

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

**VOLT.AI Version**: 1.0.0  
**NEC Edition**: 2023  
**Last Updated**: February 2026

---

*© 2026 VOLT.AI. All rights reserved.*  
*National Electrical Code® and NEC® are registered trademarks of the National Fire Protection Association (NFPA).*
