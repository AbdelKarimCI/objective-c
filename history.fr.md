# Historique du depot

Ce document conserve le README pour deux jalons clefs du client iOS : la mise a jour iOS 14 (etiquette `ios14-refresh`) et la version initiale `cfbf1b3` (2015-02-04).

## 2020-09-18 | ios14-refresh

### Migration iOS 14
Cette revision modernise WebApiClient pour iOS 14 tout en restant en Objective-C :

- Mise a jour du target principal vers iOS 14 / Xcode 12.
- Ajout d'une extension WidgetKit SwiftUI "Factures a suivre" partageant le cache local.
- Declaration des categories App Library et des raccourcis dynamiques dans `Info.plist`.
- Mise a jour des messages de confidentialite (`NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`) et prise en compte de la localisation approximate.
- Nettoyage des journaux sensibles pour les etiquettes App Privacy 2020.

#### Instructions clefs
- Creer ou migrer le projet Xcode 12 (cible iOS 14), puis rattacher les repertoires Objective-C existants.
- Ajouter une cible Widget Extension en SwiftUI, configuree pour partager les donnees via UserDefaults suite / App Group.
- Verifier `UIApplicationSceneManifest`, `UIApplicationSupportsMultipleScenes` et les categories App Library dans `Resources/Info.plist`.
- Tester la combinaison application + widget sur simulateur iOS 14 (Command+R puis ajout du widget). 

## 2015-02-04 | cfbf1b3

### WebApiClient (Objective-C)
Cette application iOS reproduit les fonctionnalites principales du client Android "WebApiClient" :

- Authentification par jeton OAuth2 (grant_type=password) et stockage local dans `WACTokenStore`.
- Configuration de l'URL de base de l'API via `WACApiConfigStore`.
- CRUD sur les clients, produits, factures et lignes de factures.
- Consultation des factures d'un client et des details associes avec rafraichissement manuel (`UIRefreshControl`).
- Cache local hors-ligne (JSON persiste sur disque) via `WACLocalCacheStore` alimentant `WACDataRepository`.

#### Structure du projet
```
WebApiClient/
??? WebApiClient/               # Code Objective-C (AppDelegate, Services, UI)
�   ??? Controllers/            # UIViewController et UITableViewController
�   ??? Models/                 # Modeles metiers (clients, produits, factures)
�   ??? Services/               # Acces reseau (NSURLSession) et repository
�   ??? Stores/                 # Token, configuration API, cache hors-ligne
�   ??? Utilities/              # Coordinator et configuration d'authentification
??? Resources/
    ??? Info.plist              # Configuration de l'application
```

> IMPORTANT : Le repository ne contient pas de fichier `.xcodeproj` pre-genere. Creez un projet iOS "App" (Objective-C) cible iOS 8.0+ dans Xcode 6.x, puis ajoutez l'ensemble des fichiers `.m/.h` exposes ci-dessus. Veillez a :
>
> - Remplacer `AppDelegate` et `main.m` generes par ceux fournis.
> - Ajouter `UIKit.framework` et `Foundation.framework` si besoin.
> - Pointer `INFOPLIST_FILE` vers `Resources/Info.plist`.
>

#### Pre-requis
- Xcode 6.3 (ou Xcode 6.x) avec iOS SDK 8.3.
- Objective-C avec ARC actif.
- Pas de dependances externes (utilisation de `NSURLSession` standard et UIKit).

#### Configuration
1. Ouvrir le projet Xcode cree et verifier la valeur par defaut de l'URL API dans `WACApiConfigStore` (`http://10.0.2.2:5000/`).
2. Adapter les constantes d'authentification (autorite, client_id, resource) dans `Utilities/WACAuthConfiguration.m` si necessaire.
3. Compiler sur simulateur iOS 8.3 et executer. L'ecran de connexion permet de modifier l'URL de l'API et de saisir les identifiants.

#### Limitations connues
- Le fichier projet Xcode doit etre genere manuellement (voir remarque ci-dessus).
- Toute l'interface est construite en code `UIView`/`UITableView`.
- La selection des produits lors de l'ajout d'une ligne de facture se fait par saisie manuelle de la reference.
- Le cache local est base sur des fichiers JSON simples (pas de Core Data) afin d'eviter des dependances supplementaires.
- Tests automatises non fournis.

#### Verification rapide
- Compilation : Xcode 6.x, cible iOS 8.0, architecture i386/x86_64 (simulateur), `Command+B`.
- Lancer l'application : l'ecran de login s'affiche, la configuration API est accessible via le bouton "Configurer l'URL de l'API".
