//
//  MProfileViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 2/11/2565 BE.
//

import UIKit
import SwiftLoader

class MProfileViewController: UIViewController {
    
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var profileImageView: UIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()

        profileImageView.layer.cornerRadius = profileImageView.frame.width/2
        userNameLabel.text = "Manager"
        emailLabel.text = "\(UserDefaults.standard.string(forKey: K.UserDefaultKeys.email))"
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    @IBAction func clickedLogOut(_ sender: Any) {
        
        let message = "You are going to log out Manager account of Hunter Poké"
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
