//
//  PreparationTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 20/10/2565 BE.
//

import UIKit

class PreparationRecordTableViewCell: UITableViewCell {

    @IBOutlet weak var createDateLabel: UILabel!
    @IBOutlet weak var modDateLabel: UILabel!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var unwrappedUsageLabel: UILabel!
    @IBOutlet weak var totalPreparationLabel: UILabel!
    @IBOutlet weak var wasteLabel: UILabel!
    @IBOutlet weak var expirationLabel: UILabel!
//    @IBOutlet weak var mainIngredientLabel: UILabel!
//    @IBOutlet weak var alterIngredientLabel: UILabel!
//    @IBOutlet weak var recorderLabel: UILabel!
    
    @IBOutlet weak var containerViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var chevronButton: UIButton!
    @IBOutlet weak var yieldContainer: UIView!
    @IBOutlet weak var yieldLabel: UILabel!
    
    static let identifier = "preparationCell1"
    
    let containerExpandHeight: CGFloat = 250
    let containerCollapsedHeight: CGFloat = 90
    let cellExpandHeight: CGFloat = 280
    let cellCollapsedHeight: CGFloat = 110
    
    var resizeDelegate: ResizeTableViewCellProtocol!
    var indexPath: IndexPath!
    var isExpanded: Bool = true {
        didSet {
            if isExpanded {
                containerViewHeightConstraint.constant = containerExpandHeight
                chevronButton.imageView!.rotate180(withDuration: 0.1)
            } else {
                containerViewHeightConstraint.constant = containerCollapsedHeight
                chevronButton.imageView!.rotate180(withDuration: 0.1)
            }
        }
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        isExpanded = true
        yieldContainer.layer.cornerRadius = yieldContainer.frame.height / 2
    }
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    @IBAction func tappedDelete(_ sender: Any) {
        
    }
    
    @IBAction func tappedEdit(_ sender: Any) {
        
    }
    
    @IBAction func tappedResizeCell(_ sender: Any) {
        resizeDelegate.resize(from: indexPath)
    }
    
}
