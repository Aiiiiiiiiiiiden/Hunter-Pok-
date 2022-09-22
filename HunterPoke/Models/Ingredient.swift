//
//  Ingredient.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 9/9/2565 BE.
//

import Foundation
import RealmSwift

class Ingredient: Object {
    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
    @Persisted var name: String
    @Persisted var image: Data
    @Persisted var shelf_life: Int
    @Persisted var gps_standard: Double
    @Persisted var gps_upperlower: Double
    @Persisted var yield_standard: Double
    @Persisted var yield_upperlower: Double
    @Persisted var creation_date: Date
    @Persisted(originProperty: "ingredients") var group: LinkingObjects<Group>
    
    override init() {
        super.init()
    }
    
    init(name: String, imageData: Data, shelfLife: Int, gpsStandard: Double, gpsUpperLower: Double, yieldStandard: Double, yieldUpperLower: Double) {
        self.name = name
        self.image = imageData
        self.shelf_life = shelfLife
        self.gps_standard = gpsStandard
        self.gps_upperlower = gpsUpperLower
        self.yield_standard = yieldStandard
        self.yield_upperlower = yieldUpperLower
        self.creation_date = Date()
    }

    
    
}
