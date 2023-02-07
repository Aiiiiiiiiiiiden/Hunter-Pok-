//
//  Preparation.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 10/9/2565 BE.
//

import Foundation
import RealmSwift


// How much prepared from a raw material
// PreparedAmount = (RawMat or Unwrapped RawMat) - wasteAmount
//
//
// Only Salmon and Tuna (ShelfLife = 1) record preparationWaste or wasteAmount of Preparation
// ExpiredDate - must be assigned from Ingredient's shelf life
//
class Preparation: Object, ObjectKeyIdentifiable {
    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var ingredientId: String
    @Persisted var preparedAmount: Double
    @Persisted var wasteAmount: Double?
    @Persisted var unwrappedRM: Double?
    @Persisted var expire_date: Date
    @Persisted var date: Date = Date()
    @Persisted var modified_date: Date?
    
    var yield: Double? {
        get {
            if wasteAmount != nil {
                let rawmat = preparedAmount + wasteAmount!
                return ((preparedAmount/rawmat) * 100).twoDigits
            } else {
                return nil
            }
            
        }
    }
}


