//
//  IngredientUnitCollectionViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 25/8/2565 BE.
//

import UIKit

class IngredientUnitCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var ingredientImage: UIImageView!
    @IBOutlet weak var ingredientName: UILabel!
    @IBOutlet weak var ingredientValue: UILabel!
    
    static let identifier = "ingredientUnitCell"
    
    override func awakeFromNib() {
        super.awakeFromNib()

        // Initialization code
    }
    

}
