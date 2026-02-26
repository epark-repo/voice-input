# Voice Input for AI Tools — Product Requirements Document

> **Version:** 2.0
> **Last Updated:** 2026-02-07
> **Status:** Draft
> **Platform:** macOS only (14.0 Sonoma+)
> **Distribution:** Homebrew Cask

---

## 1. Overview

### 1.1 Problem Statement

AI 도구(Claude Code, Antigravity, Gemini, ChatGPT 등)를 사용할 때 모든 명령과 프롬프트를 키보드로 타이핑해야 한다. 긴 프롬프트 작성 시 생산성이 떨어지고, 반복적인 타이핑으로 인한 피로감이 발생한다.

### 1.2 Solution

macOS 메뉴바 상주 앱으로, 키보드 단축키 또는 메뉴바 아이콘 클릭 한 번으로 음성 입력을 시작/정지할 수 있다. 전사된 텍스트는 현재 포커스된 텍스트 필드에 자동 삽입되어, AI 도구는 물론 macOS 네이티브 앱을 포함한 모든 텍스트 입력 환경에서 동일하게 작동한다.

### 1.3 Target Users

- AI 도구를 일상적으로 사용하는 개발자 및 지식 노동자
- 영어와 한국어를 혼용하는 사용자 (한 문장 안에서 code-switching 포함)
- 긴 프롬프트를 자주 작성하는 사용자

### 1.4 Scope & Constraints

| 항목 | 결정 사항 |
|------|----------|
| 플랫폼 | **macOS 전용.** Windows/Linux는 지원하지 않는다. |
| 배포 | **Homebrew Cask** 단일 채널로 배포한다. |
| 클라우드 전사 방식 | **일괄 전사(batch) 우선.** 녹음 완료 후 오디오를 API로 전송하여 전사한다. |
| 다국어 혼용 | **한 문장 내 영어+한국어 code-switching을 지원한다.** |

---

## 2. Goals & Success Metrics

| Goal | Metric | Target |
|------|--------|--------|
| 빠른 음성 입력 시작 | 단축키 → 녹음 시작 지연 | < 300ms |
| 높은 인식 정확도 | Word Error Rate (WER) | < 5% (조용한 환경) |
| 자연스러운 텍스트 삽입 | 전사 완료 → 텍스트 삽입 지연 | < 500ms |
| 다국어 지원 | 영어/한국어 전환 및 혼용 | 단일 utterance 내 code-switching 정상 동작 |
| 시스템 전역 호환 | AI 도구 + 네이티브 앱 호환율 | 100% (Accessibility/Clipboard 중 하나로 동작) |

---

## 3. Functional Requirements

### 3.1 Core — 음성 전사 (Dictation)

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-01 | 음성을 실시간으로 텍스트로 전사한다 | P0 |
| FR-02 | 전사된 텍스트를 현재 포커스된 입력 필드에 자동 삽입한다 (시스템 전역 동작) | P0 |
| FR-03 | 영어(en-US)와 한국어(ko-KR)를 지원한다 | P0 |
| FR-04 | 입력 언어를 수동 전환할 수 있다 (메뉴바 메뉴 또는 단축키) | P0 |
| FR-05 | 한 문장 내에서 영어/한국어 혼용(code-switching)을 인식한다 (예: "이 function을 refactor해줘") | P0 |
| FR-06 | 자동 구두점 삽입을 지원한다 (마침표, 쉼표, 물음표 등) | P1 |
| FR-07 | 음성 입력 중 실시간 미리보기(floating overlay)를 표시한다 | P1 |
| FR-08 | 영어/한국어 자동 감지(auto-detect) 모드를 제공한다 | P2 |

### 3.2 앱 제어

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-10 | 글로벌 키보드 단축키로 딕테이션을 시작/정지(토글)한다. 기본값: `⌥ + Space` | P0 |
| FR-11 | macOS 메뉴바(우측 상단 아이콘 영역)에 상주하며 아이콘 클릭으로 시작/정지한다 | P0 |
| FR-12 | 메뉴바 아이콘은 녹음 상태를 시각적으로 구분한다 (idle / recording / processing) | P0 |
| FR-13 | Escape 키로 현재 녹음을 취소(삽입하지 않고 폐기)할 수 있다 | P1 |
| FR-14 | 앱은 macOS 로그인 시 자동 시작 옵션을 제공한다 | P1 |

### 3.3 설정 (Preferences)

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-20 | 글로벌 단축키를 사용자가 변경할 수 있다 | P0 |
| FR-21 | 기본 음성 인식 언어를 설정할 수 있다 | P0 |
| FR-22 | 음성 인식 엔진을 선택할 수 있다 (Apple Speech / Whisper API / Gemini API) | P1 |
| FR-23 | API Key 입력 및 관리 UI를 제공한다 (OpenAI, Google) | P1 |
| FR-24 | 자동 구두점, 자동 대문자 등 전사 옵션을 설정할 수 있다 | P1 |
| FR-25 | 오디오 입력 장치(마이크)를 선택할 수 있다 | P2 |
| FR-26 | 음성 활동 감지(VAD) 감도를 조절할 수 있다 | P2 |

### 3.4 AI 모델 연동

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-30 | OpenAI Whisper API를 음성 인식 엔진으로 사용할 수 있다 (일괄 전사 방식) | P1 |
| FR-31 | Google Gemini API를 음성 인식 엔진으로 사용할 수 있다 (일괄 전사 방식) | P1 |
| FR-32 | 클라우드 API 전사 시, 녹음 완료 후 오디오 파일을 API로 전송하여 일괄 전사한다 | P1 |
| FR-33 | AI 모델을 활용한 전사 후처리를 지원한다 (오타 교정, 구두점 보정, 문맥 기반 수정) | P2 |
| FR-34 | AI 모델을 활용한 음성 명령 해석을 지원한다 (예: "이전 문장 삭제해줘") | P3 |

### 3.5 API 사용량 추적 (Usage Tracking)

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-40 | 클라우드 API 호출 횟수를 엔진별로 기록한다 | P1 |
| FR-41 | 전송된 오디오 길이(초)를 엔진별로 누적 기록한다 | P1 |
| FR-42 | API 제공자별 단가 기반으로 예상 비용(USD)을 산출하여 표시한다 | P1 |
| FR-43 | 월별/일별 사용량 요약을 설정 화면에서 확인할 수 있다 | P1 |
| FR-44 | 사용자 정의 사용량 제한(월별 금액 또는 호출 횟수)을 설정할 수 있다 | P2 |
| FR-45 | 사용량 제한 도달 시 알림을 표시하고, 로컬 엔진으로 자동 전환한다 | P2 |
| FR-46 | 사용량 데이터를 CSV로 내보낼 수 있다 | P3 |

### 3.6 대상 앱 호환성

앱은 시스템 전역 텍스트 삽입 방식으로 동작하므로, 별도 플러그인 없이 다음 앱들에서 작동해야 한다.

#### 3.6.1 AI 도구

| AI Tool | 인터페이스 | 호환 방식 |
|---------|-----------|----------|
| Claude Code | Terminal (iTerm2, Terminal.app, VS Code Terminal) | 클립보드 붙여넣기 |
| Antigravity | 웹 브라우저 | Accessibility API 또는 클립보드 붙여넣기 |
| Gemini | 웹 브라우저 | Accessibility API 또는 클립보드 붙여넣기 |
| ChatGPT | 웹 브라우저 / 데스크톱 앱 | Accessibility API 또는 클립보드 붙여넣기 |

#### 3.6.2 macOS 네이티브 앱

| App | 카테고리 | 호환 방식 | 비고 |
|-----|---------|----------|------|
| Notes (메모) | 텍스트 편집 | Accessibility API (NSTextView) | 서식 있는 텍스트 필드 — plain text로 삽입 |
| TextEdit (텍스트 편집기) | 텍스트 편집 | Accessibility API (NSTextView) | RTF/plain 모드 모두 지원 |
| Pages | 문서 작성 | Accessibility API 또는 클립보드 | |
| Mail (메일) | 이메일 | Accessibility API (NSTextView) | 본문 작성 영역 |
| Messages (메시지) | 메시징 | Accessibility API | |
| Safari | 웹 브라우저 | Accessibility API 또는 클립보드 | 웹 텍스트 필드 |
| Spotlight / Finder 검색 | 검색 | 클립보드 붙여넣기 | 입력 필드 한정 |

#### 3.6.3 서드파티 앱 (일반 호환)

| App 유형 | 예시 | 호환 방식 |
|----------|------|----------|
| 코드 에디터 | VS Code, Xcode, Cursor | Accessibility API 또는 클립보드 |
| 터미널 | iTerm2, Terminal.app, Warp | 클립보드 붙여넣기 |
| 웹 브라우저 | Chrome, Firefox, Arc | Accessibility API 또는 클립보드 |
| 노트/문서 | Notion, Obsidian, Bear | Accessibility API 또는 클립보드 |
| 메시징 | Slack, Discord, Telegram | Accessibility API 또는 클립보드 |

> **Design Principle:** 텍스트 입력이 가능한 **모든** macOS 앱에서 동작하는 것이 목표이다. 앱별 특수 연동이 아닌, macOS의 Accessibility API와 클립보드라는 두 가지 시스템 레벨 메커니즘으로 범용 호환성을 확보한다.

#### 3.6.4 텍스트 삽입 호환성 요구사항

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-50 | 표준 NSTextView/NSTextField 기반 앱에서 Accessibility API를 통해 직접 텍스트를 삽입한다 | P0 |
| FR-51 | 웹 브라우저의 `<input>`, `<textarea>`, `contenteditable` 요소에 텍스트를 삽입한다 | P0 |
| FR-52 | Accessibility API 삽입 실패 시 클립보드 기반 삽입으로 자동 fallback한다 | P0 |
| FR-53 | 터미널 앱에서는 항상 클립보드 기반 삽입을 사용한다 | P0 |
| FR-54 | 커서 위치에 텍스트를 삽입한다 (기존 텍스트를 덮어쓰지 않는다) | P0 |
| FR-55 | 서식 있는 텍스트 편집기(Notes, TextEdit RTF 등)에서는 plain text로 삽입하여 기존 서식을 깨뜨리지 않는다 | P1 |
| FR-56 | 클립보드 fallback 사용 시, 삽입 전 기존 클립보드 내용을 백업하고 삽입 후 복원한다 | P1 |
| FR-57 | 포커스된 앱의 Bundle ID를 감지하여 최적의 삽입 방식을 자동 선택한다 | P2 |

---

## 4. Non-Functional Requirements

### 4.1 Performance

| ID | Requirement | Target |
|----|-------------|--------|
| NFR-01 | 앱 메모리 사용량 (idle 상태) | < 50MB |
| NFR-02 | 앱 메모리 사용량 (recording 상태) | < 150MB |
| NFR-03 | CPU 사용률 (idle 상태) | < 1% |
| NFR-04 | 단축키 → 녹음 시작 응답 시간 | < 300ms |
| NFR-05 | 로컬 STT 전사 지연 (utterance 완료 후) | < 1s |
| NFR-06 | 클라우드 API STT 전사 지연 (일괄 전사) | < 3s (30초 이하 오디오 기준) |

### 4.2 Privacy & Security

| ID | Requirement |
|----|-------------|
| NFR-10 | 로컬 음성 인식 모드에서는 오디오 데이터가 기기 외부로 전송되지 않는다 |
| NFR-11 | 클라우드 API 사용 시, 사용자에게 데이터 전송 사실을 명확히 고지한다 |
| NFR-12 | API Key는 macOS Keychain에 암호화 저장한다 |
| NFR-13 | 오디오 데이터는 전사 완료 후 즉시 메모리에서 삭제한다 (디스크 저장 없음) |
| NFR-14 | macOS 마이크 권한, 접근성(Accessibility) 권한을 사용자에게 명시적으로 요청한다 |
| NFR-15 | 사용량 추적 데이터는 로컬에만 저장하며 외부 전송하지 않는다 |

### 4.3 Reliability

| ID | Requirement |
|----|-------------|
| NFR-20 | 네트워크 연결 없이 로컬 음성 인식(Apple Speech)으로 동작 가능해야 한다 |
| NFR-21 | 클라우드 API 실패 시 자동으로 로컬 엔진으로 fallback한다 |
| NFR-22 | 앱 크래시 후 자동 재시작을 지원한다 |
| NFR-23 | 사용량 제한 초과 시 자동으로 로컬 엔진으로 fallback한다 |

---

## 5. System Architecture (High-Level)

```
┌──────────────────────────────────────────────────────┐
│                   macOS Menu Bar App                  │
│                   (Swift / AppKit)                    │
├──────────────────────────────────────────────────────┤
│                                                       │
│  ┌───────────┐  ┌────────────┐  ┌────────────────┐   │
│  │ HotKey    │  │ Audio      │  │ Settings       │   │
│  │ Manager   │  │ Capture    │  │ Manager        │   │
│  └─────┬─────┘  └─────┬──────┘  └────────────────┘   │
│        │              │                               │
│        ▼              ▼                               │
│  ┌──────────────────────────────┐                     │
│  │      STT Engine Router       │                     │
│  │  ┌──────────┬────────┬────┐  │                     │
│  │  │ Apple    │ Whisper│ Gem│  │                     │
│  │  │ Speech   │ API    │ API│  │                     │
│  │  │ (stream) │ (batch)│(ba)│  │                     │
│  │  └──────────┴────────┴────┘  │                     │
│  └──────────────┬───────────────┘                     │
│                 │                                     │
│        ┌────────┴────────┐                            │
│        ▼                 ▼                            │
│  ┌──────────────┐  ┌──────────────────┐              │
│  │ Post-        │  │ Usage Tracker     │              │
│  │ Processor    │  │ - Call count      │              │
│  │ (Optional)   │  │ - Audio duration  │              │
│  │ - Punctuation│  │ - Cost estimate   │              │
│  │ - Code-switch│  │ - Limit alerts    │              │
│  └──────┬───────┘  └──────────────────┘              │
│         │                                             │
│         ▼                                             │
│  ┌──────────────────────────────────────┐            │
│  │     Text Insertion Engine             │            │
│  │                                       │            │
│  │  ┌─────────────────────────────────┐  │            │
│  │  │ App Detector (Bundle ID check)  │  │            │
│  │  └───────────┬─────────────────────┘  │            │
│  │              │                        │            │
│  │      ┌───────┴───────┐                │            │
│  │      ▼               ▼                │            │
│  │  ┌──────────┐  ┌──────────────────┐   │            │
│  │  │ AX API   │  │ Clipboard + ⌘V   │   │            │
│  │  │ Insert   │  │ Fallback         │   │            │
│  │  │(NSText*, │  │(Terminal, etc.)  │   │            │
│  │  │ WebView) │  │                  │   │            │
│  │  └──────────┘  └──────────────────┘   │            │
│  └──────────────────────────────────────┘            │
│                                                       │
└──────────────────────────────────────────────────────┘
```

---

## 6. User Flows

### 6.1 기본 음성 입력 Flow

```
1. 사용자가 임의의 앱(AI 도구, Notes, 브라우저 등)의 입력 필드에 커서를 놓는다
2. ⌥ + Space 를 누른다 (또는 메뉴바 아이콘 클릭)
3. 메뉴바 아이콘이 "recording" 상태로 변경된다
4. Floating overlay에 실시간 전사 텍스트가 표시된다 (로컬 엔진 미리보기)
5. 사용자가 음성 입력을 마친다
6. ⌥ + Space 를 다시 누른다 (또는 메뉴바 아이콘 클릭)
7-a. [로컬 엔진] 최종 전사 텍스트가 즉시 포커스된 입력 필드에 삽입된다
7-b. [클라우드 엔진] 메뉴바 아이콘이 "processing"으로 변경 → 오디오 일괄 전송 →
     전사 결과 수신 → 포커스된 입력 필드에 삽입
8. 메뉴바 아이콘이 "idle" 상태로 복귀한다
```

### 6.2 언어 전환 Flow

```
1. 메뉴바 아이콘 클릭 → 드롭다운 메뉴 표시
2. "Language: English ▸" 선택
3. "한국어" 선택
4. 다음 음성 입력부터 한국어로 인식
   (또는 설정된 단축키로 즉시 전환)

* Code-switching 모드에서는 언어 전환 없이 영어/한국어가
  한 문장 내에서 자동 인식됨
```

### 6.3 최초 설정 Flow

```
1. Homebrew로 설치: brew install --cask voice-input
2. 앱 최초 실행
3. 마이크 권한 요청 다이얼로그 → 사용자 허용
4. 접근성(Accessibility) 권한 요청 안내 → 시스템 설정으로 이동 → 사용자 허용
5. 기본 언어 선택 (English / 한국어 / Code-switching)
6. 글로벌 단축키 확인 (기본값: ⌥ + Space, 변경 가능)
7. (선택) 클라우드 API 설정 — API Key 입력
8. 설정 완료 → 메뉴바에 아이콘 표시
```

### 6.4 macOS 네이티브 앱 사용 Flow (예: Apple Notes)

```
1. 사용자가 Notes 앱에서 새 메모를 열고 텍스트 영역에 커서를 놓는다
2. ⌥ + Space 를 누른다
3. 앱이 포커스된 앱(com.apple.Notes)과 텍스트 필드를 감지한다
4. NSTextView 기반이므로 Accessibility API 삽입 모드를 선택한다
5. 음성 입력 및 전사 진행 (기본 Flow와 동일)
6. 전사 결과를 plain text로 삽입한다 (Notes의 기존 서식 유지)
7. 삽입된 텍스트가 Notes의 커서 위치에 자연스럽게 나타난다
```

### 6.5 사용량 확인 Flow

```
1. 메뉴바 아이콘 클릭 → 드롭다운 메뉴 → Preferences
2. "Usage" 탭 선택
3. 대시보드에서 확인:
   - 이번 달 Whisper API: 142회 호출 / 47분 오디오 / $0.28
   - 이번 달 Gemini API: 38회 호출 / 12분 오디오 / $0.05
   - 월별 제한: $5.00 중 $0.33 사용 (6.6%)
4. (선택) "Export CSV" 버튼으로 사용량 데이터 내보내기
```

---

## 7. UI/UX Specification

### 7.1 메뉴바 아이콘

| 상태 | 아이콘 | 설명 |
|------|--------|------|
| Idle | 마이크 (회색) | 대기 상태. 클릭 시 녹음 시작 |
| Recording | 마이크 (빨강, 펄스 애니메이션) | 녹음 중. 클릭 시 녹음 정지 및 전사 |
| Processing | 마이크 (주황, 스피너) | 클라우드 API 일괄 전사 처리 중 |

### 7.2 메뉴바 드롭다운 메뉴

```
┌─────────────────────────────────┐
│  Voice Input                     │
├─────────────────────────────────┤
│  ● Start Dictation      ⌥⎵      │
│  Language: English       ▸       │
│  Engine: Local (Apple)   ▸       │
│─────────────────────────────────│
│  This Month: $0.33 / $5.00      │
│─────────────────────────────────│
│  Preferences...          ⌘,     │
│  About                           │
│─────────────────────────────────│
│  Quit Voice Input        ⌘Q     │
└─────────────────────────────────┘
```

### 7.3 Floating Overlay (실시간 미리보기)

- 화면 하단 중앙에 반투명 HUD 스타일로 표시
- 현재까지 전사된 텍스트를 실시간으로 보여줌
- 녹음 중에만 표시, 녹음 종료 시 자동 사라짐
- 크기: 가로 최대 600px, 세로 자동 확장 (최대 4줄)
- 현재 인식 언어 표시 (좌측 하단에 "EN" / "KO" / "MIX" 뱃지)

### 7.4 설정 화면 (Preferences)

**탭 구성:**

| 탭 | 내용 |
|----|------|
| General | 로그인 시 자동 시작, 기본 언어, 메뉴바 아이콘 스타일 |
| Shortcuts | 글로벌 단축키 변경, 언어 전환 단축키, 녹음 취소 단축키 |
| Speech Engine | 엔진 선택 (Local / Whisper / Gemini), API Key 관리, 전사 방식(일괄) 설정 |
| Usage | 엔진별 호출 횟수, 오디오 시간, 예상 비용, 월별 제한 설정, CSV 내보내기 |
| Advanced | VAD 감도, 오디오 입력 장치, 전사 후처리 옵션, 앱별 삽입 방식 오버라이드 |

---

## 8. Technical Considerations

### 8.1 개발 스택

| Component | Technology |
|-----------|------------|
| Language | Swift 5.9+ |
| UI Framework | SwiftUI + AppKit (메뉴바 앱) |
| 로컬 음성 인식 | Apple Speech Framework (`SFSpeechRecognizer`) |
| 오디오 캡처 | AVFoundation (`AVAudioEngine`) |
| 글로벌 단축키 | Carbon HotKey API 또는 `MASShortcut` / `HotKey` 라이브러리 |
| 텍스트 삽입 | Accessibility API (`AXUIElement`) + CGEvent (클립보드 fallback) |
| 앱 감지 | `NSWorkspace.shared.frontmostApplication` (Bundle ID) |
| 네트워크 | URLSession (API 호출) |
| 저장소 | UserDefaults (설정), Keychain (API Keys), SQLite/CoreData (사용량 로그) |
| 배포 | **Homebrew Cask** |
| 자동 업데이트 | Sparkle framework |

### 8.2 필수 macOS 권한

| 권한 | 용도 | Info.plist Key |
|------|------|----------------|
| 마이크 | 음성 캡처 | `NSMicrophoneUsageDescription` |
| 음성 인식 | Apple Speech API | `NSSpeechRecognitionUsageDescription` |
| 접근성 | 텍스트 필드 감지 및 삽입 | Accessibility (시스템 설정에서 수동 허용) |

### 8.3 텍스트 삽입 전략

#### 삽입 방식 결정 로직

```
포커스된 앱의 Bundle ID 확인
  │
  ├─ 터미널 앱 (com.apple.Terminal, com.googlecode.iterm2,
  │  dev.warp.Warp-Stable, etc.)
  │  └─→ 항상 Clipboard + ⌘V
  │
  ├─ 네이티브 앱 (com.apple.Notes, com.apple.TextEdit,
  │  com.apple.mail, etc.)
  │  └─→ Accessibility API (AXUIElement) 시도
  │      └─ 실패 시 → Clipboard + ⌘V fallback
  │
  ├─ 웹 브라우저 (com.apple.Safari, com.google.Chrome,
  │  company.thebrowser.Browser, etc.)
  │  └─→ Accessibility API 시도
  │      └─ 실패 시 → Clipboard + ⌘V fallback
  │
  └─ 기타 앱
     └─→ Accessibility API 시도
         └─ 실패 시 → Clipboard + ⌘V fallback
```

#### 삽입 방식 상세

1. **Primary — Accessibility API:** `AXUIElementCopyAttributeValue`로 포커스된 텍스트 필드를 탐지하고, `AXUIElementSetAttributeValue`로 커서 위치에 텍스트 삽입. 서식 있는 에디터에서는 plain text로 삽입.
2. **Fallback — Clipboard:** 기존 클립보드 내용을 백업 → 전사 텍스트를 클립보드에 복사 → `⌘+V` CGEvent 시뮬레이션 → 100ms 대기 → 원래 클립보드 내용 복원.

### 8.4 클라우드 API 연동 (일괄 전사)

**전사 Flow (클라우드 엔진 선택 시):**
```
녹음 시작 → 오디오 버퍼에 축적 → 녹음 정지
  → 오디오를 m4a/wav로 인코딩
  → 선택된 API로 전송
  → 전사 결과 수신
  → 텍스트 삽입
```

**OpenAI Whisper API:**
- Endpoint: `POST https://api.openai.com/v1/audio/transcriptions`
- 모델: `whisper-1`
- 오디오 포맷: m4a (권장, 압축률 높음) 또는 wav
- 최대 파일 크기: 25MB
- 비용 단가: $0.006 / minute

**Google Gemini API:**
- Gemini 모델의 multimodal audio 입력 활용
- 오디오를 base64 인코딩하여 batch request로 전송
- 비용 단가: API 제공자 요금제에 따름

### 8.5 Code-switching (다국어 혼용) 구현 전략

| 엔진 | Code-switching 지원 방식 |
|------|------------------------|
| Apple Speech | `SFSpeechRecognizer`의 locale을 `ko-KR`로 설정 시 영어 단어도 부분 인식 가능. 완전한 code-switching은 제한적 |
| Whisper API | `language` 파라미터 생략 시 자동 감지. 영어/한국어 혼용 음성에서 우수한 성능 |
| Gemini API | 프롬프트에 "이 오디오는 한국어와 영어가 혼용됩니다" 힌트를 포함하여 정확도 향상 |

> **권장:** Code-switching 모드에서는 Whisper API 또는 Gemini API를 기본 엔진으로 권장. 로컬 Apple Speech는 단일 언어 모드에서만 최적 동작.

### 8.6 사용량 추적 데이터 모델

```
UsageRecord {
    id: UUID
    timestamp: Date
    engine: "whisper" | "gemini"
    audioDurationSec: Float      // 전송된 오디오 길이 (초)
    apiCalls: Int                // API 호출 횟수 (보통 1)
    estimatedCostUSD: Float      // 예상 비용 (USD)
    transcriptionLength: Int     // 전사 결과 문자 수
    language: String             // 인식 언어
}
```

---

## 9. Edge Cases & Error Handling

| Scenario | 처리 방식 |
|----------|----------|
| 마이크 권한 거부됨 | 알림 표시 + 시스템 설정으로 이동 안내 |
| 접근성 권한 없음 | 첫 사용 시 권한 요청 가이드 표시. 미허용 시 클립보드 fallback으로 동작 |
| 네트워크 끊김 (클라우드 모드) | 로컬 엔진으로 자동 fallback + 사용자 알림 |
| 포커스된 텍스트 필드 없음 | Floating overlay에 전사 결과 표시 + 클립보드에 복사 + 알림 |
| 장시간 무음 | 설정된 시간(기본 10초) 후 자동 녹음 정지 |
| API Rate Limit 초과 | 에러 메시지 표시 + 로컬 엔진 fallback |
| API Key 미설정 상태에서 클라우드 엔진 선택 | API Key 입력 화면으로 안내 |
| 월별 사용량 제한 초과 | 알림 표시 + 로컬 엔진으로 자동 전환 |
| 서식 있는 텍스트 필드에 삽입 | plain text로 삽입하여 기존 서식 유지 |
| 클립보드 복원 실패 | 원본 클립보드 내용 유실 가능성 알림 (P3에서 개선) |
| 앱 전환 중 녹음 정지 시 | 녹음 시작 시점의 앱이 아닌, 정지 시점의 포커스된 앱에 삽입 |

---

## 10. Privacy Policy Summary

- **로컬 모드 (기본):** 모든 음성 데이터는 기기 내에서 처리. 외부 전송 없음.
- **클라우드 모드:** 오디오 데이터가 선택된 API 제공자(OpenAI / Google)로 전송됨. 앱 내 명확한 고지 및 사용자 동의 필요.
- **데이터 보존:** 오디오 녹음은 디스크에 저장하지 않음. 전사 완료 즉시 메모리에서 삭제.
- **설정 데이터:** 앱 설정은 로컬 저장. API Key는 macOS Keychain에 암호화 저장.
- **사용량 데이터:** API 호출 횟수, 오디오 길이, 비용 등 사용량 로그는 로컬에만 저장. 외부 전송 없음.

---

## 11. Release Plan

### Phase 1 — MVP (v0.1)
- [ ] 메뉴바 상주 앱 기본 구조
- [ ] Apple Speech Framework 기반 로컬 음성 인식 (영어/한국어)
- [ ] 글로벌 단축키 (`⌥ + Space`) 토글
- [ ] Accessibility API + 클립보드 fallback 텍스트 삽입
- [ ] 포커스된 앱 Bundle ID 감지 및 삽입 방식 자동 선택
- [ ] macOS 네이티브 앱 호환성 검증 (Notes, TextEdit, Mail, Safari)
- [ ] 메뉴바 아이콘 상태 표시 (idle / recording)
- [ ] 기본 설정 화면 (언어, 단축키)
- [ ] Homebrew Cask 패키지 구성

### Phase 2 — Cloud Integration (v0.2)
- [ ] OpenAI Whisper API 연동 (일괄 전사)
- [ ] Google Gemini API 연동 (일괄 전사)
- [ ] API Key 관리 UI
- [ ] 엔진 fallback 로직 (클라우드 → 로컬)
- [ ] Floating overlay (실시간 미리보기)
- [ ] API 사용량 추적 기본 기능 (호출 횟수, 오디오 길이, 예상 비용)
- [ ] 설정 화면 Usage 탭

### Phase 3 — Polish (v0.3)
- [ ] 자동 구두점 삽입
- [ ] 영어/한국어 code-switching 지원 (클라우드 엔진)
- [ ] 영어/한국어 자동 감지 (로컬 엔진)
- [ ] AI 기반 전사 후처리 (오타 교정, 문맥 보정)
- [ ] 로그인 시 자동 시작
- [ ] 사용량 제한 설정 및 자동 전환
- [ ] VAD 감도 조절
- [ ] 오디오 입력 장치 선택

### Phase 4 — Advanced (v1.0)
- [ ] 음성 명령 해석 ("이전 문장 삭제", "줄바꿈" 등)
- [ ] 사용자 정의 음성 명령
- [ ] 앱별 삽입 방식 오버라이드 설정
- [ ] 사용량 데이터 CSV 내보내기
- [ ] 자동 업데이트 (Sparkle framework)

---

## 12. Decisions Log

이전에 Open Question으로 분류되었던 항목들의 결정 기록.

| # | Question | Decision | Date |
|---|----------|----------|------|
| 1 | Whisper API의 실시간 스트리밍 전사 vs. 녹음 후 일괄 전사 중 어떤 방식을 우선할 것인가? | **일괄 전사(batch) 우선.** 녹음 완료 후 오디오를 API로 전송. 정확도 높고 구현 단순. | 2026-02-07 |
| 2 | 무료 사용량 제한 또는 API 비용 추적 기능이 필요한가? | **상세 추적 필요.** 엔진별 호출 횟수, 오디오 시간, 예상 비용, 월별 제한 알림, CSV 내보내기 지원. | 2026-02-07 |
| 3 | 향후 Windows/Linux 크로스플랫폼 지원 계획이 있는가? | **macOS 전용.** 크로스플랫폼은 고려하지 않으며 네이티브 macOS 최적화에 집중. | 2026-02-07 |
| 4 | App Store 배포 vs. 독립 배포(DMG/Homebrew) 중 어떤 방식을 택할 것인가? | **Homebrew Cask** 단일 채널로 배포. App Store 심사 부담 없이 빠른 배포 가능. | 2026-02-07 |
| 5 | 다국어 동시 인식(code-switching) 지원이 필요한가? | **필요함.** 한 문장 내 영어+한국어 혼용 인식 지원. 클라우드 엔진에서 우선 지원, 로컬은 제한적. | 2026-02-07 |

---

## Appendix A: Glossary

| 용어 | 정의 |
|------|------|
| STT | Speech-to-Text. 음성을 텍스트로 변환하는 기술 |
| VAD | Voice Activity Detection. 음성 구간과 무음 구간을 구분하는 기술 |
| WER | Word Error Rate. 음성 인식 정확도를 측정하는 지표 |
| HUD | Heads-Up Display. 반투명 오버레이 UI |
| Floating Overlay | 화면 위에 떠 있는 소형 UI 윈도우 |
| Fallback | 기본 방식 실패 시 대체 수단으로 전환하는 것 |
| Code-switching | 한 문장 또는 대화 내에서 두 가지 이상의 언어를 혼용하는 것 |
| Bundle ID | macOS 앱의 고유 식별자 (예: `com.apple.Notes`) |
| Batch Transcription | 오디오 녹음이 완료된 후 전체 파일을 한 번에 전사하는 방식 |

## Appendix B: Competitive Reference

| App | 특징 | 차별점 (본 앱) |
|-----|------|---------------|
| macOS 기본 딕테이션 | 시스템 내장, 무료 | 클라우드 API 선택, 다국어 code-switching, 사용량 추적 |
| Whisper Transcription | Whisper 모델 기반 | 시스템 전역 텍스트 삽입, 메뉴바 UX, 다중 엔진, 비용 추적 |
| Superwhisper | 로컬 Whisper, 메뉴바 앱 | 다중 클라우드 API 지원, AI 후처리, code-switching, 비용 관리 |

## Appendix C: 앱별 텍스트 삽입 호환성 매트릭스

| App | Bundle ID | Primary 방식 | Fallback | 서식 처리 | 검증 상태 |
|-----|-----------|-------------|----------|----------|----------|
| Notes | `com.apple.Notes` | AX API | Clipboard | Plain text 삽입 | Phase 1 |
| TextEdit | `com.apple.TextEdit` | AX API | Clipboard | Plain text 삽입 | Phase 1 |
| Mail | `com.apple.mail` | AX API | Clipboard | Plain text 삽입 | Phase 1 |
| Safari | `com.apple.Safari` | AX API | Clipboard | N/A | Phase 1 |
| Messages | `com.apple.MobileSMS` | AX API | Clipboard | N/A | Phase 1 |
| Pages | `com.apple.iWork.Pages` | AX API | Clipboard | Plain text 삽입 | Phase 2 |
| Terminal | `com.apple.Terminal` | Clipboard | — | N/A | Phase 1 |
| iTerm2 | `com.googlecode.iterm2` | Clipboard | — | N/A | Phase 1 |
| VS Code | `com.microsoft.VSCode` | AX API | Clipboard | N/A | Phase 1 |
| Chrome | `com.google.Chrome` | AX API | Clipboard | N/A | Phase 1 |
| ChatGPT | `com.openai.chat` | AX API | Clipboard | N/A | Phase 1 |
