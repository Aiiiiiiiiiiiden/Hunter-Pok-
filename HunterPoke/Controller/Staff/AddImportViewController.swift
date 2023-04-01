//
//  AddImportViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/10/2565 BE.
//

import UIKit
import RealmSwift
import LGButton

class AddImportViewController: UIViewController {
    
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var recordButton: LGButton!
    @IBOutlet weak var importAmountTextField: CustomTextField!
    
    var ingredient: Ingredient!
    var ingredientId: String!
    var type: InventoryType!
    var defaultRealm: Realm!

    override func viewDidLoad() {
        super.viewDidLoad()

        prepareViews()
        prepareRealm()
    }
    

    func prepareViews() {
        
        ingredientNameLabel.text = "\(type.rawValue) - \(ingredient.name)"
        headerTitle.text = "Import"
        importAmountTextField.delegate = self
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
        recordButton.isLoading = true
        
        if let importAmountText = importAmountTextField.text,
            let importAmount = Double(importAmountText) {
            
            if type == .RawMaterial {
                
                if checkRMUsage(newImportAmount: importAmount) {
                    
                    let rmImport = RM_Import()
                    rmImport.ingredientId = ingredientId
                    rmImport.partition = RealmManager.shared.partition
                    rmImport.total_amount = importAmount
                    
                    do {
                        try defaultRealm.write {
                            defaultRealm.add(rmImport)
                        }
                        
                        NotificationCenter.default.post(name: .RMImportAdded, object: nil)
                        
                        self.dismiss(animated: true)
                        
                    } catch {
                        print("Error Adding RM_Import")
                        print(error.localizedDescription)
                    }
                    
                } else {
                    
                    openAlert(title: "Insuffient Balance",
                              message: "Something serious wrong at this point :(",
                              alertStyle: .alert,
                              actionTitles: ["OK"],
                              actionStyles: [.default],
                              actions: [
                                {_ in
                                    self.recordButton.isLoading = false
                                }
                              ])
                    
                }
                
            } else {
                
                if checkPRPUsage(newImportAmount: importAmount) {
                    
                    let prpImport = PRP_Import()
                    prpImport.ingredientId = ingredientId
                    prpImport.partition = RealmManager.shared.partition
                    prpImport.total_amount = importAmount
                    
                    do {
                        try defaultRealm.write({
                            defaultRealm.add(prpImport)
                        })
                        
                        self.dismiss(animated: true)
                        
                    } catch {
                        print("Error Adding PRP_Improt")
                        print(error.localizedDescription)
                    }
                    
                } else {
                    
                    openAlert(title: "Insuffient Balance",
                              message: "Something serious wrong at this point :(",
                              alertStyle: .alert,
                              actionTitles: ["OK"],
                              actionStyles: [.default],
                              actions: [
                                {_ in
                                    self.recordButton.isLoading = false
                                }
                              ])
                    
                }
                
            }
            
        } else {
            openAlert(title: "Invalid Amount",
                      message: "Please enter improt amount before recording.",
                      alertStyle: .alert,
                      actionTitles: ["OK"],
                      actionStyles: [.default], actions: [
                {_ in
                    self.recordButton.isLoading = false
                }
            ])
        }
        
    }
    
    
    // Always returns true for Imports
    func checkRMUsage(newImportAmount: Double) -> Bool {
        
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: Date()), getIngredientPredicate(id: ingredientId)])
        let rmUsage = defaultRealm.objects(RM_Usage.self).filter(predicate).first!
        let rmWastes = defaultRealm.objects(RM_Waste.self).filter(predicate)
        let rmImports = defaultRealm.objects(RM_Import.self).filter(predicate)
        let rmExports = defaultRealm.objects(RM_Export.self).filter(predicate)
        
        let beginning = rmUsage.beginningBalance
        let ending = rmUsage.endingBalance ?? 0.0
        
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
        
        let start = beginning + totalImport + newImportAmount
        let end = totalExport + totalWastes + ending
        
        if start < end {
            return false
        } else {
            
            // If it is valid, change the usage too.
            do {
                try defaultRealm.write({
                    rmUsage.usageAmount = start - end
                })
            } catch {
                print("Error changing RM_Usage-usageAmount while adding Import.")
                print(error.localizedDescription)
            }
            
            return true
        }
        
    }
    
    // Always returns true for Imports
    func checkPRPUsage(newImportAmount: Double) -> Bool {
        
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: Date()), getIngredientPredicate(id: ingredientId)])
        let prpUsage = defaultRealm.objects(PRP_Usage.self).filter(predicate).first!
        let prpPreparations = defaultRealm.objects(Preparation.self).filter(predicate)
        let prpWastes = defaultRealm.objects(PRP_Waste.self).filter(predicate)
        let prpImports = defaultRealm.objects(PRP_Import.self).filter(predicate)
        let prpExports = defaultRealm.objects(PRP_Export.self).filter(predicate)
        
        let beginning = prpUsage.beginningBalance
        let ending = prpUsage.endingBalance ?? 0.0
        
        var totalPrepAmount = 0.0
        var totalImport = 0.0
        var totalExport = 0.0
        var totalWastes = 0.0
        
        for prep in prpPreparations {
            totalPrepAmount += prep.preparedAmount
        }
        
        for prpImport in prpImports {
            totalImport += prpImport.total_amount
        }
        
        for prpExport in prpExports {
            totalExport += prpExport.total_amount
        }
        
        for prpWaste in prpWastes {
            totalWastes += prpWaste.amount
        }
        
        let start = beginning + totalImport + totalPrepAmount + newImportAmount
        let end = totalExport + totalWastes + ending
        
        if start < end {
            return false
        } else {
            
            do {
                
                try defaultRealm.write({
                    prpUsage.usageAmount = start - end
                })
                
            } catch {
                print("Error changing PRP_Usage-usageAmount while adding Import.")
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

extension AddImportViewController: UITextFieldDelegate {
    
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

