//
//  IngredientsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 23/5/2565 BE.
//

import UIKit

protocol NavigationDelegate {
    func navigateToDetails()
}

class IngredientsViewController: UIViewController {
    
    @IBOutlet weak var ingredientSearchBar: IngredientSearchBar!
    @IBOutlet weak var ingredientCollectionView: UICollectionView!
    
    var ingredients: [TempIngredient] = [
        TempIngredient(name: "Salmon", yield: 90, beginningBalance: 12000, endingBalance: 10000, isFavorite: true),
        TempIngredient(name: "Tuna", yield: 88, beginningBalance: 9000, endingBalance: 9000, isFavorite: false),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Tuna", yield: 88, beginningBalance: 9000, endingBalance: 9000, isFavorite: false),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Tuna", yield: 88, beginningBalance: 9000, endingBalance: 9000, isFavorite: false),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true)
    ]
    var flag: Bool = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        
        ingredientSearchBar.updateHeight(height: ingredientSearchBar.frame.height - 5)
        
        ingredientCollectionView.delegate = self
        ingredientCollectionView.dataSource = self
        ingredientCollectionView.register(UINib(nibName: "IngredientCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientCollectionCell")
    }
}

extension IngredientsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return ingredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let ingredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientCollectionCell", for: indexPath) as! IngredientCollectionViewCell
        let currentIngredient = ingredients[indexPath.row]
        ingredientCell.ingredientImageView.image = currentIngredient.image
        ingredientCell.ingredientName.text = currentIngredient.name
        return ingredientCell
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
        performSegue(withIdentifier: "toIngredientActionsScene", sender: nil)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}

extension IngredientsViewController: NavigationDelegate {
    func navigateToDetails() {
        let storyboard = UIStoryboard(name: "Staff", bundle: Bundle.main)
        let ingredientDetailVC = storyboard.instantiateViewController(withIdentifier: "ingredientDetailScene") as! IngredientDetailViewController
        self.navigationController!.pushViewController(ingredientDetailVC, animated: true)
    }
}

