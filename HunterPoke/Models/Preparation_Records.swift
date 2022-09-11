//
//  Preparation.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class PRP_EndingBalance: Object {
    @Persisted (primaryKey: true) var _id: ObjectId = ObjectId.generate()
    @Persisted var forIngredient: Ingredient
    @Persisted var forBranch: Branch
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class PRP_Usage: Object {
    @Persisted (primaryKey: true) var _id: ObjectId = ObjectId.generate()
    @Persisted var forIngredient: Ingredient
    @Persisted var forBranch: Branch
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}

class PRP_BeginningBalance: Object {
    @Persisted (primaryKey: true) var _id: ObjectId = ObjectId.generate()
    @Persisted var forIngredient: Ingredient
    @Persisted var forBranch: Branch
    @Persisted var amount: Double
    @Persisted var date: Date = Date()
}

class PRP_Import: Object {
    @Persisted (primaryKey: true) var _id: ObjectId = ObjectId.generate()
    @Persisted var forIngredient: Ingredient
    @Persisted var forBranch: Branch
    @Persisted var supplier_id: Supplier
    @Persisted var total_amount: Double
    @Persisted var net_import: Double
    @Persisted var date: Date = Date()
    @Persisted var mod_date: Date?
}
