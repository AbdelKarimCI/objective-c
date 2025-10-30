# Suite Objective-C

Ce dépôt regroupe les briques Objective-C/Swift de la suite de facturation, **modernisées pour iOS 18 et Xcode 16**. L’application cliente `WebApiClient` reste majoritairement en Objective-C, mais les fonctionnalités partagées (widgets, passerelles App Group) sont désormais distribuées via Swift Package Manager.

## Nouveautés 2024

- Support de Xcode 16, iOS 18 (minimum conseillé : iOS 15, compilation iOS 18 SDK).
- Nouveau package Swift `WebApiClientShared` (partage de données, App Group, tests).
- Package `InvoiceSummaryWidgets` fournissant un widget interactif iOS 17+ basé sur App Intents.
- Exemple de widget mis à jour avec boutons « Marquer comme payée » (interactive widgets iOS 17).
- Documentation refondue pour intégrer les packages SPM dans un workspace Xcode.

## Prérequis

- macOS 15 (Sequoia) ou ultérieur.
- Xcode 16 (toolchain Swift 6, SDK iOS 18).
- Compte Apple Developer pour activer les App Groups nécessaires au widget.

## Structure

```
.
├── Package.swift                 # Point d'entrée Swift Package Manager
├── Sources/
│   ├── WebApiClientShared/       # Données partagées, passerelles Objective-C ⇆ Swift
│   └── InvoiceSummaryWidgets/    # TimelineProvider, vues SwiftUI, App Intents
├── Tests/WebApiClientSharedTests # Tests unitaires SPM
└── WebApiClient/                 # Projet Objective-C historique (contrôleurs, services…)
```

## Démarrage rapide

1. Ouvrez `Package.swift` dans Xcode 16 pour créer le workspace Swift Package Manager.
2. Ajoutez la cible iOS « App » Objective-C existante (ou créez-en une nouvelle) et liez-là au produit `WebApiClientShared`.
3. Ajoutez une cible « Widget Extension » iOS 17+ et référencez le produit `InvoiceSummaryWidgets`.
4. Ajustez l’identifiant d’App Group dans `WACWidgetBridge.m` et au sein de votre configuration de cible.
5. `⌘U` pour exécuter les tests SPM puis `⌘R` pour lancer l’application exemple iOS 18.

## Historique

Les changements détaillés restent disponibles dans `history.fr.md`, `history.en.md` et `history.ar.md`.
