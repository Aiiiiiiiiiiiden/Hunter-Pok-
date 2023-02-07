//
//  Supplier.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class Supplier: Object, ObjectKeyIdentifiable {
    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String
    
    @Persisted var forBranch: Branch?
    @Persisted var name: String
    @Persisted var address: String
    @Persisted var phone: String
}
