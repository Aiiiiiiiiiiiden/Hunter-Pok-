//
//  AddPreparationViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 10/6/2565 BE.
//

import UIKit

class AddPreparationViewController: UIViewController, RecordProtocol {
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func clickedRemove(_sender: CircleButton) {
        dismissRecord()
    }
    
    func dismissRecord() {
        print("Dismiss.")
        self.view.removeFromSuperview()
    }
    
    func saveRecord() {
        print("Saving...")
    }
}
