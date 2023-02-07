//
//  ViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 13/5/2565 BE.
//

import UIKit
import RealmSwift
import LGButton

class SignInViewController: UIViewController {
    
    @IBOutlet weak var userNameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var blurView: UIVisualEffectView!
    @IBOutlet weak var loginButton: LGButton!
    
    var currentUser: HunterUser!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//            uploadUsers()
//            uploadBranches()
        
        blurView.roundCorners(corners: [.topLeft, .topRight, .bottomLeft, .bottomRight], radius: 20)
        blurView.backgroundColor = UIColor(white: 0.0, alpha: 0.0)
        let blur = UIBlurEffect(style: .prominent)
        blurView.effect = blur
        
        
    }
    
    func uploadUsers() {
        Task {
            do {
                var app = App(id: "application-0-lairk")
                let credentials = Credentials.anonymous
                let anonUser = try await app.login(credentials: credentials)
                let syncedConfig = anonUser.configuration(partitionValue: PartitionRole.general.rawValue, cancelAsyncOpenOnNonFatalErrors: true)
                let syncedRealm = try await Realm(configuration: syncedConfig)
                
                try syncedRealm.write {
                    let emquartierUser = HunterUser(email: "hunter-emquartier@gmail.com", partition: "General", role: PartitionRole.emquartier.rawValue)
                    let commonsUser = HunterUser(email: "hunter-commons@gmail.com", partition: "General", role: PartitionRole.commons.rawValue)
                    let managerUser = HunterUser(email: "hunter-manager@gmail.com", partition: "General", role: PartitionRole.manager.rawValue)
                    
                    syncedRealm.add([emquartierUser, commonsUser, managerUser])
                }
            }
        }
    }
    
    func uploadBranches() {
        Task {
            do {
                var app = App(id: "application-0-lairk")
                let credentials = Credentials.anonymous
                let anonUser = try await app.login(credentials: credentials)
                let syncedConfig = anonUser.configuration(partitionValue: PartitionRole.general.rawValue, cancelAsyncOpenOnNonFatalErrors: true)
                let syncedRealm = try await Realm(configuration: syncedConfig)
                
                try syncedRealm.write {
                    let emquartierBranch = Branch(name: PartitionRole.emquartier.rawValue)
                    let commonsBranch = Branch(name: PartitionRole.commons.rawValue)
                    syncedRealm.add([emquartierBranch, commonsBranch])
                }
                
                
                
            }
        }
    }
    
//    func uploadUser() {
//
//    }
//
//    func upload() {
//        Task.init {
//            do {
//                let app = App(id: "application-1-qjcky")
//                let user = try await app.login(credentials: Credentials.anonymous)
//                let syncedConfig = user.configuration(partitionValue: "general", cancelAsyncOpenOnNonFatalErrors: true)
//                self.syncedRealm = try await Realm(configuration: syncedConfig, downloadBeforeOpen: .never)
//
////                print("SyncedRealm: \(syncedRealm.configuration.fileURL)")
////                if let session = syncedRealm.syncSession {
////                    print("SyncedRealm.SyncSession is not nil.")
////                    session.resume()
////                }
//                print("SyncedRealm URL: ")
//                print(syncedRealm.configuration.fileURL)
//                syncedRealm.autorefresh = true
//
//                let newHunterUser = HunterUser(email: "branch-emquartier@gmail.com", partition: Role.emquartier.rawValue)
//                try syncedRealm.write({
//                    syncedRealm.add(newHunterUser)
//                    syncedRealm.add(newHunterUser)
//                    syncedRealm.add(newHunterUser)
//                })
//
//                let mongoClient = user.mongoClient("mongodb-atlas")
//                let mongoDatabase = mongoClient.database(named: "main_restaurant")
//                let hunterUsers = mongoDatabase.collection(withName: "HunterUser")
//
//                let users = syncedRealm.objects(HunterUser.self)
//                guard let usersAsDoc = users as? [Document] else { return }
//                try await hunterUsers.insertMany(usersAsDoc)
//
//            } catch {
//                print("Error uploading to synced realm.")
//                print(error.localizedDescription)
//            }
//        }
//    }
    
    func validateUser(withEmail email: String, password: String) {
        
        
        Task {
            
            // Login
            do {
                let _ = try await RealmManager.shared.login(email: email, password: password)
                let _ = try await RealmManager.shared.initializeAllRealms()
                
                // Initialise with GeneralRealm first
                guard let generalRealm = RealmManager.shared.generalRealm else {
                    fatalError()
                }

                let allUsers = generalRealm.objects(HunterUser.self)
                
                print("All Users: ")
                for user in allUsers { print(user) }
                
                let queryUsers = allUsers.where {
                    $0.email == email
                }
                print("All Query Users: ")
                for queryUser in queryUsers { print(queryUser) }
                
                guard let user = queryUsers.first else {
                    let dismissAlertVC = AlertManager.getDoneAlert(title: "No User found.", message: nil)
                    present(dismissAlertVC, animated: true)
                    return
                }
                
                
                // Initialise with Partition-based Realm
                RealmManager.shared.setDefaultRealm(withPartition: user.role)
                RealmManager.shared.setDefaultConfig(partition: PartitionRole(rawValue: user.role)!)
                saveToUserDefaults(userEmail: user.email, userPartition: user.role, userPassword: password)
                
                // Navigate based on user
                if user.role == PartitionRole.manager.rawValue {
                    
                    let storyboard = UIStoryboard(name: "Manager", bundle: nil)
                    guard let managerTabBarVC = storyboard.instantiateViewController(withIdentifier: "managerTabBarScene") as? UITabBarController else { return }
                    managerTabBarVC.modalPresentationStyle = .fullScreen
                    present(managerTabBarVC, animated: true)
                    
                } else {
                    
                    let storyboard = UIStoryboard(name: "Staff", bundle: nil)
                    let staffTabBarVC = storyboard.instantiateViewController(withIdentifier: "staffTabBarScene") as! UITabBarController
                    staffTabBarVC.modalPresentationStyle = .fullScreen
                    present(staffTabBarVC, animated: true)
                    
                }
            } catch {
                print("Error validating user.")
                print(error.localizedDescription)
                
                openAlert(title: "Cannot sign in.", message: error.localizedDescription, alertStyle: .alert, actionTitles: ["OK"], actionStyles: [.default], actions: [
                    {_ in
                        self.loginButton.isLoading = false
                    }
                ])
            }
            
        }
    }
    
    func saveToUserDefaults(userEmail: String, userPartition: String, userPassword: String) {
        let defaults = UserDefaults.standard
        print("UserDefault userEmail: \(userEmail)")
        print("UserDefault userPartition: \(userPartition)")
        defaults.removeObject(forKey: K.UserDefaultKeys.email)
        defaults.removeObject(forKey: K.UserDefaultKeys.partition)
        defaults.removeObject(forKey: K.UserDefaultKeys.password)
        
        defaults.set(userEmail, forKey: K.UserDefaultKeys.email)
        defaults.set(userPartition, forKey: K.UserDefaultKeys.partition)
        defaults.set(userPassword, forKey: K.UserDefaultKeys.password)
    }
    
    
    
    
    @IBAction func signInClicked(_ sender: LGButton) {
        sender.isLoading = true
        if let username = userNameTextField.text,
            let password = passwordTextField.text {
//            uploadUsers()
//            uploadBranches()
            validateUser(withEmail: username, password: password)
//            validateUser(withEmail: "hunter-manager@gmail.com", password: "manager123")
//            validateUser(withEmail: "hunter-emquartier@gmail.com", password: "emquartier123")
//            validateUser(withEmail: "hunter-commons@gmail.com", password: "commons123")
//            validateUser(withEmail: "hunter-siam@gmail.com", password: "siam123")
            
        } else {
            let doneAlertVC = AlertManager.getDoneAlert(title: "Fill in Username or Password", message: nil)
            present(doneAlertVC, animated: true)
        }
    }
    
    @IBAction func forgotPassword(_ sender: Any) {
//        validateUser(withEmail: "hunter-emquartier@gmail.com", password: "emquartier123")
    }
}

    

class AlertManager {
    static func getDoneAlert(title: String, message: String?) -> UIAlertController {
        let okAction = UIAlertAction(title: "OK", style: .destructive)
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(okAction)
        return alertController
    }
}

