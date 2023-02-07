//
//  Preparation.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift


class TheoreticalUsage: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class  PRP_Usage: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var beginningBalance: Double
    @Persisted var endingBalance: Double?
    @Persisted var usageAmount: Double?
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
    
    
    func updateUsageAmount(preparations: [Preparation]?,
                           wastes: [PRP_Waste]?,
                           imports: [PRP_Import]?,
                           exports: [PRP_Export]?) -> Bool {
        
        var totalPreparedAmount: Double = 0
        var totalImport: Double = 0
        var totalExport: Double = 0
        var totalWaste: Double = 0
        
        if let preparations = preparations {
            for prep in preparations {
                totalPreparedAmount += prep.preparedAmount
            }
        }
        
        if let wastes = wastes {
            for waste in wastes {
                totalWaste += waste.amount
            }
        }
        
        if let imports = imports {
            for rmImport in imports {
                totalImport += rmImport.total_amount
            }
        }
        
        if let exports = exports {
            for rmExport in exports {
                totalExport += rmExport.total_amount
            }
        }
        
        guard let endingBalance = endingBalance else {
            print("EndingBalance found nil.")
            return false
        }
        
        let newBeginningBalance = beginningBalance + totalPreparedAmount + totalImport - totalExport
        if newBeginningBalance >= endingBalance {
            print("UsageAmount updated.")
            self.usageAmount = newBeginningBalance - endingBalance
            return true
        } else {
            print("BeginningBalance is less than EndingBalance.")
            return false
        }
        
    }
}


class PRP_Import: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var supplierName: String
    @Persisted var total_amount: Double
    @Persisted var net_import: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class PRP_Export: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var receiverBranch: String
    @Persisted var total_amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class PRP_Waste: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var amount: Double
    @Persisted var reason: String
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
    
    var rmWaste: PRPWaste {
        get { return PRPWaste(rawValue: reason) ?? .none }
        set { self.reason = newValue.rawValue }
    }
    
}

enum PRPWaste: String {
    case none
    case defect
    case expired
}
