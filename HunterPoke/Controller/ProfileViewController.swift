//
//  ProfileViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 5/11/2565 BE.
//

import UIKit
import SwiftLoader

class ProfileViewController: UIViewController {
    
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()

        profileImageView.layer.cornerRadius = profileImageView.frame.width/2
        userNameLabel.text = "Staff (\(RealmManager.shared.partition!))"
        emailLabel.text = "\(UserDefaults.standard.string(forKey: K.UserDefaultKeys.email)!)"
    }
    

    @IBAction func clickedLogOut(_ sender: Any) {
        
        let message = "You are going to log out Staff (\(RealmManager.shared.partition)) account of Hunter Poké"
        openAlert(title: "Are you sure?", message: message, alertStyle: .alert, actionTitles: ["No", "Yes"], actionStyles: [.cancel, .default], actions: [
            {_ in
                
            }, { _ in
                
                SwiftLoader.show(animated: true)
                
                if RealmManager.shared.app.currentUser != nil {
                    print("User is not nil.")
                    print("All Users: ")
                    print(RealmManager.shared.app.allUsers)
                    
                    RealmManager.shared.app.currentUser!.logOut(completion: { error in
                        if let error = error {
                            print(error.localizedDescription)
                        } else {
                            print("Log out successful.")
                            print("Checking RealmUser: \(RealmManager.shared.app.currentUser)")
                            
                            DispatchQueue.main.async {
                                let storyboard = UIStoryboard(name: "Staff", bundle: nil)
                                let signinVC = storyboard.instantiateViewController(withIdentifier: "signInScene") as! SignInViewController
                                signinVC.modalPresentationStyle = .fullScreen
                                signinVC.modalTransitionStyle = .coverVertical
                                self.present(signinVC, animated: true)
                            }
                            
                        }
                    })
                }
            }
        ])
        
        
    }


}
