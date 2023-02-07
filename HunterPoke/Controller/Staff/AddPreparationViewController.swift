//
//  AddPreparationViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 27/10/2565 BE.
//

import UIKit
import LGButton
import RealmSwift

class AddPreparationViewController: UIViewController {
    
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var totalAmountTF: CustomTextField!
    @IBOutlet weak var wasteAmountTF: CustomTextField!
    @IBOutlet weak var beforePrepTF: CustomTextField!
    @IBOutlet weak var recordButton: LGButton!
    
    @IBOutlet weak var wasteStackView: UIStackView!

    var ingredientId: String!
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        recordButton.isEnabled = false
        totalAmountTF.delegate = self
        wasteAmountTF.delegate = self
        beforePrepTF.delegate = self
        
        checkIngredient()
        if RealmManager.shared.currentGroup.groupType == .NoPreparationWaste {
            wasteStackView.alpha = 0
            wasteStackView.isUserInteractionEnabled = false
        }
    }
    
    func checkIngredient() {
        if let ingredient = RealmManager.shared.currentIngredient {
            ingredientNameLabel.text = "\(ingredient.name)"
        }
    }
    
    
    @IBAction func record(_ sender: Any) {
        recordButton.isLoading = true
        
        do {
            let defaultRealm = try Realm(configuration: RealmManager.shared.defaultRealmConfig)
            let groupType = RealmManager.shared.currentGroupType
            
            if groupType != .NoPreparationWaste {
                // Shelf Life == 0
                
                if  let preparedAmount = totalAmountTF.text,
                    let wasteAmount = wasteAmountTF.text {
                    
                    let prepared = Double(preparedAmount)!
                    let waste = Double(wasteAmount)!
                    
                    let preparation = Preparation()
                    preparation.partition = RealmManager.shared.partition
                    preparation.preparedAmount = prepared
                    preparation.wasteAmount = waste
                    preparation.ingredientId = ingredientId
                    
                    
                    // Expiration Day calculation
                    preparation.expire_date = MyDateFormatter.shared.getEndDay(date: Date())
                    
                    
                    try defaultRealm.write {
                        defaultRealm.add(preparation)
                    }
                }
            } else {
                // Shelf Life > 1
                
                if  let preparedAmount = totalAmountTF.text {
                    
                    let prepared = Double(preparedAmount)!
                    
                    let preparation = Preparation()
                    preparation.partition = RealmManager.shared.partition
                    preparation.preparedAmount = prepared
                    preparation.ingredientId = ingredientId
                    
                    
                    // Expiration Day calculation
                    // Expiration Day calculation
                    let ingredient = RealmManager.shared.currentIngredient
                    let shelfLife = ingredient!.shelf_life
                    
                    var expireDay = MyDateFormatter.shared.getStartofDay(date: Date())
                    expireDay = Calendar.current.date(bySetting: .day, value: shelfLife - 1, of: expireDay)!
                    expireDay = MyDateFormatter.shared.getEndDay(date: expireDay)
                    
                    preparation.expire_date = expireDay
                    
                    
                    try defaultRealm.write {
                        defaultRealm.add(preparation)
                    }
                }
                
            }
            
            self.dismiss(animated: true)
            
        } catch {
            print(error.localizedDescription)
        }
        
    }
    
    @IBAction func crossClicked(_ sender: Any) {
        self.dismiss(animated: true)
    }

}

extension AddPreparationViewController: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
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
        return true
    }
}

