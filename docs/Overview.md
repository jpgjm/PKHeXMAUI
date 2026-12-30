# Overview

## Layout

| Path | Purpose |
|---|---|
| `UPSTREAM.txt` | Upstream repo and commit, integration version and build number (`CFBundleVersion`) |
| `patches/0001-ios-build.patch` | All changes to the upstream tree (new files included) |
| `scripts/apply-patches.sh` | Applies the patches to an upstream checkout and commits |
| `scripts/make-patch.sh` | Writes the patch again from an edited upstream checkout |
| `scripts/package-ipa.sh` | Ad-hoc signs the `.app` and zips it as `Payload/` |
| `.github/workflows/build-pkhexmaui-ipa.yml` | `xcode-27` runner (the newest iOS workload needs the newest Xcode; the run fails with a clear error when that Xcode is missing): fetch → patch → `dotnet workload install maui-ios` → select Xcode → `dotnet build -f net10.0-ios -r ios-arm64` → IPA |

## What the patch changes

| File | Change | Why |
|---|---|---|
| `PKHeX.MAUI.csproj` | iOS only: `SupportedOSPlatformVersion` 26.0 (minimum iOS; upstream sets 14.0), `ApplicationId` `PKHeX.MAUI` (same as the Android package name), `ApplicationTitle` `PKHeX MAUI`, `ApplicationVersion` from `INTEGRATION_BUILD` | Upstream has no `ApplicationId` |
| `Platforms/iOS/Info.plist` | `UIFileSharingEnabled`, `LSSupportsOpeningDocumentsInPlace` | The app's Documents folder shows in the Files app, so saves can be put there |
| `Platforms/iOS/Info.plist`, `Platforms/iOS/SceneDelegate.cs` (new) | `UIApplicationSceneManifest` and `SceneDelegate : MauiUISceneDelegate`, copied from the MAUI 10.0.120 maui-mobile template | The iOS 27 SDK build fails without the scene lifecycle (MT7199); the OS requires it from iOS 27 |
| `Util/comboBox.xaml.cs` | iOS dropdown (`DropdownOverlay`): the list floats on the window below the entry (above when there is no room); a touch outside closes it and passes through | Upstream shows the list only on Android (`PopupWindow`) |
| `Util/PickedFiles.cs` (new) | `PickedFiles.PickAsync`: on iOS the picked file is copied into the cache through `OpenReadAsync` | MAUI's iOS picker drops the security-scoped access; `File.ReadAllBytes(FullPath)` would fail outside the app |
| same file | `PickedFolders.PickAsync`: own iOS folder picker that starts the security-scoped access; `persist: true` stores a bookmark, restored at launch | CommunityToolkit's iOS FolderPicker never starts the access |
| 9 call sites | `FilePicker.PickAsync()` → `PickedFiles.PickAsync()`, `FolderPicker.PickAsync(` → `PickedFolders.PickAsync(`; the trainer folder setting uses `persist: true` | Uses the above |
| `SaveEditors/Gen5/Misc/MiscCityForest.xaml.cs` | Dump: checks `IsSuccessful` and writes to `Path.Combine(folder, name)`; import: reads `FullPath` instead of `FileName` | Upstream bugs (wrote to `"Folder { … }…"`, read a bare file name) |
| `Util/AppLog.cs`, `Util/LogPage.cs` (new), `AppShell.xaml`, `MauiProgram.cs` | In-app log with levels, kept in `AppData/logs/app.log` (2 MB, one `.old`), unhandled exceptions logged, version and device written at launch; **Debug Log** page in the flyout with Share and Clear | No Xcode console without a Mac |

## Updating to a new upstream commit

1. Clone upstream at the new commit, `bash scripts/apply-patches.sh <clone>`; fix conflicts by hand if it fails.
2. `git reset --soft HEAD~1` in the clone, then `bash scripts/make-patch.sh <clone>`.
3. Change `UPSTREAM_COMMIT`, raise `INTEGRATION_VERSION` and `INTEGRATION_BUILD`.

## Limits

- Not tested on a device yet. The new C# files were compiled on Linux against the MAUI 10.0.120 / CommunityToolkit 15.0.1 iOS assemblies and the Microsoft.iOS 26.2 reference pack with stubs for the XAML part; the whole app has only been built by the workflow.
- The dropdown is drawn by placing MAUI's CollectionView platform view by hand; layout on a device is unverified.
- On iPad with a pointer, moving the pointer over the screen may close the dropdown (hit testing on hover).
- Android-only features stay Android-only (all-files permission for trainer data, landscape lock in the text editor).
