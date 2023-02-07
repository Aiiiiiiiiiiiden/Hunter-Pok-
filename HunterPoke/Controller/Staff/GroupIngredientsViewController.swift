//
//  GroupIngredientsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 17/9/2565 BE.
//

import UIKit
import RealmSwift

class GroupIngredientsViewController: UIViewController {
    
    @IBOutlet weak var ingredientsCollectionView: UICollectionView!
    @IBOutlet weak var noIngredientsLabel: UILabel!
    
    var ingredients: List<Ingredient>!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        ingredientsCollectionView.delegate = self
        ingredientsCollectionView.dataSource = self
        ingredientsCollectionView.register(UINib(nibName: "IngredientCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientCollectionCell")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if !ingredients.isEmpty {
            noIngredientsLabel.isHidden = true
        }
    }
}

extension GroupIngredientsViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return ingredients.count
//        return ingredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let ingredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientCollectionCell", for: indexPath) as! IngredientCollectionViewCell
        let ingredient = ingredients[indexPath.row]
        ingredientCell.ingredientName.text = ingredient.name
        ingredientCell.ingredientImageView.image = UIImage(data: ingredient.image)
        
        return ingredientCell
    }
    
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
        let selectedIngredient = ingredients[indexPath.row]
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        guard let ingredientDetailVC = storyboard.instantiateViewController(withIdentifier: "mIngredientDetailScene") as? MIngredientDetailViewController else { return }
        ingredientDetailVC.ingredient = selectedIngredient
        self.navigationController?.pushViewController(ingredientDetailVC, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}
