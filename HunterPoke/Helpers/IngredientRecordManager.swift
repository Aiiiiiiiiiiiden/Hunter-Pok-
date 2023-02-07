//
//  IngredientRecordManager.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 26/10/2565 BE.
//

import Foundation
import RealmSwift

class IngredientRecordManager {
    
    static let shared = IngredientRecordManager()
    
    
    
    func getDateANDIngredientCompoundPredicate(date: Date, id: String) -> NSPredicate {
        return NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: date), getIngredientPredicate(id: id)])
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
    
    
    func getActualRMUsage(branch partition: String, ingredientId: String, date: Date = Date()) -> Double {
        do {
            let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: date), getIngredientPredicate(id: ingredientId)])
            
            let config = RealmManager.shared.user.configuration(partitionValue: partition)
            let realm = try Realm(configuration: config)
            
            let rmUsage = realm.objects(RM_Usage.self).filter(predicate).first!
            
            if rmUsage.endingBalance == nil {
                return 0.0
            } else {
                
                let rmImports = realm.objects(RM_Import.self).filter(predicate)
                let rmExports = realm.objects(RM_Export.self).filter(predicate)
                let rmWastes = realm.objects(RM_Waste.self).filter(predicate)
                
                let beginnginBalance = rmUsage.beginningBalance
                let endinBalance = rmUsage.endingBalance!
                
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
                
                let start = beginnginBalance + totalImport
                let end = totalExport + totalWastes + endinBalance
                
                if start < end {
                    return -1
                } else {
                    return start - end
                }
            }
        } catch {
            print("Error getting actual RM_Usage.")
            print(#function)
            print(error.localizedDescription)
            return 0.0
        }
    }
    
    
    func getActualPRPUsage(branch partition: String, ingredientId: String, date: Date = Date()) throws ->  Double {
        
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: date), getIngredientPredicate(id: ingredientId)])
        
        do {
            let config = RealmManager.shared.user.configuration(partitionValue: partition)
            let realm = try Realm(configuration: config)
            
            let ingredient = realm.object(ofType: Ingredient.self, forPrimaryKey: ingredientId)
            let group = ingredient!.group.first!
            
            if group.groupType == .ShelfLife0 {
                
                // Return Standard Prepared Usage
                //
                let rmUsage = getActualRMUsage(branch: partition, ingredientId: ingredientId)
                
                if rmUsage == -1 {
                    return -1
                } else {
                    return rmUsage * (ingredient!.standardYield * 0.01)
                }
                
            } else {
                
                let prpUsage = realm.objects(PRP_Usage.self).filter(predicate).first
                
                if prpUsage!.endingBalance == nil {
                    return 0.0
                } else {
                    
                    let prpImports = realm.objects(PRP_Import.self).filter(predicate)
                    let prpExports = realm.objects(PRP_Export.self).filter(predicate)
                    let prpWastes = realm.objects(PRP_Waste.self).filter(predicate)
                    
                    let beginnginBalance = prpUsage!.beginningBalance
                    let endinBalance = prpUsage!.endingBalance!
                    
                    var totalImport = 0.0
                    var totalExport = 0.0
                    var totalWastes = 0.0
                    
                    for prpImport in prpImports {
                        totalImport += prpImport.total_amount
                    }
                    
                    for prpExport in prpExports {
                        totalExport += prpExport.total_amount
                    }
                    
                    for prpWaste in prpWastes {
                        totalWastes += prpWaste.amount
                    }
                    
                    let start = beginnginBalance + totalImport
                    let end = totalExport + totalWastes + endinBalance
                    
                    if start < end {
                        return -1
                    } else {
                        return start - end
                    }
                }
            }
        } catch {
            print("Error getting actual RM_Usage.")
            print(#function)
            throw error
        }
    }
    
    func getYield() {
        
    }
    
}
