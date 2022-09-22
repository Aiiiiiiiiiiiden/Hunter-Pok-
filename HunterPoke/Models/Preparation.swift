//
//  Preparation.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 10/9/2565 BE.
//

import Foundation
import RealmSwift

class Preparation: Object {
    @Persisted (primaryKey: true) var id: String = UUID().uuidString
    @Persisted var rmUsageID: String
    @Persisted var unwrapped_prep: Unwrapped_Preparation?
    @Persisted var amount: Double
    @Persisted var expire_date: Date
    @Persisted var recorded_date: Date
    @Persisted var modified_date: Date
    @Persisted var ingredientID: String
//    @Persisted var ingredient: Ingredient
//    private let ingredients: 
}

class PreparationWaste: Object {
    @Persisted (primaryKey: true) var id: String = UUID().uuidString
    @Persisted var preparation: Preparation?
    @Persisted var amount: Double
    @Persisted var recorded_date: Date
    @Persisted var modified_date: Date
}

class Unwrapped_Preparation: EmbeddedObject {
    @Persisted var amount: Double
}
