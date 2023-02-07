//
//  GroupDetailViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 16/9/2565 BE.
//

import UIKit

class GroupDetailViewController: UIViewController {
    
    @IBOutlet weak var groupNameLabel: UILabel!
    @IBOutlet weak var groupInfo: UILabel!
    
    @IBOutlet weak var titleContainer: UIView!
    @IBOutlet weak var bodyContainer: UIView!
    @IBOutlet weak var propertiesView: UIView!
    @IBOutlet weak var ingredientsView: UIView!
    
    @IBOutlet weak var propertiesButton: JigglyButton!
    @IBOutlet weak var ingredientButton: JigglyButton!
    
    var group: Group!

    override func viewDidLoad() {
        super.viewDidLoad()

        self.tabClicked(propertiesButton)
        groupNameLabel.text = group.name
        groupInfo.text = "Contains \(group.ingredients.count) ingredients."
        titleContainer.layer.applyDefaultShadow()
        bodyContainer.layer.applyDefaultShadow()
    }
    
//    func sendDataToContainers() {
//        guard let propertiesVC = propertiesView.inputViewController as? PropertiesViewController else { fatalError() }
//        propertiesVC.group = self.group
//    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toPropertiesVC" {
            if let propertiesVC = segue.destination as? PropertiesViewController {
                propertiesVC.groupType = group.groupType
                propertiesView.isHidden = false
                ingredientsView.isHidden = true
                propertiesButton.selectionState = true
                ingredientButton.selectionState = false
            }
        } else {
            if let groupIngredientsVC = segue.destination as? GroupIngredientsViewController {
                groupIngredientsVC.ingredients = group.ingredients
                print(#function)
            }
        }
    }
    
    @IBAction func back(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func tabClicked(_ sender: JigglyButton) {
        if sender.tag == 0 {
            propertiesButton.selectionState = true
            ingredientButton.selectionState = false
            propertiesView.isHidden = true
            ingredientsView.isHidden = false
        } else {
            propertiesButton.selectionState = false
            ingredientButton.selectionState = true
            propertiesView.isHidden = false
            ingredientsView.isHidden = true
        }
    }
    

}
