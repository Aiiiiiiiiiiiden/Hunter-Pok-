//
//  MIngredientDetailViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 20/9/2565 BE.
//

import UIKit
import RealmSwift

class MIngredientDetailViewController: UIViewController {
    
    @IBOutlet weak var ingredientImageView: UIImageView!
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var lastUpdateStatusLabel: UILabel!
    
    @IBOutlet weak var generalView: UIView!
    @IBOutlet weak var menuItemsView: UIView!
    
    @IBOutlet weak var generalButton: JigglyButton!
    @IBOutlet weak var menuButton: JigglyButton!
    
    @IBOutlet weak var titleContainer: UIView!
    @IBOutlet weak var bodyContainer: UIView!
    
    var syncedRealm: Realm!
    var ingredient: Ingredient!

    override func viewDidLoad() {
        super.viewDidLoad()
        generalButton.selectionState = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = true
        prepareRealm()
        setup()
    }
    
    func prepareRealm() {
        Task {
            do {
                let config = RealmManager.shared.defaultRealmConfig
                self.syncedRealm = try Realm(configuration: config!)
                
            } catch {
                print(error.localizedDescription)
                print("Error init realm.")
            }
        }
    }
    
    private func setup() {
        tabClicked(generalButton)
        
        titleContainer.layer.applyDefaultShadow()
        bodyContainer.layer.applyDefaultShadow()
        generalView.isHidden = false
        menuItemsView.isHidden = true
        
        guard let ingredient = ingredient else { return }
        ingredientNameLabel.text = ingredient.name
        ingredientImageView.image = UIImage(data: ingredient.image)
        
        
    }
    
    @IBAction func tabClicked(_ sender: JigglyButton) {
        if sender.tag == 0 {
            generalView.isHidden = false
            menuItemsView.isHidden = true
        } else {
            generalView.isHidden = true
            menuItemsView.isHidden = false
        }
    }
    
    @IBAction func back(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let generalVC = segue.destination as? MIngredientGeneralViewController {
            generalVC.ingredient = self.ingredient
        }
            
//        if let menuItemsVC = segue.destination as? MInredientMenusViewController {
//            menuItemsVC.ingredient = self.ingredient
//        }
    }
    
    func deleteIngredinet() {
        
        let group = RealmManager.shared.currentGroup
        
        openAlert(title: "Are you sure", message: "You are going to delete \nIngredient: \(ingredient.name) \nGroup: \(group!.name)", alertStyle: .alert, actionTitles: ["Cancel", "OK"], actionStyles: [.cancel, .default], actions: [
            {_ in
               // Dismissing Alert Controller
            },
            { [self] _ in
                if RealmManager.shared.currentGroup == nil {
                    
                } else {
                    
                    let config = RealmManager.shared.generalRealmConfig
                    let realm = try! Realm(configuration: config!)
                    let group = RealmManager.shared.currentGroup
                    let ingredientId = self.ingredient._id
                    
                    do {
                        try realm.write({
                            realm.delete(self.ingredient)
                        })
                        
                        self.navigationController?.popViewController(animated: true)
                    } catch {
                        
                    }
                }
            }
        ])
        
    }

}
