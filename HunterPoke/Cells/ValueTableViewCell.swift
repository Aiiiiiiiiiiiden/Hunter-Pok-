//
//  ValueTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 23/10/2565 BE.
//

import UIKit

class ValueTableViewCell: UITableViewCell {

    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var valueImageView: UIImageView!
    @IBOutlet weak var valueTextField: CustomTextField!
    
    static let identifier = "valueTableViewCell"
    var valueName: String = "" {
        didSet {
            valueLabel.text = valueName
        }
    }
    
    var value: Double {
        get {
            return Double(valueTextField.text!) ?? 0.0
        }
        
        set {
            valueTextField.text = String(newValue)
        }
    }
    
    var valueImage: UIImage? = nil {
        didSet {
            if valueImage == nil {
                valueImageView.isHidden = true
            } else {
                valueImageView.image = valueImage!
                valueImageView.isHidden = false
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
    
}

extension ValueTableViewCell: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if let x = string.rangeOfCharacter(from: NSCharacterSet.decimalDigits) {
            return true
        } else {
            return false
        }
    }
}
