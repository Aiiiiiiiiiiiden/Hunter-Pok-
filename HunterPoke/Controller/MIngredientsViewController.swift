//
//  GIngredientsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 20/9/2565 BE.
//

import UIKit
import RealmSwift
import SwiftUI

class MIngredientsViewController: UIViewController {
    
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var ingredientSearchBar: IngredientSearchBar!
    @IBOutlet weak var ingredientsCollectionView: UICollectionView!
    
    var syncedRealm: Realm!
    var groups: [Group]  = []

    override func viewDidLoad() {
        super.viewDidLoad()
        
        dateLabel.text = "\(MyDateFormatter.shared.getFormattedDateString(of: Date(), with: .titleDateFormat))"
        
        ingredientSearchBar.updateHeight(height: ingredientSearchBar.frame.height - 5)
        ingredientsCollectionView.delegate = self
        ingredientsCollectionView.dataSource = self
        ingredientsCollectionView.register(UINib(nibName: "IngredientCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientCollectionCell")
        ingredientsCollectionView.register(UINib(nibName: "IngredientsHeaderView", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "ingredientsHeader")
    }
    
    deinit {
        print("Deinit MIngredientsVC.")
    }
    
    func prepareRealm() {
        Task {
            do {
                let config = RealmManager.shared.generalRealmConfig
                self.syncedRealm = try await Realm(configuration: config!)
                fetchGroups()
            } catch {
                print("Cannot Innitialise Realm.")
                print(error.localizedDescription)
            }
        }
    }
    
    @IBAction func checkRealm(_ sender: UIButton) {
        if self.syncedRealm == nil {
            print("SyncedRealm is nil.")
        } else {
            print("SyncedRealm is not nil.")
        }
    }
    
    
}

// MARK: - Life Cycle
extension MIngredientsViewController {
    
    override func viewWillAppear(_ animated: Bool) {
        prepareRealm()
    }
    
}


// Realm
extension MIngredientsViewController {
       
    func fetchGroups() {
        let realmGroup = syncedRealm.objects(Group.self).where {
            $0.ingredients.count > 0
        }
    
        self.groups = Array(realmGroup)
        
        ingredientsCollectionView.reloadData()
        
        print("MIngredients::Groups")
        print(groups)
    }
}

extension MIngredientsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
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
        
        
        return headerView
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 90)
    }
}

extension MIngredientsViewController: UICollectionViewDelegateFlowLayout {
    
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
        // To Ingredient Detail
        let selectedIngredient = groups[indexPath.section].ingredients[indexPath.row]
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        guard let ingredientDetailVC = storyboard.instantiateViewController(withIdentifier: "mIngredientDetailScene") as? MIngredientDetailViewController else { return }
        ingredientDetailVC.ingredient = selectedIngredient
        RealmManager.shared.currentGroup = groups[indexPath.section]
        RealmManager.shared.currentIngredient = groups[indexPath.section].ingredients[indexPath.row]
        self.navigationController?.pushViewController(ingredientDetailVC, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}


