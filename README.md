# LinguaFlow

> A spaced-repetition vocabulary app for language learners — built with SwiftUI and Clean Architecture.

![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)
![Platform](https://img.shields.io/badge/iOS-17.0%2B-blue.svg)
![Xcode](https://img.shields.io/badge/Xcode-16-blue.svg)
![Tests](https://img.shields.io/badge/tests-7%20passing-brightgreen.svg)
![Architecture](https://img.shields.io/badge/architecture-Clean-purple.svg)
![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)

LinguaFlow helps you learn foreign-language vocabulary using the **SM-2 spaced-repetition algorithm** — the same scheduling approach behind Anki. Add languages, build word lists, and review each word right before you're about to forget it. Optional AI explanations (via the Anthropic API) add richer context for tricky words, while the core review flow works fully offline.

The project was built as a portfolio piece to practice **Clean Architecture, protocol-oriented dependency injection, Core Data persistence, local notifications, and unit testing** in a real SwiftUI app.

---

## Screenshots

| Languages | Word list | Word card |
|:---:|:---:|:---:|
| ![Languages](screenshots/languages.png) | ![Word list](screenshots/words-empty.png) | ![Word card](screenshots/word-card.png) |

| Notification permission | Review & self-assessment | All caught up |
|:---:|:---:|:---:|
| ![Permission](screenshots/permission.png) | ![Review](screenshots/review.png) | ![Done](screenshots/done.png) |

> The app UI is localized in Russian; screenshots reflect that. Feature names below are in English.

---

## Features

- **Multiple languages** — add and manage a list of languages, each with its own vocabulary.
- **Word management** — add, delete, and search words. Search is live and debounced, powered by **Combine**.
- **Spaced repetition (SM-2)** — every word is scheduled for review based on your recall. Self-assessment with three grades: *I don't remember* / *Hard* / *Easy* (quality 0 / 3 / 5), Anki-style.
- **Local notifications** — reminders fire exactly when a word is due for review. Scheduling and cancellation are tied to the review and delete flows, so no "ghost" reminders are left behind.
- **AI explanations (optional)** — tap *Explain* to get an AI-generated explanation of a word via the Anthropic API. Requires an API key; the rest of the app works without it.
- **Persistent storage** — all data is stored locally with **Core Data**.
- **Thoughtful empty states** — clear guidance when there are no words yet or nothing left to review.

---

## Architecture

LinguaFlow follows **Clean Architecture** with three layers and a strict dependency rule: all dependencies point inward, toward the domain. The domain layer knows nothing about Core Data or the notification system — it only depends on protocols it defines itself.

```
┌─────────────────────────────────────────────┐
│                PRESENTATION                   │
│   SwiftUI Views  ·  ViewModels (@MainActor)   │
│   LanguageListView · WordListView             │
│   ReviewWordView                              │
└───────────────────────┬─────────────────────-┘
                        │ depends on
                        ▼
┌─────────────────────────────────────────────┐
│                   DOMAIN                      │
│   Models: Language, Word                      │
│   Use Cases: ReviewWordUseCase                │
│   SM2Algorithm                                │
│   Protocols (contracts):                      │
│     WordRepositoryProtocol                    │
│     NotificationServiceProtocol               │
│     AIServiceProtocol                         │
└───────────────────────▲─────────────────────-┘
                        │ implements
                        │
┌───────────────────────┴─────────────────────-┐
│                    DATA                       │
│   Core Data: PersistenceController            │
│   Repositories: WordRepository,               │
│                 LanguageRepository            │
│   Services: NotificationService,              │
│             ClaudeService                     │
└─────────────────────────────────────────────┘
```

**Key patterns**

- **Protocol-oriented DI** — use cases and view models depend on protocols, not concrete types. A single `DependencyFactory` (composition root) wires everything together.
- **Dependency Rule** — the domain defines protocols; the data layer implements them. Concrete details (Core Data, `UNUserNotificationCenter`, the Anthropic API) can be swapped without touching business logic.
- **Testability by design** — because dependencies are protocols, tests inject spies/stubs instead of real systems.

---

## Tech stack

| Area | Technology |
|---|---|
| Language | Swift |
| UI | SwiftUI |
| Reactivity | Combine (debounced search) |
| Persistence | Core Data |
| Notifications | UserNotifications (local) |
| Concurrency | async/await, `@MainActor` |
| Testing | Swift Testing |
| AI (optional) | Anthropic API |

---

## Testing

Tests are written with Apple's **Swift Testing** framework (`@Test`, `#expect`, `#require`) and follow a **Given / When / Then** structure. Dependencies are replaced with hand-written **spies** and **stubs**, so tests run in complete isolation — no Core Data, no real notification center. The full suite runs in milliseconds.

**What's covered (7 tests):**

- **SM2Algorithm** — interval grows on correct recall, resets on failure, and the ease factor never drops below its minimum.
- **ReviewWordUseCase** — reviewing a word schedules a notification, and it schedules the *recalculated* word (not the original), guarding against a subtle date bug.
- **WordListViewModel** — deleting a word cancels its notification; and if deletion fails, the notification is *not* cancelled (preventing a state mismatch).

The spies capture both the *fact* of a call and the *argument* passed, enabling interaction testing (e.g. "was the correct word scheduled?").

---

## Getting started

### Requirements

- Xcode 16 or later
- iOS 17.0+ deployment target *(adjust to match your project settings)*

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/uluanaro/linguaflow.git
   cd linguaflow
   ```

2. **Add your API key (only needed for the AI "Explain" feature)**

   The app reads the Anthropic API key from a `Secrets.swift` file that is **not** committed to the repo. Copy the template and add your key:
   ```bash
   cp LinguaFlow/Secrets.example.swift LinguaFlow/Secrets.swift
   ```
   Then open `Secrets.swift` and replace the placeholder with your key:
   ```swift
   enum Secrets {
       static let anthropicAPIKey = "sk-ant-your-key-here"
   }
   ```
   > `Secrets.swift` is listed in `.gitignore`, so your key never leaves your machine. The core review flow works without a key — only the *Explain* button needs it.

3. **Open and run**
   ```bash
   open LinguaFlow.xcodeproj
   ```
   Build and run (`⌘R`). Run tests with `⌘U`.

---

## Design decisions

**Self-assessment instead of AI grading.** During review, *you* grade your recall (I don't remember / Hard / Easy), rather than having the AI judge your answer. This keeps the core loop fast, offline, and predictable — closer to how Anki works — and makes the AI a helper (explanations on demand) rather than a gatekeeper. It's a deliberate product choice, not a limitation.

**Local notifications, no server.** Review dates are computed on-device by SM-2, so reminders are scheduled locally — no push server or APNs needed. Each notification uses the word's `id` as its identifier, which makes rescheduling (on review) and cancellation (on delete) precise.

---

## Roadmap

- [ ] Accessibility pass (VoiceOver labels, Dynamic Type)
- [ ] Optional example sentences generated on demand
- [ ] iCloud sync across devices

---

## License

Released under the MIT License. See [LICENSE](LICENSE) for details.

---

Built by [uluanaro](https://github.com/uluanaro) as part of an iOS development portfolio.
