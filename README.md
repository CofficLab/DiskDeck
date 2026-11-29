# DiskDeck

DiskDeck is a focused macOS disk utility: every volume, every internal drive,
live I/O, and a Blackmagic-style sequential read/write speed test.

## Requirements

- macOS 14.0+
- Xcode 16.0+
- Swift 6.0+

## Development

```sh
open DiskDeck.xcodeproj   # select the DiskDeck scheme and run
```

## Layout

- `DiskDeckApp/` — app target, `DiskDeck-Info.plist`, assets, brand manifest
- `Packages/PluginDiskInfo/` — vendored plugin package (volumes, hardware,
  live I/O, speed test); kept in sync with the Lumi copy

## Tests

```sh
cd Packages/PluginDiskInfo && swift test
```
