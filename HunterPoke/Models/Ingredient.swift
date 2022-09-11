//
//  Ingredient.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class Ingredient: Object {
    @Persisted (primaryKey: true) var _id: ObjectId
    @Persisted var name: String
    @Persisted var creation_date: Date
    @Persisted var shelf_life: Int
    @Persisted var group: Group
}

class StandYield: Object {
    @Persisted (primaryKey: true) var _id: ObjectId
    @Persisted var ingredient: Ingredient
    @Persisted var value: Double
    @Persisted var from_date: Date
}
