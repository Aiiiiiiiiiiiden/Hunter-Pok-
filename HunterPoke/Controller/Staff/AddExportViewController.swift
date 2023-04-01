//
//  AddExportViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 3/11/2565 BE.
//

import UIKit
import iOSDropDown
import LGButton
import RealmSwift

class AddExportViewController: UIViewController {
    
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var headerTitle: UILabel!
    @IBOutlet weak var recordButton: LGButton!
    @IBOutlet weak var exportAmountTextField: CustomTextField!
    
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
        headerTitle.text = "Export"
        exportAmountTextField.delegate = self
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
        
        if let exportAmountText = exportAmountTextField.text {
            
            let exportAmount = Double(exportAmountText)!
            
            do {
                try self.defaultRealm.write {
                    if type == .RawMaterial {
                        let rmExport = RM_Export()
                        rmExport.ingredientId = ingredientId
                        rmExport.partition = RealmManager.shared.partition
                        rmExport.total_amount = exportAmount
                        
                        // Change to dynamic data source from drop down
                        if RealmManager.shared.partition == PartitionRole.emquartier.rawValue {
                            rmExport.receiverBranch = "Commons"
                        } else {
                            rmExport.receiverBranch = "Emquartier"
                        }
                        
                        defaultRealm.add(rmExport)
                        NotificationCenter.default.post(name: .RMExportAdded, object: nil)
                        
                    } else {
                        let prpExport = PRP_Export()
                        prpExport.ingredientId = ingredientId
                        prpExport.partition = RealmManager.shared.partition
                        prpExport.total_amount = exportAmount
                        
                        // Change to dynamic data source from drop down
                        if RealmManager.shared.partition == PartitionRole.emquartier.rawValue {
                            prpExport.receiverBranch = "Commons"
                        } else {
                            prpExport.receiverBranch = "Emquartier"
                        }
                        
                        defaultRealm.add(prpExport)
                    }
                    
                    self.dismiss(animated: true)
                }
            } catch {
                print(error.localizedDescription)
            }
        }
        
    }

    @IBAction func crossClicked(_ sender: Any) {
        self.dismiss(animated: true)
    }
}

extension AddExportViewController: UITextFieldDelegate {
    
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

