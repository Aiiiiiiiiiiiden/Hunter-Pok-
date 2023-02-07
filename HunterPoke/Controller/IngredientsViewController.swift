//
//  IngredientsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 23/5/2565 BE.
//

import UIKit
import RealmSwift

protocol NavigationDelegate {
    func navigateToDetails()
    
}
struct TempIngredient {
    var name: String
    var yield: Int
    var beginningBalance: Int
    var endingBalance: Int
    var isFavorite: Bool
    var image: UIImage?
}

class IngredientsViewController: UIViewController {
    
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var actionsContainerView: UIView!
    @IBOutlet weak var crossmarkButton: UIButton!
    
    @IBOutlet weak var branchTitleLabel: UILabel!
    @IBOutlet weak var ingredientSearchBar: IngredientSearchBar!
    @IBOutlet weak var ingredientsCollectionView: UICollectionView!
    
    private var actionsNavigator: UINavigationController!
    private var actionsVC: IngredientActionsViewController!
    
    var groups: [Group] = []
    var flag: Bool = true
    var generalRealm: Realm!
    var selectedIngredient: Ingredient!
    
    var refreshControl = UIRefreshControl()
    
    //temp
    private var selectedGroup: Group!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        
        prepareRealm()
        
        actionsContainerView.layer.cornerRadius = 20
//        prepareTempDataSet()
        
        
        let branch = UserDefaults.standard.string(forKey: K.UserDefaultKeys.partition)
        branchTitleLabel.text = "\(branch!) Branch"
        
        backgroundView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(clearActionsVC(_:))))

        
        ingredientSearchBar.updateHeight(height: ingredientSearchBar.frame.height - 5)
        
        
        refreshControl.addTarget(self, action: #selector(reloadIngredientsCollection(_:)), for: .valueChanged)
        ingredientsCollectionView.refreshControl = refreshControl
        ingredientsCollectionView.delegate = self
        ingredientsCollectionView.dataSource = self
        ingredientsCollectionView.register(UINib(nibName: "IngredientCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientCollectionCell")
        ingredientsCollectionView.register(UINib(nibName: "IngredientsHeaderView", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "ingredientsHeader")
    }
    
    func prepareRealm() {
        Task {
            self.generalRealm = try await Realm(configuration: RealmManager.shared.generalRealmConfig)
            self.fetchGroups()
        }
    }
    
    @objc func reloadIngredientsCollection(_ sender: UIRefreshControl) {
        fetchGroups()
        sender.endRefreshing()
    }
    
    
    
    func fetchGroups() {
        let realmGroup = generalRealm.objects(Group.self).where {
            $0.ingredients.count > 0
        }
        
        self.groups = Array(realmGroup)
        ingredientsCollectionView.reloadData()
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toIngredientActionsScene" {
            print("Prepared IngredientActionsVC")
            if let navigationController = segue.destination as? UINavigationController,
               let ingredientActionsVC = navigationController.children.first as? IngredientActionsViewController {
                //Check
                print("NavigationController Children xD: ")
                for vc in navigationController.viewControllers {
                    print(vc)
                }
                self.actionsNavigator = navigationController
                self.actionsVC = ingredientActionsVC
                self.actionsVC.navigationDelegate = self
                
            } else {
                fatalError()
            }
        } else {
            if segue.identifier == "toIngredientDetailScene" {
                if let ingredientDetailVC = segue.destination as? IngredientDetailViewController {
                    ingredientDetailVC.ingredient = self.selectedIngredient
                    //temp
                    ingredientDetailVC.group = self.selectedGroup
                }
            }
        }
    }
    
    
    
    @IBAction func tappedCrossButton(_ sender: UIButton) {
        hideUnhideBackgroundView()
    }
    
    @objc func clearActionsVC(_ sender: Any) {
        hideUnhideBackgroundView()
    }
    
    func hideUnhideBackgroundView() {
        // Animate IngredientActionsVC appearance
        
        
        // Animate
        if !backgroundView.isHidden {
            UIView.animate(withDuration: 0.2, delay: 0) {
                self.backgroundView.alpha = 0
                self.actionsContainerView.alpha = 0
                self.crossmarkButton.alpha = 0
            } completion: { (finished) in
                self.backgroundView.isHidden = !self.backgroundView.isHidden
                self.actionsContainerView.isHidden = !self.actionsContainerView.isHidden
                self.crossmarkButton.isHidden = !self.crossmarkButton.isHidden
                self.actionsNavigator.popToRootViewController(animated: false)
            }
        } else {
            UIView.animate(withDuration: 0.2, delay: 0) {
                self.backgroundView.alpha = 1
                self.actionsContainerView.alpha = 1
                self.crossmarkButton.alpha = 1
            } completion: { (finished) in
                self.backgroundView.isHidden = !self.backgroundView.isHidden
                self.actionsContainerView.isHidden = !self.actionsContainerView.isHidden
                self.crossmarkButton.isHidden = !self.crossmarkButton.isHidden
            }
        }
        
    }
}


extension IngredientsViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.frame.width
        let cellWidth = (collectionViewWidth / 2) - 10
        print("CollectionWidth: \(collectionViewWidth)")
        
        return CGSize(width: cellWidth, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        hideUnhideBackgroundView()
        
        let group = groups[indexPath.section]
        let ingredient = groups[indexPath.section].ingredients[indexPath.row]
        
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        guard let presenterNavigator = storyboard.instantiateViewController(withIdentifier: "actionPresenterNavigatorScene") as? UINavigationController,
              let ingredientActionsPresenterVC = presenterNavigator.viewControllers.first as? IngredientActionsPresenterVC else {
            
            print("Cannot instantiate IngredientActionsPresenterVC.")
            return
        }
        
        presenterNavigator.modalTransitionStyle = .crossDissolve
        presenterNavigator.modalPresentationStyle = .overCurrentContext
        ingredientActionsPresenterVC.ingredient = ingredient
        ingredientActionsPresenterVC.group = group
        
        self.tabBarController!.present(presenterNavigator, animated: true)
        
        
        self.selectedIngredient = ingredient
        
        //temp
        self.selectedGroup = group
        
        RealmManager.shared.currentGroup = selectedGroup
        RealmManager.shared.currentIngredient = selectedIngredient
        
        if actionsVC != nil {
            actionsVC.ingredient = selectedIngredient
        } else {
            print("ActionsVC is nil.")
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}

extension IngredientsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return groups.count
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let ingredientCount = groups[section].ingredients.count
        return ingredientCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let ingredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientCollectionCell", for: indexPath) as! IngredientCollectionViewCell
        let currentIngredient = groups[indexPath.section].ingredients[indexPath.row]
        ingredientCell.ingredientImageView.image = UIImage(data: currentIngredient.image)!
        ingredientCell.ingredientName.text = currentIngredient.name
        return ingredientCell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let group = groups[indexPath.section]
        let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "ingredientsHeader", for: indexPath) as! IngredientsHeaderView
        headerView.headerLabel.text = group.name
        
        
        if group.ingredients.isEmpty {
            headerView.isHidden = true
        } else {
            headerView.isHidden = false
        }
        
        return headerView
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 90)
    }
}


extension IngredientsViewController: NavigationDelegate {
    func navigateToDetails() {
        performSegue(withIdentifier: "toIngredientDetailScene", sender: self)
    }
    
}

