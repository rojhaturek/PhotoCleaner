# Photo Cleaner

Photo Cleaner is a SwiftUI module that helps you triage items in your iOS Photo Library through a Tinder-style swipe interface. Swipe right to keep the current photo or swipe left to queue it for deletion.

## Developed By
- Rojhat Urek

## Features
- Photo access and management via `PHPhotoLibrary`
- Swipeable card interface (right: keep, left: delete)
- Counters for total and remaining items
- User feedback screens for permission states and errors
- Accessible controls that mirror swipe actions

## Module Layout
```
Sources/
  PhotoCleaner/
    AuthorizationState.swift
    PhotoAsset.swift
    PhotoAssetImageView.swift
    PhotoCleaningViewModel.swift
    PhotoCleanerRootView.swift
    PhotoLibraryService.swift
    SwipeablePhotoView.swift
```

## Integration Guide
1. Create a new **iOS App** (SwiftUI) project or add the module to an existing app.
2. Add the `Sources/PhotoCleaner` directory to your project, or import the package via Swift Package Manager.
3. Present the root view from your `ContentView.swift`:
   ```swift
   import SwiftUI
   import PhotoCleaner

   struct ContentView: View {
       var body: some View {
           PhotoCleanerRootView()
       }
   }
   ```
4. Add the following keys to your `Info.plist`:
   - `Privacy - Photo Library Usage Description`
   - (Optional) `Privacy - Photo Library Additions Usage Description`

> **Note:** Photo deletion cannot be undone. Calls to `PHPhotoLibrary.shared()` require a real device; simulators have limited Photo Library support.

## Sample Host App
The `PhotoCleanerHost` directory contains a SwiftUI showcase app that wires the module into a full experience. App name and `bundleIdentifier` values are placeholders. For signing, the `DEVELOPMENT_TEAM` field is left empty in source control; open the project in Xcode and assign your own team and bundle identifier under **Signing & Capabilities** before archiving or running on devices.

## Development Notes
- The swipe threshold is set to 25% of the card width.
- Deletions are performed with `PHPhotoLibrary.shared().performChanges`, and errors are surfaced to the user.
- The refresh button in the toolbar triggers a new asset fetch.

## Future Improvements
- Provide a stronger undo flow before deletions are committed.
- Offer a dedicated view when only limited-library permissions are granted.
- Enhance card animations and add haptic feedback.
