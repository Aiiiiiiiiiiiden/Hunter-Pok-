//
//  FavoriteCollectionViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 18/5/2565 BE.
//

import UIKit

class FavoriteCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var container: UIView!
    @IBOutlet weak var ingredientImage: UIImageView!
    @IBOutlet weak var ingredientName: UILabel!
    @IBOutlet weak var yieldLabel: UILabel!
    @IBOutlet weak var favoriteIcon: UIImageView!
    @IBOutlet weak var beginningBalanceLabel: UILabel!
    @IBOutlet weak var endingBalanceLabel: UILabel!
    
    @IBOutlet weak var rawmatButton: JigglyButton!
    @IBOutlet weak var preparationButton: JigglyButton!
    
    static let identifier = "favoriteIngredientCell"
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        
        container.layer.applySketchShadow(color: .systemGray6, alpha: 6, x: 0, y: 2, blur: 20, spread: 10)
        container.layer.cornerRadius = 20
        
    }
    
    @IBAction func tabClicked(_ sender: JigglyButton) {
        if sender.tag != rawmatButton.tag {
            rawmatButton.selectionState = false
        } else {
            preparationButton.selectionState = false
        }
    }
    
}
