# PRIVATE UI Redesign — Change Notes

## Updated files
- `ThreeOneOSFive/ContentView.swift`
  - Added a two-second idle auto-hide for the floating category navigation.
  - Kept a bottom double-chevron control to reveal the navigation again.
  - Added tap and drag interaction resets for the idle timer.
  - Updated category labels and visible Info / Bypass copy to English.
  - Removed the editable profile-name field and light/dark appearance toggle.
  - Kept the profile photo picker, color selector, banner selector, and existing license/device/game information.
  - Made the home banner use an adaptive 2.13:1 layout.
  - Applied theme-tinted glass styling to Info and Bypass cards.
- `ThreeOneOSFive/views/PatchProjectsView.swift`
  - Changed the patch activation switch to display the actual receipt state until the operation succeeds.
  - Updated operation modal wording to English and made its subtitle specific to applying/removing.
  - Kept progress indeterminate because the existing service does not expose percentage progress.
  - Changed the five unassigned texture placeholders to Texture 1–5 with `avatar` descriptions and disabled switches.
  - Corrected alternate HS lookup to tolerate the existing malformed legacy filename without renaming the bundled patch.
  - Updated patch cards to use the theme-tinted glass treatment.
- `ThreeOneOSFive/views/DesignSystem.swift`
  - Updated `PrivateChamferedCard` to cut all four corners diagonally.
- `ThreeOneOSFive/App.swift`
  - Fixed the app language environment to English.
- `ThreeOneOSFive/views/SettingsView.swift`
  - Removed the language selector so the interface remains English.
- `ThreeOneOSFive/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`
  - Replaced the app icon with the supplied PRIVATE logo.
- `ThreeOneOSFive/Assets.xcassets/PrivateLogo.imageset/logo.png`
  - Replaced the in-app logo asset with the supplied PRIVATE logo.

## Preserved
No files under `helpers/`, `kexploit/`, `BundledPatches/`, license/authentication services, patch transaction services, or connection services were modified.

## Checks performed
- Parsed all 49 Swift source files with `swiftc -frontend -parse`: no syntax errors.
- Validated all asset-catalog `Contents.json` files.
- Validated the Xcode project file with `plutil`.
- Confirmed the AppIcon asset is a 1024 × 1024 PNG.

## Not verified
This environment does not include Xcode or `xcodebuild`, so an iOS SDK build, simulator run, archive, and IPA export could not be executed here. These notes do not claim that an IPA build succeeded.
