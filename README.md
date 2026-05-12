# Torrential

Pure Swift BitTorrent download manager — a ground-up Swift reimplementation of Motrix/motrix-next.

## Architecture

- **TorrentialCore** — aria2 JSON-RPC client, engine lifecycle, SwiftData models, services
- **TorrentialUI** — reusable SwiftUI components, Liquid Glass effects, themes
- **macOS App** — SwiftUI NavigationSplitView layout with sidebar/task list/detail
- **Safari Extension** — intercept magnet/torrent links from Safari
- **iOS / visionOS** — targets ready for future expansion

## Requirements

- macOS 15.0+ (Liquid Glass effects on macOS 26.0+)
- Xcode 26.5 (or equivalent Swift 6 toolchain)
- aria2c binary placed in `Torrential/Resources/binaries/`

## Building

1. Open `Torrential.xcodeproj` in Xcode
2. Add `Packages/TorrentialCore` and `Packages/TorrentialUI` as local package dependencies
3. Build and run

Or via command line:
```bash
cd Packages/TorrentialCore && swift build
cd Packages/TorrentialUI && swift build
swift test
```

## License

MIT
