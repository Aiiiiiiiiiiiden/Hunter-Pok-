//
//  Branch.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class Branch: Object, ObjectKeyIdentifiable {
    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
    @Persisted var partition: String = "General"
    @Persisted var name: String
    @Persisted var image: Data?
    @Persisted var address: String?
    @Persisted var phone: String?

    convenience init(name: String) {
        self.init()
        self.name = name
    }
}
