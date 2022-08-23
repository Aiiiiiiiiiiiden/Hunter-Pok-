//
//  WidgetCollectionViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 6/6/2565 BE.
//

import UIKit

enum InventoryType {
    case RawMaterial, Preparation
}

enum RecordType {
    case EndingBalance, Waste, Import, Export
}

protocol WidgetViewControllerProtocol {
    func showRecordView(ofType inventoryType: InventoryType, forRecord recordType: RecordType)
}

class WidgetCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var iconView: RoundIconView!
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var leadingPaddingConstraint: NSLayoutConstraint!
    @IBOutlet weak var trailingPaddingConstraint: NSLayoutConstraint!
    
    var inventoryType: InventoryType!
    var recordType: RecordType!
    var widgetViewControllerProtocolDelegate: WidgetViewControllerProtocol!
    
    var widgetThemeColor: UIColor = .systemGreen {
        didSet {
            iconView.mainColor = widgetThemeColor
            addButton.backgroundColor = widgetThemeColor
            numberLabel.textColor = widgetThemeColor
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    @IBAction func addRecord(_ sender: UIButton) {
        jiggle(sender: sender)
        widgetViewControllerProtocolDelegate.showRecordView(ofType: .Preparation, forRecord: .EndingBalance)
    }
    
    private func jiggle(sender: UIButton) {
        sender.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)

        UIView.animate(withDuration: 0.5,
                       delay: 0,
                       usingSpringWithDamping: CGFloat(0.4),
                       initialSpringVelocity: CGFloat(10.0),
                       options: UIView.AnimationOptions.allowUserInteraction,
                       animations: {
            sender.transform = CGAffineTransform.identity

        }, completion: { Void in()  })
    }
}
