//
//  GroupTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 16/9/2565 BE.
//

import UIKit
import RealmSwift

protocol GroupCellDelegate {
    func tapped(at index: Int)
}

class GroupTableViewCell: UITableViewCell {
    
    @IBOutlet weak var groupNameLabel: UILabel!
    @IBOutlet weak var groupIngredients: UICollectionView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var noticeLabel: UILabel!

    
    var delegate: GroupCellDelegate!
    var index: Int!
    var ingredients: List<Ingredient>! {
        didSet {
            if !ingredients.isEmpty {
                noticeLabel.isHidden = true
            } else {
                noticeLabel.isHidden = false
            }
            groupIngredients.reloadData()
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        
        containerView.layer.applyDefaultShadow()
        
        if let ingredients = ingredients, !ingredients.isEmpty {
            noticeLabel.isHidden = true
        }
        
        groupIngredients.delegate = self
        groupIngredients.dataSource = self
        groupIngredients.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientUnitCell")
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @IBAction func moreInfo(_ sender: Any) {
        delegate.tapped(at: index)
    }
}

extension GroupTableViewCell: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return ingredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let unitIngredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientUnitCell", for: indexPath) as! IngredientUnitCollectionViewCell
        let ingredient = ingredients[indexPath.row]
        unitIngredientCell.ingredientName.text = ingredient.name
        unitIngredientCell.ingredientValue.isHidden = true
        unitIngredientCell.ingredientImage.image = UIImage(data: ingredient.image)
        
//        guard let ingredientValue = unitIngredient.value else {
//            unitIngredientCell.ingredientValue.isHidden = true
//            unitIngredientCell.ingredientName.numberOfLines = 2
//            return unitIngredientCell
//        }
        
        return unitIngredientCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 30) / 4
        let height = (collectionView.frame.height - 10) / 2
        
        return CGSize(width: width, height: height)
    }
}

extension GroupTableViewCell: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}
