//
//  SceneDelegate.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 13/5/2565 BE.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        window = UIWindow(windowScene: windowScene)
        
        if RealmManager.shared.app.currentUser != nil,
           let _ = UserDefaults.standard.string(forKey: K.UserDefaultKeys.email),
           let partition = UserDefaults.standard.string(forKey: K.UserDefaultKeys.partition) {
            
            RealmManager.shared.setDefaultConfig(partition: PartitionRole(rawValue: partition)!)

            if PartitionRole(rawValue: partition) == .manager {
                print("Manager Storyboard.")
                let storyboard = UIStoryboard(name: "Manager", bundle: nil)
                let managerTabBarVC = storyboard.instantiateViewController(withIdentifier: "managerTabBarScene") as! UITabBarController
                window?.rootViewController = managerTabBarVC
            } else {
                print("Staff Storyboard.")
                let storyboard = UIStoryboard(name: "Staff", bundle: nil)
                let staffTabBarVC = storyboard.instantiateViewController(withIdentifier: "staffTabBarScene") as! UITabBarController
                window?.rootViewController = staffTabBarVC
            }
        } else {
            let storyboard = UIStoryboard(name: "Staff", bundle: nil)
            let signinVC = storyboard.instantiateViewController(withIdentifier: "signInScene") as! SignInViewController

            window?.rootViewController = signinVC
        }

        window?.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

