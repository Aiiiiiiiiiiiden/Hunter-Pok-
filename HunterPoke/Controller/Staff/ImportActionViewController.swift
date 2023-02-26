//
//  ImportActionViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 19/10/2565 BE.
//

import UIKit
import LGButton

class ImportActionViewController: UIViewController {
    
    @IBOutlet weak var actionTitle: UILabel!
    @IBOutlet weak var recordButton: LGButton!
    
    static let identifier = "importActionScene"
    
    lazy var ingredientType: IngredientType = .RawMaterial

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    private func setupView() {
        actionTitle.text = ingredientType == .RawMaterial ? "Import (Raw Material)" : "Import (Preparation)"
    }
    
    @IBAction func tappedRecord(_ sender: LGButton) {
        sender.isLoading = true
    }
    
    @IBAction func tappedBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

