//
//  MenuDetailViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 8/1/2566 BE.
//

import UIKit
import RealmSwift

class MenuDetailViewController: UIViewController {
    
    @IBOutlet weak var menuTitle: UILabel!
    @IBOutlet weak var ingredientCountLabel: UILabel!
    @IBOutlet weak var ingredientsTable: UITableView!
    @IBOutlet weak var menuImageView: UIImageView!
    
    var menu: Menu!
    var filteredIngredinets: [Ingredient] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(self.refreshIngredients(_:)), for: .valueChanged)
        
        ingredientsTable.contentInset = UIEdgeInsets(top: 20, left: 0, bottom: 0, right: 0)
        ingredientsTable.delegate = self
        ingredientsTable.dataSource = self
        ingredientsTable.refreshControl = refreshControl
        ingredientsTable.register(UINib(nibName: "MenuIngredientAmountTableViewCell", bundle: nil), forCellReuseIdentifier: MenuIngredientAmountTableViewCell.identifier)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        menuTitle.text = menu.name
        menuImageView.image = UIImage(data: menu.image!)
        ingredientCountLabel.text = "Contains \(menu.ingredientAmountDict.count) ingredients."
        refreshIngredients(ingredientsTable.refreshControl!)
        
        print("Menu name: \(menu.name)")
    }
    
    
    // TODO: Fetch related 'Ingredient' from menu to show ingredient's name, image
    
    func fetchIngredients() async {
        
        filteredIngredinets.removeAll()
        
        do {
            let config = RealmManager.shared.generalRealmConfig
            let realm = try await Realm(configuration: config!)
            
            var idAmounts = menu.ingredientAmountDict
            
            for (ingredientId, _) in idAmounts {
                guard let ingredient = realm.object(ofType: Ingredient.self, forPrimaryKey: ingredientId) else {
                    return
                }
                
                filteredIngredinets.append(ingredient)
            }
        } catch {
            print("Cannot init realm.")
            print(error.localizedDescription)
        }
    }
    
    @objc func refreshIngredients(_ sender: UIRefreshControl) {
        
        sender.beginRefreshing()
        
        Task {
            await fetchIngredients()
            
            ingredientsTable.reloadData()
            sender.endRefreshing()
        }
        
    }
    
    @IBAction func toEditMenu(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        guard let editMenuVC = storyboard.instantiateViewController(withIdentifier: "editMenu") as? EditMenuViewController else {
            print("Cannot instantiate EditMenuVC.")
            return
        }
        
        editMenuVC.menu = menu
        self.navigationController!.pushViewController(editMenuVC, animated: true)
    }
    
    @IBAction func tappedCross(_ sender: Any) {
        self.dismiss(animated: true)
    }
    

}

extension MenuDetailViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredIngredinets.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let menuIngredientCell = tableView.dequeueReusableCell(withIdentifier: MenuIngredientAmountTableViewCell.identifier,for: indexPath) as! MenuIngredientAmountTableViewCell
        
        let ingredient = filteredIngredinets[indexPath.row]
        let amount = menu.ingredientAmountDict[ingredient._id]!
        
        menuIngredientCell.viewOnly = true
        menuIngredientCell.ingredientImageView.image = UIImage(data: ingredient.image)
        menuIngredientCell.ingredientNameLabel.text = "\(ingredient.name)"
        menuIngredientCell.ingredientAmountLabel.text = "\(amount) g"
        
        return menuIngredientCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
}
