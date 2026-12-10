# Architecture & data handling

This note describes how Scrap Drawer works today. It is intentionally practical rather than aspirational: the goal is to make future changes safe and easy to reason about.

## System overview

```text
                         ┌──────────────────────────────┐
                         │          AppShell            │
                         │ responsive rail / bottom nav │
                         └──────────────┬───────────────┘
                                        │
       ┌────────────────────────────────┼────────────────────────────────┐
       ▼                                ▼                                ▼
 Home / Drawers                    Add or edit                        Gallery Review
 public archive                    a memory                           system Photos library
       │                                │                                │
       └───────────────┐                ▼                                ▼
                       │          ScrapStore                      PhotoManager / PhotoKit
                       │                │                                │
                       ▼                ▼                                ▼
                  Locker gate     LocalScrapRepository             cleanup tray → deletion
                  device auth      preferences + app media
```

## Layers

### App and feature UI

`lib/app/app_shell.dart` owns the five top-level destinations: Home, Drawers, Add, Review, and Locker. It chooses a NavigationRail on larger screens and a bottom navigation bar on phones.

Each screen is feature-scoped under `lib/features/`. The archive screens receive the same `ScrapStore`, so a saved or edited memory is immediately reflected throughout the app.

### State and persistence

`ScrapStore` is a `ChangeNotifier` that holds collections and scraps in memory. It delegates durable work to `LocalScrapRepository`:

| Data | Storage | Why |
| --- | --- | --- |
| Collection and memory metadata | `SharedPreferencesAsync`, JSON under `scrap_drawer.library.v1` | Small, local structured state. |
| Selected photos | App documents directory: `scrap_drawer_media/` | The app retains its own copy; a later permission change does not break a saved memory. |
| Attached audio | The same app media directory | A chosen local soundtrack remains playable after picker access expires. |
| Photo-library items under review | Never copied by Review | Review works against the system library until a user explicitly confirms deletion. |

Deleting a memory removes only the app-owned copies belonging to that memory. It does not delete the original image from the user’s device photo library.

### Gallery Review

The Review experience has a deliberately staged destructive flow:

1. Request photo access when the feature opens.
2. Read the system albums using `photo_manager`.
3. Load and shuffle up to 500 assets from the selected album.
4. A right swipe keeps an item; a left swipe queues it in `_discarded`.
5. **Exit for now** opens the cleanup tray. A user can restore any queued item there.
6. Only **Delete permanently** calls `PhotoManager.editor.deleteWithIds`.

The macOS implementation also has a small native PhotoKit bridge in `macos/Runner/MainFlutterWindow.swift`. It requests read/write authorization directly before the Flutter plugin loads albums. This exists to prevent a stale debug-plugin permission value from incorrectly blocking an already-authorised user.

### Locker

Private memories use the same persistence layer as other memories, marked with `isPrivate: true`. `LockerGate` uses `local_auth` to request the operating-system authentication challenge. The app supports the device’s configured method, such as Face ID, Touch ID, PIN, or password.

This is a UI access gate, not encrypted storage. See the security boundary below.

### Soundtracks

`SoundtrackPlayer` chooses behaviour from the saved URL/path:

- An app-owned local file or direct playable audio URL uses `just_audio`.
- A Spotify track link is parsed for its track ID and rendered as a compact Spotify embed using `webview_flutter`.

No Spotify credential, account, or API token is stored by Scrap Drawer.

## Platform contracts

| Platform | Important configuration |
| --- | --- |
| iOS | `NSPhotoLibraryUsageDescription` and `NSPhotoLibraryAddUsageDescription` explain photo review and removal. |
| Android | Requests `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, and compatibility storage permission for older Android versions. |
| macOS | Uses PhotoKit plus the macOS Photos privacy permission; distribution builds must be signed with the appropriate identity. |

## Security boundary

The project relies on the operating system for app sandboxing, photo-library consent, and device authentication. It does **not** currently add app-level encryption to data saved in the app documents directory or preferences.

That means the correct threat model is: it keeps private memories out of the normal app UI and behind the device prompt, but it is not suitable for protecting secrets against a compromised or unlocked device, forensic extraction, or a user with filesystem-level access.

If cryptographic protection becomes a product requirement, the next safe design would be:

1. Generate a random per-library encryption key.
2. Store that key in Keychain/Keystore with device-authentication access control.
3. Encrypt metadata and media with an authenticated cipher such as AES-GCM.
4. Version the encrypted file format and build a recovery/export story before shipping it.

Do not add homemade encryption or treat a UI lock screen as equivalent to encrypted storage.

## Change guide

- Add a top-level destination in `AppShell` and keep both navigation variants in sync.
- Add archive fields to `Scrap`, update its JSON methods, then adapt `LocalScrapRepository` and the editor UI.
- Keep destructive photo-library operations staged behind the cleanup tray.
- Do not rely on a single cached permission status on macOS; re-check native PhotoKit when diagnosing permission issues.
- Test changes at phone width as well as desktop width. The app intentionally changes from rail layouts to a bottom navigation layout below 700 logical pixels.
