//
//  WasteRecordTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 20/10/2565 BE.
//

import UIKit

class WasteRecordTableViewCell: UITableViewCell {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var createDateTimeLabel: UILabel!
    @IBOutlet weak var modDateTimeLabel: UILabel!
    @IBOutlet weak var wasteTotalLabel: UILabel!
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var containerViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var chevronButton: UIButton!

    static let identifier = "wasteRecordCell"
    
    let containerExpandHeight: CGFloat = 200
    let containerCollapsedHeight: CGFloat = 90
    let cellExpandHeight: CGFloat = 230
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
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @IBAction func tappedDelete(_ sender: Any) {
        
    }
    
    @IBAction func tappedEdit(_ sender: Any) {
        
    }
    
    @IBAction func tappedResizeCell(_ sender: Any) {
        resizeDelegate.resize(from: indexPath)
    }
    
}
