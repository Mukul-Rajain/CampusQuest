# CampusQuest (Uniflow) – iOS Campus Knowledge & Exploration App

**CampusQuest** is a native iOS application built with **Swift**, **UIKit**, **Storyboards**, **Auto Layout**, **MVVM**, **MapKit**, **UserDefaults**, and **URLSession**. It helps first-year university students master campus services, academic regulations, career placement workflows, and student activities through bite-sized survival guides, scenario-based quizzes, and a 4-mechanic gamification loop.

---

## Project Details
- **Course Deliverable:** Individual Project – GamifyLearn (iOS Gamification-Based Learning App)
- **Author:** Mukul Rajain
- **Bundle Identifier:** `bud.CampusQuest`
- **Tested Environment:** Xcode 27.2, Swift 5, iOS Simulator (iPhone SE & iPhone 16 Pro)
- **Third-Party Dependencies:** None (100% Apple native frameworks: `UIKit`, `Foundation`, `MapKit`)

---

## Architecture & Folder Structure
```text
CampusQuest/
├── AppDelegate.swift                 # Global navigation & tab bar appearance
├── SceneDelegate.swift               # Window root routing (Login vs MainTabBarController)
├── Base.lproj/Main.storyboard        # 8 scenes, 4-tab UITabBarController, Auto Layout
├── Info.plist                        # App configuration
├── Models/
│   ├── CampusModels.swift            # UserProfile, CampusModule, QuizQuestion, QuizResult, Achievement, InsiderTip
│   ├── AppStateManager.swift         # Singleton state, seeded modules/badges, UserDefaults persistence
│   └── CampusTheme.swift             # 3 live color palettes (Plum, Sage, Cobalt)
├── ViewModels/
│   ├── AuthViewModel.swift           # Login/registration input validation
│   ├── DashboardViewModel.swift      # XP, Rank, summary stats, MKAnnotation mapping
│   ├── QuizViewModel.swift           # 3-shield quiz state, scoring, pass/fail logic
│   └── ProfileViewModel.swift        # Profile editing validation & sign-out
├── Services/
│   └── InsiderTipService.swift       # URLSession + JSONDecoder Web Service client
├── Views/
│   ├── ModuleTableViewCell.swift     # Custom UITableViewCell for campus modules
│   └── AchievementTableViewCell.swift# Custom UITableViewCell for Digital Campus Passport
└── Controllers/
    ├── LoginViewController.swift
    ├── DashboardViewController.swift
    ├── ModulesViewController.swift
    ├── ModuleDetailViewController.swift
    ├── QuizViewController.swift
    ├── ResultsViewController.swift
    ├── AchievementsViewController.swift
    └── ProfileViewController.swift
```

---

## Setup & Running Instructions
1. Open `CampusQuest.xcodeproj` in Xcode (Xcode 16+ / 27.2 recommended).
2. Select an iOS Simulator target (e.g., **iPhone 16 Pro** or **iPhone SE**).
3. Press **`Cmd + R`** to build and run.
4. No CocoaPods or Swift Package Manager installation is required.

---

## Web Service Integration (`URLSession` + JSON)
- **Endpoint:** `https://gist.githubusercontent.com/Mukul-Rajain/653e15265bfc3aa31b147df6db7940c8/raw`
- **Payload Format:** JSON array of `InsiderTip` objects (`moduleId`, `tipTitle`, `tipBody`) for `mod_library`, `mod_academic`, `mod_placement`, and `mod_activities`.
- **States Handled in `ModuleDetailViewController`:**
  - **Loading:** Displays `UIActivityIndicatorView` and status text.
  - **Success:** Renders the fetched Senior Insider Tip card.
  - **Failure / Offline:** Displays a user-friendly error message and a **Retry Loading Tip** button while keeping the survival guide and quiz fully usable.

---

## Known Limitations
- Campus map coordinates in `AppStateManager.swift` use sample university quad coordinates for demonstration.
- User accounts and progress are stored locally on-device via `UserDefaults` rather than a remote authentication server.
- The Senior Insider Tips endpoint is read-only static JSON hosted on GitHub Gist.

---

## External Assets & Acknowledgements
- **Icons:** Apple **SF Symbols** (`graduationcap.fill`, `map.fill`, `book.fill`, `rosette`, `person.crop.circle.fill`, `books.vertical.fill`, `doc.text.magnifyingglass`, `briefcase.fill`, `figure.run`, `heart.fill`, `checkmark.seal.fill`, `lock.fill`, `crown.fill`, etc.).
- **Frameworks:** Apple `UIKit`, `Foundation`, `MapKit`.
- **AI Assistance:** Antigravity AI coding assistant used for code structuring, Storyboard Auto Layout verification, and report drafting support (all code verified, built, and tested in Xcode).
