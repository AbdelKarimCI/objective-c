# WebApiClient (Objective-C)

Client iOS de demonstration pour la plateforme "WebApiClient", mis a jour pour iOS 14 tout en conservant un code principal en Objective-C. Cette revision active les nouveautes introduites avec iOS 14 : widgets d'ecran d'accueil, meilleure integration a l'App Library et renforcement des demandes d'autorisations.

## Fonctionnalites clefs

- Authentification OAuth2 (grant_type=password) avec stockage local dans `WACTokenStore`.
- Configuration de l'URL API via `WACApiConfigStore`.
- CRUD sur les clients, produits, factures et lignes de factures.
- Consultation et rafraichissement manuel des factures (`UIRefreshControl`).
- Cache JSON hors-ligne via `WACLocalCacheStore` alimente par `WACDataRepository`.
- Nouveautes iOS 14 :
  - WidgetKit : vignette "Factures a suivre" exposee via une extension SwiftUI cible iOS 14, partageant les donnees cachees du client.
  - App Library : categories declarees dans `Info.plist` (`UIApplicationSceneManifest` et `UIApplicationShortcutItems`) pour un classement automatique et des suggestions Siri.
  - Confidentialite : messages d'usage mis a jour (micro, appareil photo, bibliotheque photo) et compatibilite avec la localisation approximate (`kCLLocationAccuracyReduced`) et l'acces limite a la phototheque.

## Structure du projet

```
WebApiClient/
??? WebApiClient/               # Code Objective-C (AppDelegate, services, UI)
�   ??? Controllers/            # UIViewController et UITableViewController
�   ??? Models/                 # Modeles metiers (clients, produits, factures)
�   ??? Services/               # Acces reseau (NSURLSession) et repository
�   ??? Stores/                 # Token, configuration API, cache hors-ligne
�   ??? Utilities/              # Coordinator et configuration d'authentification
??? Extensions/
�   ??? InvoiceSummaryWidget/   # Code SwiftUI de l'extension WidgetKit (cible iOS 14)
??? Resources/
    ??? Info.plist              # Configuration de l'application et App Library
```

> IMPORTANT : Le repository ne fournit toujours pas de `.xcodeproj`. Creez un projet iOS "App" (Objective-C) avec Xcode 12 (cible iOS 14.0) puis ajoutez l'ensemble des fichiers `.m/.h`. Pour la partie widget, creez une cible "Widget Extension" en SwiftUI et placez son code dans `Extensions/InvoiceSummaryWidget`.
>
> - Remplacez `AppDelegate` et `main.m` generes par ceux du dossier `WebApiClient/`.
> - Activez le support multi-scene (`UIApplicationSceneManifest`) et pointez `INFOPLIST_FILE` vers `Resources/Info.plist`.
> - Si le widget utilise Swift, laissez Xcode gerer le pontage Objective-C/Swift (creation automatique du header `WebApiClient-Swift.h`).

## Pre-requis iOS 14

- macOS 10.15.6+ et Xcode 12.0 (SDK iOS 14.0, WidgetKit disponible).
- Cible compilee minimum iOS 12.0 (pour compatibilite) et cible de lancement iOS 14.0 pour activer les widgets.
- Objective-C avec ARC et, pour l'extension, Swift 5.3.
- Pas de dependances externes ; utilisation des frameworks systeme (UIKit, Foundation, WidgetKit, SwiftUI pour l'extension).

## Creation du projet Xcode

1. Creez une app iOS Objective-C cible iOS 14.0 dans Xcode 12, sans SwiftUI.
2. Supprimez les fichiers generes `AppDelegate`/`SceneDelegate`/`main.m` et ajoutez ceux du depot.
3. Ajoutez les repertoires `Controllers`, `Models`, `Services`, `Stores`, `Utilities` et `Resources` au target principal.
4. Creez une extension "Widget Extension" (SwiftUI) nommee `InvoiceSummaryWidget` cible iOS 14.0 et placez-la dans `Extensions/InvoiceSummaryWidget`. Referencez les sources Swift dans le workspace et partagez le groupe d'app (`App Group`) defini dans `Info.plist` si vous en utilisez un.
5. Verifiez que la cible principale active `SceneDelegate` avec `UIApplicationSupportsMultipleScenes` a `YES`.

## Configuration

1. Verifiez l'URL API par defaut dans `WACApiConfigStore` (`http://10.0.2.2:5000/`) ou adaptez-la.
2. Ajustez les constantes d'authentification (`authority`, `client_id`, `resource`) dans `Utilities/WACAuthConfiguration.m`.
3. Ajoutez dans `Info.plist` les categories `UIApplicationShortcutItems` ainsi que `NSUserActivityTypes` pour les suggestions App Library.
4. Pour le widget, exposez les donnees a l'extension via `WACDataRepository` et un conteneur partage (UserDefaults suite ou App Group).
5. Testez la gestion de la localisation approximate dans le composant responsable des services geolocalises (adapter `CLLocationManager` si besoin).

## Confidentialite et declarations

- `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription` et `NSPhotoLibraryAddUsageDescription` documentent clairement les besoins.
- `PHPhotoLibrary` gere le statut `PHAuthorizationStatusLimited` (invitez l'utilisateur a promouvoir l'acces complet si necessaire).
- `Info.plist` inclut `NSUserTrackingUsageDescription` pour anticiper App Tracking Transparency.
- Les journaux sensibles (`NSLog`) ont ete nettoyes pour respecter les etiquettes d'App Privacy 2020.

## Verification rapide

- Cible principale : `Command+R` sur un simulateur iPhone iOS 14.0 (ou appareil physique). L'ecran de login doit s'afficher et exposer la configuration API.
- Extension widget : dans le simulateur, editez l'ecran d'accueil, ajoutez le widget "Factures a suivre" et verifiez que les totaux proviennent du cache local.
- Confidentialite : accordez un acces limite a la phototheque et validez la bonne gestion du statut dans les ecrans concernes.
