//
//  ActionTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/5/2565 BE.
//

import UIKit

class ActionTableViewCell: UITableViewCell {

    @IBOutlet weak var actionImageView: UIImageView!
    @IBOutlet weak var actionTitle: UILabel!
    @IBOutlet weak var containerView: UIView!
    
    var topInset: CGFloat = 10
    var bottomInset: CGFloat = 10
    var leftInset: CGFloat = 0
    var rightInset: CGFloat = 0
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    override func layoutMarginsDidChange() {
        super.layoutMarginsDidChange()
        self.layoutMargins = UIEdgeInsets(top: topInset, left: leftInset, bottom: bottomInset, right: rightInset)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.frame = contentView.frame.inset(by: UIEdgeInsets(top: 5, left: 0, bottom: 5, right: 0))
    }
    
}
