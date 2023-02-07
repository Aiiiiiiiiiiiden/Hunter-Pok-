//
//  IngredientHeaderTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/11/2565 BE.
//

import UIKit

class IngredientHeaderTableViewCell: UITableViewCell {

    @IBOutlet weak var headerTitleLabel: UILabel!
    
    static let identifier = "ingredientHeaderTableViewCell"
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
