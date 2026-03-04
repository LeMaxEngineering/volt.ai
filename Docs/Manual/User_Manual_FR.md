# Manuel d'Utilisation VOLT.AI
## Assistant de Calculs Électriques pour NEC 2023

---

## Table des Matières

1. [Introduction](#introduction)
2. [Premiers Pas](#premiers-pas)
3. [Navigation de l'Application](#navigation-de-lapplication)
4. [Fonctionnalités](#fonctionnalités)
   - [Calculateur de Circuit Moteur](#calculateur-de-circuit-moteur)
   - [Calculs de Dérivations](#calculs-de-dérivations)
   - [Analyse de Chute de Tension](#analyse-de-chute-de-tension)
5. [Configuration](#configuration)
6. [Comprendre les Résultats](#comprendre-les-résultats)
7. [Sécurité et Conformité](#sécurité-et-conformité)
8. [Dépannage](#dépannage)
9. [Spécifications Techniques](#spécifications-techniques)

---

## Introduction

VOLT.AI est une application professionnelle de calculs électriques conçue pour les électriciens, ingénieurs électriciens et entrepreneurs. L'application fournit des calculs conformes au NEC 2023 pour les circuits de moteurs, les dérivations et l'analyse de chute de tension, avec une documentation procédurale générée par IA.

### Fonctionnalités Clés

- **Conforme au NEC 2023**: Tous les calculs suivent le Code Électrique National édition 2023
- **Support Multilingue**: Disponible en Anglais, Espagnol et Français
- **Procédures Générées par IA**: Guides étape par étape basés sur les articles du NEC
- **Intégration Caméra**: Numérisez les plaques de moteurs pour extraction automatique de données
- **Rapports Techniques**: Générez des documents PDF détaillés avec les calculs
- **Capacité Hors Ligne**: Les calculs principaux fonctionnent sans connexion internet

---

## Premiers Pas

### Configuration Requise

- **iOS**: iOS 14.0 ou ultérieur
- **Android**: Android 8.0 (API 26) ou ultérieur
- **Stockage**: 150 MB d'espace disponible

### Installation

1. Téléchargez VOLT.AI depuis l'App Store (iOS) ou Google Play Store (Android)
2. Ouvrez l'application
3. Consultez et acceptez la clause de non-responsabilité légale
4. Configurez vos paramètres par défaut (édition NEC, matériau du conducteur)

### Premier Lancement

Au premier lancement, vous verrez:
1. **Écran de Démarrage**: Image de marque et initialisation
2. **Écran de Bienvenue**: Clause de non-responsabilité et conditions d'utilisation
3. **Écran de Configuration**: Définissez vos préférences

---

## Navigation de l'Application

### Écrans Principaux

| Écran | Description |
|-------|-------------|
| **Démarrage** | Écran de chargement avec logo |
| **Bienvenue** | Acceptation de la clause de non-responsabilité |
| **Configuration** | Préférences d'édition NEC et de matériau |
| **Sélection de Tâches** | Tableau de bord pour choisir les types de calcul |
| **Entrée Moteur** | Entrez les paramètres ou numérisez la plaque |
| **Résultats** | Voir les résultats et le rapport technique |

### Flux de Navigation

```
Démarrage → Bienvenue → Configuration → Sélection de Tâches
                                              ↓
                                   ┌──────────┼──────────┐
                                   ↓          ↓          ↓
                               Moteurs  Dérivations  Chute Tension
                                   ↓
                            Entrée Moteur
                                   ↓
                               Résultats
```

---

## Gestion du Compte et Connexion

### Options de Connexion

- **Continuer en Invité** : Explorez les calculateurs sans synchronisation cloud.
- **Email et Mot de Passe** : Débloquez l'enregistrement des projets et la gestion du mot de passe.
- **Google Sign-In** : Disponible sur Android, iOS et Web via le flux popup Firebase.

> **Astuce** : Après la clause de non-responsabilité sur l'Écran de Bienvenue, touchez **Continuer avec Google** ou **Continuer avec Email** pour vous authentifier. Sur le web, aucun changement d'`index.html` n'est requis car Firebase gère l'OAuth.

### Modifier votre Mot de Passe (Utilisateurs Email)

1. Connectez-vous avec votre compte email/mot de passe.
2. Touchez l'**icône d'engrenage** sur n'importe quel écran pour ouvrir le panneau des réglages.
3. Dans **Actions de Compte**, sélectionnez **Changer de mot de passe**.
4. Saisissez votre mot de passe actuel puis le nouveau deux fois (minimum 8 caractères).
5. Touchez **Mettre à jour**. Une notification confirme la réussite.

Si le mot de passe courant est incorrect ou la confirmation ne correspond pas, des messages en ligne vous aident à corriger. Les comptes uniquement Google n'affichent pas cette action.

### Se Déconnecter

Depuis le panneau des réglages, touchez **Se déconnecter en toute sécurité**. L'application revient au flux Démarrage/Bienvenue pour vous reconnecter ou changer de compte.

---

## Fonctionnalités

### Calculateur de Circuit Moteur

Calculez les exigences complètes du circuit dérivé du moteur basées sur l'Article 430 du NEC.

#### Paramètres d'Entrée

| Paramètre | Options | Description |
|-----------|---------|-------------|
| **Chevaux-Vapeur** | 0.5 - 200 HP | Puissance nominale du moteur en HP |
| **Tension** | 208V, 230V, 460V, 575V | Tension du système |
| **Phase** | 1-Phase, 3-Phases | Type de système de puissance |
| **Type d'Isolation** | THHN, THWN, XHHW | Isolation du conducteur |
| **Type de Conduit** | EMT, PVC, IMC | Type de canalisation |

#### Résultats du Calcul

1. **Courant à Pleine Charge (FLC)**: De la Table 430.250 du NEC
2. **Taille du Conducteur**: Dimensionnée à 125% du FLC (Art. 430.22)
3. **Taille du Disjoncteur**: Dimensionnée à 250% du FLC (Art. 430.52)
4. **Fil de Mise à la Terre**: De la Table 250.122 du NEC
5. **Taille du Conduit**: Basée sur le remplissage du conducteur

#### Utilisation de la Numérisation Caméra

1. Appuyez sur l'icône caméra sur l'écran Entrée Moteur
2. Positionnez la plaque du moteur dans le cadre
3. Assurez un bon éclairage et un texte clair
4. L'application extraira: HP, Tension, Phase, FLC, RPM
5. Vérifiez les données extraites et confirmez

### Calculs de Dérivations

*(Disponible dans une mise à jour future)*

### Analyse de Chute de Tension

*(Disponible dans une mise à jour future)*

---

## Configuration

Accédez aux paramètres via l'icône d'engrenage ou lors de la configuration initiale.

### Paramètres Disponibles

| Paramètre | Options | Par Défaut |
|-----------|---------|------------|
| **Édition NEC** | NEC 2020, NEC 2023, NEC 2026 | NEC 2023 |
| **Matériau du Conducteur** | Cuivre, Aluminium | Cuivre |
| **Classement de Température** | 60°C, 75°C, 90°C | 75°C |
| **Langue** | English, Español, Français | Système |

---

## Comprendre les Résultats

### Disposition de l'Écran des Résultats

1. **Statut de Conformité**: Coche verte pour les résultats conformes au NEC
2. **Spécifications Rapides**: Taille de fil, disjoncteur, conduit, fil de terre
3. **Procédure IA**: Guide d'installation étape par étape
4. **Détails du Calcul**: Détail de tous les calculs

### Exemple de Sortie

```
Moteur: 10 HP, 460V, 3-Phases

Spécifications du Circuit:
• FLC: 14.0 A (Table 430.250)
• Conducteur: 14 AWG THHN Cu
• Disjoncteur: 35 A (250% du FLC)
• Conduit: 1/2" EMT
• Terre: 10 AWG Cu

Base du Calcul:
• Conducteur: 14.0 × 1.25 = 17.5 A → 14 AWG (20A @ 75°C)
• Disjoncteur: 14.0 × 2.5 = 35 A → taille standard 35 A
```

### Options d'Exportation

- **Partager**: Envoyez les résultats par email/message
- **Rapport PDF**: Générez un document technique détaillé
- **Sauvegarder**: Stockez le calcul pour référence ultérieure

---

## Sécurité et Conformité

### Avertissements Importants

⚠️ **ATTENTION**: Cette application est uniquement un aide au calcul. Vérifiez toujours tous les calculs et consultez un ingénieur électricien agréé ou un inspecteur avant l'installation.

- Tous les calculs suivent les normes NEC 2023
- Les amendements locaux peuvent varier du NEC
- Consultez toujours votre Autorité Compétente (AHJ)
- Les conditions sur le terrain peuvent nécessiter des ajustements

### Conformité au Code

VOLT.AI référence les tables et articles suivants du NEC:

- **Table 430.250**: Courants à pleine charge pour moteurs
- **Table 310.16**: Ampacités des conducteurs
- **Table 250.122**: Dimensionnement du conducteur de mise à la terre
- **Article 430**: Moteurs et contrôleurs de moteurs
- **Article 310**: Conducteurs pour câblage général

---

## Dépannage

### Problèmes Courants

| Problème | Solution |
|----------|----------|
| Caméra ne fait pas le point | Nettoyez l'objectif, assurez un éclairage adéquat |
| Échec de numérisation de plaque | Essayez la saisie manuelle, assurez un texte clair |
| Calcul semble incorrect | Vérifiez que les paramètres correspondent à la plaque |
| L'application plante au démarrage | Mettez à jour vers la dernière version, redémarrez |
| Résultats non sauvegardés | Vérifiez les permissions de stockage |

### Contacter le Support

- Email: support@voltai.app
- Site Web: https://voltai.app/support

---

## Spécifications Techniques

### Moteur de Calcul

- **Standard**: Édition NEC 2023
- **Tables**: 430.250, 310.16, 250.122
- **Précision**: Valeurs arrondies aux exigences standard NEC

### Moteur IA

- **Génération de Procédures**: Basée sur les exigences des articles NEC
- **Validation**: Croisée avec les tables du code
- **Langue**: Génération en langage naturel pour les procédures

### Stockage de Données

- **Local**: Préférences utilisateur, calculs récents
- **Cloud**: (Optionnel) Sauvegarde et synchronisation avec Firebase
- **Confidentialité**: Aucune donnée personnelle partagée sans consentement

---

## Informations de Version

**Version VOLT.AI**: 1.0.0  
**Édition NEC**: 2023  
**Dernière Mise à Jour**: Février 2026

---

*© 2026 VOLT.AI. Tous droits réservés.*  
*National Electrical Code® et NEC® sont des marques déposées de la National Fire Protection Association (NFPA).*
