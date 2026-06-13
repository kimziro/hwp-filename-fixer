<div align="center">
  <img src="Assets/AppIcon/HWPFilenameFixer_1024.png" width="160" alt="HWP Filename Fixer icon">
  <h1>HWP Filename Fixer</h1>
  <p>A native macOS menu bar utility that repairs broken Korean HWP/HWPX filenames.</p>
  <p>
    <a href="README.ko.md">한국어</a>
    ·
    <a href="https://github.com/kimziro/hwp-filename-fixer/releases/latest">Download</a>
  </p>
</div>

## What It Fixes

Files transferred between operating systems, cloud drives, and archive tools
can sometimes arrive with decomposed Korean characters.

```text
ㄱㅗㅏㅈㅔ.hwp  ->  과제.hwp
ㅇㅗㅣㄴㅉㅗㄱ.hwpx  ->  왼쪽.hwpx
```

HWP Filename Fixer watches folders you explicitly select and repairs the
names of regular `.hwp` and `.hwpx` files. It does not modify document
contents.

## Features

- Watches multiple user-selected folders
- Repairs decomposed and mixed Korean Jamo
- Review-before-renaming mode by default
- Optional automatic renaming
- Undo for recent changes
- Subfolder scanning
- Menu bar operation and optional launch at login
- File conflict detection
- No analytics, advertisements, or network requests

## Requirements

- macOS 26 or later
- Apple Silicon Mac
- The app interface is currently available in Korean

The current binary was tested on macOS 27.0 beta.

## Installation

1. Download `HWP-Filename-Fixer-v2.0.0.zip` from
   [Releases](https://github.com/kimziro/hwp-filename-fixer/releases).
2. Extract the ZIP and move `HWP Filename Fixer.app` to `Applications`.
3. Right-click the app and choose **Open**.
4. Add a folder, then enable monitoring.

This release is ad-hoc signed and is not notarized by Apple. If Gatekeeper
still blocks the app after you try to open it:

1. Open **System Settings**.
2. Go to **Privacy & Security** and scroll down to **Security**.
3. Click **Open Anyway** next to the HWP Filename Fixer message.
4. Confirm **Open** and enter your Mac login password if requested.

Do not disable Gatekeeper or SIP globally. See
[Apple's official instructions](https://support.apple.com/en-us/102445).

## Privacy

The app runs entirely on your Mac and contains no networking code. It can
access only folders you select through the macOS folder picker.

To support persistent folder access and undo history, it stores:

- Security-scoped folder bookmarks in app preferences
- Recent original and renamed file paths in
  `~/Library/Application Support/HWP Filename Fixer/history.json`

No filenames, paths, document contents, or account information are sent
anywhere.

To remove all local settings and history:

```bash
rm -rf "$HOME/Library/Application Support/HWP Filename Fixer"
defaults delete io.github.kimziro.HWPFilenameFixer
```

## Build

Building the UI app requires the full Xcode installation:

```bash
./scripts/run_tests.command
./scripts/build_app.command
```

The app is written in a single Swift source file using SwiftUI, AppKit,
Foundation, and ServiceManagement. No third-party dependencies are used.

## Verification

Each release includes `SHA256SUMS.txt`:

```bash
shasum -a 256 -c SHA256SUMS.txt
```

## License

[MIT](LICENSE)
