# Voice Input

A macOS menu bar app that lets you input text by voice into any application. Works with AI tools (Claude Code, ChatGPT, Gemini), native apps (Notes, TextEdit), web browsers, and terminal emulators.

## Features

- **Global hotkey** (⌥+Space) to toggle recording from any app
- **Apple Speech Recognition** — on-device, supports English and Korean
- **Whisper (Default)** — local whisper.cpp with base model (~150MB), fast
- **Whisper (Better)** — local whisper.cpp with small model (~500MB), higher accuracy
- **Smart text insertion** — uses Accessibility API for native apps, clipboard fallback for terminals
- **Menu bar app** — stays out of your way, shows recording state via icon color

## Requirements

- macOS 13.0 (Ventura) or later
- Microphone permission
- Speech Recognition permission
- Accessibility permission (for text insertion via AX API)

## Installation

### From DMG

1. Download `VoiceInput.dmg` from [Releases](https://github.com/user/voice-input/releases)
2. Open the DMG and drag `VoiceInput.app` to Applications
3. Launch Voice Input — grant permissions when prompted
4. Enable Accessibility access in System Settings > Privacy & Security > Accessibility

### Build from Source

```bash
# Clone and build
git clone https://github.com/user/voice-input.git
cd voice-input
make run
```

## Usage

1. Press **⌥+Space** (or click the menu bar icon) to start recording
2. Speak naturally — text appears in the currently focused app
3. Press **⌥+Space** again to stop recording and insert the text
4. Click the menu bar icon > **Settings** to change language or shortcut

### Menu Bar Icon States

| Color | State |
|-------|-------|
| Gray | Idle — ready to record |
| Red | Recording — listening to your speech |
| Orange | Processing — converting speech to text |

## Settings

Open via menu bar icon > Settings, or **⌘,**

- **Engine**: Apple Speech, Whisper (Default), or Whisper (Better)
- **Language**: English (US) or 한국어
- **Shortcut**: Customize the global hotkey (default: ⌥+Space)

## Development

```bash
make setup    # Resolve SPM dependencies
make build    # Build release .app bundle
make debug    # Build debug .app bundle
make run      # Build and launch
make clean    # Remove build artifacts
make package  # Create DMG for distribution

# Whisper setup
make setup-whisper        # Install whisper.cpp + base model (~150MB)
make setup-whisper-small  # Install whisper.cpp + small model (~500MB)
make uninstall-whisper-small  # Remove small model only
make uninstall-whisper    # Remove all whisper data (~/.voiceinput)
```

## Architecture

- **Build system**: Swift Package Manager + shell script for .app bundle assembly
- **Text insertion**: AXUIElement API (native apps) → Clipboard + ⌘V fallback (terminals)
- **Global hotkey**: [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) library
- **No sandbox**: Required for AXUIElement/CGEvent access. Distributed via DMG/Homebrew, not App Store.

## License

MIT
