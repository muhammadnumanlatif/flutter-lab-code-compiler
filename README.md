<div align="center">

<!-- Dark-framed hero badge so the light logo stays crisp on both GitHub Light & Dark themes -->
<table>
  <tr>
    <td align="center" bgcolor="#0F172A" style="padding: 24px 40px; border-radius: 16px;">
      <a href="https://flutter-lab.com">
        <img src="assets/images/flutter-lab-light-logo.png" alt="Flutter Lab Logo" width="220" />
      </a>
    </td>
  </tr>
</table>

<br />

# ⚡ Flutter Lab Code Compiler

**A modern, ultra-responsive, multi-platform Code Compiler & IDE Playground powered by the [Wandbox API](https://wandbox.org/) — built with Flutter & GetX by [Flutter Lab](https://flutter-lab.com).**

<p>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.32%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.32+" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.8%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.8+" /></a>
  <a href="https://pub.dev/packages/get"><img src="https://img.shields.io/badge/State-GetX-8A2BE2?style=for-the-badge&logo=flutter&logoColor=white" alt="GetX State Management" /></a>
  <a href="https://pub.dev/packages/dio"><img src="https://img.shields.io/badge/HTTP-Dio-00ACC1?style=for-the-badge" alt="Dio HTTP Client" /></a>
  <a href="https://github.com/melpon/wandbox/blob/master/kennel2/API.rst"><img src="https://img.shields.io/badge/Wandbox_API-35%2B_Languages-10B981?style=for-the-badge&logo=gnubash&logoColor=white" alt="Wandbox API 35+ Languages" /></a>
  <img src="https://img.shields.io/badge/Responsive-Mobile%20%7C%20Tablet%20%7C%20Desktop-F59E0B?style=for-the-badge" alt="Responsive Mobile Tablet Desktop" />
  <a href="#-license"><img src="https://img.shields.io/badge/License-MIT-64748B?style=for-the-badge" alt="MIT License" /></a>
</p>

<p>
  <a href="#-features">Features</a> •
  <a href="#-architecture">Architecture</a> •
  <a href="#-tech-stack">Tech Stack</a> •
  <a href="#-screenshots">Screenshots</a> •
  <a href="#-quick-start">Quick Start</a> •
  <a href="#-codester-package">Codester Package</a>
</p>

</div>

---

## ✨ Features

| Feature | Description |
| :--- | :--- |
| 🌐 **35+ Programming Languages** | Compile and execute C++, C, Rust, Go, Python, Dart, Java, TypeScript, Kotlin, Swift, Haskell, Ruby, PHP, and more via the **Wandbox API** (`GET /api/list.json` & `POST /api/compile.json`). |
| ⚡ **GetX Reactive Architecture** | Clean separation of concerns powered by `GetxController`, `.obs` reactive state, `Obx` fine-grained rebuilds, `AppBindings` dependency injection, and `GetMaterialApp` routing. |
| 🤖 **"Labby" Interactive Guide Character** | An animated `CustomPainter` + `flutter_animate` companion that walks new users through a 4-step interactive tour and reacts dynamically to **idle**, **compiling**, **success**, and **error** states. |
| 📱 **Fully Responsive IDE Workspace** | Adapts seamlessly across **Mobile** (`< 600px` tabbed Editor/Console + bottom sheet), **Tablet** (`600px–1024px` collapsible `NavigationRail` + split pane), and **Desktop/Web** (`> 1024px` 3-pane IDE). |
| 🛡️ **Offline Fallback & CORS Proxy Support** | Live API health status indicator, local compiler/template cache (`shared_preferences`), bundled fallback templates for 35+ languages, and configurable Base URL / CORS proxy in Settings. |
| 🔗 **Permalinks & Local Snippet History** | Generate shareable Wandbox permalinks (`save: true`), browse recent runs locally, and inspect separated `stdout`, `stderr`, compiler logs, exit codes, and execution timing. |
| 🎨 **Modern IDE Aesthetics & Animations** | Dark-first & light-adaptive Material 3 themes, `JetBrains Mono` code typography, syntax highlighting (`flutter_code_editor`), shimmer skeletons, and fluid micro-interactions. |

---

## 🧭 Architecture

```mermaid
flowchart LR
    UI["Responsive IDE UI<br/>(Mobile · Tablet · Desktop)"] -->|Obx / GetX| CTRL["GetX Controllers<br/>(Compiler · Editor · Mascot · Snippets · Settings)"]
    CTRL -->|AppBindings DI| REPO["Repositories<br/>(CompilerRepository · SnippetRepository)"]
    REPO -->|Dio + CancelToken| API["Wandbox API<br/>(https://wandbox.org/api)"]
    REPO -->|Offline Fallback| CACHE["Local Cache & Bundled Templates<br/>(shared_preferences)"]
    CTRL -->|Reactive State| LABBY["Labby Guide Character<br/>(Idle · Guiding · Compiling · Success · Error)"]
```

### Project Structure

```text
lib/
├── main.dart
├── app.dart                              # GetMaterialApp + Theme + AppBindings + GetPages
├── core/
│   ├── bindings/app_bindings.dart        # GetX dependency injection
│   ├── constants/
│   │   ├── api_constants.dart            # Wandbox endpoints & timeouts
│   │   └── fallback_compilers.dart       # Bundled offline compiler & template data
│   ├── theme/
│   │   ├── app_theme.dart                # Dark/Light IDE ColorSchemes & JetBrains Mono
│   │   └── editor_themes.dart            # Syntax highlighting themes
│   └── utils/responsive.dart             # Mobile / Tablet / Desktop breakpoints
├── features/
│   ├── compiler/                         # Wandbox API service, models, controllers & IDE panes
│   ├── guide_character/                  # Labby CustomPainter, MascotController & tour overlay
│   ├── snippets/                         # Local history & Wandbox permalink sharing
│   └── settings/                         # Theme, font size, custom API/CORS URL & About Flutter Lab
└── assets/
    └── images/assets/images/flutter-lab-light-logo.png # Flutter Lab brand logo
```

---

## 🛠️ Tech Stack

| Layer | Package | Purpose |
| :--- | :--- | :--- |
| **State Management, DI & Routing** | [`get`](https://pub.dev/packages/get) | Reactive `.obs` state, `GetxController`, `Bindings`, and `GetMaterialApp` navigation |
| **Networking** | [`dio`](https://pub.dev/packages/dio) | HTTP client with interceptors, timeouts, and `CancelToken` run cancellation |
| **Code Editor** | [`flutter_code_editor`](https://pub.dev/packages/flutter_code_editor) & [`highlight`](https://pub.dev/packages/highlight) | Multi-language syntax highlighting, line numbers, and code folding |
| **Animations** | [`flutter_animate`](https://pub.dev/packages/flutter_animate) | Chainable micro-interactions, shimmer loaders, and smooth panel transitions |
| **Typography** | [`google_fonts`](https://pub.dev/packages/google_fonts) | `Plus Jakarta Sans` UI typography & `JetBrains Mono` monospace editor font |
| **Persistence** | [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Cached compiler list, recent snippets, theme preference, and custom API URL |
| **Icons & Sharing** | [`lucide_icons_flutter`](https://pub.dev/packages/lucide_icons_flutter), [`share_plus`](https://pub.dev/packages/share_plus), [`url_launcher`](https://pub.dev/packages/url_launcher) | Crisp developer icons, native permalink sharing, and external links |

---

## 📸 Screenshots

> _Preview slots — populated with captured builds in `dist/codester/listing/screenshots/`._

| Desktop 3-Pane IDE (Dark) | Mobile Tabbed Editor & Console |
| :---: | :---: |
| ![Desktop IDE Dark](dist/codester/listing/screenshots/desktop-dark.png) | ![Mobile Editor](dist/codester/listing/screenshots/mobile-editor.png) |

| Labby Interactive Guide | 35+ Languages & Compiler Flags |
| :---: | :---: |
| ![Labby Guide](dist/codester/listing/screenshots/labby-guide.png) | ![Language Selector](dist/codester/listing/screenshots/languages-flags.png) |

---

## 🚀 Quick Start

### Prerequisites
- **Flutter SDK:** `>= 3.32.0`
- **Dart SDK:** `>= 3.8.0`

### 1. Clone the Repository
```bash
git clone https://github.com/muhammadnumanlatif/flutter-lab-code-compiler.git
cd flutter-lab-code-compiler
```

### 2. Install Dependencies & Run
```bash
flutter pub get
flutter run
```

### 3. Wandbox API & Web CORS Configuration
- By default, the app connects directly to **`https://wandbox.org/api`** (no API key required).
- If running on **Flutter Web** and browser CORS blocks direct requests, or if you host your own Wandbox instance, open **Settings → API Endpoint** inside the app (or update `ApiConstants.baseUrl` in `lib/core/constants/api_constants.dart`) to point to your CORS proxy or custom Wandbox server.
- If Wandbox is unreachable, the app automatically switches to **Offline Fallback Mode** using cached/bundled language templates so the UI remains explorable.

---

## 📦 Codester Package

This repository is structured for clean distribution on **[Codester](https://www.codester.com/)**:

```text
dist/codester/
├── flutter-lab-code-compiler-v1.0.0.zip   # Clean source + documentation/index.html + LICENSE.txt
├── demo/                                  # Release Android APK & Flutter Web demo build
└── listing/                               # 590x300 preview banner, screenshots & listing copy
```

Run the packaging script to validate (`flutter analyze` & `flutter test`) and generate the clean release archive:
```bash
bash scripts/package_codester.sh
```

---

## 📄 License

Distributed under the **MIT License**. See `LICENSE.txt` for more information.

---

<div align="center">

<table>
  <tr>
    <td align="center" bgcolor="#0F172A" style="padding: 12px 24px; border-radius: 12px;">
      <a href="https://flutter-lab.com">
        <img src="assets/images/flutter-lab-light-logo.png" alt="Flutter Lab" width="140" />
      </a>
    </td>
  </tr>
</table>

**Crafted with ❤️ by [Flutter Lab](https://flutter-lab.com)**  
Powered by the open-source [Wandbox API](https://github.com/melpon/wandbox/blob/master/kennel2/API.rst)

</div>
