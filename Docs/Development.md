# Linux development and iPad testing

## Tools and limits

Use [Swift for Linux](https://www.swift.org/install/linux/) and the
[official xtool release](https://github.com/xtool-org/xtool/releases).
The first host check used Ubuntu 26.04 x86_64, Swift 6.4.4 via Swiftly,
xtool 1.26.0 and the existing usbmuxd package. With Swiftly, source its
generated environment file if Swift commands are missing from PATH.
If FUSE is unavailable, prefix xtool commands with
`APPIMAGE_EXTRACT_AND_RUN=1`.

From the repository root, run the following checks.

```bash
swift --version
xtool --version
swift test
swiftc -frontend -parse -target arm64-apple-ios17.0 Sources/Aether/*.swift Sources/AetherCore/*.swift
swift sdk list
xtool devices --usb --no-wait
```

SwiftPM tests exercise AetherCore. The app files use `#if os(iOS)`, so
a successful Linux build says nothing about Apple framework type checking.
The parse command checks syntax only. Keep device output private.

## xtool

`Package.swift` defines the Aether library product. `xtool.yml` points to
the iPad plist and uses a provisional development bundle identifier.
No team, signing identity or profile is configured in the repository.

[xtool's Linux instructions](https://github.com/xtool-org/xtool/blob/main/Documentation/xtool.docc/Installation-Linux.md)
require an Apple SDK from an Xcode archive. The standard
[Xcode and Apple SDKs Agreement](https://www.apple.com/legal/sla/docs/xcode.pdf)
restricts use to Apple-branded hardware running macOS. Installing the open
source tools alone does not grant rights to use that SDK on a Linux PC.
Do not download third-party SDK bundles or put SDKs or signing files in Git.

On an authorized environment with the required SDK, `xtool dev build`
checks the unsigned app. Signing and `xtool dev run` additionally require
local Apple account setup, a paired iPad, trust and Developer Mode on the
device. Handle credentials interactively outside this project. Record the
OS version and test results without serial numbers or account details.

The initial Linux check found no Darwin SDK or USB iPad. The unsigned
build stopped at the Xcode archive prompt. Native type checking, linking,
signing, installation and runtime behavior remain unverified.

## Try the same sources on iPad

1. Run `python3 Scripts/export-playground.py` on Linux. It writes
   `dist/Aether.swiftpm.zip` containing a Playground manifest and five Swift
   files. It contains no saved notes, Apple frameworks or signing material.
2. Transfer the zip to Files on the iPad and tap it to extract
   `Aether.swiftpm`. Open that package in Swift Playground and use
   [Run App](https://support.apple.com/guide/playgrounds-ipad/run-your-app-itc650868b1f/4.6/ipados/18.0).
3. Use disposable notes. The Playground has its own storage environment.
   A successful Playground run does not verify xtool signing or deployment.

### Device acceptance checklist

- In airplane mode create a folder and a notebook in it, then an unfiled one.
- Write with Pencil, change tools, erase and try undo and redo. Toggle finger
  drawing, pan and zoom. Check the toolbar in portrait, landscape and Split View.
- Add a second page. Switch immediately after a stroke and check each page
  for missing or misplaced ink. Switch notebooks and repeat.
- Background the app immediately after writing. Return, stop and relaunch.
  Check names, ordering and ink. Record any errors and Pencil latency.
- Repeat on the signed app before treating device deployment as verified.
