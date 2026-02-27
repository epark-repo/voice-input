# Voice Input

A macOS menu bar app that converts speech to text and inserts it into any application.
Works with AI tools (Claude Code, ChatGPT, Gemini), native apps (Notes, TextEdit), web browsers, and terminals.

## Features

- **Global Hotkey** — Toggle recording from anywhere with ⌥+Space
- **Whisper** — Local whisper.cpp for fast and accurate speech recognition
- **Apple Speech** — On-device Apple speech recognition (English / Korean)
- **Smart Text Insertion** — Accessibility API for native apps, clipboard fallback for terminals
- **Menu Bar App** — Status indicator in the menu bar (gray: idle, red: recording, orange: processing)

## Requirements

- macOS 13.0 (Ventura) or later
- Microphone permission
- Speech Recognition permission
- Accessibility permission

## Installation

### From DMG

1. Download `VoiceInput.dmg` from [Releases](https://github.com/yongpark77/voice-input/releases)
2. Open the DMG and drag `VoiceInput.app` to Applications
3. Launch and grant permissions when prompted
4. Enable Accessibility access in System Settings > Privacy & Security > Accessibility

### Build from Source

```bash
git clone https://github.com/yongpark77/voice-input.git
cd voice-input
make run
```

## Usage

1. Press **⌥+Space** to start recording
2. Speak naturally
3. Press **⌥+Space** again to stop — text is inserted into the focused app
4. Click the menu bar icon > **Settings** to change language, engine, or shortcut

## Settings

Menu bar icon > Settings (or **⌘,**)

| Setting | Options |
|---------|---------|
| Engine | Apple Speech / Whisper |
| Language | English (US) / Korean |
| Shortcut | Global hotkey (default: ⌥+Space) |

## Development

```bash
make setup              # Resolve SPM dependencies
make build              # Build release .app bundle
make debug              # Build debug .app bundle
make run                # Build and launch
make clean              # Remove build artifacts
make package            # Create DMG for distribution
make setup-whisper      # Install whisper.cpp + small model
make uninstall-whisper  # Remove whisper data (~/.voiceinput)
```

## Architecture

```
Sources/VoiceInput/
├── App/            # Entry point, AppDelegate, AppState (state machine)
├── Audio/          # AVAudioEngine capture, permission management
├── Speech/         # SFSpeechRecognizer, Whisper integration
├── TextInsertion/  # AXUIElement + clipboard fallback
├── HotKey/         # KeyboardShortcuts integration
├── UI/             # MenuBarManager, Settings views
└── Settings/       # UserDefaults wrapper
```

- **Build**: Swift Package Manager + shell scripts for .app bundle assembly
- **Text Insertion**: AXUIElement API (native apps) → Clipboard + ⌘V (terminals)
- **Global Hotkey**: [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) v1.10.0
- **No Sandbox**: Sandbox disabled for AXUIElement/CGEvent access. Distributed via DMG.

## License

MIT
