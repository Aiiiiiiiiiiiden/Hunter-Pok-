//
//  Ingredient.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class Ingredient: Object, ObjectKeyIdentifiable {
    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String = "General"
    
    @Persisted var name: String
    @Persisted var image: Data
    @Persisted var shelf_life: Int
    @Persisted var hasUnwrapped: Bool
    @Persisted var date: Date
    @Persisted var mod_date: Date
    @Persisted var standardYield: Double
    
    // In percent value
    @Persisted var theoreticalThreshold: Double
    
    @Persisted(originProperty: "ingredients") var group: LinkingObjects<Group>
    
    override init() {
        super.init()
    }
    
    init(name: String, imageData: Data, shelfLife: Int) {
        self.name = name
        self.image = imageData
        self.shelf_life = shelfLife
        self.date = Date()
        self.mod_date = Date()
    }
}



//class GramPerSales: Object {
//    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
//    @Persisted var partition: String
//    @Persisted var ingredientId: String
//    @Persisted var standard: Double
//    @Persisted var limit: Double
//
//    override init() {
//        super.init()
//    }
//
//    convenience init(partition: String, ingredientId: String) {
//        self.init()
//        self.partition = partition
//        self.ingredientId = ingredientId
//        self.standard = 0.0
//        self.limit = 0.0
//    }
//
//    init(partition: String, ingredientId: String, standard: Double, limit: Double) {
//        self.partition = partition
//        self.ingredientId = ingredientId
//        self.standard = standard
//        self.limit = limit
//    }
//
//    var limitDescription: String {
//        get { return "\(limit)%" }
//    }
//}
//
//class Yield: Object, ObjectKeyIdentifiable {
//    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
//    @Persisted var partition: String
//    @Persisted var ingredientId: String
//    @Persisted var standard: Double
//    @Persisted var limit: Double
//
//    override init() {
//        super.init()
//    }
//
//    convenience init(partition: String, ingredientId: String) {
//        self.init()
//        self.partition = partition
//        self.ingredientId = ingredientId
//        self.standard = 0.0
//        self.limit = 0.0
//    }
//
//    init(partition: String, ingredientId: String, standard: Double, limit: Double) {
//        self.partition = partition
//        self.ingredientId = ingredientId
//        self.standard = standard
//        self.limit = limit
//    }
//}
