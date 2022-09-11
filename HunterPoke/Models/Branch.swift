//
//  Branch.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class Branch: Object {
    @Persisted (primaryKey: true) var _id: ObjectId = ObjectId.generate()
    @Persisted var name: String
    @Persisted var address: String
    @Persisted var phone: String
}
