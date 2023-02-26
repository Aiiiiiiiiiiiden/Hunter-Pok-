//
//  UsageRecordTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 20/10/2565 BE.
//

import UIKit

class UsageRecordTableViewCell: UITableViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var createDateTimeLabel: UILabel!
    @IBOutlet weak var modDateTimeLabel: UILabel!
    @IBOutlet weak var beginningBalanceLabel: UILabel!
    @IBOutlet weak var endingBalanceLabel: UILabel!
    @IBOutlet weak var usageLabel: UILabel!
    
    @IBOutlet weak var containerViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var chevronButton: UIButton!
    
    static let identifier = "usageRecordCell"
    
    let containerExpandHeight: CGFloat = 200
    let containerCollapsedHeight: CGFloat = 90
    let cellExpandHeight: CGFloat = 230
    let cellCollapsedHeight: CGFloat = 110
    
    weak var delegate: RecordTableViewCellDelegate?
    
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
    }
    
    func bind(usage: RM_Usage, indexPath: IndexPath) {
        let dateString = MyDateFormatter.shared.getFormattedDateString(of: usage.date, with: .recordDate)
        let timeString = MyDateFormatter.shared.getFormattedDateString(of: usage.date, with: .recordTime)
        let dateTimeText = "\(dateString) (\(timeString))"
        
        self.beginningBalanceLabel.text = "\(usage.beginningBalance)"
        self.createDateTimeLabel.text = dateTimeText
        self.indexPath = indexPath
        self.endingBalanceLabel.text = "--.--"
        self.usageLabel.text = "--.--"
        
        guard let endingBalance = usage.endingBalance,
              let usageAmount = usage.usageAmount else {
            return
        }
        
        self.endingBalanceLabel.text = "\(endingBalance)"
        self.usageLabel.text = "\(usageAmount)"
        
    }
    
    func bind(usage: PRP_Usage) {
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    @IBAction func tappedDelete(_ sender: Any) {
        
    }
    
    @IBAction func tappedEdit(_ sender: Any) {
        delegate?.editRecordRM(self, recordType: .Usage, indexPath: indexPath)
    }
    
    @IBAction func tappedResizeCell(_ sender: Any) {
        resizeDelegate.resize(from: indexPath)
    }
    
}
