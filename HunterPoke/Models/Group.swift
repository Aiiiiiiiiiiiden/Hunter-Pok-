//
//  Group.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import RealmSwift

class Group: Object {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    @Persisted var name: String    
    @Persisted var prepUsage: PrepUsageOption
    @Persisted var prepWaste: PrepWasteOption
    @Persisted var rcEachPrep: EachPrepOption
    @Persisted var rcPrepareEB: PrepareEBOption
    @Persisted var ingredients = List<Ingredient>()
    @Persisted var created_date: Date
    
    override init() {
        super.init()
    }
    
    init(name: String, prepUsage: PrepUsageOption, prepWaste: PrepWasteOption, rcEachPrep: EachPrepOption, rcPrepareEB: PrepareEBOption) {
        self.name = name
        self.prepUsage = prepUsage
        self.prepWaste = prepWaste
        self.rcEachPrep = rcEachPrep
        self.rcPrepareEB = rcPrepareEB
        self.created_date = Date()
    }
}

enum PrepareEBOption: String, PersistableEnum {
    case none
    case yes
    case no
}

enum EachPrepOption: String, PersistableEnum {
    case none
    case no
    case yes
    case yesWithPrepWaste
    case yesWithBeforePrep
    case yesWithPrepWasteNBeforePrep
}

enum PrepWasteOption: String, PersistableEnum {
    case none
    case fromPrepRecord
    case fromUsages
}

enum PrepUsageOption: String, PersistableEnum {
    case none
    case fromPreparedEB
    case fromPOS
    
}
