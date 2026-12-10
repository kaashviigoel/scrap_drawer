# Scrap Drawer

<p align="center">
  <img src="assets/branding/scrap_drawer_icon.png" width="120" alt="Scrap Drawer app icon" />
</p>

<p align="center"><strong>A private little archive for keeping memories — and clearing the photos that no longer need to stay.</strong></p>

Scrap Drawer is a local-first Flutter app that combines two deliberately different experiences:

- **Review** your device photo albums one image at a time, swipe to keep or queue photos for deletion, then make one final decision before deleting anything.
- **Archive** the memories worth keeping as mini albums with photos, notes, drawers, optional soundtracks, and a device-authenticated private locker.

The product idea is simple: decluttering should feel less like admin, and saving a memory should feel more intentional than leaving it in an endless camera roll.

> [!WARNING]
> The Review flow can permanently delete photos from the system photo library once you select **Delete permanently**. Photos are first placed in a reversible cleanup tray; deletion is never triggered by an individual swipe.

## What it does

| Area | What you can do |
| --- | --- |
| Photo review | Grant Photos access, pick an album, then swipe right to keep or left to queue a photo for deletion. |
| Cleanup tray | Review every queued photo, restore accidental discards, then delete the remaining items in one action. |
| Memory archive | Create a scrapbook memory with a title, note, multiple photos, drawer, and soundtrack. |
| Drawers | Organise memories into collections such as `happy things`, `people`, `words`, and `random`. |
| Locker | Mark a memory private and open it only after the device authentication prompt succeeds. |
| Soundtrack | Attach a local audio file for in-app playback, use a direct audio URL, or add a Spotify track link for its in-app embed. |
| Local-first storage | Keep metadata and copied attachments on-device; there are no accounts, analytics, cloud sync, or social feed. |

## Product flow

```text
Device photo library
        │
        ▼
Choose album → shuffled photo queue → swipe keep / queue discard
                                              │
                                              ▼
                                  cleanup tray (restore if needed)
                                              │
                                              ▼
                                delete selected photos permanently

Saved moments → drawer → public archive or device-authenticated locker
```

## Tech stack

- [Flutter](https://flutter.dev/) / Dart
- `photo_manager` for the device Photos library and system-library deletion
- `local_auth` for Touch ID, Face ID, PIN, or device-password authentication
- `shared_preferences` for the local archive index
- `path_provider` + `file_selector` for app-owned media storage and attachments
- `just_audio` for local/direct audio playback
- `webview_flutter` for an in-app Spotify track embed
- `flutter_launcher_icons` for iOS, Android, and macOS launcher icons

## Project structure

```text
lib/
├── app/                 # Material theme and responsive navigation shell
├── data/                # Local JSON metadata + copied-media repository
├── features/
│   ├── add_scrap/       # Create and edit memories
│   ├── drawers/         # Collection and board views
│   ├── gallery/         # Album picker, swipe review, cleanup tray
│   ├── home/            # Archive dashboard
│   ├── landing/         # First-run entry screen
│   └── locker/          # Device-authenticated private archive
├── models/              # Scrap and collection data types
├── security/            # Device-authentication wrapper
├── state/               # In-memory archive store
└── widgets/             # Shared mark and soundtrack player

docs/
└── ARCHITECTURE.md      # Data flow, permissions, and security notes

assets/branding/         # Source launcher-icon artwork
```

## Run it locally

### Prerequisites

- Flutter SDK compatible with Dart `^3.12.0`
- Xcode for iOS/macOS, or Android Studio / Android SDK for Android
- A physical device or simulator with a photo library to use Review

```bash
git clone https://github.com/kaashviigoel/scrap_drawer.git
cd scrap_drawer
flutter pub get
flutter run
```

Useful platform builds:

```bash
flutter build ios --simulator
flutter build apk --debug
flutter build macos --debug
```

## Permissions

Scrap Drawer requests photo access only when entering **Review**. It needs it to list albums, fetch thumbnails, and delete the items you explicitly confirm in the cleanup tray.

- **iOS:** choose *Allow Full Access* for the full review experience. Limited access only exposes the photos selected in the system picker.
- **Android 13+:** the app requests image/video media permissions. Android may allow selected-photo access instead of the entire library.
- **macOS:** grant Photos access to the signed app in **System Settings → Privacy & Security → Photos**. The app asks PhotoKit directly because macOS permission status can occasionally be stale in debug builds.

If access was previously denied, use the Review screen’s **Open device settings** route, grant access, then return to the app.

## Privacy and security

Scrap Drawer is intentionally local-first, but it is **not a cryptographic vault**.

- Archive metadata is stored locally in platform preferences.
- Images and attached audio are copied into the app’s documents directory so the original selected file is not moved or edited.
- The Locker is guarded by the operating system’s device-authentication prompt. It controls access through the app UI.
- Memory files and metadata are **not additionally encrypted at rest** by Scrap Drawer. Do not use it to store passwords, recovery phrases, government IDs, or other high-risk secrets.
- Spotify embeds and remote audio URLs require network access and are governed by their respective providers.

See [Architecture & data handling](docs/ARCHITECTURE.md) for detailed implementation notes.

## Current scope and limitations

- No accounts, backups, cloud sync, Google Photos login, collaboration, or web version.
- Review currently reads the system photo library, not a third-party cloud provider’s remote-only library.
- Deletion succeeds only when the operating system grants the app write access to the selected item; the cleanup tray reports any items that could not be deleted.
- Spotify links render as an in-app embed. Full in-app audio playback is supported for local files and direct playable audio URLs.
- The locker is an app-level privacy gate, not end-to-end encryption.

## Development notes

```bash
flutter analyze
```

To regenerate launcher icons after replacing `assets/branding/scrap_drawer_icon.png`:

```bash
dart run flutter_launcher_icons
```

## Roadmap ideas

- Search, favourites, and tags across memories
- Export/import an encrypted archive backup
- Better album filters and review statistics
- Selective Google Photos integration
- Optional music metadata lookup instead of pasting links

## License

This repository currently has no published license. Treat the code and visual assets as all rights reserved unless the repository owner adds one.
