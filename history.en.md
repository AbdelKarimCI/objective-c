# Repository History

This document captures two key README revisions of the iOS client: the iOS 14 refresh (tag `ios14-refresh`) and the original Objective-C port `cfbf1b3` (2015-02-04).

## 2020-09-18 | ios14-refresh

### iOS 14 migration
This update modernises WebApiClient for iOS 14 while keeping the production code in Objective-C:

- Bumps the primary target to iOS 14 / Xcode 12.
- Adds a SwiftUI WidgetKit extension ("Outstanding invoices") that reuses the local cache.
- Declares App Library categories and dynamic quick actions in `Info.plist`.
- Refreshes privacy prompts (`NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`) and honours reduced-accuracy location.
- Cleans sensitive logs to align with the 2020 App Privacy reporting.

#### Key instructions
- Create or migrate the Xcode 12 project (iOS 14 target) and link the existing Objective-C folders.
- Add a SwiftUI Widget Extension target named `InvoiceSummaryWidget` and share data via an App Group or shared UserDefaults.
- Review `UIApplicationSceneManifest`, `UIApplicationSupportsMultipleScenes`, and App Library metadata in `Resources/Info.plist`.
- Test both the app and the widget on an iOS 14 simulator (Command+R, then add the widget from the home screen).

## 2015-02-04 | cfbf1b3

### WebApiClient (Objective-C)
This iOS application mirrors the main features of the Android "WebApiClient":

- OAuth2 token authentication (password grant) with local storage in `WACTokenStore`.
- API base URL configuration via `WACApiConfigStore`.
- CRUD operations on customers, products, invoices, and invoice lines.
- Customer invoice browsing with manual refresh (`UIRefreshControl`).
- Offline JSON cache persisted to disk via `WACLocalCacheStore`, feeding `WACDataRepository`.

#### Project layout
```
WebApiClient/
??? WebApiClient/               # Objective-C code (AppDelegate, services, UI)
?   ??? Controllers/            # UIViewController and UITableViewController
?   ??? Models/                 # Business models (clients, products, invoices)
?   ??? Services/               # Networking (NSURLSession) and repository
?   ??? Stores/                 # Token, API configuration, offline cache
?   ??? Utilities/              # Coordinator and auth configuration
??? Resources/
    ??? Info.plist              # App configuration
```

> IMPORTANT: The repository does not ship a pre-generated `.xcodeproj`. Create an iOS "App" project (Objective-C) targeting iOS 8.0+ in Xcode 6.x, then add every `.m/.h` file listed above. Make sure to:
>
> - Replace the generated `AppDelegate` and `main.m` with the provided ones.
> - Add `UIKit.framework` and `Foundation.framework` if required.
> - Point `INFOPLIST_FILE` to `Resources/Info.plist`.
>

#### Prerequisites
- Xcode 6.3 (or any Xcode 6.x) with iOS SDK 8.3.
- Objective-C with ARC enabled.
- No external dependencies (built-in `NSURLSession` and UIKit only).

#### Configuration
1. Open the newly created Xcode project and verify the default API URL in `WACApiConfigStore` (`http://10.0.2.2:5000/`).
2. Update authentication constants (authority, client_id, resource) inside `Utilities/WACAuthConfiguration.m` if needed.
3. Build for the iOS 8.3 simulator and run. The login screen lets you adjust the API URL and enter credentials.

#### Known limitations
- The Xcode project file must be generated manually (see the note above).
- The entire UI is coded with `UIView`/`UITableView`.
- Selecting products when adding invoice lines requires typing the reference manually.
- The offline cache uses simple JSON files (no Core Data) to avoid extra dependencies.
- No automated tests are provided.

#### Quick verification
- Build: Xcode 6.x, target iOS 8.0, architectures i386/x86_64 (simulator), `Command+B`.
- Run: the login screen appears and the API configuration is accessible via "Configurer l'URL de l'API".
