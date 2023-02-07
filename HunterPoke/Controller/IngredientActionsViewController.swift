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
    @IBOutlet weak var importView: UIView!
//    @IBOutlet weak var exportButton: UIButton!
//    @IBOutlet weak var preparationButton: UIButton!
//    @IBOutlet weak var endingBalanceButton: UIButton!
    
    var navigationDelegate: NavigationDelegate!
    var ingredient: Ingredient!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.ingredientName.text = ingredient.name
        self.ingredientImageView.image = UIImage(data: ingredient.image)!
        
        self.view.layer.cornerRadius = 20
        importView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(navigateToImportRM(_:))))

        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(touchesBackgroundView(_:)))
        if let backgroundView = backgroundView {
            backgroundView.addGestureRecognizer(tapGestureRecognizer)
        }
    }
    
    
    @objc func navigateToImportRM(_ sender: Any) {
        self.performSegue(withIdentifier: "toImportAction", sender: self)
    }
    
    @IBAction func dismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func tappedSeeDetails(_ sender: Any) {
        navigationDelegate.navigateToDetails()
    }

    @objc func touchesBackgroundView(_ sender: Any) {
        self.dismiss(animated: true)
    }

}
