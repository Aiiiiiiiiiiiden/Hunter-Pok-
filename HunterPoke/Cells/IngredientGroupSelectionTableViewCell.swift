//
//  IngredientGroupSelectionTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 18/9/2565 BE.
//

import UIKit

class IngredientGroupSelectionTableViewCell: UITableViewCell {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var selectBulletImageView: UIImageView!
    @IBOutlet weak var groupNameLabel: UILabel!
    
    static let identifier = "groupSelectionCell"
    
    var chosen: Bool = false {
        didSet {
            if chosen {
                select()
            } else {
                deselect()
            }
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func select() {
        selectBulletImageView.image = UIImage(systemName: "record.circle.fill")!
        selectBulletImageView.tintColor = UIColor(named: K.Colors.primary)
    }
    
    func deselect() {
        selectBulletImageView.image = UIImage(systemName: "circle.fill")!
        selectBulletImageView.tintColor = .white
    }
    
}
