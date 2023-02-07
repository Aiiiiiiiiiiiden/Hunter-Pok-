//
//  Group.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import RealmSwift

class Group: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String = "General"
    
    @Persisted var name: String
    @Persisted var ingredients = List<Ingredient>()
    @Persisted var type = GroupType.ShelfLife0.rawValue
    @Persisted var date = Date()
    @Persisted var mod_date: Date?
    
    convenience init(name: String) {
        self.init()
        self.name = name
    }
    
    var groupType: GroupType {
        get { GroupType(rawValue: type)! }
        set { type = newValue.rawValue }
    }
    
}

enum GroupType: String {
    case ShelfLife1 = "Shelf Life Equals 1"
    case NoPreparationWaste = "No Preparation Waste"
    case ShelfLife0 = "No Prepared Ingredient Records"
    
    var description: String {
        switch self {
        case .ShelfLife1:
            return "Ingredients in this group will have shelf life of 1. Beginning Balance and Ending Balance of Prepared Ingredient will be 0 every day. Therefore Staff won't need to record Balances, but they can still record preparation amount, imports, exports and wastes."
        case .NoPreparationWaste:
            return "Ingredients in this group will not record any preparation waste, and must have more than 1 day of shelf life. "
        case .ShelfLife0:
            return "Ingredients in this group have 0 shelf life, meaning these ingredients will be used right away after they prepared. Therefore, no preparation data, such as balances, imports, exports, wastes of prepared ingredients will be recorded by Staff."
        }
    }
}

