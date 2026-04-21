# FlashCards iOS

English ↔ Russian flashcard app for iOS 18, built with SwiftUI + SwiftData.
---

## Requirements

| Tool | Version |
|---|---|
| Xcode | 16.0+ |
| iOS deployment target | 18.0 |
| Swift | 5.10+ |
| macOS (build machine) | Sequoia 15+ |

No external dependencies — zero CocoaPods, zero SPM packages.

---

## Project Setup in Xcode

### 1. Create the Xcode project

1. Open Xcode → **File › New › Project**
2. Choose **iOS › App**
3. Fill in:
   - **Product Name:** `FlashCards`
   - **Bundle Identifier:** `com.yourname.flashcards` (or whatever you prefer)
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Storage:** None (SwiftData is wired up manually)
4. **Uncheck** "Include Tests" unless you want them
5. Save next to this `README.md`

### 2. Set the deployment target

In the project navigator, select the project root → **FlashCards** target → **General** → set **Minimum Deployments** to **iOS 18.0**.

### 3. Add the source files

Delete the auto-generated `ContentView.swift`. Then drag the entire `FlashCards/` folder from this repo into the Xcode project navigator. When prompted:

- ✅ **Copy items if needed**
- ✅ **Create groups**
- ✅ Target membership: **FlashCards**

The folder structure Xcode should see:

```
FlashCards/
├── FlashCardsApp.swift
├── Model/Word.swift
├── ViewModel/AppViewModel.swift
├── Views/
│   ├── HomeView.swift
│   ├── CardView.swift
│   ├── AddWordView.swift
│   └── WordListView.swift
├── Theme/AppTheme.swift
├── Resources/words.json
└── Fonts/Inter-VariableFont_opsz,wght.ttf   ← already added
```

### 4. Register the Inter font in Xcode

The variable font file is already in `FlashCards/Fonts/`. Two things still needed in Xcode:

1. Select `Inter-VariableFont_opsz,wght.ttf` in the project navigator → Inspector → ensure **Target Membership: FlashCards** is checked
2. Open `Info.plist` → add the key **Fonts provided by application** (`UIAppFonts`) → add the string:
   ```
   Inter-VariableFont_opsz,wght.ttf
   ```

The app uses Inter via `AppTheme.inter(size:weight:)` — a thin wrapper around `Font.custom("Inter", size:)`. All font calls across every view go through this helper.

> The app compiles and runs without Inter — system SF Pro is used as fallback. Add the font only when you want pixel-perfect parity with the Android app.

### 5. Add words.json to the bundle

`Resources/words.json` must be in the app bundle (not just the filesystem):

1. Select `words.json` in Xcode
2. Inspector → **Target Membership: FlashCards** ✅
3. Confirm it appears under **Build Phases › Copy Bundle Resources**

### 6. Build & run

Select the **iPhone 16 Pro** simulator (iOS 18) and press **⌘R**.

On first launch the app has no words. Tap the **⋯** menu in WordListView → **Загрузить из приложения** to load the 20 bundled starter words.

---

## Architecture

```
AppViewModel  (@Observable)
    │
    ├── session logic   startSession / nextCard / revealCard
    ├── CRUD            addWord / deleteWords
    └── import          importJSON(url:) / loadBundle()

SwiftData
    └── Word  (@Model)  english · russian · createdAt · id
```

`AppViewModel` is created once in `FlashCardsApp` and injected via `.environment()`. Views read it with `@Environment(AppViewModel.self)`. No singletons.

SwiftData's `ModelContainer` is attached to the `WindowGroup` — all views share one container through `@Environment(\.modelContext)`.

---

## Adding Words

| Method | How |
|---|---|
| In-app | Tap **+** FAB → fill in both fields → Сохранить |
| JSON import | WordListView ⋯ → Импортировать JSON → pick file from Files app |
| Bundle | WordListView ⋯ → Загрузить из приложения |
| iCloud Drive | Drop a JSON file into the app's iCloud Documents folder (future) |

JSON format:

```json
[
  { "english": "apple", "russian": "яблоко" },
  { "english": "to run", "russian": "бежать" }
]
```

---

## Theme

Colors are defined in [FlashCards/Theme/AppTheme.swift](FlashCards/Theme/AppTheme.swift).

| Token | Light | Dark |
|---|---|---|
| Primary (orange) | `#D97757` | `#D97757` |
| Background | `#FAF9F7` | `#1A1917` |
| Surface | `#FFFFFF` | `#252320` |
| onSurfaceVariant | `#5C5550` | `#B0ABAB` |
| Outline | `#D4CEC8` | `#3D3A36` |

Dark mode is toggled in-app (moon/sun icon in the nav bar). The preference is stored in `AppViewModel.isDarkTheme` and applied via `.preferredColorScheme`.

---

## File Reference

| File | Purpose |
|---|---|
| [FlashCardsApp.swift](FlashCards/FlashCardsApp.swift) | `@main`, `ModelContainer`, `AppViewModel` state |
| [Model/Word.swift](FlashCards/Model/Word.swift) | SwiftData model + `WordJSON` Codable struct |
| [ViewModel/AppViewModel.swift](FlashCards/ViewModel/AppViewModel.swift) | All business logic |
| [Views/HomeView.swift](FlashCards/Views/HomeView.swift) | Landing screen, mode picker, FAB |
| [Views/CardView.swift](FlashCards/Views/CardView.swift) | Flashcard, tap-to-reveal, swipe gesture |
| [Views/AddWordView.swift](FlashCards/Views/AddWordView.swift) | Add-word sheet |
| [Views/WordListView.swift](FlashCards/Views/WordListView.swift) | Word list, search, JSON import |
| [Theme/AppTheme.swift](FlashCards/Theme/AppTheme.swift) | Color palette, light/dark helpers |
| [Resources/words.json](FlashCards/Resources/words.json) | 20 starter words |
