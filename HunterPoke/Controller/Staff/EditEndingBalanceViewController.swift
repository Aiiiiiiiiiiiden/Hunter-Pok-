//
//  EditEndingBalanceViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 27/10/2565 BE.
//

import UIKit
import LGButton
import RealmSwift

protocol EndingBalanceProtocol {
    func updateEndingBalance()
}

class EditEndingBalanceViewController: UIViewController {
    
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var recordButton: LGButton!
    @IBOutlet weak var amountTF: CustomTextField!
    
    var ingredient: Ingredient!
    var ingredientId: String!
    var type: InventoryType!
    var defaultRealm: Realm!

    override func viewDidLoad() {
        super.viewDidLoad()

        prepareRealm()
        prepareViews()
    }
    
    func prepareViews() {
        amountTF.delegate = self
        ingredientNameLabel.text = "\(type.rawValue) - \(ingredient.name)"
        headerTitle.text = "Ending Balance"
    }
    
    func prepareRealm() {
        
        Task {
            do {
                let config = RealmManager.shared.defaultRealmConfig
                self.defaultRealm = try Realm(configuration: config!)
            } catch {
                print(error.localizedDescription)
            }
        }
    }

    @IBAction func record(_ sender: Any) {
        
        
        if let amountText = amountTF.text {
            
            recordButton.isLoading = true
            
            let endingBalance = Double(amountText)!
            
            if checkRMEndingBalance(endingBalance: endingBalance) {
                
                let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: Date()), getIngredientPredicate(id: ingredient._id)])
                let rmUsage = defaultRealm.objects(RM_Usage.self).filter(predicate).first!
                
                do {
                    try defaultRealm.write({
                        rmUsage.endingBalance = endingBalance
                    })
                    self.dismiss(animated: true)
                } catch {
                    print(#function)
                    print(error.localizedDescription)
                }
            } else {
                openAlert(title: "Invalid Amount", message: "Ending balance should be greater than input value.", alertStyle: .alert, actionTitles: ["OK"], actionStyles: [.cancel], actions: [
                    {_ in
                        self.recordButton.isLoading = false
                    }
                ])
            }
        }
    }
    
    func checkRMEndingBalance(endingBalance: Double) -> Bool {
        
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: Date()), getIngredientPredicate(id: ingredient._id)])
        
        print("DefaultRealm: \(RealmManager.shared.partition)")
        let rmUsage = defaultRealm.objects(RM_Usage.self).filter(predicate).first!
        let rmImports = defaultRealm.objects(RM_Import.self).filter(predicate)
        let rmExports = defaultRealm.objects(RM_Export.self).filter(predicate)
        let rmWastes = defaultRealm.objects(RM_Waste.self).filter(predicate)
        
        let beginnginBalance = rmUsage.beginningBalance
        
        var totalImport = 0.0
        var totalExport = 0.0
        var totalWastes = 0.0
        
        for rmImport in rmImports {
            totalImport += rmImport.total_amount
        }
        
        for rmExport in rmExports {
            totalExport += rmExport.total_amount
        }
        
        for rmWaste in rmWastes {
            totalWastes += rmWaste.amount
        }
        
        print("Checking Ending Balance before assigning: ")
        print("Beginning: \(beginnginBalance)")
        print("Ending: \(endingBalance)")
        print("Total Import: \(totalImport)")
        print("Total Export: \(totalExport)")
        print("Total Wastes: \(totalWastes)")
        
        let start = beginnginBalance + totalImport
        let end = totalExport + totalWastes + endingBalance
        
        print("New Beginning: \(start)")
        print("New Ending: \(end)")
        if start < end {
            print("RM_Usage is negative.")
            return false
        } else {
            print("RM_Usage will be \(start - end)")
            do {
                try defaultRealm.write {
                    rmUsage.usageAmount = start - end
                }
            } catch {
                print("Error changing usage amount.")
                print(error.localizedDescription)
            }
            return true
        }
    }
    
    func getDatePredicate(date: Date) -> NSPredicate {
        let startOfday = MyDateFormatter.shared.getStartofDay(date: date)
        let endOfday = MyDateFormatter.shared.getEndDay(date: date)
        
        print(#function)
        print(startOfday)
        print(endOfday)
        
        return NSPredicate(format: "date >= %@ AND date < %@", argumentArray: [startOfday, endOfday])// datePredicate
    }
    
    func getIngredientPredicate(id: String) -> NSPredicate {
        return NSPredicate(format: "ingredientId == %@", id)
    }
    
    @IBAction func crossClicked(_ sender: Any) {
        self.dismiss(animated: true)
    }
}

extension EditEndingBalanceViewController: UITextFieldDelegate {
    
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
