# CampusQuest – Presentation & Viva Preparation Guide (10 Marks)

## Recommended 8-Minute Walkthrough Flow

### 1. Problem & Target Users (~1 min)
- **Who:** First-year university students transitioning to campus life.
- **Problem:** Static orientation handbooks are overwhelming and lack feedback, so students miss deadlines (add/drop windows, medical certificate rules, library policies, placement clinics).
- **Solution:** **CampusQuest** turns orientation into short survival guides, 3-shield scenario quizzes, progressive `MapKit` zone unlocks, and collectible Passport Stamps.

### 2. Live App Walkthrough (~3–4 min)
1. **Login (`LoginViewController`):** Show validation (empty name / invalid email / short password) -> valid sign-in.
2. **Dashboard (`DashboardViewController`):** Point out Welcome, Rank (*Lost Fresher*), XP `UIProgressView`, summary cards (`0/4` Zones, `0/5` Stamps), and `MKMapView` with locked pins.
3. **Modules (`ModulesViewController`):** Show custom `ModuleTableViewCell`s (`UITableView`) and tap **Library Services**.
4. **Module Details (`ModuleDetailViewController`):** Show the survival guide `UITextView` and live **Senior Insider Tip** fetched via `URLSession` (if testing offline, toggle Wi-Fi off to show the error state + **Retry Loading Tip** button).
5. **Quiz (`QuizViewController`):** Answer 1 question wrong to show the `-1 Shield` feedback and heart icon update (and explain the `UIAlertController` on 0 lives), then complete the quiz.
6. **Results (`ResultsViewController`):** Show `+XP`, unlocked map zone, and Passport Stamp announcement -> tap **Return to Modules**.
7. **Sync Across Tabs:**
   - **Dashboard:** XP, Rank progress bar, `1/4` Zones, and green unlocked pin on `MKMapView`.
   - **Passport (`AchievementsViewController`):** `Library Pass` now shows **Earned** in `UITableView`.
   - **Profile (`ProfileViewController`):** Show Edit/Save validation and switch the **Theme** (`Plum` / `Sage` / `Cobalt`) live using `UISegmentedControl`.

### 3. Technical Explanation (~2 min)
- **Architecture:** MVVM (`Models/`, `ViewModels/`, `Services/`, `Views/`, `Controllers/`). Business logic (validation, scoring, rank thresholds, badge unlocking) lives in ViewModels and `AppStateManager`, keeping ViewControllers focused on UI updates.
- **UI & Navigation:** `Main.storyboard` with Auto Layout + Safe Areas, `UITabBarController` (4 tabs) each wrapped in a `UINavigationController`.
- **Persistence:** `UserDefaults` with `Codable` (`UserProfile`) plus `CampusTheme` raw value.
- **Web Service:** `InsiderTipService` using `URLSession.shared.dataTask` + `JSONDecoder` on a GitHub Gist raw JSON endpoint.

### 4. Testing & Reflection (~1 min)
- Tested on two Simulator sizes (iPhone SE & iPhone 16 Pro), offline/retry Web Service states, and persistence across app restarts.
- **Known Limitation:** Local `UserDefaults` storage (single-device) and read-only JSON endpoint.
- **Next Improvement:** Integrate live university SSO and a backend API for dynamic campus events (building toward the broader **UniFlow** vision).

---

## Prepared Answers to Common Viva Questions

1. **Why did you choose these gamification mechanics?**
   - Each mechanic reinforces learning rather than acting as decoration: **3 Accuracy Shields** encourage careful reading of the survival guide; **XP & Ranks** (*Lost Fresher* -> *Block Navigator* -> *Campus Pro*) show cumulative progress; **MapKit Zone Unlocks** tie each module to a real campus location; and **Passport Stamps** (including the master *Campus Explorer* badge) reward full completion.
2. **How is your `UITableView` populated and updated?**
   - `ModulesViewController` and `AchievementsViewController` implement `UITableViewDataSource` (`numberOfRowsInSection`, `cellForRowAt`) using custom `ModuleTableViewCell` and `AchievementTableViewCell` subclasses. In `viewWillAppear`, both controllers call `tableView.reloadData()` so state changes from completing a quiz reflect immediately.
3. **What happens if the Web Service request fails?**
   - `InsiderTipService` checks transport errors, HTTP `200...299` status codes, and `JSONDecoder` errors, returning a typed `InsiderTipError`. `ModuleDetailViewController` stops the `UIActivityIndicatorView`, displays a friendly error message, and reveals the **Retry Loading Tip** button while keeping the survival guide and **Start Survival Quiz** button fully functional.
4. **Where are points/progress calculated and stored?**
   - `QuizViewModel.buildResult()` calculates `earnedPoints` (`correctAnswers * 30`) and `passed` (`percentage >= 60 && livesRemaining > 0`). `AppStateManager.shared.recordQuizResult(_:)` updates `UserProfile` (preventing duplicate XP on re-runs), unlocks matching `Achievement` stamps, and persists the `Codable` `UserProfile` to `UserDefaults`.
5. **How did you make the interface accessible and usable?**
   - Used Auto Layout with Safe Areas, `UIScrollView`/`UITextView` padding, readable contrast across all 3 `CampusTheme` palettes (including Dark Mode support), `accessibilityLabel`s on key inputs/buttons/cells/progress bars, and non-color status indicators (text pills `"Completed"`/`"Explore"`, `"Earned"`/`"Locked"`, and distinct SF Symbols).
6. **What would you improve with another week of development?**
   - Add unit tests (`XCTest`) for `AuthViewModel` and `QuizViewModel`, expand each module with interactive campus building directions in `MapKit`, and add a daily challenge streak mechanic.
