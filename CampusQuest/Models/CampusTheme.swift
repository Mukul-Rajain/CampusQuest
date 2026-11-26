//
//  CampusTheme.swift
//  Uniflow (CampusQuest)
//

import UIKit

enum CampusTheme: Int, CaseIterable {
    case plumLime = 0
    case sageTerracotta = 1
    case cobaltMango = 2

    private static let storageKey = "campusquest_selected_theme_v1"

    static var current: CampusTheme {
        get {
            let saved = UserDefaults.standard.integer(forKey: storageKey)
            return CampusTheme(rawValue: saved) ?? .plumLime
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: storageKey)
        }
    }

    var title: String {
        switch self {
        case .plumLime: return "Plum"
        case .sageTerracotta: return "Sage"
        case .cobaltMango: return "Cobalt"
        }
    }

    var primaryColor: UIColor {
        switch self {
        case .plumLime:
            // Deep Plum
            return UIColor(red: 0.42, green: 0.13, blue: 0.66, alpha: 1.0)
        case .sageTerracotta:
            // Botanical Sage
            return UIColor(red: 0.29, green: 0.49, blue: 0.35, alpha: 1.0)
        case .cobaltMango:
            // Electric Cobalt
            return UIColor(red: 0.11, green: 0.31, blue: 0.85, alpha: 1.0)
        }
    }

    var secondaryColor: UIColor {
        switch self {
        case .plumLime:
            // Crisp Lime
            return UIColor(red: 0.40, green: 0.64, blue: 0.05, alpha: 1.0)
        case .sageTerracotta:
            // Warm Terracotta
            return UIColor(red: 0.78, green: 0.35, blue: 0.20, alpha: 1.0)
        case .cobaltMango:
            // Vibrant Mango
            return UIColor(red: 0.92, green: 0.55, blue: 0.04, alpha: 1.0)
        }
    }

    var canvasBackgroundColor: UIColor {
        return UIColor { traitCollection in
            if traitCollection.userInterfaceStyle == .dark {
                switch self {
                case .plumLime:
                    // Deep Obsidian Black
                    return UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1.0)
                case .sageTerracotta, .cobaltMango:
                    return .systemGroupedBackground
                }
            }
            switch self {
            case .plumLime:
                // Soft Charcoal-Plum Tint (keeps dark text legible)
                return UIColor(red: 0.94, green: 0.93, blue: 0.96, alpha: 1.0)
            case .sageTerracotta:
                // Warm Ivory
                return UIColor(red: 0.98, green: 0.96, blue: 0.93, alpha: 1.0)
            case .cobaltMango:
                // Cool Stone
                return UIColor(red: 0.94, green: 0.94, blue: 0.92, alpha: 1.0)
            }
        }
    }

    static func apply(to window: UIWindow?) {
        let primary = CampusTheme.current.primaryColor

        UINavigationBar.appearance().tintColor = primary
        UITabBar.appearance().tintColor = primary

        guard let window = window else { return }
        window.tintColor = primary

        if let tabBarController = window.rootViewController as? UITabBarController {
            tabBarController.tabBar.tintColor = primary
            tabBarController.viewControllers?.forEach { vc in
                if let nav = vc as? UINavigationController {
                    nav.navigationBar.tintColor = primary
                }
            }
        }
    }
}
