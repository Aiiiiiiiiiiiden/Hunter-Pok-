//
//  Group.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import RealmSwift

class Group: Object {
    @Persisted(primaryKey: true) var _id: ObjectId = ObjectId.generate()
    @Persisted var name: String
    @Persisted var prep_usage: Prep_Usage
    @Persisted var prep_waste: Prep_Waste
    @Persisted var rc_each_prep: RC_Each_Prep
    @Persisted var rc_prepare_eb: RC_Prepare_EB
    @Persisted var ingredients = List<Ingredient>()
}


class Prep_Usage: EmbeddedObject {
    @Persisted var option: String
}

class Prep_Waste: EmbeddedObject {
    @Persisted var option: String
}

class RC_Each_Prep: EmbeddedObject {
    @Persisted var option: String
}

class RC_Prepare_EB: EmbeddedObject {
    @Persisted var option: String
}
