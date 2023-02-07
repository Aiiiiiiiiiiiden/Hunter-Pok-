//
//  EditMenuViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/11/2565 BE.
//

import UIKit
import RealmSwift
import Photos
import PhotosUI
import SwiftLoader
import LGButton

class EditMenuViewController: UIViewController {
    
    @IBOutlet weak var formTitleLabel: UILabel!
    @IBOutlet weak var menuImageView: UIImageView!
    @IBOutlet weak var ingredientListTableView: UITableView!
    @IBOutlet weak var menuNameTF: CustomTextField!
    @IBOutlet weak var selectionInfoLabel: UILabel!
    @IBOutlet weak var doneButton: LGButton!
    @IBOutlet weak var formViewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var backNavigationButton: UIButton!
    
    var generalRealm: Realm!
    
    var groups: [Group] = []
    var indexPathAmountDict: [IndexPath: Double] = [:]
    var ingredientAmountDict: [String: Double] = [:]
    
    var menu: Menu?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTableView()
        setupViews()
        
        ingredientListTableView.refreshControl!.beginRefreshing()
        fetchGroups()
    }
    
    func setupViews() {
        
        if let menu = menu {
            formTitleLabel.text = "Edit Menu"
            self.ingredientAmountDict = menu.ingredientAmountDict
            self.menuImageView.image = UIImage(data: menu.image!)
            self.menuImageView.contentMode = .scaleAspectFill
            self.menuNameTF.text = menu.name
            self.selectionInfoLabel.text = "(\(menu.ingredientAmountDict.count) selected)"
            self.doneButton.titleString = "Update"
            
        } else {
            formTitleLabel.text = "New Menu"
            formViewTopConstraint.constant = 30
            backNavigationButton.isHidden = true
        }
        
        menuImageView.isUserInteractionEnabled = true
        menuImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tappedImagePicker(_:))))
    }
    
    func setupTableView() {
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(self.pullRefresh(_:)), for: .valueChanged)
        
        ingredientListTableView.refreshControl = refreshControl
        ingredientListTableView.separatorStyle = .none
        ingredientListTableView.delegate = self
        ingredientListTableView.dataSource = self
        ingredientListTableView.register(UINib(nibName: "MenuIngredientAmountTableViewCell", bundle: nil), forCellReuseIdentifier: MenuIngredientAmountTableViewCell.identifier)
        ingredientListTableView.register(UINib(nibName: "IngredientHeaderTableViewCell", bundle: nil), forCellReuseIdentifier: IngredientHeaderTableViewCell.identifier)
        
    }
    
    func fetchGroups() {
        Task {
            let generalConfig = RealmManager.shared.generalRealmConfig
            self.generalRealm = try await Realm(configuration: generalConfig!)
            self.groups = Array(generalRealm.objects(Group.self))
            ingredientListTableView.reloadData()
            ingredientListTableView.refreshControl!.endRefreshing()
        }
        
    }
    
    @objc func pullRefresh(_ sender: UIRefreshControl) {
        fetchGroups()
    }
    
    @objc func tappedImagePicker(_ sender: UITapGestureRecognizer) {
     
        print(#function)
        var config = PHPickerConfiguration(photoLibrary: .shared())
        let filter = PHPickerFilter.any(of: [.images])
        
        config.filter = filter
        config.selectionLimit = 1
        
        let photoPicker = PHPickerViewController(configuration: config)
        photoPicker.delegate = self
        
        present(photoPicker, animated: true)
        
    }
    
    
    // MARK: - IBActions
    
    @IBAction func doneClicked(_ sender: UIButton) {
        
        
        if ingredientAmountDict.isEmpty {
            
            openAlert(title: "Empty Ingredients",
                      message: "Select at least 1 ingredient with amount for a menu.",
                      alertStyle: .alert, actionTitles: ["OK"],
                      actionStyles: [.default],
                      actions: [
                        {_ in
                            
                        }
                      ])
            
        } else {
            
            
            guard let menuName = menuNameTF.text, !menuName.isEmpty else {
                
                openAlert(title: "Empty Menu Name", message: "Input menu name.", alertStyle: .alert, actionTitles: ["OK"], actionStyles: [.default], actions: [
                    {_ in
                        
                    }
                ])
                
                return
                
            }
            
            var message = ""
            
            if let _ = menu {
                message = "Updating menu - \(menu!.name)"
            } else {
                message = "Creating new menu - \(menuName)"
            }
            
            openAlert(title: "Are you sure?", message: message, alertStyle: .alert, actionTitles: ["No", "Yes"], actionStyles: [.destructive, .default], actions: [
                {_ in
                    
                },
                { _ in
                    
                    if let menu = self.menu {
                        Task {
                            do {
                                let config = RealmManager.shared.generalRealmConfig
                                let realm = try Realm(configuration: config!)
                                
                                try realm.write({
                                    menu.name = menuName
                                    menu.ingredientAmountDict = self.ingredientAmountDict
                                    menu.image = self.menuImageView.image!.jpegData(compressionQuality: 0.2)!
                                })
                                
                                guard let menuDetailVC = self.navigationController!.viewControllers[0] as? MenuDetailViewController else {
                                    fatalError()
                                }
                                
                                menuDetailVC.menu = menu
                                self.navigationController!.popViewController(animated: true)
                                
                            }
                        }
                    } else {
                        
                        let menu = Menu(name: menuName)
                        let image = self.menuImageView.image!
                        
                        menu.image = image.jpegData(compressionQuality: 0.2)!
                        menu.ingredientAmountDict = self.ingredientAmountDict
                        
                        print(menu)
                        print("Menu Dict: \(menu.ingredientAmountDict)")
                        
                        
                        self.doneButton.isLoading = true
                        self.view.isUserInteractionEnabled = false
                        
                        print("Image Size: \(NSData(data: menu.image!).length)")
                        
                        Task {
                            
                            do {
                                let generalConfig = RealmManager.shared.generalRealmConfig
                                let generalRealm = try Realm(configuration: generalConfig!)
                                try generalRealm.write({
                                    generalRealm.add(menu)
                                })
                                
                                
                                self.dismiss(animated: true)
                                
                            } catch {
                                print(error.localizedDescription)
                                print("Error adding Menu to GeneralRealm.")
                                
                            }
                        }
                        
                        
                    }
                }
            ])
            
//            openAlert(title: "Are you sure?",
//                      message: "You are going to create Menu - \(menuName) with \(indexPathAmountDict.count) ingredients.",
//                      alertStyle: .alert,
//                      actionTitles: ["No", "Yes"],
//                      actionStyles: [.destructive, .default],
//                      actions: [
//                {_ in
//
//
//                },
//                { [self] in
//                    var ingredientAmountDict = [String: Double]()
//
//                    for (indexPath, amount) in indexPathAmountDict {
//                        let ingredientId = groups[indexPath.section].ingredients[indexPath.row]._id
//                        ingredientAmountDict[ingredientId] = amount
//                    }
//
//                    let menu = Menu(name: menuName)
//                    menu.image = menuImageView.image!.pngData()
//                    menu.ingredientAmountDict = ingredientAmountDict
//                }
//            ])
            
            
            
            
        }
        
    }
    
    @IBAction func cancelClicked(_ sender: UIButton) {
        
        if let navigationController = self.navigationController {
            navigationController.popViewController(animated: true)
        }
        
        self.dismiss(animated: true)
    }
    
}


// MARK: - TableView Delegate
extension EditMenuViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return groups.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return groups[section].ingredients.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let menuIngredientCell = tableView.dequeueReusableCell(withIdentifier: MenuIngredientAmountTableViewCell.identifier, for: indexPath) as! MenuIngredientAmountTableViewCell
        let ingredient = groups[indexPath.section].ingredients[indexPath.row]
        
        menuIngredientCell.ingredientImageView.image = UIImage(data: ingredient.image)!
        menuIngredientCell.ingredientNameLabel.text = ingredient.name
        
//        if indexPathAmountDict.keys.contains(indexPath) {
//            menuIngredientCell.chosen = true
//            menuIngredientCell.ingredientAmountTF.isUserInteractionEnabled = true
//        } else {
//            menuIngredientCell.chosen = false
//            menuIngredientCell.ingredientAmountTF.isUserInteractionEnabled = false
//        }
        
        if ingredientAmountDict.keys.contains(ingredient._id) {
            menuIngredientCell.chosen = true
            menuIngredientCell.ingredientAmountTF.isUserInteractionEnabled = true
            menuIngredientCell.ingredientAmountTF.text = "\(ingredientAmountDict[ingredient._id]!)"
        } else {
            menuIngredientCell.chosen = false
            menuIngredientCell.ingredientAmountTF.isUserInteractionEnabled = false
            menuIngredientCell.ingredientAmountTF.text = "0.0"
        }
        
        menuIngredientCell.ingredientId = ingredient._id
        menuIngredientCell.delegate = self
        
        return menuIngredientCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    func tableView(_ tableView: UITableView, selectionFollowsFocusForRowAt indexPath: IndexPath) -> Bool {
        return false
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        let group = groups[section]
        
        if group.ingredients.isEmpty {
            
            return nil

        } else {
            
            let ingredientHeaderView = tableView.dequeueReusableCell(withIdentifier: IngredientHeaderTableViewCell.identifier) as! IngredientHeaderTableViewCell
            ingredientHeaderView.headerTitleLabel.text = group.name
            
            return ingredientHeaderView
        }
    }
    
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        
        let group = groups[section]
        
        if group.ingredients.isEmpty {
            return 0
        }
        
        return 60
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let menuIngredientCell = tableView.cellForRow(at: indexPath) as! MenuIngredientAmountTableViewCell
        
        // Select
        if !menuIngredientCell.chosen {
            
            menuIngredientCell.ingredientAmountTF.isUserInteractionEnabled = true
            
            if menuIngredientCell.ingredientAmountTF.text! == "0.0" {
                menuIngredientCell.ingredientAmountTF.becomeFirstResponder()
            } else {
                let ingredientId = groups[indexPath.section].ingredients[indexPath.row]._id
                
                ingredientAmountDict[ingredientId] = Double(menuIngredientCell.ingredientAmountTF.text!)!
                selectionInfoLabel.text = "(\(ingredientAmountDict.count) selected)"
            }
            
            DispatchQueue.main.async {
                menuIngredientCell.chosen = true
            }
            
        } else {
            // Deselect
            let menuIngredientId = menuIngredientCell.ingredientId!
            menuIngredientCell.ingredientAmountTF.isUserInteractionEnabled = false
            
            DispatchQueue.main.async {
                menuIngredientCell.chosen = false
            }
            
            menuIngredientCell.ingredientAmountTF.resignFirstResponder()
            ingredientAmountDict.removeValue(forKey: menuIngredientId)
            selectionInfoLabel.text = "(\(ingredientAmountDict.count) selected)"
            
        }
        
        print("====================================")
        print("Selected Ingredients with Amounts: ")
        print(indexPathAmountDict)
    }
    
}


// MARK: - MenuIngredientDelegate
extension EditMenuViewController: MenuIngredientAmountDelegate {
    
    func amountChanged(for ingredientId: String, amount: Double) {
        ingredientAmountDict[ingredientId] = amount
        selectionInfoLabel.text = "(\(ingredientAmountDict.count) selected)"
    }
}



// MARK: - Photopicker delegate
extension EditMenuViewController: PHPickerViewControllerDelegate {
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        print(#function)
        
        if !results.isEmpty {
            
            let item = results[0]
            let itemProvider = item.itemProvider
            
            if itemProvider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                itemProvider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, error in
                    guard let data = data,
                          let cgImageSource = CGImageSourceCreateWithData(data as CFData, nil),
                          let properties = CGImageSourceCopyPropertiesAtIndex(cgImageSource, 0, nil) else { return }
                    
                    print(properties)
                    
                    guard let image = UIImage(data: data) else { return }
                    
                    DispatchQueue.main.async {
                        self.menuImageView.image = image
                        self.menuImageView.contentMode = .scaleAspectFill
                        self.dismiss(animated: true)
                    }
                }
            } else {
                print("NO!")
            }
            
        }
        
    }
    
}

