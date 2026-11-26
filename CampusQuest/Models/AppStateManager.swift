//
//  AppStateManager.swift
//  Uniflow (CampusQuest)
//

import Foundation

final class AppStateManager {

    static let shared = AppStateManager()

    private let profileStorageKey = "campusquest_user_profile_v1"
    private let loggedInStorageKey = "campusquest_is_logged_in_v1"

    private(set) var currentUser: UserProfile?
    private(set) var isLoggedIn: Bool = false

    let modules: [CampusModule]
    let achievements: [Achievement]

    private init() {
        self.modules = AppStateManager.seedModules()
        self.achievements = AppStateManager.seedAchievements()
        self.loadState()
    }

    // MARK: - Authentication & Profile

    func login(name: String, email: String) {
        if var existing = loadStoredProfile(), existing.email.lowercased() == email.lowercased() {
            existing.name = name
            currentUser = existing
        } else {
            currentUser = UserProfile(
                name: name,
                email: email,
                totalXP: 0,
                completedModuleIDs: [],
                unlockedAchievementIDs: []
            )
        }
        isLoggedIn = true
        saveState()
    }

    func updateProfile(name: String, email: String) {
        guard var user = currentUser else { return }
        user.name = name
        user.email = email
        currentUser = user
        saveState()
    }

    func signOut() {
        isLoggedIn = false
        UserDefaults.standard.set(false, forKey: loggedInStorageKey)
    }

    // MARK: - Progress & Gamification

    func isModuleCompleted(_ moduleID: String) -> Bool {
        return currentUser?.completedModuleIDs.contains(moduleID) ?? false
    }

    func isAchievementUnlocked(_ achievementID: String) -> Bool {
        return currentUser?.unlockedAchievementIDs.contains(achievementID) ?? false
    }

    func recordQuizResult(_ result: QuizResult) -> (newlyUnlockedModule: Bool, newlyUnlockedAchievements: [Achievement]) {
        guard result.passed, var user = currentUser else {
            return (false, [])
        }

        var newlyUnlockedModule = false
        var newlyUnlockedAchievements: [Achievement] = []

        if !user.completedModuleIDs.contains(result.moduleID) {
            user.completedModuleIDs.append(result.moduleID)
            user.totalXP += result.earnedPoints
            newlyUnlockedModule = true
        }

        // Check module-specific passport stamps
        for achievement in achievements {
            if let reqModuleID = achievement.requiredModuleID,
               reqModuleID == result.moduleID,
               !user.unlockedAchievementIDs.contains(achievement.id) {
                user.unlockedAchievementIDs.append(achievement.id)
                newlyUnlockedAchievements.append(achievement)
            }
        }

        // Check master Campus Explorer badge
        let allModuleIDs = Set(modules.map { $0.id })
        let completedSet = Set(user.completedModuleIDs)
        if allModuleIDs.isSubset(of: completedSet) {
            if let masterBadge = achievements.first(where: { $0.requiredModuleID == nil }),
               !user.unlockedAchievementIDs.contains(masterBadge.id) {
                user.unlockedAchievementIDs.append(masterBadge.id)
                newlyUnlockedAchievements.append(masterBadge)
            }
        }

        currentUser = user
        saveState()
        return (newlyUnlockedModule, newlyUnlockedAchievements)
    }

    // MARK: - Persistence (UserDefaults + Codable)

    private func saveState() {
        UserDefaults.standard.set(isLoggedIn, forKey: loggedInStorageKey)
        if let user = currentUser, let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: profileStorageKey)
        }
    }

    private func loadState() {
        isLoggedIn = UserDefaults.standard.bool(forKey: loggedInStorageKey)
        currentUser = loadStoredProfile()
        if currentUser == nil {
            isLoggedIn = false
        }
    }

    private func loadStoredProfile() -> UserProfile? {
        guard let data = UserDefaults.standard.data(forKey: profileStorageKey) else {
            return nil
        }
        return try? JSONDecoder().decode(UserProfile.self, from: data)
    }

    // MARK: - Seed Data

    private static func seedModules() -> [CampusModule] {
        return [
            CampusModule(
                id: "mod_library",
                title: "Library Services",
                summary: "Borrowing limits, quiet study zones, and digital journal access.",
                guideText: """
                Central Library Survival Guide

                • Hours: Open Mon–Sat 8:00 AM to 10:00 PM (extended to midnight during exam weeks).
                • Student ID Card: Your physical or digital Student ID is required at the entry turnstile and self-checkout kiosks.
                • Borrowing Limits: Undergraduates can borrow up to 6 books for 14 days. You can renew once online if no hold is placed.
                • Study Zones: Ground Floor is for collaborative group work; Floors 2 and 3 are strictly silent zones.
                • Digital Access: Connect to the campus Wi-Fi or library VPN to download IEEE, ACM, and Springer papers for free.
                """,
                iconName: "books.vertical.fill",
                latitude: 37.4275,
                longitude: -122.1697,
                questions: [
                    QuizQuestion(
                        id: "lib_q1",
                        scenarioText: "You need a silent desk to study for tomorrow's midterm, and your friend wants to discuss slides aloud. Where should you go?",
                        options: [
                            "Ground Floor collaborative zone",
                            "Floor 3 silent reading hall",
                            "Book checkout counter"
                        ],
                        correctOptionIndex: 0,
                        explanation: "The Ground Floor is designated for group discussion, while Floors 2 and 3 are strictly silent zones."
                    ),
                    QuizQuestion(
                        id: "lib_q2",
                        scenarioText: "You lost your Student ID card right before entering the library to borrow a textbook. What should you do?",
                        options: [
                            "Use a friend's ID card at the kiosk",
                            "Visit the Student Services desk for a temporary pass",
                            "Take the book without scanning it"
                        ],
                        correctOptionIndex: 1,
                        explanation: "Never share IDs or remove un-checked-out books; Student Services issues a temporary access pass."
                    ),
                    QuizQuestion(
                        id: "lib_q3",
                        scenarioText: "Your 14-day book loan expires tomorrow, and you still need it for an assignment. What is the fastest option?",
                        options: [
                            "Renew once online via the library portal",
                            "Keep it and pay the late fine",
                            "Return it and wait 7 days"
                        ],
                        correctOptionIndex: 0,
                        explanation: "Books with no active holds can be renewed once online before the due date."
                    )
                ]
            ),
            CampusModule(
                id: "mod_academic",
                title: "Academic Regulations",
                summary: "Attendance rules, credit requirements, and exam conduct.",
                guideText: """
                Academic Regulations Survival Guide

                • Minimum Attendance: Maintain at least 75% attendance in every registered course to remain eligible for final exams.
                • Medical Leaves: Submit medical certificates to the Academic Office within 5 working days of returning to class.
                • Add/Drop Window: Course changes are permitted only during the first 2 weeks of the semester without penalty.
                • Exam Hall Rules: Arrive 15 minutes early. Smartwatches and phones must be switched off and stored in your bag.
                • Academic Integrity: Always cite sources properly—plagiarism in assignments results in zero credit and disciplinary review.
                """,
                iconName: "doc.text.magnifyingglass",
                latitude: 37.4288,
                longitude: -122.1712,
                questions: [
                    QuizQuestion(
                        id: "aca_q1",
                        scenarioText: "You were sick with a fever for 4 days and missed labs. When must you submit your medical certificate to the Academic Office?",
                        options: [
                            "At the end of the semester",
                            "Within 5 working days of returning",
                            "Only if the professor asks"
                        ],
                        correctOptionIndex: 1,
                        explanation: "Medical documentation must be submitted within 5 working days of returning so attendance can be adjusted."
                    ),
                    QuizQuestion(
                        id: "aca_q2",
                        scenarioText: "You realize in Week 1 that an elective clashes with your core lab. What should you do?",
                        options: [
                            "Drop or swap it during the 2-week Add/Drop window",
                            "Stop attending and ignore it",
                            "Wait until final exams to drop"
                        ],
                        correctOptionIndex: 0,
                        explanation: "The Add/Drop window in the first 2 weeks lets you adjust courses without academic or fee penalties."
                    ),
                    QuizQuestion(
                        id: "aca_q3",
                        scenarioText: "You are about to enter the final exam hall wearing a smartwatch. What is the correct action?",
                        options: [
                            "Keep it on airplane mode on your wrist",
                            "Switch it off and store it inside your bag",
                            "Leave it on the desk face-down"
                        ],
                        correctOptionIndex: 1,
                        explanation: "Smartwatches and phones are prohibited on your person or desk during exams and must be stored in your bag."
                    )
                ]
            ),
            CampusModule(
                id: "mod_placement",
                title: "Placement Cell",
                summary: "Internships, resume reviews, and career fair preparation.",
                guideText: """
                Placement & Career Cell Survival Guide

                • Registration: Create your Placement Portal profile by Semester 3 to receive internship alerts.
                • Resume Clinics: Book a 20-minute 1-on-1 review every Tuesday and Thursday afternoon at Block C, Room 204.
                • Mock Interviews: Technical and HR mock sessions open 3 weeks before the annual Career Fair.
                • Dress Code: Formal or smart-business attire is mandatory for all on-campus recruiter interviews.
                • Offer Policy: Accepting a full-time offer updates your portal status automatically—check eligibility rules before applying to additional tiers.
                """,
                iconName: "briefcase.fill",
                latitude: 37.4264,
                longitude: -122.1678,
                questions: [
                    QuizQuestion(
                        id: "pla_q1",
                        scenarioText: "You want feedback on your first internship resume before the Career Fair. Where should you go?",
                        options: [
                            "Block C, Room 204 Resume Clinic",
                            "The Main Cafeteria notice board",
                            "Library silent floor"
                        ],
                        correctOptionIndex: 0,
                        explanation: "The Placement Cell hosts 1-on-1 Resume Clinics every Tuesday and Thursday at Block C, Room 204."
                    ),
                    QuizQuestion(
                        id: "pla_q2",
                        scenarioText: "You have an on-campus recruiter interview tomorrow morning. What should you wear?",
                        options: [
                            "Hoodie and sneakers",
                            "Formal or smart-business attire",
                            "Gym clothes"
                        ],
                        correctOptionIndex: 1,
                        explanation: "Formal or smart-business attire is mandatory for all on-campus recruiter interviews."
                    ),
                    QuizQuestion(
                        id: "pla_q3",
                        scenarioText: "When do technical and HR mock interview slots open?",
                        options: [
                            "The morning of the Career Fair",
                            "3 weeks before the annual Career Fair",
                            "Only after graduation"
                        ],
                        correctOptionIndex: 1,
                        explanation: "Mock interview slots open 3 weeks ahead of the Career Fair so students have time to polish weak areas."
                    )
                ]
            ),
            CampusModule(
                id: "mod_activities",
                title: "Student Activities",
                summary: "Clubs, sports complex access, and campus events.",
                guideText: """
                Student Activities & Wellness Guide

                • Club Fair: Held in the Main Quad during Week 2—every student can join up to 3 active clubs.
                • Sports Complex: Gym and indoor courts are free with your Student ID from 6:00 AM to 9:00 PM.
                • Event Passes: Register for hackathons, cultural fests, and workshops via the Student Hub to earn co-curricular credits.
                • Counseling & Wellness: Confidential student wellness support is available weekdays at the Health Annex.
                • Lost & Found: Unclaimed items from lecture halls are held at the Security Gatehouse for 30 days.
                """,
                iconName: "figure.run",
                latitude: 37.4295,
                longitude: -122.1684,
                questions: [
                    QuizQuestion(
                        id: "act_q1",
                        scenarioText: "You left your umbrella and notebook in Lecture Hall B after class. Where should you check first?",
                        options: [
                            "Security Gatehouse Lost & Found",
                            "Placement Cell",
                            "Academic Registrar"
                        ],
                        correctOptionIndex: 0,
                        explanation: "Lost & Found items from lecture halls are logged and held at the Security Gatehouse for 30 days."
                    ),
                    QuizQuestion(
                        id: "act_q2",
                        scenarioText: "You want to use the campus badminton court after 5:00 PM. What do you need to bring?",
                        options: [
                            "A separate paid gym membership",
                            "Your Student ID card",
                            "A signed letter from your Dean"
                        ],
                        correctOptionIndex: 1,
                        explanation: "The Sports Complex is free for enrolled students with a valid Student ID from 6:00 AM to 9:00 PM."
                    ),
                    QuizQuestion(
                        id: "act_q3",
                        scenarioText: "When does the campus Club Fair take place each semester?",
                        options: [
                            "During Week 2 in the Main Quad",
                            "During final exam week",
                            "Only in summer break"
                        ],
                        correctOptionIndex: 0,
                        explanation: "The Club Fair happens in Week 2 in the Main Quad so freshers can explore and sign up early."
                    )
                ]
            )
        ]
    }

    private static func seedAchievements() -> [Achievement] {
        return [
            Achievement(
                id: "ach_library",
                title: "Library Pass",
                requirement: "Pass the Library Services survival quiz.",
                badgeIcon: "book.closed.fill",
                requiredModuleID: "mod_library"
            ),
            Achievement(
                id: "ach_academic",
                title: "Rulebook Key",
                requirement: "Pass the Academic Regulations survival quiz.",
                badgeIcon: "key.fill",
                requiredModuleID: "mod_academic"
            ),
            Achievement(
                id: "ach_placement",
                title: "Career Compass",
                requirement: "Pass the Placement Cell survival quiz.",
                badgeIcon: "safari.fill",
                requiredModuleID: "mod_placement"
            ),
            Achievement(
                id: "ach_activities",
                title: "Club Spirit",
                requirement: "Pass the Student Activities survival quiz.",
                badgeIcon: "star.circle.fill",
                requiredModuleID: "mod_activities"
            ),
            Achievement(
                id: "ach_explorer",
                title: "Campus Explorer",
                requirement: "Complete all 4 campus survival modules.",
                badgeIcon: "crown.fill",
                requiredModuleID: nil
            )
        ]
    }
}
