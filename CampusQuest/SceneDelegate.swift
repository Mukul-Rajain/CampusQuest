//
//  SceneDelegate.swift
//  Uniflow (CampusQuest)
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let rootIdentifier = AppStateManager.shared.isLoggedIn ? "MainTabBarController" : "LoginViewController"
        let rootVC = storyboard.instantiateViewController(withIdentifier: rootIdentifier)

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = rootVC
        self.window = window
        CampusTheme.apply(to: window)
        window.makeKeyAndVisible()
    }
}
