//
//  SceneDelegate.swift
//  MovieCatalog
//
//  Created by Сергей on 09.10.2025.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)

        if let token = KeychainTokenStorage().readToken(), !token.isEmpty {
            window?.rootViewController = MainTabBarController()
        } else {
            let signInVC = SignInViewController()
            let navigationController = UINavigationController(rootViewController: signInVC)
            window?.rootViewController = navigationController
        }
        window?.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) { }

    func sceneDidBecomeActive(_ scene: UIScene) { }

    func sceneWillResignActive(_ scene: UIScene) { }

    func sceneWillEnterForeground(_ scene: UIScene) { }

    func sceneDidEnterBackground(_ scene: UIScene) { }

}
