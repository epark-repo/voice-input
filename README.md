# Voice Input

macOS 메뉴 바 앱으로, 음성을 텍스트로 변환하여 어떤 앱에든 입력할 수 있습니다.
AI 도구(Claude Code, ChatGPT, Gemini), 네이티브 앱(Notes, TextEdit), 웹 브라우저, 터미널 등에서 동작합니다.

## Features

- **Global Hotkey** — ⌥+Space로 어디서든 녹음 시작/중지
- **Whisper** — 로컬 whisper.cpp 기반, 빠르고 정확한 음성 인식
- **Apple Speech** — 온디바이스 Apple 음성 인식 (영어/한국어)
- **Smart Text Insertion** — Accessibility API로 네이티브 앱에 직접 입력, 터미널은 클립보드 fallback
- **Menu Bar App** — 메뉴 바 아이콘으로 상태 표시 (회색: 대기, 빨강: 녹음 중, 주황: 처리 중)

## Requirements

- macOS 13.0 (Ventura) 이상
- 마이크 권한
- 음성 인식 권한
- 손쉬운 사용(Accessibility) 권한

## Installation

### From DMG

1. [Releases](https://github.com/yongpark77/voice-input/releases)에서 `VoiceInput.dmg` 다운로드
2. DMG를 열고 `VoiceInput.app`을 Applications로 드래그
3. 실행 후 권한 요청 승인
4. 시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용에서 접근 허용

### Build from Source

```bash
git clone https://github.com/yongpark77/voice-input.git
cd voice-input
make run
```

## Usage

1. **⌥+Space**를 눌러 녹음 시작
2. 자연스럽게 말하기
3. **⌥+Space**를 다시 눌러 녹음 중지 — 텍스트가 현재 포커스된 앱에 입력됨
4. 메뉴 바 아이콘 > **Settings**에서 언어, 엔진, 단축키 변경 가능

## Settings

메뉴 바 아이콘 > Settings (또는 **⌘,**)

| 설정 | 옵션 |
|------|------|
| Engine | Apple Speech / Whisper |
| Language | English (US) / 한국어 |
| Shortcut | 글로벌 단축키 (기본: ⌥+Space) |

## Development

```bash
make setup              # SPM 의존성 해결
make build              # Release .app 빌드
make debug              # Debug .app 빌드
make run                # 빌드 후 실행
make clean              # 빌드 산출물 제거
make package            # 배포용 DMG 생성
make setup-whisper      # whisper.cpp + small 모델 설치
make uninstall-whisper  # whisper 데이터 제거 (~/.voiceinput)
```

## Architecture

```
Sources/VoiceInput/
├── App/            # 진입점, AppDelegate, AppState (상태 머신)
├── Audio/          # AVAudioEngine 캡처, 권한 관리
├── Speech/         # SFSpeechRecognizer, Whisper 연동
├── TextInsertion/  # AXUIElement + 클립보드 fallback
├── HotKey/         # KeyboardShortcuts 연동
├── UI/             # MenuBarManager, Settings 뷰
└── Settings/       # UserDefaults 래퍼
```

- **Build**: Swift Package Manager + 셸 스크립트로 .app 번들 조립
- **Text Insertion**: AXUIElement API (네이티브 앱) → Clipboard + ⌘V (터미널)
- **Global Hotkey**: [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) v1.10.0
- **No Sandbox**: AXUIElement/CGEvent 접근을 위해 샌드박스 비활성화. DMG로 배포.

## License

MIT
