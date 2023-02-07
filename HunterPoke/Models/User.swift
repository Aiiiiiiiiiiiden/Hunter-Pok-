//
//  User.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 14/10/2565 BE.
//

import Foundation
import RealmSwift

// For Database Partition
enum PartitionRole: String {
    case unknown = "Unknown"
    case general = "General"
    case manager = "Manager"
    case emquartier = "Emquartier"
    case commons = "Commons"
    case siam = "Siam"
}

class MyUser {
    static var app: App!
}

class HunterUser: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: String = UUID().uuidString
    @Persisted var email: String
    
    // Partition
    @Persisted var partition: String
    @Persisted var role: String
    
    convenience init(email: String, partition: String, role: String) {
        self.init()
        self.email = email
        self.partition = partition
        self.role = role
    }
}
