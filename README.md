# 🐍 Snakes & Ladders — iOS 26 Edition

> Built with **Xcode 26** · **Swift 6** · **SwiftUI** · **iOS 26.0+**

---

## ✨ iOS 26 Exclusive Features Used

| Feature | Usage |
|---|---|
| `.glassEffect(in:)` | All cards, buttons, dice, banners — Liquid Glass surfaces |
| `MeshGradient` | Animated mesh backgrounds on Menu & Game screens |
| `@Observable` macro | Replaces `ObservableObject` — Swift 6 observation |
| `@MainActor` class | Strict Swift 6 concurrency on GameModel |
| `presentationBackground(.ultraThinMaterial)` | Winner sheet backdrop |
| SF Symbols 7 | `dice.fill`, `gamecontroller.fill`, `trophy.fill`, `mappin.circle.fill` |
| Swift 6.0 | `SWIFT_VERSION = 6.0` in build settings |
| Deployment Target | `IPHONEOS_DEPLOYMENT_TARGET = 26.0` |

---

## 🎮 Game Features

- **100-square board** (10×10) with Boustrophedon numbering
- **1–4 Players** with colored circle tokens
- **11 Snakes 🐍** — drawn with Canvas curves, coloured eyes
- **9 Ladders 🪜** — drawn as dual-rail shapes with rungs
- **Animated dice** rolling + step-by-step token movement
- **Exact 100 = Win** · Overshoot = Skip turn
- **Player stats** — moves, snake bites, ladder climbs
- **Confetti** winner celebration
- **Dark theme** throughout

---

## 🚀 Setup

### Requirements
- **macOS 26** (Sequoia 26) or later
- **Xcode 26** (beta) — for iOS 26 SDK
- **iOS 26 Simulator** or physical device on iOS 26

### Steps
```bash
1. Unzip SnakesAndLaddersApp_iOS26.zip
2. Open SnakesAndLaddersApp/SnakesAndLadders.xcodeproj in Xcode 26
3. Select "iPhone 16" (iOS 26 simulator)
4. Press ▶  (Cmd+R)
```

> ⚠️ **Note:** `.glassEffect()` and `MeshGradient` require iOS 26 SDK.
> The project will NOT compile on Xcode 15 or earlier.

---

## 📂 File Structure

```
SnakesAndLaddersApp/
├── SnakesAndLadders.xcodeproj/
│   └── project.pbxproj          ← iOS 26 / Swift 6 config
└── SnakesAndLadders/
    ├── SnakesAndLaddersApp.swift ← @main entry
    ├── ContentView.swift         ← Root + phase routing
    ├── GameModel.swift           ← @Observable @MainActor model
    ├── BoardHelper.swift         ← Grid math, colors, positions
    ├── BoardView.swift           ← Board + Canvas snakes/ladders + tokens
    ├── GameComponents.swift      ← Dice, score cards, banner, confetti
    ├── GameView.swift            ← Game screen + winner sheet
    ├── MenuView.swift            ← Home screen
    └── Assets.xcassets/
```

---

## 🐍 Snakes · 🪜 Ladders

**Snakes (head → tail)**
99→21, 91→68, 87→24, 74→53, 64→18, 62→19, 56→9, 49→11, 47→26, 35→8, 28→5

**Ladders (bottom → top)**
4→14, 9→31, 20→38, 28→84, 40→59, 51→67, 63→81, 71→91, 80→99

---

Built with ❤️ using **iOS 26 Liquid Glass design language** | Swift 6 | SwiftUI
