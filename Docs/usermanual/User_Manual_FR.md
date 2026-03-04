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
   - [Analyse de Plans](#analyse-de-plans)
5. [Configuration](#configuration)
6. [Comprendre les Résultats](#comprendre-les-résultats)
7. [Compte & Sécurité](#compte--sécurité)
8. [Sécurité et Conformité](#sécurité-et-conformité)
9. [Dépannage](#dépannage)
10. [Spécifications Techniques](#spécifications-techniques)

---

## Introduction

VOLT.AI est une application professionnelle de calculs électriques conçue pour les électriciens, ingénieurs électriciens et entrepreneurs. L'application fournit des calculs conformes au NEC 2023 pour les circuits de moteurs, les dérivations et l'analyse de chute de tension, avec une documentation procédurale générée par IA.

### Fonctionnalités Clés

- **Conforme au NEC 2023**: Tous les calculs suivent le Code Électrique National édition 2023
- **Support Multilingue**: Disponible en Anglais, Espagnol et Français
- **Procédures Générées par IA**: Guides étape par étape basés sur les articles du NEC
- **Analyse de Plans**: Superposition NEC + Vision Cloud pour diagrammes importés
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

Effectuez les calculs de demande selon les Articles 215/220 avec dimensionnement automatique du conducteur, du neutre et des protections.

#### Paramètres d'Entrée

| Paramètre | Options | Description |
|-----------|---------|-------------|
| **Charge Totale (kVA)** | Saisie numérique | Somme des charges connectées ou données issues d'un scan. |
| **Catégorie de Charge** | Général, Habitation, Éclairage | Applique les facteurs de demande NEC appropriés et le multiplicateur pour charge continue. |
| **Charge Continue** | Activé / Désactivé | Ajoute automatiquement le 125% lorsque requis par l'Article 215. |
| **Tension & Phase** | 120/208/240/277/480 V • 1Ø / 3Ø | Détermine les ampères de base utilisés pour l'ampacité. |
| **Type d'Isolation** | THHN, THWN-2, XHHW-2 | Sélectionne la colonne de la Table 310.16. |
| **Type de Conduit** | EMT, PVC, IMC | Influence le dimensionnement du conduit et les notes de remplissage. |

#### Résultats du Calcul

1. Courant de base et courant ajusté par demande (Art. 215.2).
2. Taille recommandée du conducteur et du neutre selon la Table 310.16.
3. Dispositif de protection recommandé (Articles 240 / 215).
4. Conducteur de mise à la terre (EGC) tiré de la Table 250.122.
5. Résumé de configuration des conducteurs et taille de conduit proposée.
6. Rapport PDF exportable avec citations NEC/NFPA et bloc de divulgation légal.

### Analyse de Chute de Tension

Dimensionnez les conducteurs de dérivation ou d'alimentation pour respecter les notes informatives FPN 210.19(A) et 215.2(A)(3).

#### Paramètres d'Entrée

| Paramètre | Options | Description |
|-----------|---------|-------------|
| **Type de Charge** | A, kVA, kW, HP | Modélise l'éclairage, la distribution ou les moteurs sans conversions manuelles. |
| **Valeur de Charge** | Saisie numérique | Validation intégrée pour garantir des valeurs positives. |
| **Tension & Phase** | 120/208/240/277/480 V • 1Ø / 3Ø | Ajuste les constantes d'impédance et le facteur de phase. |
| **Longueur du Conducteur** | Pies / mètres | Inclut automatiquement l'aller-retour avec un interrupteur d'unité. |
| **Chute Admissible** | Curseur 1–8% + raccourcis 3% / 5% | Correspond aux limites recommandées par le NEC. |
| **Dimensionnement Automatique** | Activé par défaut | Permet d'évaluer un AWG précis lorsque désactivé. |
| **Isolation & Conduit** | THHN/THWN/XHHW • EMT/PVC/IMC | Impacte les constantes de résistance et les notes d'installation. |

#### Résultats du Calcul

1. Chute de tension calculée (volts et pourcentage) vs objectif admissible.
2. Indicateur d'état (Conforme / À surveiller) avec conducteur conseillé.
3. Tableau comparatif de plusieurs AWG.
4. Procédure générée par IA avec références NEC.
5. Rapport PDF incluant maintenant le rappel d'homologation professionnelle.

### Analyse de Plans

Créez une révision numérique de schémas unifilaires, tableaux ou croquis terrain et recevez des suggestions NEC enrichies par vision artificielle.

#### Flux Télécharger & Scanner

1. Ouvrez **Projets → Analyse de Plans** puis importez un PDF/JPG/PNG ou prenez une photo.
2. Dès que le fichier est stocké dans Firebase, la fonction cloud **parseUnifilarDiagramV2** détecte disjoncteurs, conducteurs, notes, etc.
3. Chaque entité est complétée par les tailles NEC (disjoncteur, conducteur, EGC, conduit, chute de tension) lorsque les données sont suffisantes.
4. Les résultats reviennent dans la fiche projet avec un encart **CALCULS NEC** pour chaque entité.
5. Touchez **Ré-analyser** pour relancer la fonction après avoir mis à jour le plan sans le recharger.

#### Affichage des Données

- **Statut & Complétude** : Score automatique indiquant si une revue humaine est nécessaire.
- **Cartes d'Entité** : Texte extrait, dimensionnement NEC, pourcentage de confiance.
- **Champs Manquants** : Liste les données absentes (longueur, libellé du disjoncteur, etc.).
- **Voir Original** : Ouvre le fichier source pour contrôle visuel.

#### Bonnes Pratiques

- Utilisez des prises bien éclairées, parfaitement planes, minimum 8 MP.
- Ajoutez les longueurs de conducteurs pour activer les recommandations de chute de tension.
- Supprimez les scans obsolètes via le bouton **Supprimer** pour garder le projet propre.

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

----

## Compte & Sécurité

VOLT.AI nécessite une authentification sécurisée avant toute opération cloud.

- **Connexion Google** : Compatible comptes professionnels.
- **Persistance de session** : Les mobiles restent connectés après redémarrage ; une déconnexion volontaire renvoie à l'écran Bienvenue.
- **Sécurité Firebase** : Les règles Firestore/Storage limitent l'accès au propriétaire (UID authentifié).
- **Ré-authentification** : Si le rafraîchissement silencieux échoue, retournez à Bienvenue pour vous reconnecter.
- **Résidence des données** : Stockage dans le projet Firebase `voltai-e42e7` (us-central1).

---

## Sécurité et Conformité

### Avertissements Importants

⚠️ **ATTENTION**: Cette application est uniquement un aide au calcul. Vérifiez toujours tous les calculs et consultez un ingénieur électricien agréé ou un inspecteur avant l'installation.

- Tous les calculs suivent les normes NEC 2023
- Les amendements locaux peuvent varier du NEC
- Consultez toujours votre Autorité Compétente (AHJ)
- Les conditions sur le terrain peuvent nécessiter des ajustements
- Les rapports techniques demeurent informatifs jusqu'à validation et signature par un ingénieur électricien professionnel licencié

### Conformité au Code

VOLT.AI référence les tables et articles suivants du NEC:

- **Table 430.250**: Courants à pleine charge pour moteurs
- **Table 310.16**: Ampacités des conducteurs
- **Table 250.122**: Dimensionnement du conducteur de mise à la terre
- **Article 430**: Moteurs et contrôleurs de moteurs
- **Article 310**: Conducteurs pour câblage général

### PDF & Mentions Terrain

Chaque PDF exporté contient désormais un bloc « Divulgation Légale et Terrain » rappelant que :

- Toute conception doit être validée par un ingénieur licencié et l'AHJ avant travaux.
- Les amendements locaux ou les fiches fabricants peuvent modifier la sélection finale.
- Les conditions réelles (regroupement, température, harmoniques) peuvent imposer des dératings.
- Les pratiques NFPA 70E s'appliquent : dé-energiser, vérifier l'absence de tension et utiliser les EPI requis.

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
| Analyse de plans sans résultats | Touchez **Ré-analyser** ou importez une image plus lisible |
| Nouvel icône absent | Désinstallez l'ancienne version avant d'installer l'APK mis à jour |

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

**Version VOLT.AI**: 1.1.0  
**Édition NEC**: 2023  
**Dernière Mise à Jour**: Mars 2026

---

*© 2026 VOLT.AI. Tous droits réservés.*  
*National Electrical Code® et NEC® sont des marques déposées de la National Fire Protection Association (NFPA).*
