//
//  AddWasteViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 27/10/2565 BE.
//

import UIKit
import iOSDropDown
import LGButton
import RealmSwift

class AddWasteViewController: UIViewController {
    
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var reasonDropDown: DropDown!
    @IBOutlet weak var recordButton: LGButton!
    @IBOutlet weak var wasteLabel: CustomTextField!
    
    var ingredient: Ingredient!
    var ingredientId: String!
    var type: InventoryType!
    var defaultRealm: Realm!
    
    var amount: Double = 0.0
    var reason: String = ""
    var reasons = [
        RMWaste.defect.rawValue,
        RMWaste.expired.rawValue
    ]
    
    var rmWaste: RMWaste?
    var prpWaste: PRPWaste?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        prepareRealm()
        prepareViews()
    }
    
    func prepareViews() {
        wasteLabel.delegate = self
        ingredientNameLabel.text = "\(type.rawValue) - \(ingredient.name)"
        headerTitle.text = "Waste"
        
        reasonDropDown.optionArray = reasons
        reasonDropDown.didSelect { selectedText, index, id in
            self.reason = selectedText
        }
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
        
        if let wasteText = wasteLabel.text,
           let wasteAmount = Double(wasteText),
           wasteAmount > 0,
           !reason.isEmpty {
            
            if type == .RawMaterial {
                
                if checkRMUsage(newWasteAmount: wasteAmount) {
                    
                    let rmWaste = RM_Waste()
                    rmWaste.partition = RealmManager.shared.partition
                    rmWaste.ingredientId = ingredientId
                    rmWaste.amount = wasteAmount
                    rmWaste.reason = reason
                    
                    do { 
                        try defaultRealm.write {
                            defaultRealm.add(rmWaste)
                        }
                    } catch {
                        print("Error Adding RM_Waste")
                        print(error.localizedDescription)
                    }
                    
                    self.dismiss(animated: true)
                    
                } else {
                    
                    openAlert(title: "Insuffient Balance",
                              message: "Should have enough raw material balance before adding waste or exporting.",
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
                let groupType = RealmManager.shared.currentGroupType
                
                if groupType == .ShelfLife1 {
                    
                    if checkPRPUsage(newWasteAmount: wasteAmount) {
                        
                        let prpWaste = PRP_Waste()
                        prpWaste.partition = RealmManager.shared.partition
                        prpWaste.ingredientId = ingredientId
                        prpWaste.amount = wasteAmount
                        prpWaste.reason = reason
                        
                        do {
                            try defaultRealm.write {
                                defaultRealm.add(prpWaste)
                            }
                        } catch {
                            print("Error Adding PRP_Waste")
                            print(error.localizedDescription)
                        }
                        
                        self.dismiss(animated: true)
                        
                    } else {
                        
                        openAlert(title: "Insuffient Balance",
                                  message: "Should have enough prepared amount before adding waste or exporting.",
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
                    
                    let prpWaste = PRP_Waste()
                    prpWaste.partition = RealmManager.shared.partition
                    prpWaste.ingredientId = ingredientId
                    prpWaste.amount = wasteAmount
                    prpWaste.reason = reason
                    
                    do {
                        try defaultRealm.write {
                            defaultRealm.add(prpWaste)
                        }
                    } catch {
                        print("Error Adding PRP_Waste")
                        print(error.localizedDescription)
                    }
                    
                    self.dismiss(animated: true)
                    
                }
            }
            
        } else {
            openAlert(title: "Invalid Amount",
                      message: "Please enter waste amount or choose a reason of waste before recording.",
                      alertStyle: .alert,
                      actionTitles: ["OK"],
                      actionStyles: [.default], actions: [
                {_ in
                    self.recordButton.isLoading = false
                }
            ])
        }
    }
    
    func checkPRPUsage(newWasteAmount: Double) -> Bool {
        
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
        
        let start = beginning + totalImport + totalPrepAmount
        let end = totalExport + totalWastes + newWasteAmount + ending
        
        if start < end {
            return false
        } else {
            
            do {
                
                try defaultRealm.write({
                    prpUsage.usageAmount = start - end
                })
                
            } catch {
                print("Error changing PRP_Usage-usageAmount while adding Waste.")
                print(error.localizedDescription)
            }
            
            return true
        }
    }
    
    func checkRMUsage(newWasteAmount: Double) -> Bool {
        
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
        
        let start = beginning + totalImport
        let end = totalExport + totalWastes + newWasteAmount + ending
        
        if start < end {
            return false
        } else {
            
            // If it is valid, change the usage too.
            do {
                try defaultRealm.write({
                    rmUsage.usageAmount = start - end
                })
            } catch {
                print("Error changing RM_Usage-usageAmount while adding waste.")
                print(error.localizedDescription)
            }
            
            return true
        }
        
    }
    
    func addWasteRecord(amount: Double, reason: String) {
        
        do {
            try self.defaultRealm.write {
                
                if type == .RawMaterial {
                    
                    let rmWasteRecord = RM_Waste()
                    rmWasteRecord.ingredientId = ingredientId
                    rmWasteRecord.partition = UserDefaults.standard.string(forKey: K.UserDefaultKeys.partition)!
                    rmWasteRecord.amount = amount
                    rmWasteRecord.reason = reason
                    
                    defaultRealm.add(rmWasteRecord)
                    self.dismiss(animated: true)
                    
                } else {
                    
                    let prpWasteRecord = PRP_Waste()
                    prpWasteRecord.ingredientId = ingredientId
                    prpWasteRecord.partition = UserDefaults.standard.string(forKey: K.UserDefaultKeys.partition)!
                    prpWasteRecord.amount = amount
                    prpWasteRecord.reason = reason
                    
                    defaultRealm.add(prpWasteRecord)
                    self.dismiss(animated: true)
                    
                }
            }
        } catch {
            
            print("Error adding waste record.")
            print(error.localizedDescription)
            
        }
    }
    
    @IBAction func crossClicked(_ sender: Any) {
        self.dismiss(animated: true)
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
}

extension AddWasteViewController: UITextFieldDelegate {
    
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
