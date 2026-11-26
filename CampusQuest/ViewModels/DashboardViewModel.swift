//
//  DashboardViewModel.swift
//  Uniflow (CampusQuest)
//

import Foundation
import MapKit

final class CampusZoneAnnotation: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let title: String?
    let subtitle: String?
    let moduleID: String
    let isUnlocked: Bool

    init(module: CampusModule, isUnlocked: Bool) {
        self.coordinate = CLLocationCoordinate2D(latitude: module.latitude, longitude: module.longitude)
        self.title = module.title
        self.subtitle = isUnlocked ? "Unlocked Zone" : "Locked — Pass Quiz to Unlock"
        self.moduleID = module.id
        self.isUnlocked = isUnlocked
        super.init()
    }
}

final class DashboardViewModel {

    private var user: UserProfile? {
        return AppStateManager.shared.currentUser
    }

    var welcomeText: String {
        let name = user?.name ?? "Explorer"
        return "Welcome, \(name)!"
    }

    var rankText: String {
        return "Rank: \(user?.campusRank ?? "Lost Fresher")"
    }

    var xpText: String {
        let xp = user?.totalXP ?? 0
        return "\(xp) XP"
    }

    var xpProgress: Float {
        return user?.progressToNextRank ?? 0.0
    }

    var completedModulesText: String {
        let completed = user?.completedModuleIDs.count ?? 0
        let total = AppStateManager.shared.modules.count
        return "\(completed)/\(total)"
    }

    var badgesCountText: String {
        let unlocked = user?.unlockedAchievementIDs.count ?? 0
        let total = AppStateManager.shared.achievements.count
        return "\(unlocked)/\(total)"
    }

    var mapAnnotations: [CampusZoneAnnotation] {
        return AppStateManager.shared.modules.map { module in
            let unlocked = AppStateManager.shared.isModuleCompleted(module.id)
            return CampusZoneAnnotation(module: module, isUnlocked: unlocked)
        }
    }

    var defaultMapRegion: MKCoordinateRegion {
        let center = CLLocationCoordinate2D(latitude: 37.4280, longitude: -122.1693)
        let span = MKCoordinateSpan(latitudeDelta: 0.008, longitudeDelta: 0.008)
        return MKCoordinateRegion(center: center, span: span)
    }
}
