# WebApiClient (Objective-C / SwiftPM)

Application cliente de démonstration pour la plateforme « WebApiClient », **mise à jour pour iOS 18 et Xcode 16**. Le cœur reste en Objective-C tandis que les fonctionnalités partagées (widgets, logique App Group, tests) sont désormais distribuées via Swift Package Manager.

## Fonctionnalités clefs 2024

- Authentification OAuth2 (grant_type=password) et stockage sécurisé via `WACTokenStore`.
- Référentiel de données hors-ligne (`WACDataRepository`, `WACLocalCacheStore`) avec actualisation automatique des widgets.
- Package Swift `WebApiClientShared` : transfert de snapshot pour les widgets, encodage JSON, helpers de formatage.
- Package Swift `InvoiceSummaryWidgets` : AppIntent TimelineProvider, vues SwiftUI et widget interactif iOS 17+ (« Marquer comme payée »).
- Nouveau pont Objective-C ⇆ Swift (`WACWidgetBridge`) pour publier les factures dans l’App Group.
- Tests unitaires SPM (`WidgetSummaryStoreTests`) assurant la compatibilité du format partagé.

## Structure

```
WebApiClient/
├── Controllers/                # UI UIKit historique
├── Models/                     # Modèles métier Objective-C
├── Services/                   # API client, repository, synchronisation
├── Stores/                     # Token/config/cache
├── Utilities/                  # Coordinator, auth, Widget bridge
├── Extensions/InvoiceSummaryWidget/
│   └── InvoiceSummaryWidget.swift  # Entrée @main minimaliste (import SPM)
├── Resources/                  # Info.plist & assets
└── ../Sources/                 # Swift packages (voir Package.swift à la racine)
```

## Mise en place avec Xcode 16

1. Ouvrez `Package.swift` dans Xcode 16 pour charger les produits `WebApiClientShared` et `InvoiceSummaryWidgets`.
2. Ajoutez (ou créez) une cible iOS « App » Objective-C :
   - Cible de déploiement recommandée : iOS 15.0 (l’exécution est validée sur iOS 18).
   - Ajoutez tous les fichiers `.m/.h` présents dans `WebApiClient/` (conservez `main.m`).
   - Dans *Build Settings › INFOPLIST_FILE*, pointez sur `WebApiClient/Resources/Info.plist`.
3. Ajoutez le package local au target principal :
   - *Frameworks, Libraries, and Embedded Content* → `+` → `Add Other...` → `Add Package Dependency...` → sélectionnez `WebApiClientShared`.
4. Créez une cible « Widget Extension » iOS 17+ (SwiftUI) et ajoutez le produit `InvoiceSummaryWidgets`. Le fichier `InvoiceSummaryWidget.swift` fourni suffit : il expose le widget défini dans le package.
5. Activez un App Group partagé pour l’app et le widget, puis remplacez `kWidgetSuiteName` dans `WACWidgetBridge.m` par votre identifiant (ex. `group.com.votre.societe.webapiclient`). Idem côté capabilities Xcode.
6. Compilez (`⌘B`) puis lancez l’app (`⌘R`). Exécutez les tests SwiftPM (`⌘U`) pour valider le flux de sérialisation avant soumission.

## Partage de données avec les widgets

- `WACDataRepository` appelle `WACWidgetBridge` dès qu’un snapshot de factures est mis à jour.
- `WACWidgetBridge` convertit les objets Objective-C en dictionnaires neutres puis invoque `WidgetSummaryBridge.persistInvoices(...)` (Swift), qui sérialise le snapshot et demande à `WidgetCenter` de recharger la timeline.
- Le widget (module `InvoiceSummaryWidgets`) exploite `WidgetSummaryStore` pour lire le snapshot, afficher les montants formatés et offrir une action `MarkInvoicePaidIntent` (AppIntent) qui retire l’élément du cache partagé.
- Les données restent compatibles avec l’ancien dictionnaire `widget.invoice.summary` afin de préserver les installations existantes.

## Points de configuration

- URL/API : modifiez `WACApiConfigStore` pour adapter l’endpoint de l’API Web actuelle.
- Authentification : ajustez `Utilities/WACAuthConfiguration.m` (authority, client_id, resource).
- App Groups : même identifiant dans Xcode, `WACWidgetBridge.m` et votre provisioning.
- Confidentialité : les clés `NSUserTrackingUsageDescription`, `NSCameraUsageDescription`, etc. restent valides pour iOS 18.

## Vérifications rapides

- **Application** : `⌘R` sur simulateur iOS 18 → l’écran de connexion apparaît et synchronise les factures. Ajoutez / modifiez des factures pour constater la mise à jour du widget.
- **Tests** : `swift test` ou `⌘U` dans Xcode valide le format partagé.
- **Widget** : sur un simulateur iOS 17/18, ajoutez le widget « Invoices summary », utilisez l’action « Mark as paid » et vérifiez la mise à jour immédiate.

Pour toute modification majeure, mettez à jour `Package.swift`, la documentation ci-dessus et les tests SPM associés.
