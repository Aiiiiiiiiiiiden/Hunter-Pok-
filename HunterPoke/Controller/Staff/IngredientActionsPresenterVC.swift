//
//  IngredientActionsPresenterVC.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 31/12/2565 BE.
//

import UIKit

class IngredientActionsPresenterVC: UIViewController {
    
    var group: Group?
    var ingredient: Ingredient?
    var ingredientActionsVC: IngredientActionsPresenterVC!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.backToIngredients(_:)))
        view.addGestureRecognizer(tapGesture)
        view.isUserInteractionEnabled = true
    }
    
    @objc func backToIngredients(_ sender: UIGestureRecognizer) {
        print("View is tapped.")
        self.dismiss(animated: true)
    }
    
    @IBAction func tappedCross(_ sender: UIButton) {
        
        UIView.animate(withDuration: 0.1, delay: 0) {
            self.view.alpha = 0
        } completion: { _ in
            self.dismiss(animated: false)
        }

    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "forIngredientActions" {
            
            print("IngredientActionsSegue")
            
            if let navigationController = segue.destination as? UINavigationController,
               let ingredientActionsVC = navigationController.children.first as? IngredientActionsViewController {
                
                guard let ingredient = ingredient else {
                    print("No Ingredient to present IngredientActionsVC.")
                    return
                }
                
                ingredientActionsVC.ingredient = ingredient
                ingredientActionsVC.navigationDelegate = self
                
            } else {
                print("Segue has no VC to present.")
                return
            }
        }
    }
}

extension IngredientActionsPresenterVC: NavigationDelegate {
    func navigateToDetails() {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        guard let ingredientDetailsVC = storyboard.instantiateViewController(withIdentifier: "ingredientDetailScene") as? IngredientDetailViewController else {
            print("Instantiate IngredientDetail Error.")
            return
        }
        
        guard let ingredient = ingredient,
            let group = group else {
            print("No Group/Ingredient to present IngredinetDetailsVC.")
            return
        }
        
        ingredientDetailsVC.group = group
        ingredientDetailsVC.ingredient = ingredient
        
        self.navigationController?.pushViewController(ingredientDetailsVC, animated: true)
    }
}
