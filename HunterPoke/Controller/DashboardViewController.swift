//
//  DashboardViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 18/5/2565 BE.
//

import UIKit

struct TempIngredient {
    var name: String = ""
    var yield: Int = 0
    var beginningBalance: Int = 0
    var endingBalance: Int = 0
    var isFavorite: Bool = true
    var image: UIImage = UIImage(named: "dummy_salmon")!
}

class DashboardViewController: UIViewController {
    
    var ingredients: [TempIngredient] = [
        TempIngredient(name: "Salmon", yield: 90, beginningBalance: 12000, endingBalance: 10000, isFavorite: true),
        TempIngredient(name: "Tuna", yield: 88, beginningBalance: 9000, endingBalance: 9000, isFavorite: false),
        TempIngredient(name: "Edammame", yield: 99, beginningBalance: 300, endingBalance: 250, isFavorite: true)
    ]
    
    @IBOutlet weak var shortCutCollectionView: UICollectionView!
    @IBOutlet weak var logoImageView: UIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.setNeedsLayout()
        self.view.layoutIfNeeded()
        
        logoImageView.layer.cornerRadius = logoImageView.frame.width / 2
        
        shortCutCollectionView.delegate = self
        shortCutCollectionView.dataSource = self
        shortCutCollectionView.register(UINib(nibName: "FavoriteCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "favoriteIngredientCell")
    }
}

extension DashboardViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return ingredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let currentIngredient = ingredients[indexPath.row]
        let favoriteCell = collectionView.dequeueReusableCell(withReuseIdentifier: "favoriteIngredientCell", for: indexPath) as! FavoriteCollectionViewCell
        
        favoriteCell.yieldLabel.text = "\(currentIngredient.yield)"
        favoriteCell.ingredientName.text = currentIngredient.name
        favoriteCell.beginningBalanceLabel.text = "\(currentIngredient.beginningBalance)"
        favoriteCell.endingBalanceLabel.text = "\(currentIngredient.endingBalance)"
        
        if currentIngredient.isFavorite {
            favoriteCell.favoriteIcon.image = UIImage(systemName: "heart.fill")
        } else {
            favoriteCell.favoriteIcon.image = UIImage(systemName: "heart")
        }
        
        return favoriteCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width / 2, height: collectionView.frame.height - 20)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}
