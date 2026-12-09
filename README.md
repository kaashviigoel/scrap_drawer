# Scrap Drawer

A private Flutter app for keeping small personal scraps: photos, quotes, links, screenshots, and notes.

## Build order

1. **Architecture and navigation — current:** Home, Drawers, Add Scrap, and Locker have clear, separate screen boundaries.
2. **Local features:** save scraps, create drawers, choose photos, and open a random saved scrap.
3. **Visual system:** stationery-inspired layouts, themes, stickers, and polished interactions.

## Current structure

```text
lib/
  app/             App theme and responsive navigation shell
  features/        One folder per screen/feature
    home/
    drawers/
    add_scrap/
    locker/
```

The first release is deliberately local-only: no accounts, cloud backend, or social feed.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
