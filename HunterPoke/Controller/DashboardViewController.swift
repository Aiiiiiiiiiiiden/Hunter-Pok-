//
//  DashboardViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 18/5/2565 BE.
//

import UIKit
import RealmSwift

class DashboardViewController: UIViewController {
    
    @IBOutlet weak var logoImageView: UIImageView!
    
    @IBOutlet weak var groupTabCollectionView: UICollectionView!
    @IBOutlet weak var ingredientsCollectionView: UICollectionView!
    
    var syncedRealm: Realm!
    var selectedGroup: Group!
    var groups: Results<Group>? {
        didSet {
            groupTabCollectionView.reloadData()
        }
    }
    
    var currentIngredients: List<Ingredient>? {
        didSet {
            ingredientsCollectionView.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        
        logoImageView.layer.cornerRadius = logoImageView.frame.width / 2
        
        groupTabCollectionView.tag = 0
        ingredientsCollectionView.tag = 0
        groupTabCollectionView.register(UINib(nibName: "TabButtonCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: TabButtonCollectionViewCell.identifier)
        ingredientsCollectionView.register(UINib(nibName: "FavoriteCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: FavoriteCollectionViewCell.identifier)
        
    }
}

extension DashboardViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 0 {
            return groups?.count ?? 0
        } else {
            return currentIngredients?.count ?? 0
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView.tag == 0 {
            let group = groups![indexPath.row]
            let tabButtonCollectionCell = collectionView.dequeueReusableCell(withReuseIdentifier: TabButtonCollectionViewCell.identifier, for: indexPath) as! TabButtonCollectionViewCell
            tabButtonCollectionCell.button.titleLabel!.text = group.name
            
            if indexPath.row == 0 {
                tabButtonCollectionCell.button.backgroundColor = UIColor(named: K.Colors.primary)
            } else {
                tabButtonCollectionCell.button.backgroundColor = UIColor(named: K.Colors.gray2)
            }
            return tabButtonCollectionCell
        } else {
            
            let ingredient = currentIngredients![indexPath.row]
            let favoriteCollectionCell = collectionView.dequeueReusableCell(withReuseIdentifier: FavoriteCollectionViewCell.identifier, for: indexPath) as! FavoriteCollectionViewCell
            favoriteCollectionCell.ingredientName.text = ingredient.name
            // The rest data population
            
            return favoriteCollectionCell
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width / 2, height: collectionView.frame.height - 20)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }

}

// MARK: - Realm
extension DashboardViewController {
    

    func fetchGroups() {
        self.groups = syncedRealm.objects(Group.self)
        if self.groups!.count > 0 {
            selectedGroup = self.groups!.first!
            currentIngredients = self.groups!.first!.ingredients
        }
    }
}
