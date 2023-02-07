//
//  RMImportActionViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 19/10/2565 BE.
//

import UIKit
import LGButton

class RMImportActionViewController: UIViewController {
    
    @IBOutlet weak var recordButton: LGButton!

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    
    
    @IBAction func tappedRecord(_ sender: LGButton) {
        sender.isLoading = true
    }
    
    @IBAction func tappedBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

