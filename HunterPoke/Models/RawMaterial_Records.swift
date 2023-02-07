//
//  RawMaterial.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class RM_Usage: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var beginningBalance: Double
    @Persisted var endingBalance: Double?
    @Persisted var usageAmount: Double?
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
    
    func updateUsageAmount(wastes: [RM_Waste]?,
                           imports: [RM_Import]?,
                           exports: [RM_Export]?) -> Bool {
        var totalImport: Double = 0
        var totalExport: Double = 0
        var totalWaste: Double = 0
        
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
        
        let newBeginningBalance = beginningBalance + totalImport - totalExport - totalWaste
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

class RM_Import: Object, ObjectKeyIdentifiable {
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

class RM_Export: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var receiverBranch: String
    @Persisted var total_amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class RM_Waste: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var amount: Double
    @Persisted var reason: String
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
    
    var rmWaste: RMWaste {
        get { return RMWaste(rawValue: reason) ?? .none }
        set { self.reason = newValue.rawValue }
    }
    
    
}

enum RMWaste: String {
    case none
    case expired
    case defect
}
