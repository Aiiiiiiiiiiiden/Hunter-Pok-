//
//  RawMaterial.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class RM_EndingBalance: Object {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var ingredientID: String
    @Persisted var branchID: String
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class RM_Usage: Object {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var ingredientID: String
    @Persisted var branchID: String
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class RM_BeginningBalance: Object {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var ingredientID: String
    @Persisted var branchID: String
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
}

class RM_Import: Object {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var ingredientID: String
    @Persisted var branchID: String
    @Persisted var supplierID: String
    @Persisted var total_amount: Double
    @Persisted var net_import: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}
