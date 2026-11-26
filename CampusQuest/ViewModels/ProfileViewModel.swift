//
//  ProfileViewModel.swift
//  Uniflow (CampusQuest)
//

import Foundation

final class ProfileViewModel {

    private var user: UserProfile? {
        return AppStateManager.shared.currentUser
    }

    var name: String {
        return user?.name ?? ""
    }

    var email: String {
        return user?.email ?? ""
    }

    var rankText: String {
        return user?.campusRank ?? "Lost Fresher"
    }

    var xpText: String {
        return "\(user?.totalXP ?? 0) XP"
    }

    var completedModulesText: String {
        let count = user?.completedModuleIDs.count ?? 0
        let total = AppStateManager.shared.modules.count
        return "\(count) of \(total) Modules"
    }

    var stampsEarnedText: String {
        let count = user?.unlockedAchievementIDs.count ?? 0
        let total = AppStateManager.shared.achievements.count
        return "\(count) of \(total) Stamps"
    }

    func validateAndSave(name: String?, email: String?) -> String? {
        let trimmedName = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = (email ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedName.count >= 2 else {
            return "Name must be at least 2 characters."
        }

        let emailParts = trimmedEmail.split(separator: "@")
        guard emailParts.count == 2,
              !emailParts[0].isEmpty,
              emailParts[1].contains(".") else {
            return "Please enter a valid email address."
        }

        AppStateManager.shared.updateProfile(name: trimmedName, email: trimmedEmail)
        return nil
    }

    func signOut() {
        AppStateManager.shared.signOut()
    }
}
