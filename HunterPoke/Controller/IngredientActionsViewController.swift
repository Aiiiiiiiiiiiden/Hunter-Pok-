//
//  IngredientActionsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 13/6/2565 BE.
//

import UIKit

class IngredientActionsViewController: UIViewController {
    
    @IBOutlet var backgroundView: UIView!
    @IBOutlet weak var ingredientImageView: UIImageView!
    @IBOutlet weak var ingredientName: UILabel!
    @IBOutlet weak var averageYieldLabel: UILabel!
//    @IBOutlet weak var seeDetailsButton: UIButton!
//    @IBOutlet weak var importButton: UIButton!
//    @IBOutlet weak var exportButton: UIButton!
//    @IBOutlet weak var preparationButton: UIButton!
//    @IBOutlet weak var endingBalanceButton: UIButton
    
    var navigationDelegate: NavigationDelegate!

    override func viewDidLoad() {
        super.viewDidLoad()

        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(touchesBackgroundView(_:)))
        backgroundView.addGestureRecognizer(tapGestureRecognizer)
    }
    
    @IBAction func dismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }

    @objc func touchesBackgroundView(_ sender: Any) {
        self.dismiss(animated: true)
    }

}
