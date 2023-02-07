//
//  MenuIngredientAmountTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/11/2565 BE.
//

import UIKit

protocol MenuIngredientAmountDelegate {
    func amountChanged(for ingredientId: String, amount: Double)
}

class MenuIngredientAmountTableViewCell: UITableViewCell {
    
    @IBOutlet weak var ingredientImageView: UIImageView!
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var ingredientAmountTF: CustomTextField!
    @IBOutlet weak var ingredientAmountLabel: UILabel!
    @IBOutlet weak var rightContainerView: UIView!

    static let identifier = "menuIngredinetAmountTableViewCell"
    
    var ingredientId: String!
    var delegate: MenuIngredientAmountDelegate!
    var viewOnly: Bool = false {
        didSet {
            if viewOnly == true {
                ingredientAmountTF.isHidden = true
                ingredientAmountLabel.isHidden = false
            }
        }
    }
    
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
        
        ingredientAmountTF.delegate = self
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func select() {
//        DispatchQueue.main.async {
            self.rightContainerView.backgroundColor = UIColor(named: K.Colors.primary_softer)!
            self.ingredientAmountTF.borderColor = UIColor(named: K.Colors.primary_soft)
            self.ingredientAmountTF.textColor = UIColor(named: K.Colors.primary)
//        }
        
    }
    
    func deselect() {
//        DispatchQueue.main.async {
            self.rightContainerView.backgroundColor = UIColor(named: K.Colors.gray5)
            self.ingredientAmountTF.borderColor = .white
            self.ingredientAmountTF.textColor = UIColor(named: K.Colors.gray3)
//        }
    }
    
}

extension MenuIngredientAmountTableViewCell: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.locale = .current
        formatter.roundingMode = .down
        
        print(string)
        let existingTextHasDecimalSeparator = textField.text?.range( of: ".")
        let replacementTextHasDecimalSeparator = string.range( of: ".")

        let charactersNotAllowed = NSCharacterSet.letters
        let specialCharacters = "!@#$%^&*()_+{}][:\"\';?><,/'§€£¥|~…\\-=`~"
        let specialCharactersNotAllowed = CharacterSet(charactersIn: specialCharacters)
        
        let replacementTextHasLetter = string.rangeOfCharacter(from: charactersNotAllowed)
        
        let replacementTextHasSymbols = string.rangeOfCharacter(from: specialCharactersNotAllowed)

        if existingTextHasDecimalSeparator != nil && replacementTextHasDecimalSeparator != nil {
            // Do not allow multiple decimal separators
            return false
        }
        if replacementTextHasLetter != nil || replacementTextHasSymbols != nil  {
            // Do not allow letters
            return false
        }
            
        print("TextField Text: \(textField.text)")
        print("Range: \(range)")
        print("Replacement: \(string)")
        
        textField.text = textField.text == "0.0" ? "" : textField.text
        
        
//        string = string == "" ? "0" : string

//        delegate.changedAmount(amount: Double(textField.text)!, indexPath: indexPath)
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField, reason: UITextField.DidEndEditingReason) {
        if textField.text!.isEmpty {
            textField.text = "0.0"
            delegate.amountChanged(for: ingredientId, amount: 0.0)
            self.deselect()
        } else if textField.text == "0.0" {
            self.deselect()
        } else {
            let value = Double(textField.text!)!
            textField.text = "\(value)"
            delegate.amountChanged(for: ingredientId, amount: value)
        }
    }
}

